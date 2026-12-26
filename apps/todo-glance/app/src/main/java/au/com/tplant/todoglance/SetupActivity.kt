package au.com.tplant.todoglance

import android.app.Activity
import android.os.Bundle
import android.text.InputType
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.Toast
import com.kieronquinn.app.smartspacer.sdk.provider.SmartspacerTargetProvider
import kotlin.concurrent.thread

class SetupActivity : Activity() {

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    val prefs = Todoist.prefs(this)
    val token = EditText(this).apply {
      hint = getString(R.string.token)
      inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
      setText(prefs.getString("token", ""))
    }
    val filter = EditText(this).apply {
      hint = getString(R.string.filter)
      setText(prefs.getString("filter", Todoist.DEFAULT_FILTER))
    }
    val save = Button(this).apply {
      text = getString(R.string.save)
      setOnClickListener {
        prefs.edit()
          .putString("token", token.text.toString().trim())
          .putString("filter", filter.text.toString().trim())
          .apply()
        refresh()
      }
    }
    setContentView(LinearLayout(this).apply {
      orientation = LinearLayout.VERTICAL
      fitsSystemWindows = true
      setPadding(48, 48, 48, 48)
      addView(token)
      addView(filter)
      addView(save)
    })
  }

  private fun refresh() = thread {
    try {
      Todoist.refresh(applicationContext)
      RefreshJob.schedule(applicationContext)
      SmartspacerTargetProvider.notifyChange(applicationContext, TodoTarget::class.java)
      runOnUiThread {
        setResult(RESULT_OK)
        finish()
      }
    } catch (e: Exception) {
      runOnUiThread { Toast.makeText(this, e.toString(), Toast.LENGTH_LONG).show() }
    }
  }
}
