package com.furkan.task_flow

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.webkit.MimeTypeMap
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Share target (ROADMAP 4.6.1): what another app sends with ACTION_SEND is
 * kept here until Dart takes it. A shared picture is copied into the cache
 * (the source URI is only readable for a short while).
 */
object ShareChannel {
    const val NAME = "task_flow/share"

    private var pending: Map<String, String?>? = null

    /** Remembers the share carried by [intent], if it is one. */
    fun remember(context: Context, intent: Intent?) {
        if (intent == null || intent.action != Intent.ACTION_SEND) return
        val text = intent.getStringExtra(Intent.EXTRA_TEXT)
        val subject = intent.getStringExtra(Intent.EXTRA_SUBJECT)
        @Suppress("DEPRECATION")
        val stream = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
        val image = stream?.let { copyToCache(context, it, intent.type) }
        if (text == null && subject == null && image == null) return
        pending = mapOf("text" to text, "subject" to subject, "imagePath" to image)
    }

    private fun copyToCache(context: Context, uri: Uri, mime: String?): String? = try {
        val resolver: ContentResolver = context.contentResolver
        val type = resolver.getType(uri) ?: mime
        val ext = MimeTypeMap.getSingleton().getExtensionFromMimeType(type) ?: "bin"
        val file = File(context.cacheDir, "share_${System.currentTimeMillis()}.$ext")
        resolver.openInputStream(uri)?.use { input -> file.outputStream().use { input.copyTo(it) } }
        file.absolutePath
    } catch (e: Exception) {
        null
    }

    fun register(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "take" -> {
                    val p = pending
                    pending = null
                    result.success(p)
                }
                else -> result.notImplemented()
            }
        }
    }
}
