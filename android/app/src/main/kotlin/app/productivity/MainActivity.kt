package app.productivity

import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** A fragment activity, because the fingerprint prompt needs one. */
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeyVault.register(this, messenger)
        MethodChannel(messenger, "app.productivity/window").setMethodCallHandler { call, reply ->
            when (call.method) {
                "hideInRecents" -> {
                    hideInRecents(call.arguments as Boolean)
                    reply.success(null)
                }
                else -> reply.notImplemented()
            }
        }
    }

    /** Keeps the contents out of the list of recent apps. Before Android 13 this also blocks screenshots. */
    private fun hideInRecents(hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
