package com.dashcore.app

import android.content.ContentProvider
import android.content.ContentValues
import android.database.Cursor
import android.net.Uri
import android.os.Binder
import android.os.Bundle

/** Shares only the selected vehicle label and appearance with DashMix. */
class DashMixAppearance : ContentProvider() {
    override fun onCreate()=true
    override fun call(method: String,arg: String?,extras: Bundle?): Bundle {
        val ctx=requireNotNull(context)
        val packages=ctx.packageManager.getPackagesForUid(Binder.getCallingUid()).orEmpty()
        if(Binder.getCallingUid()!=android.os.Process.myUid() && "com.dashmix.app" !in packages) throw SecurityException("Cliente desconocido")
        require(method=="appearance")
        val prefs=ctx.getSharedPreferences("FlutterSharedPreferences",0)
        return Bundle().apply {
            putInt("version",1)
            putInt("accent",(prefs.all["flutter.accent_color"] as? Number)?.toInt() ?: 0xff00e5ff.toInt())
            putString("brand",prefs.getString("flutter.ignition_vehicle_brand","")?.take(40))
            putString("model",prefs.getString("flutter.dashmix_vehicle_model","")?.take(60))
            putString("year",prefs.getString("flutter.dashmix_vehicle_year","")?.take(20))
        }
    }
    override fun query(uri: Uri,p: Array<out String>?,s: String?,a: Array<out String>?,o: String?): Cursor?=null
    override fun getType(uri: Uri): String?=null
    override fun insert(uri: Uri,v: ContentValues?): Uri?=throw UnsupportedOperationException()
    override fun delete(uri: Uri,s: String?,a: Array<out String>?): Int=throw UnsupportedOperationException()
    override fun update(uri: Uri,v: ContentValues?,s: String?,a: Array<out String>?): Int=throw UnsupportedOperationException()
}
