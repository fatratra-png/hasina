package mg.hasina.hasina

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens the system text-to-speech settings so the user can download
        // an English voice; falls back to the main Settings screen.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hasina/system")
            .setMethodCallHandler { call, result ->
                if (call.method != "openTtsSettings") return@setMethodCallHandler result.notImplemented()
                try {
                    startActivity(Intent("com.android.settings.TTS_SETTINGS"))
                } catch (e: ActivityNotFoundException) {
                    startActivity(Intent(Settings.ACTION_SETTINGS))
                }
                result.success(null)
            }
    }
}
