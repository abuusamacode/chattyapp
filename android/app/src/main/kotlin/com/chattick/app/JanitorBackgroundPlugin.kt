package com.chattick.app

import android.content.Context
import androidx.work.*
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import java.util.concurrent.CountDownLatch

class JanitorBackgroundPlugin {
    companion object {
        private const val CHANNEL = "chattick/janitor_background"
        private const val CLEANUP_WORK_NAME = "storage_cleanup_work"
    }

    private var methodChannel: MethodChannel? = null

    fun configureFlutterEngine(flutterEngine: FlutterEngine, context: Context) {
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "setupWorkManager" -> {
                    setupWorkManager(context, call.arguments as Map<String, Any>)
                    result.success(true)
                }
                "cancelBackgroundTasks" -> {
                    cancelBackgroundTasks(context)
                    result.success(true)
                }
                "isBackgroundTasksEnabled" -> {
                    val isEnabled = isBackgroundTasksEnabled(context)
                    result.success(isEnabled)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun setupWorkManager(context: Context, arguments: Map<String, Any>) {
        val intervalHours = arguments["intervalHours"] as? Int ?: 24
        val requiresCharging = arguments["requiresCharging"] as? Boolean ?: false
        val requiresWifi = arguments["requiresWifi"] as? Boolean ?: false

        val constraints = Constraints.Builder()
            .setRequiredNetworkType(NetworkType.NOT_REQUIRED)
            .setRequiresCharging(requiresCharging)
            .setRequiresBatteryNotLow(true)
            .apply {
                if (requiresWifi) {
                    setRequiredNetworkType(NetworkType.UNMETERED)
                }
            }
            .build()

        val cleanupRequest = PeriodicWorkRequestBuilder<StorageCleanupWorker>(
            intervalHours.toLong(), TimeUnit.HOURS,
            2, TimeUnit.HOURS // Flex interval
        )
            .setConstraints(constraints)
            .setBackoffCriteria(
                BackoffPolicy.EXPONENTIAL,
                WorkRequest.MIN_BACKOFF_MILLIS,
                TimeUnit.MILLISECONDS
            )
            .addTag("storage_cleanup")
            .build()

        WorkManager.getInstance(context).enqueueUniquePeriodicWork(
            CLEANUP_WORK_NAME,
            ExistingPeriodicWorkPolicy.KEEP,
            cleanupRequest
        )
    }

    private fun cancelBackgroundTasks(context: Context) {
        WorkManager.getInstance(context).cancelUniqueWork(CLEANUP_WORK_NAME)
    }

    private fun isBackgroundTasksEnabled(context: Context): Boolean {
        val workManager = WorkManager.getInstance(context)
        return try {
            val workInfos = workManager.getWorkInfosForUniqueWork(CLEANUP_WORK_NAME).get()
            workInfos.any { it.state != WorkInfo.State.CANCELLED }
        } catch (e: Exception) {
            false
        }
    }
}

class StorageCleanupWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : Worker(appContext, workerParams) {

    override fun doWork(): Result {
        return try {
            // Create a FlutterEngine to execute Dart code in background
            val flutterEngine = FlutterEngine(applicationContext)

            // Initialize the engine
            flutterEngine.dartExecutor.executeDartEntrypoint(
                io.flutter.embedding.engine.dart.DartExecutor.DartEntrypoint.createDefault()
            )

            // Execute the background cleanup function
            val methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chattick/janitor_background")

            // Use CountDownLatch for proper synchronization
            val latch = CountDownLatch(1)
            var cleanupResult: Map<String, Any>? = null

            // Call the cleanup method and wait for result
            methodChannel.invokeMethod("performCleanup", null, object : MethodChannel.Result {
                override fun success(result: Any?) {
                    cleanupResult = result as? Map<String, Any>
                    latch.countDown()
                }

                override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                    latch.countDown()
                }

                override fun notImplemented() {
                    latch.countDown()
                }
            })

            // Wait for completion (with timeout)
            val completed = latch.await(30, TimeUnit.SECONDS)

            flutterEngine.destroy()

            if (completed && cleanupResult?.get("success") == true) {
                Result.success()
            } else {
                Result.retry()
            }
        } catch (e: Exception) {
            e.printStackTrace()
            Result.failure()
        }
    }
}
