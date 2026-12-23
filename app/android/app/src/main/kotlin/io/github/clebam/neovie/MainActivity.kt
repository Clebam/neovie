package io.github.clebam.neovie

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Intent
import android.graphics.Bitmap
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.provider.ContactsContract
import android.provider.Settings
import android.view.PixelCopy
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import java.io.ByteArrayOutputStream
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pickContactResult: MethodChannel.Result? = null
    private var pickSoundResult: MethodChannel.Result? = null
    private var preview: Ringtone? = null

    // Never shown over the lock screen: an alarm rings through its notification
    // (« Pris », « Reporter ») and the app opens once the phone is unlocked.
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Health data: no screenshot of the app in the recent apps list. Before
        // Android 13 only FLAG_SECURE hides it (screenshots too); the problem
        // report then falls back to its Flutter capture.
        if (Build.VERSION.SDK_INT >= 33) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE,
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neovie/settings")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openNotificationSettings" -> {
                        openSettings(notificationSettings())
                        result.success(null)
                    }
                    "openEmergencyInfo" -> result.success(openEmergencyInfo())
                    "copySensitive" -> {
                        copySensitive(call.argument<String>("text") ?: "")
                        result.success(null)
                    }
                    "notificationAskedBefore" -> {
                        val prefs = getSharedPreferences("neovie", MODE_PRIVATE)
                        result.success(prefs.getBoolean("notificationsAsked", false))
                        prefs.edit().putBoolean("notificationsAsked", true).apply()
                    }
                    "notificationRationale" -> result.success(
                        Build.VERSION.SDK_INT >= 33 &&
                            shouldShowRequestPermissionRationale(
                                android.Manifest.permission.POST_NOTIFICATIONS,
                            ),
                    )
                    "pickContact" -> pickContact(result)
                    "canUseFullScreenIntent" -> result.success(
                        Build.VERSION.SDK_INT < 34 ||
                            getSystemService(android.app.NotificationManager::class.java)
                                .canUseFullScreenIntent(),
                    )
                    "captureWindow" -> captureWindow(result)
                    "pickAlarmSound" -> pickAlarmSound(call.argument<String>("current"), result)
                    "playAlarmSound" -> {
                        playAlarmSound(call.argument<String>("uri"))
                        result.success(null)
                    }
                    "stopAlarmSound" -> {
                        stopAlarmSound()
                        result.success(null)
                    }
                    "openFullScreenSettings" -> {
                        openSettings(fullScreenSettings())
                        result.success(null)
                    }
                    "zoneCity" -> result.success(call.argument<String>("id")?.let(ZoneNotice::city))
                    "saveZoneNotice" -> {
                        ZoneNotice.save(
                            this,
                            call.argument("zone"),
                            call.argument("title"),
                            call.argument("text"),
                            call.argument("channel"),
                        )
                        result.success(null)
                    }
                    "zoneAnswered" -> {
                        ZoneNotice.answered(this)
                        result.success(null)
                    }
                    "takeZoneQuestion" -> result.success(takeZoneQuestion())
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    /** Whether the time zone notification opened the app, once per tap. */
    private fun takeZoneQuestion(): Boolean {
        val asked = intent?.action == ZoneNotice.ASK_ZONE &&
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0
        if (asked) intent.action = Intent.ACTION_MAIN
        return asked
    }

    /** Opens [page], or the Settings home on a device without that page. */
    private fun openSettings(page: Intent) {
        try {
            startActivity(page)
        } catch (e: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }

    /** Android 14+ page « Alarme en plein écran » for Néovie, else its notification settings. */
    private fun fullScreenSettings(): Intent =
        if (Build.VERSION.SDK_INT >= 34) {
            Intent(
                Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                Uri.parse("package:$packageName"),
            )
        } else {
            notificationSettings()
        }

    /** PNG of what the screen shows (720 px wide), null on failure or when the
     *  copy comes out fully transparent. Flutter draws in its own SurfaceView:
     *  a copy of the window alone is empty. */
    private fun captureWindow(result: MethodChannel.Result) {
        val surface = findSurfaceView(window.decorView)
        val width = surface?.width ?: window.decorView.width
        val height = surface?.height ?: window.decorView.height
        if (Build.VERSION.SDK_INT < 26 || width == 0 || height == 0) {
            result.success(null)
            return
        }
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val done = PixelCopy.OnPixelCopyFinishedListener { status ->
            if (status != PixelCopy.SUCCESS || isBlank(bitmap)) {
                result.success(null)
                return@OnPixelCopyFinishedListener
            }
            val scaledWidth = minOf(720, bitmap.width)
            val scaled = Bitmap.createScaledBitmap(
                bitmap,
                scaledWidth,
                bitmap.height * scaledWidth / bitmap.width,
                true,
            )
            val out = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.PNG, 100, out)
            result.success(out.toByteArray())
        }
        try {
            val handler = Handler(Looper.getMainLooper())
            if (surface != null) {
                PixelCopy.request(surface, bitmap, done, handler)
            } else {
                PixelCopy.request(window, bitmap, done, handler)
            }
        } catch (e: IllegalArgumentException) {
            result.success(null)
        }
    }

    private fun findSurfaceView(view: View): SurfaceView? {
        if (view is SurfaceView && view.width > 0) return view
        if (view is ViewGroup) {
            for (i in 0 until view.childCount) {
                findSurfaceView(view.getChildAt(i))?.let { return it }
            }
        }
        return null
    }

    /** True when every sampled pixel is fully transparent. */
    private fun isBlank(bitmap: Bitmap): Boolean {
        val stepX = maxOf(1, bitmap.width / 40)
        val stepY = maxOf(1, bitmap.height / 80)
        for (y in 0 until bitmap.height step stepY) {
            for (x in 0 until bitmap.width step stepX) {
                if (bitmap.getPixel(x, y) ushr 24 != 0) return false
            }
        }
        return true
    }

    /** Android ringtone picker on alarm sounds. Returns the picked sound (uri null
     *  for the phone's default alarm sound) or null when cancelled. Only Néovie's
     *  alarm channel uses it: the phone's own alarm settings are untouched. */
    private fun pickAlarmSound(current: String?, result: MethodChannel.Result) {
        if (pickSoundResult != null) {
            result.success(null)
            return
        }
        pickSoundResult = result
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            .putExtra(
                RingtoneManager.EXTRA_RINGTONE_DEFAULT_URI,
                Settings.System.DEFAULT_ALARM_ALERT_URI,
            )
            .putExtra(
                RingtoneManager.EXTRA_RINGTONE_EXISTING_URI,
                current?.let(Uri::parse) ?: Settings.System.DEFAULT_ALARM_ALERT_URI,
            )
        try {
            startActivityForResult(intent, PICK_SOUND)
        } catch (e: ActivityNotFoundException) {
            pickSoundResult = null
            result.success(null)
        }
    }

    private fun pickedSound(resultCode: Int, data: Intent?): Map<String, String?>? {
        if (resultCode != RESULT_OK) return null
        @Suppress("DEPRECATION")
        val uri = data?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
        if (uri == null || uri == Settings.System.DEFAULT_ALARM_ALERT_URI) {
            return mapOf("uri" to null, "title" to null)
        }
        val title = try {
            RingtoneManager.getRingtone(this, uri)?.getTitle(this)
        } catch (e: Exception) {
            null
        }
        return mapOf("uri" to uri.toString(), "title" to title)
    }

    /** Plays [uri] (null: default alarm sound) at the alarm volume, as the alarm will. */
    private fun playAlarmSound(uri: String?) {
        stopAlarmSound()
        val sound = uri?.let(Uri::parse) ?: Settings.System.DEFAULT_ALARM_ALERT_URI
        preview = RingtoneManager.getRingtone(this, sound)?.apply {
            audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            play()
        }
    }

    private fun stopAlarmSound() {
        preview?.stop()
        preview = null
    }

    override fun onPause() {
        stopAlarmSound()
        super.onPause()
    }

    /** Android contact picker on phone numbers. The picked entry comes with a
     *  one-off read grant: no READ_CONTACTS permission. Null when cancelled. */
    private fun pickContact(result: MethodChannel.Result) {
        if (pickContactResult != null) {
            result.success(null)
            return
        }
        pickContactResult = result
        try {
            startActivityForResult(
                Intent(Intent.ACTION_PICK, ContactsContract.CommonDataKinds.Phone.CONTENT_URI),
                PICK_CONTACT,
            )
        } catch (e: ActivityNotFoundException) {
            pickContactResult = null
            result.success(null)
        }
    }

    @Deprecated("Activity result API not available on FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PICK_SOUND) {
            val sound = pickSoundResult ?: return
            pickSoundResult = null
            sound.success(pickedSound(resultCode, data))
            return
        }
        if (requestCode != PICK_CONTACT) return
        val result = pickContactResult ?: return
        pickContactResult = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null || uri.authority != ContactsContract.AUTHORITY) {
            result.success(null)
            return
        }
        val picked = try {
            contentResolver.query(
                uri,
                arrayOf(
                    ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                    ContactsContract.CommonDataKinds.Phone.NUMBER,
                ),
                null,
                null,
                null,
            )?.use { c ->
                if (c.moveToFirst()) {
                    mapOf("name" to (c.getString(0) ?: ""), "phone" to (c.getString(1) ?: ""))
                } else {
                    null
                }
            }
        } catch (e: Exception) {
            null
        }
        result.success(picked)
    }

    /** Android emergency information editor (AOSP action, not in the public SDK);
     *  falls back on the Settings home. True when the editor itself opened. */
    private fun openEmergencyInfo(): Boolean {
        val editor = Intent("android.settings.EDIT_EMERGENCY_INFO")
        return try {
            startActivity(editor)
            true
        } catch (e: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
            false
        }
    }

    /** Clipboard copy flagged sensitive: no preview, kept out of keyboard history. */
    private fun copySensitive(text: String) {
        val clip = ClipData.newPlainText("", text)
        clip.description.extras = PersistableBundle().apply {
            putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
        }
        val clipboard = getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(clip)
        // Android 13 clears the clipboard by itself; before, after 60 s unless
        // something else was copied since.
        if (Build.VERSION.SDK_INT >= 33) return
        var replaced = false
        val listener = ClipboardManager.OnPrimaryClipChangedListener { replaced = true }
        clipboard.addPrimaryClipChangedListener(listener)
        Handler(Looper.getMainLooper()).postDelayed({
            clipboard.removePrimaryClipChangedListener(listener)
            if (replaced) return@postDelayed
            if (Build.VERSION.SDK_INT >= 28) {
                clipboard.clearPrimaryClip()
            } else {
                clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
            }
        }, 60_000)
    }

    private fun notificationSettings(): Intent =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
        }

    private companion object {
        const val PICK_CONTACT = 4201
        const val PICK_SOUND = 4202
    }
}
