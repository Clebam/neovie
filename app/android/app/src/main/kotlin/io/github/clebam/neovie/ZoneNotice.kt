package io.github.clebam.neovie

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.icu.text.TimeZoneNames
import android.icu.util.ULocale
import android.os.Build
import java.util.TimeZone

/** Notification shown when the phone's time leaves the zone of the intake times. */
object ZoneNotice {
    const val ASK_ZONE = "io.github.clebam.neovie.ASK_ZONE"
    private const val CHANNEL = "zone_v1"
    private const val TAG = "zone"
    private const val ID = 1

    /** City of the zone [id] in French, null when Android has none. */
    fun city(id: String): String? =
        TimeZoneNames.getInstance(ULocale.FRENCH).getExemplarLocationName(id)

    /** Texts written by the app for the home [zone]; no notification when null. */
    fun save(context: Context, zone: String?, title: String?, text: String?, channel: String?) {
        val prefs = prefs(context)
        val changed = zone != prefs.getString("zoneHome", null)
        prefs.edit().apply {
            putString("zoneHome", zone)
            putString("zoneTitle", title)
            putString("zoneText", text)
            putString("zoneChannel", channel)
            if (changed) remove("zoneAnswered")
        }.apply()
        if (zone == null || sameTime(zone)) cancel(context)
    }

    /** The home time is kept in the current zone. */
    fun answered(context: Context) {
        prefs(context).edit().putString("zoneAnswered", TimeZone.getDefault().id).apply()
        cancel(context)
    }

    fun check(context: Context) {
        val prefs = prefs(context)
        val home = prefs.getString("zoneHome", null) ?: return
        if (sameTime(home)) {
            prefs.edit().remove("zoneAnswered").apply()
            cancel(context)
            return
        }
        if (prefs.getString("zoneAnswered", null)?.let(::sameTime) == true) return
        show(
            context,
            prefs.getString("zoneTitle", null) ?: return,
            prefs.getString("zoneText", null) ?: return,
            prefs.getString("zoneChannel", null) ?: return,
        )
    }

    private fun show(context: Context, title: String, text: String, channel: String) {
        val open = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.setAction(ASK_ZONE) ?: return
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager(context).createNotificationChannel(
                NotificationChannel(CHANNEL, channel, NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        manager(context).notify(
            TAG,
            ID,
            builder
                .setSmallIcon(R.drawable.ic_notification)
                .setColor(0xFF005EB8.toInt())
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(Notification.BigTextStyle().bigText(text))
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setAutoCancel(true)
                .setContentIntent(
                    PendingIntent.getActivity(
                        context,
                        0,
                        open,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
                .build(),
        )
    }

    private fun sameTime(zone: String): Boolean {
        val now = System.currentTimeMillis()
        return TimeZone.getTimeZone(zone).getOffset(now) == TimeZone.getDefault().getOffset(now)
    }

    private fun cancel(context: Context) = manager(context).cancel(TAG, ID)

    private fun manager(context: Context): NotificationManager =
        context.getSystemService(NotificationManager::class.java)

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences("neovie", Context.MODE_PRIVATE)
}

class TimeZoneReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_TIMEZONE_CHANGED) ZoneNotice.check(context)
    }
}
