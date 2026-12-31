package com.youssef.qurb.location

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequest
import androidx.work.PeriodicWorkRequest
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/** Checks the approximate location. Also re-posts the Now Bar, in case an alarm was lost. */
class LocationWorker(context: Context, parameters: WorkerParameters) : Worker(context, parameters) {

    override fun doWork(): Result {
        val updater = LocationUpdater(applicationContext)
        updater.update()
        updater.updateAreaName()
        return Result.success()
    }

    companion object {
        private const val INTERVAL_MINUTES = 30L

        fun schedule(context: Context) {
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                "location",
                ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequest.Builder(
                    LocationWorker::class.java,
                    INTERVAL_MINUTES,
                    TimeUnit.MINUTES,
                ).build(),
            )
        }

        fun checkNow(context: Context) {
            WorkManager.getInstance(context).enqueueUniqueWork(
                "location_now",
                ExistingWorkPolicy.KEEP,
                OneTimeWorkRequest.Builder(LocationWorker::class.java).build(),
            )
        }
    }
}
