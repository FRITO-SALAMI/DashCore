package com.dashcore.app

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.Normalizer
import java.util.PriorityQueue
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.*

/** Read-only regional maps. All SQL and routing runs on one bounded worker. */
class OfflineMapDatabase(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "io.dashcore.app/offline_maps")
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val generation = AtomicInteger()
    private var database: SQLiteDatabase? = null
    private var currentPath = ""
    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "cancel") { generation.incrementAndGet(); result.success(null) }
            else {
                val ticket = generation.get()
                worker.execute {
                    try {
                        if (call.method == "close") {
                            database?.close(); database = null; currentPath = ""
                            main.post { result.success(null) }; return@execute
                        }
                        val path = call.argument<String>("path") ?: error("Missing map")
                        // Only application-owned downloads, never arbitrary external files.
                        val file = File(path).canonicalFile
                        val allowed = File(context.applicationInfo.dataDir).canonicalPath + File.separator
                        require(file.path.startsWith(allowed) && file.name.matches(Regex("[a-z0-9_-]+-v[0-9]+\\.sqlite")))
                        if (path != currentPath) {
                            database?.close()
                            database = SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READONLY)
                            database!!.execSQL("PRAGMA cache_size=-3072")
                            currentPath = path
                        }
                        val db = database!!
                        db.rawQuery("PRAGMA user_version",null).use{it.moveToFirst()}
                        val value: Any? = when(call.method) {
                            "metadata" -> {
                                val values = mutableMapOf<String, Any?>()
                                db.rawQuery("SELECT key,value FROM metadata", null).use { c ->
                                    while(c.moveToNext()) values[c.getString(0)] = jsonValue(c.getString(1))
                                }
                                values
                            }
                            "viewport" -> viewport(db, call.argument<Double>("lat")!!, call.argument<Double>("lon")!!, call.argument<Double>("span")!!)
                            "search" -> {
                                val query = Normalizer.normalize(call.argument<String>("query")!!.lowercase(), Normalizer.Form.NFD).replace(Regex("\\p{M}"), "")
                                val words = query.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }.take(5)
                                if (words.isEmpty()) emptyList<Any>() else {
                                    val matches = mutableListOf<List<Any>>()
                                    db.rawQuery("SELECT name,lat,lon FROM places WHERE " + words.joinToString(" AND ") { "normalized LIKE ? ESCAPE '\\'" } + " LIMIT 25", words.map { "%" + it.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%" }.toTypedArray()).use { c ->
                                        while(c.moveToNext()) matches.add(listOf(c.getString(0),c.getDouble(1),c.getDouble(2)))
                                    }; matches
                                }
                            }
                            "route" -> route(db, call.argument<List<Double>>("start")!!, call.argument<List<Double>>("target")!!,ticket)
                            else -> error("Unknown map operation")
                        }
                        main.post { result.success(value) }
                    } catch (e: Exception) { main.post { result.error("OFFLINE_MAP",e.message,null) } }
                }
            }
        }
    }
    private fun jsonValue(value: String): Any? = when (val v = org.json.JSONTokener(value).nextValue()) {
        is JSONArray -> List(v.length()) { jsonValue(v.get(it).toString()) }
        JSONObject.NULL -> null
        else -> v
    }
    private fun points(json: String): List<List<Double>> {
        val a = JSONArray(json)
        return List(a.length()) { i -> val p = a.getJSONArray(i);listOf(p.getDouble(0),p.getDouble(1)) }
    }
    private fun cells(lat: Double, lon: Double, radius: Double): List<String> {
        val result = mutableListOf<String>()
        for(y in floor((lat-radius/111320)*100).toInt()..floor((lat+radius/111320)*100).toInt())
            for(x in floor((lon-radius/105600)*100).toInt()..floor((lon+radius/105600)*100).toInt()) result.add("$y:$x")
        return result
    }
    private fun viewport(db: SQLiteDatabase, lat: Double, lon: Double, span: Double): Map<String,Any> {
        val region = cells(lat,lon,span.coerceIn(500.0,10000.0))
        val nodes = mutableListOf<List<Double>>()
        val roads = mutableListOf<List<Any>>()
        db.rawQuery("SELECT DISTINCT w.id,w.name,w.kind,w.geometry FROM way_cells c JOIN ways w ON w.id=c.way WHERE c.cell IN (${region.joinToString(","){"?"}}) LIMIT 1800",region.toTypedArray()).use { c ->
            while(c.moveToNext() && nodes.size < 45000) {
                val geometry = points(c.getString(3)); val start = nodes.size
                nodes.addAll(geometry);roads.add(listOf(geometry.indices.map{start+it},c.getString(1),c.getString(2),0))
            }
        }
        return mapOf("nodes" to nodes,"roads" to roads,"places" to emptyList<Any>())
    }
    private fun meters(a: List<Double>, b: List<Double>) = hypot((a[0]-b[0])*111320,(a[1]-b[1])*105600)
    private fun nearest(db: SQLiteDatabase, p: List<Double>): Long? {
        val region=cells(p[0],p[1],350.0); var best=350.0;var id: Long?=null
        db.rawQuery("SELECT id,lat,lon FROM nodes WHERE cell IN (${region.joinToString(","){"?"}})",region.toTypedArray()).use { c ->
            while(c.moveToNext()) { val d=meters(p,listOf(c.getDouble(1),c.getDouble(2)));if(d<best){best=d;id=c.getLong(0)} }
        };return id
    }
    private data class State(val node: Long,val way: Long,val history: List<Long> = emptyList(),val previousNode: Long = -1)
    private data class Entry(val state: State,val g: Double,val f: Double)
    private data class Previous(val state: State,val edge: Long)
    private fun route(db: SQLiteDatabase, start: List<Double>, target: List<Double>, ticket: Int): List<List<Double>> {
        val from=nearest(db,start)?:return emptyList(); val to=nearest(db,target)?:return emptyList()
        val goal=db.rawQuery("SELECT lat,lon FROM nodes WHERE id=?",arrayOf(to.toString())).use{it.moveToFirst();listOf(it.getDouble(0),it.getDouble(1))}
        val uTurnNodes=HashSet<Long>()
        db.rawQuery("SELECT DISTINCT via FROM restrictions WHERE from_way=to_way",null).use{c->while(c.moveToNext())uTurnNodes.add(c.getLong(0))}
        val chains=mutableListOf<Pair<List<Long>,Boolean>>()
        db.rawQuery("SELECT sequence,only_turn FROM restriction_chains",null).use { c ->
            while(c.moveToNext()){val a=JSONArray(c.getString(0));chains.add(List(a.length()){a.getLong(it)} to (c.getInt(1)==1))}
        }
        val prefixes=chains.flatMap{(seq,_)->(1 until seq.size).map{seq.take(it)}}.toSet()
        fun history(previous: List<Long>, way: Long): List<Long> {
            val next=if(previous.lastOrNull()==way)previous else previous+way
            return prefixes.filter{it.size<=next.size && next.takeLast(it.size)==it}.maxByOrNull{it.size}?:emptyList()
        }
        val initial=State(from,-1);val queue=PriorityQueue<Entry>(compareBy{it.f});queue.add(Entry(initial,0.0,0.0))
        val costs=HashMap<State,Double>();costs[initial]=0.0
        val previous=HashMap<State,Previous>();var destination: State?=null;var expanded=0
        while(queue.isNotEmpty()) {
            if(ticket!=generation.get()) error("Route cancelled")
            if(++expanded>220000) error("Route exceeds device limit")
            val item=queue.remove();val state=item.state
            if(item.g > (costs[state]?:Double.POSITIVE_INFINITY))continue
            if(state.node==to){destination=state;break}
            val turns=mutableListOf<Pair<Long,Boolean>>()
            db.rawQuery("SELECT to_way,only_turn FROM restrictions WHERE via=? AND from_way=?",arrayOf(state.node.toString(),state.way.toString())).use { c ->while(c.moveToNext())turns.add(c.getLong(0) to (c.getInt(1)==1)) }
            db.rawQuery("SELECT e.id,e.dst,e.way,e.length,n.lat,n.lon FROM edges e JOIN nodes n ON n.id=e.dst WHERE e.src=?",arrayOf(state.node.toString())).use { c ->
                while(c.moveToNext()) {
                    val way=c.getLong(2)
                    val destinationNode=c.getLong(1)
                    // A same-way restriction is a U-turn, not a ban on continuing
                    // along the next segment of that street.
                    if(turns.any{!it.second && it.first==way && (way!=state.way || destinationNode==state.previousNode)} ||
                        (turns.any{it.second} && turns.none{it.second && it.first==way && (way!=state.way || destinationNode==state.previousNode)}))continue
                    if(way!=state.way && chains.any{(seq,only)->
                        if(!only) state.history.size>=seq.size-1 && state.history.takeLast(seq.size-1)==seq.dropLast(1) && way==seq.last()
                        else {
                            val progress=(1 until seq.size).lastOrNull{it<=state.history.size && state.history.takeLast(it)==seq.take(it)}?:0
                            progress>0 && way!=seq[progress] && db.rawQuery("SELECT 1 FROM edges WHERE src=? AND way=? LIMIT 1",arrayOf(state.node.toString(),seq[progress].toString())).use{it.moveToFirst()}
                        }
                    })continue
                    val next=State(destinationNode,way,history(state.history,way),if(destinationNode in uTurnNodes)state.node else -1);val g=item.g+c.getDouble(3)
                    if(g >= (costs[next]?:Double.POSITIVE_INFINITY))continue
                    costs[next]=g;previous[next]=Previous(state,c.getLong(0))
                    // Weighted A* prioritizes progress on long country trips.
                    // Routes remain legal; they are not guaranteed shortest.
                    queue.add(Entry(next,g,g+meters(listOf(c.getDouble(4),c.getDouble(5)),goal)*1.65))
                }
            }
        }
        var node=destination?:return emptyList();val ids=mutableListOf<Long>()
        while(node!=initial){val p=previous[node]?:return emptyList();ids.add(p.edge);node=p.state}
        val result=mutableListOf<List<Double>>()
        for(id in ids.asReversed())db.rawQuery("SELECT geometry FROM edges WHERE id=?",arrayOf(id.toString())).use { c ->
            if(c.moveToFirst()){val geometry=points(c.getString(0));result.addAll(if(result.isEmpty())geometry else geometry.drop(1))}
        }
        return result
    }
    fun dispose(){generation.incrementAndGet();channel.setMethodCallHandler(null);worker.execute{database?.close();database=null};worker.shutdown()}
}
