package au.com.tplant.todoglance

import android.content.Context
import android.net.Uri
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

data class Todo(val title: String, val deadline: String?)

object Todoist {
  const val DEFAULT_FILTER = "today | overdue"

  fun prefs(context: Context) = context.getSharedPreferences("todoist", Context.MODE_PRIVATE)

  fun cached(context: Context): List<Todo> =
    prefs(context).getString("tasks", null)?.let(::parse).orEmpty()

  fun refresh(context: Context) {
    val prefs = prefs(context)
    val token = prefs.getString("token", null) ?: return
    val filter = prefs.getString("filter", DEFAULT_FILTER)
    val url = URL("${BuildConfig.API_URL}/api/v1/tasks/filter?limit=50&query=${Uri.encode(filter)}")
    val connection = url.openConnection() as HttpURLConnection
    connection.connectTimeout = 5_000
    connection.readTimeout = 5_000
    connection.setRequestProperty("Authorization", "Bearer $token")
    val body = connection.inputStream.bufferedReader().use { it.readText() }
    parse(body)
    prefs.edit().putString("tasks", body).apply()
  }

  private fun parse(body: String): List<Todo> {
    val results = JSONObject(body).getJSONArray("results")
    return List(results.length()) { results.getJSONObject(it) }
      .sortedWith(
        compareBy<JSONObject> { it.optJSONObject("deadline")?.getString("date") ?: "9999" }
          .thenByDescending { it.optInt("priority") }
      )
      .map { Todo(it.getString("content"), it.optJSONObject("deadline")?.getString("date")) }
  }
}
