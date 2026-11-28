package com.dashcore.app

import android.content.Context
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Local DashMix protocol: no notification-listener permission. */
class DashMixBridge(private val context: Context, messenger: BinaryMessenger) : EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private var sink: EventChannel.EventSink? = null
    private var controller: MediaController? = null
    private var generation = 0
    private val uri = Uri.parse("content://com.dashmix.app.dashlink")
    private val callback = object : MediaController.Callback() {
        override fun onMetadataChanged(metadata: MediaMetadata?) = emit()
        override fun onPlaybackStateChanged(state: PlaybackState?) = emit()
        override fun onSessionDestroyed() { detach(); emit(); main.postDelayed(retry, 4000) }
    }
    private val retry = Runnable { if (sink != null && controller == null) connect() }
    init {
        EventChannel(messenger, "io.dashcore.app/dashmix/events").setStreamHandler(this)
        MethodChannel(messenger, "io.dashcore.app/dashmix").setMethodCallHandler { call, result ->
            if (call.method !in listOf("play", "pause", "next", "previous")) result.notImplemented()
            else worker.execute {
                val answer = runCatching { context.contentResolver.call(uri, call.method, null, Bundle().apply { putInt("version", 1) }) }.getOrNull()
                main.post { result.success(answer?.getString("status") == "ok"); if (sink != null) connect() }
            }
        }
    }
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) { sink = events; generation++; connect() }
    override fun onCancel(arguments: Any?) { generation++; sink = null; main.removeCallbacks(retry); detach() }
    private fun detach() { controller?.unregisterCallback(callback); controller = null }
    private fun connect() {
        main.removeCallbacks(retry)
        val request = generation
        worker.execute {
            val data = runCatching { context.contentResolver.call(uri, "state", null, Bundle().apply { putInt("version", 1) }) }.getOrNull()
            @Suppress("DEPRECATION")
            val token = data?.getParcelable<MediaSession.Token>("session")
            main.post {
                if (request != generation || sink == null) return@post
                if (token != null && data?.getString("status") == "ok") {
                    if (controller?.sessionToken != token) { detach(); controller = MediaController(context, token).also { it.registerCallback(callback, main) } }
                    emit()
                } else {
                    detach(); sink?.success(mapOf("playing" to false, "title" to "")); main.postDelayed(retry, 4000)
                }
            }
        }
    }
    private fun emit() {
        val metadata = controller?.metadata
        sink?.success(mapOf("playing" to (controller?.playbackState?.state == PlaybackState.STATE_PLAYING),
            "title" to (metadata?.getString(MediaMetadata.METADATA_KEY_TITLE) ?: ""),
            "artist" to (metadata?.getString(MediaMetadata.METADATA_KEY_ARTIST) ?: "")))
    }
    fun close() { onCancel(null); worker.shutdownNow() }
}
