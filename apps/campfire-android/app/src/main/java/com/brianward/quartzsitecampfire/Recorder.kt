package com.brianward.quartzsitecampfire

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import java.util.UUID
import java.util.concurrent.Executors
import kotlin.math.max

// Records where the phone goes, for the Off-Road Tracker. The points stay on this phone.
object Recorder {
    var recording by mutableStateOf(false)
        private set
    var paused by mutableStateOf(false)
        private set
    var meters by mutableDoubleStateOf(0.0)
        private set
    var mph by mutableDoubleStateOf(0.0)
        private set
    var feet by mutableDoubleStateOf(0.0)
        private set
    var steps by mutableIntStateOf(0)            // goes up with every new point, so the map knows to draw
        private set
    var waiting by mutableStateOf(false)         // no position from the satellites yet
        private set
    val marks = mutableStateListOf<TrackMark>()
    val points = ArrayList<DoubleArray>()        // latitude, longitude, elevation in metres, seconds since 1970
    val breaks = ArrayList<Int>()                // where the line starts again after a pause or a Continue
    private var started = 0.0                    // moves forward by the length of each pause
    private var pausedAt = 0.0
    private var maxMph = 0.0
    private var climb = 0.0
    private var lastHigh: Double? = null
    private var id = ""
    private var title: String? = null
    private var firstDate: Double? = null
    private var joining = false                  // the next point joins an earlier stretch, so the gap is not counted as distance
    private var unsaved = 0
    private val writer = Executors.newSingleThreadExecutor()

    private fun clock() = System.currentTimeMillis() / 1000.0
    val miles get() = meters / 1609.344
    fun seconds(): Long = if (!recording) 0 else ((if (paused) pausedAt else clock()) - started).toLong().coerceAtLeast(0)

    // Starts a new track, or carries on a saved one when it is passed in.
    fun start(context: Context, from: SavedTrack? = null) {
        if (recording) return
        points.clear(); points.addAll(from?.pts.orEmpty().filter { it.size > 3 })
        breaks.clear(); breaks.addAll(from?.breaks.orEmpty())
        marks.clear(); marks.addAll(from?.marks.orEmpty())
        meters = from?.meters ?: 0.0
        maxMph = from?.maxMph ?: 0.0
        climb = from?.climb ?: 0.0
        lastHigh = null
        id = from?.id ?: UUID.randomUUID().toString()
        title = from?.title
        firstDate = from?.date
        joining = points.isNotEmpty()
        mph = 0.0
        unsaved = 0
        paused = false
        waiting = true
        started = clock() - (from?.seconds ?: 0.0)      // the clock carries on from where it stopped
        recording = true
        steps++
        ContextCompat.startForegroundService(context, Intent(context, TrackService::class.java))
    }

    // Ends the recording and hands back the track, or null when it never moved.
    fun stop(context: Context): SavedTrack? {
        if (!recording) return null
        val track = if (points.size > 1) snapshot() else null
        recording = false
        paused = false
        waiting = false
        mph = 0.0
        points.clear(); breaks.clear(); marks.clear()
        meters = 0.0
        steps++
        context.stopService(Intent(context, TrackService::class.java))
        val draft = Shelf.draft
        writer.execute { draft.delete() }
        return track
    }

    // Lunch stop: the clock and the miles wait until Resume.
    fun pause() { if (recording && !paused) { paused = true; pausedAt = clock(); mph = 0.0; keep() } }
    fun resume() { if (recording && paused) { started += clock() - pausedAt; paused = false; joining = points.isNotEmpty() } }

    // Marks where you are now. False when there is no position yet.
    fun mark(name: String, photo: String?): Boolean {
        val at = points.lastOrNull() ?: return false
        val n = marks.size + 1
        marks.add(TrackMark(UUID.randomUUID().toString(), at[0], at[1], name.trim().ifEmpty { if (photo == null) "Mark $n" else "Photo $n" }, clock(), photo))
        keep()
        return true
    }

    private fun snapshot() = SavedTrack(id, firstDate ?: (started - SavedTrack.EPOCH), meters, seconds().toDouble(), points.toList(), marks.toList(), maxMph, climb, title, SavedTrack.now(), breaks.toList())

    // Kept up to date while recording, so a track is not lost if the phone goes off before Stop.
    fun keep() {
        if (!recording || points.size < 2) return
        unsaved = 0
        val now = snapshot(); val draft = Shelf.draft
        writer.execute { runCatching { draft.writeText(now.json().toString()) } }
    }

    fun take(at: Location) {
        if (!recording || paused || !at.hasAccuracy() || at.accuracy > 50) return
        waiting = false
        if (at.hasSpeed()) { mph = at.speed * 2.23694; maxMph = max(maxMph, mph) }
        if (at.hasAltitude()) {
            feet = at.altitude * 3.28084
            // Count a climb only once it passes 3 metres, so jitter on flat ground adds nothing.
            val high = lastHigh
            if (high == null) lastHigh = at.altitude
            else if (at.altitude - high > 3) { climb += at.altitude - high; lastHigh = at.altitude }
            else if (high - at.altitude > 3) lastHigh = at.altitude
        }
        val last = points.lastOrNull()
        if (last != null) {
            val step = gap(last[0], last[1], at.latitude, at.longitude)
            if (step < 8 && !joining) return
            if (joining) breaks.add(points.size) else meters += step
        }
        joining = false
        points.add(doubleArrayOf(at.latitude, at.longitude, if (at.hasAltitude()) at.altitude else last?.get(2) ?: 0.0, at.time / 1000.0))
        steps++
        if (++unsaved >= 25) keep()
    }
}

// Keeps the recording going with the screen off or another app in front. Android shows its notification the whole time.
class TrackService : Service(), LocationListener {
    private var lock: PowerManager.WakeLock? = null
    private var told = 0L

    override fun onBind(intent: Intent?): IBinder? = null

    @SuppressLint("MissingPermission", "WakelockTimeout")
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!Recorder.recording || !mayLocate()) { stopSelf(); return START_NOT_STICKY }
        getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel("track", "Track recording", NotificationManager.IMPORTANCE_LOW))
        val began = runCatching { ServiceCompat.startForeground(this, 1, note(), if (Build.VERSION.SDK_INT >= 29) ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION else 0) }
        if (began.isFailure) { stopSelf(); return START_NOT_STICKY }
        if (lock == null) {
            lock = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "campfire:track").also { it.acquire() }
            val manager = getSystemService(LocationManager::class.java)
            val source = if (LocationManager.GPS_PROVIDER in manager.allProviders) LocationManager.GPS_PROVIDER else LocationManager.NETWORK_PROVIDER
            runCatching { manager.requestLocationUpdates(source, 1000L, 0f, this, Looper.getMainLooper()) }
        }
        return START_NOT_STICKY
    }

    private fun note(): Notification = NotificationCompat.Builder(this, "track").setSmallIcon(R.drawable.ic_stat_track).setOngoing(true).setOnlyAlertOnce(true).setSilent(true).setColor(0xFF0A6F69.toInt())
        .setContentTitle(if (Recorder.paused) "Track paused" else "Recording your track")
        .setContentText(two(Recorder.miles) + " miles, " + trackClock(Recorder.seconds()))
        .setContentIntent(PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java).putExtra("open", "track").addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
        .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE).build()

    override fun onLocationChanged(location: Location) {
        Recorder.take(location)
        val now = System.currentTimeMillis()
        if (now - told > 10_000) { told = now; runCatching { getSystemService(NotificationManager::class.java).notify(1, note()) } }
    }
    @Deprecated("Needed by phones on Android 9 and older") override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    override fun onProviderEnabled(provider: String) {}
    override fun onProviderDisabled(provider: String) {}

    override fun onTaskRemoved(rootIntent: Intent?) { Recorder.keep() }
    override fun onDestroy() {
        runCatching { getSystemService(LocationManager::class.java).removeUpdates(this) }
        lock?.let { if (it.isHeld) it.release() }
        lock = null
        Recorder.keep()
        super.onDestroy()
    }
}
