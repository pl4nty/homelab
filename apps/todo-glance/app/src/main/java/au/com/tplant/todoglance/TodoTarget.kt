package au.com.tplant.todoglance

import android.content.ComponentName
import android.content.Intent
import android.graphics.drawable.Icon as AndroidIcon
import com.kieronquinn.app.smartspacer.sdk.model.SmartspaceTarget
import com.kieronquinn.app.smartspacer.sdk.model.uitemplatedata.Icon
import com.kieronquinn.app.smartspacer.sdk.model.uitemplatedata.TapAction
import com.kieronquinn.app.smartspacer.sdk.model.uitemplatedata.Text
import com.kieronquinn.app.smartspacer.sdk.provider.SmartspacerTargetProvider
import com.kieronquinn.app.smartspacer.sdk.utils.TargetTemplate
import java.time.LocalDate
import java.time.format.DateTimeFormatter

class TodoTarget : SmartspacerTargetProvider() {

  override fun getSmartspaceTargets(smartspacerId: String): List<SmartspaceTarget> {
    val context = provideContext()
    val todos = Todoist.cached(context)
    val first = todos.firstOrNull() ?: return emptyList()
    val subtitle = listOfNotNull(
      first.deadline?.let {
        context.getString(R.string.due, LocalDate.parse(it).format(DateTimeFormatter.ofPattern("EEE d MMM")))
      },
      (todos.size - 1).takeIf { it > 0 }?.let { context.getString(R.string.more, it) }
    ).joinToString(" · ").ifEmpty { context.getString(R.string.app_name) }
    val open = context.packageManager.getLaunchIntentForPackage("com.todoist")
      ?: Intent(context, SetupActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    return listOf(
      TargetTemplate.Basic(
        id = "todo_$smartspacerId",
        componentName = ComponentName(context, TodoTarget::class.java),
        title = Text(first.title),
        subtitle = Text(subtitle),
        icon = Icon(AndroidIcon.createWithResource(context, R.drawable.ic_todo)),
        onClick = TapAction(intent = open)
      ).create().apply { canBeDismissed = false }
    )
  }

  override fun getConfig(smartspacerId: String?): Config {
    val context = provideContext()
    val setup = Intent(context, SetupActivity::class.java)
    return Config(
      label = context.getString(R.string.app_name),
      description = context.getString(R.string.target_description),
      icon = AndroidIcon.createWithResource(context, R.drawable.ic_todo),
      setupActivity = setup,
      configActivity = setup,
      refreshPeriodMinutes = 5,
      refreshIfNotVisible = true
    )
  }

  override fun onDismiss(smartspacerId: String, targetId: String) = false
}
