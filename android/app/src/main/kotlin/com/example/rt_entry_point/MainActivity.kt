package com.example.rt_entry_point

import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity : FlutterActivity() {
	private val channelName = "rt_entry_point/device_time"

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		// Ensure generated plugins are registered so platform plugins (e.g. secure storage) are available.
		GeneratedPluginRegistrant.registerWith(flutterEngine)
		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"isAutoTimeEnabled" -> result.success(isAutoTimeEnabled())
					"openDateTimeSettings" -> result.success(openDateTimeSettings())
					else -> result.notImplemented()
				}
			}
	}

	private fun isAutoTimeEnabled(): Boolean {
		val resolver = applicationContext.contentResolver
		val autoTime = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN_MR1) {
			Settings.Global.getInt(resolver, Settings.Global.AUTO_TIME, 0)
		} else {
			Settings.System.getInt(resolver, Settings.System.AUTO_TIME, 0)
		}
		return autoTime == 1
	}

	private fun openDateTimeSettings(): Boolean {
		return try {
			val intent = Intent(Settings.ACTION_DATE_SETTINGS).apply {
				addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
			}
			startActivity(intent)
			true
		} catch (_: Exception) {
			false
		}
	}
}
