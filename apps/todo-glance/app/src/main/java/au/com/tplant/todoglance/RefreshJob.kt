package au.com.tplant.todoglance

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.util.Log
import com.kieronquinn.app.smartspacer.sdk.provider.SmartspacerTargetProvider
import kotlin.concurrent.thread

class RefreshJob : JobService() {

  override fun onStartJob(params: JobParameters): Boolean {
    thread {
      refresh(applicationContext)
      jobFinished(params, false)
    }
    return true
  }

  override fun onStopJob(params: JobParameters) = false

  companion object {
    fun schedule(context: Context) {
      context.getSystemService(JobScheduler::class.java).schedule(
        JobInfo.Builder(1, ComponentName(context, RefreshJob::class.java))
          .setPeriodic(JobInfo.getMinPeriodMillis())
          .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
          .setPersisted(true)
          .build()
      )
    }

    fun refresh(context: Context) = try {
      Todoist.refresh(context)
      SmartspacerTargetProvider.notifyChange(context, TodoTarget::class.java)
    } catch (e: Exception) {
      Log.w("TodoGlance", "Refresh failed", e)
    }
  }
}
