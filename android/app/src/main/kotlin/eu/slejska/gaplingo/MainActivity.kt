package eu.slejska.gaplingo

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val shareChannelName = "eu.slejska.gaplingo/share_intent"
    private var shareChannel: MethodChannel? = null
    private var pendingShare: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureShareIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val payload = extractSharePayload(intent) ?: return
        val channel = shareChannel
        if (channel != null) {
            channel.invokeMethod("onSharedText", payload)
        } else {
            pendingShare = payload
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannelName)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialSharedText" -> {
                    result.success(pendingShare)
                    pendingShare = null
                }
                else -> result.notImplemented()
            }
        }
        shareChannel = channel
    }

    private fun captureShareIntent(intent: Intent?) {
        val payload = extractSharePayload(intent) ?: return
        pendingShare = payload
    }

    private fun extractSharePayload(intent: Intent?): Map<String, String>? {
        when (intent?.action) {
            Intent.ACTION_SEND -> {
                val mimeType = intent.type ?: return null
                if (!mimeType.startsWith("text/")) return null

                val sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)?.trim().orEmpty()
                val sharedTitle = intent.getStringExtra(Intent.EXTRA_SUBJECT)?.trim().orEmpty()
                if (sharedText.isEmpty() && sharedTitle.isEmpty()) return null

                val payload = mutableMapOf<String, String>()
                if (sharedText.isNotEmpty()) {
                    payload["text"] = sharedText
                }
                if (sharedTitle.isNotEmpty()) {
                    payload["title"] = sharedTitle
                }
                return payload
            }
            Intent.ACTION_PROCESS_TEXT -> {
                val selectedText =
                    intent.getCharSequenceExtra(Intent.EXTRA_PROCESS_TEXT)?.toString()?.trim().orEmpty()
                if (selectedText.isEmpty()) return null
                return mapOf("text" to selectedText)
            }
            else -> return null
        }
    }
}
