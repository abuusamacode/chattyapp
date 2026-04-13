package com.chattick.app

import android.content.Context
import android.database.ContentObserver
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.MediaStore
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val SCREENSHOT_CHANNEL = "com.chattick.app/screenshot"
    private val AUDIO_ROUTER_CHANNEL = "chattick/audio_router"
    private val PROXIMITY_CHANNEL = "chattick/proximity"
    private val INSTALL_REFERRER_CHANNEL = "chattick/install_referrer"
    private var screenshotMethodChannel: MethodChannel? = null
    private var audioRouterChannel: MethodChannel? = null
    private var proximityChannel: MethodChannel? = null
    private var installReferrerChannel: MethodChannel? = null
    private val debounceInterval = 2000L // 2 seconds
    private var lastScreenshotTime = 0L

    // Proximity sensor implementation
    private var sensorManager: SensorManager? = null
    private var proximitySensor: Sensor? = null
    private var powerManager: PowerManager? = null
    private var proximityWakeLock: PowerManager.WakeLock? = null
    private var isProximityEnabled = false
    private var isScreenTurnedOff = false

    // Janitor background plugin
    private val janitorBackgroundPlugin = JanitorBackgroundPlugin()

    private val proximityListener = object : SensorEventListener {
        override fun onSensorChanged(event: SensorEvent?) {
            if (event?.sensor?.type == Sensor.TYPE_PROXIMITY) {
                val distance = event.values[0]
                val maxRange = event.sensor.maximumRange
                val isNear = distance < maxRange && distance < 5.0f // Near threshold

                handleProximityChange(isNear)

                // Notify Flutter about proximity changes
                proximityChannel?.invokeMethod("onProximityChanged", mapOf(
                    "isNear" to isNear,
                    "distance" to distance,
                    "maxRange" to maxRange
                ))
            }
        }

        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
            // Not needed for proximity sensor
        }
    }

    private fun handleProximityChange(isNear: Boolean) {
        if (!isProximityEnabled) return

        // Prefer PROXIMITY_SCREEN_OFF_WAKE_LOCK when available
        try {
            if (isNear) {
                if (proximityWakeLock?.isHeld != true) {
                    proximityWakeLock?.acquire()
                }
            } else {
                if (proximityWakeLock?.isHeld == true) {
                    proximityWakeLock?.release()
                }
            }
            return
        } catch (_: Exception) {
            // Fall through to brightness fallback
        }

        // Fallback: dim/restore brightness (does not disable touch)
        try {
            val layoutParams = window.attributes
            if (isNear && !isScreenTurnedOff) {
                layoutParams.screenBrightness = 0.0f
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                window.attributes = layoutParams
                isScreenTurnedOff = true
            } else if (!isNear && isScreenTurnedOff) {
                layoutParams.screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                window.attributes = layoutParams
                isScreenTurnedOff = false
            }
        } catch (_: Exception) {
            // Ignore fallback failures
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize sensor services
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        proximitySensor = sensorManager?.getDefaultSensor(Sensor.TYPE_PROXIMITY)
        powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager

        // Existing screenshot detection
        screenshotMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREENSHOT_CHANNEL)

        contentResolver.registerContentObserver(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            true,
            object : ContentObserver(Handler(Looper.getMainLooper())) {
                override fun onChange(selfChange: Boolean, uri: Uri?) {
                    super.onChange(selfChange, uri)

                    val currentTime = System.currentTimeMillis()
                    if (currentTime - lastScreenshotTime > debounceInterval) {
                        lastScreenshotTime = currentTime
                        screenshotMethodChannel?.invokeMethod("screenshotTaken", null)
                    }
                }
            }
        )

        // Minimal audio router channel implementation
        audioRouterChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_ROUTER_CHANNEL)
        audioRouterChannel?.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
            try {
                when (call.method) {
                    "setupAudioManager" -> {
                        @Suppress("DEPRECATION")
                        audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
                        result.success(true)
                    }
                    "getCurrentAudioRoute" -> {
                        val route = if (audioManager.isSpeakerphoneOn) "speaker" else "earpiece"
                        result.success(route)
                    }
                    "getAvailableAudioRoutes" -> {
                        // Minimal implementation: always report speaker and earpiece
                        result.success(listOf("speaker", "earpiece"))
                    }
                    "setAudioRoute" -> {
                        val target = call.arguments as? String
                        if (target == "speaker") {
                            // Turn speaker on
                            @Suppress("DEPRECATION")
                            audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
                            audioManager.isSpeakerphoneOn = true
                            result.success(true)
                        } else {
                            // Prefer earpiece
                            @Suppress("DEPRECATION")
                            audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
                            audioManager.isSpeakerphoneOn = false
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("AUDIO_ROUTER_ERROR", e.message, null)
            }
        }

        // Enhanced proximity control channel
        proximityChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PROXIMITY_CHANNEL)
        proximityChannel?.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            try {
                when (call.method) {
                    "ping" -> result.success(true)
                    "enableProximity" -> {
                        if (proximitySensor == null) {
                            result.error("NO_PROXIMITY_SENSOR", "Device does not have a proximity sensor", null)
                            return@setMethodCallHandler
                        }

                        if (!isProximityEnabled) {
                            // Register proximity sensor listener
                            sensorManager?.registerListener(
                                proximityListener,
                                proximitySensor,
                                SensorManager.SENSOR_DELAY_NORMAL
                            )

                            // Create wake lock using numeric constant (hidden API value)
                            try {
                                val level = 0x00000020 // PROXIMITY_SCREEN_OFF_WAKE_LOCK
                                proximityWakeLock = powerManager?.newWakeLock(level, "$packageName:proximity")
                            } catch (_: Exception) {
                                // Ignore if proximity wake lock creation fails
                            }

                            isProximityEnabled = true
                        }
                        result.success(true)
                    }
                    "disableProximity" -> {
                        if (isProximityEnabled) {
                            // Unregister sensor listener
                            sensorManager?.unregisterListener(proximityListener)

                            // Release wake lock
                            try {
                                proximityWakeLock?.let { lock ->
                                    if (lock.isHeld) lock.release()
                                }
                                proximityWakeLock = null
                            } catch (e: Exception) {
                                // Ignore wake lock errors
                            }

                            // Restore screen if it was turned off
                            if (isScreenTurnedOff) {
                                try {
                                    val layoutParams = window.attributes
                                    layoutParams.screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                                    window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                                    window.attributes = layoutParams
                                    isScreenTurnedOff = false
                                } catch (e: Exception) {
                                    // Ignore screen restore errors
                                }
                            }

                            isProximityEnabled = false
                        }
                        result.success(true)
                    }
                    "hasProximitySensor" -> {
                        result.success(proximitySensor != null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("PROXIMITY_ERROR", e.message, null)
            }
        }

        // Configure Janitor background plugin
        janitorBackgroundPlugin.configureFlutterEngine(flutterEngine, this)

        // Install Referrer channel for referral attribution
        installReferrerChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, INSTALL_REFERRER_CHANNEL)
        installReferrerChannel?.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            when (call.method) {
                "getInstallReferrer" -> {
                    val reader = InstallReferrerReader(this)
                    reader.getInstallReferrer { referralCode ->
                        if (referralCode != null) {
                            result.success(referralCode)
                        } else {
                            result.success(null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        // Clean up proximity sensor
        if (isProximityEnabled) {
            sensorManager?.unregisterListener(proximityListener)
            proximityWakeLock?.let { lock ->
                if (lock.isHeld) lock.release()
            }
        }
    }
}
