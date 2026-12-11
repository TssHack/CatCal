package com.ehsanfazli.catcal.data

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONArray
import org.json.JSONObject

enum class AppearanceMode { SYSTEM, LIGHT, DARK }
enum class AmbientAccent(val labelFa: String, val labelEn: String) {
    NONE("خاموش (خالص)", "Off (Pure)"),
    PASTEL_SKY("آبی پاستلی", "Pastel Sky"),
    SAKURA_PINK("صورتی ساکورا", "Sakura Pink"),
    LILAC_MIST("یاسی ملایم", "Lilac Mist"),
    SEASONAL("فصلی خودکار", "Auto Seasonal")
}

data class CatTask(
    val id: String,
    val title: String,
    val timeLabel: String,
    val isDone: Boolean
)

class AppSettingsStore(context: Context) {
    private val prefs: SharedPreferences =
        context.getSharedPreferences("catcal_prefs", Context.MODE_PRIVATE)

    var isPersian by mutableStateOf(prefs.getBoolean("is_persian", true))
        private set

    var appearanceMode by mutableStateOf(
        AppearanceMode.entries.getOrElse(prefs.getInt("appearance_mode", 0)) { AppearanceMode.SYSTEM }
    )
        private set

    var ambientAccent by mutableStateOf(
        AmbientAccent.entries.getOrElse(prefs.getInt("ambient_accent", 4)) { AmbientAccent.SEASONAL }
    )
        private set

    var seasonalParticlesEnabled by mutableStateOf(prefs.getBoolean("seasonal_particles", true))
        private set

    /** -1 = Auto GPS Nearest, 0..17 = specific station index */
    var widgetStationIndex by mutableIntStateOf(prefs.getInt("widget_station_index", -1))
        private set

    var widgetCountdownType by mutableIntStateOf(prefs.getInt("widget_countdown_type", 0))
        private set

    var hydrationGlasses by mutableIntStateOf(prefs.getInt("hydration_glasses", 3))
        private set

    val tasks = mutableStateListOf<CatTask>()

    init {
        loadTasks()
    }

    fun setLanguage(persian: Boolean) {
        isPersian = persian
        prefs.edit().putBoolean("is_persian", persian).apply()
    }

    fun setAppearance(mode: AppearanceMode) {
        appearanceMode = mode
        prefs.edit().putInt("appearance_mode", mode.ordinal).apply()
    }

    fun setAccent(accent: AmbientAccent) {
        ambientAccent = accent
        prefs.edit().putInt("ambient_accent", accent.ordinal).apply()
    }

    fun setSeasonalParticles(enabled: Boolean) {
        seasonalParticlesEnabled = enabled
        prefs.edit().putBoolean("seasonal_particles", enabled).apply()
    }

    fun setWidgetStation(index: Int) {
        widgetStationIndex = index
        prefs.edit().putInt("widget_station_index", index).apply()
    }

    fun setWidgetCountdown(type: Int) {
        widgetCountdownType = type
        prefs.edit().putInt("widget_countdown_type", type).apply()
    }

    fun addWaterGlass() {
        hydrationGlasses = (hydrationGlasses + 1).coerceAtMost(12)
        prefs.edit().putInt("hydration_glasses", hydrationGlasses).apply()
    }

    fun resetWater() {
        hydrationGlasses = 0
        prefs.edit().putInt("hydration_glasses", 0).apply()
    }

    fun addTask(title: String, timeLabel: String) {
        if (title.isBlank()) return
        tasks.add(0, CatTask(System.currentTimeMillis().toString(), title.trim(), timeLabel, false))
        saveTasks()
    }

    fun toggleTask(id: String) {
        val idx = tasks.indexOfFirst { it.id == id }
        if (idx >= 0) {
            tasks[idx] = tasks[idx].copy(isDone = !tasks[idx].isDone)
            saveTasks()
        }
    }

    fun deleteTask(id: String) {
        tasks.removeAll { it.id == id }
        saveTasks()
    }

    private fun loadTasks() {
        val raw = prefs.getString("tasks_json", null)
        if (raw == null) {
            tasks.addAll(
                listOf(
                    CatTask("1", "بررسی تقویم و مناسبت‌های امروز", "۰۹:۰۰", false),
                    CatTask("2", "چک کردن ساعت حرکت مترو تبریز", "۱۳:۳۰", false),
                    CatTask("3", "نوشیدن آب کافی و استراحت کوتاه", "۱۷:۰۰", true)
                )
            )
            return
        }
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                tasks.add(
                    CatTask(
                        id = o.getString("id"),
                        title = o.getString("title"),
                        timeLabel = o.optString("time", "۰۹:۰۰"),
                        isDone = o.optBoolean("done", false)
                    )
                )
            }
        } catch (_: Exception) {
        }
    }

    private fun saveTasks() {
        val arr = JSONArray()
        for (t in tasks) {
            arr.put(
                JSONObject().apply {
                    put("id", t.id)
                    put("title", t.title)
                    put("time", t.timeLabel)
                    put("done", t.isDone)
                }
            )
        }
        prefs.edit().putString("tasks_json", arr.toString()).apply()
    }
}
