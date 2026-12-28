package app.productivity

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Reschedules reminders when the time zone or clock changes, without the app being opened.
 *
 * Runs `rescheduleInBackground` from lib/main.dart in a short-lived Flutter engine.
 */
class TimeChangeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_TIMEZONE_CHANGED && intent.action != Intent.ACTION_TIME_CHANGED) return

        val result = goAsync()
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)

        val engine = FlutterEngine(app)
        KeyVault.register(app, engine.dartExecutor.binaryMessenger)
        val handler = Handler(Looper.getMainLooper())
        var finished = false
        val finish = {
            if (!finished) {
                finished = true
                handler.removeCallbacksAndMessages(null)
                engine.destroy()
                result.finish()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { _, reply ->
            reply.success(null)
            handler.post { finish() }
        }
        // Android stops receivers that run too long, so give up before it does.
        handler.postDelayed({ finish() }, TIMEOUT_MS)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "rescheduleInBackground"),
        )
    }

    private companion object {
        const val CHANNEL = "app.productivity/background"
        const val TIMEOUT_MS = 9_000L
    }
}
