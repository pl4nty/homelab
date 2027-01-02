package au.com.tplant.todoglance

import android.content.Context
import com.kieronquinn.app.smartspacer.sdk.receivers.SmartspacerTargetUpdateReceiver
import kotlin.concurrent.thread

class UpdateReceiver : SmartspacerTargetUpdateReceiver() {

  override fun onRequestSmartspaceTargetUpdate(context: Context, requestTargets: List<RequestTarget>) {
    val pending = goAsync()
    thread {
      RefreshJob.refresh(context)
      pending.finish()
    }
  }
}
