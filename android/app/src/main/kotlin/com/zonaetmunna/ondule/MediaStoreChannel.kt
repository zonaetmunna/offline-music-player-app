package com.zonaetmunna.ondule

import android.content.ContentResolver
import android.content.ContentUris
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Size
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/**
 * Reads the device music library straight from MediaStore.
 *
 * Only READ_MEDIA_AUDIO (Android 13+) or READ_EXTERNAL_STORAGE (older) is
 * needed; the Flutter side asks for it before calling in here.
 */
class MediaStoreChannel(
    messenger: BinaryMessenger,
    private val resolver: ContentResolver,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, NAME)
    private val worker = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "songs" -> runAsync(result) { songs() }
            "artwork" -> {
                val kind = call.argument<String>("kind") ?: "song"
                val id = call.argument<Number>("id")?.toLong()
                val size = call.argument<Number>("size")?.toInt() ?: 400
                if (id == null) {
                    result.error("bad_args", "id is required", null)
                } else {
                    runAsync(result) { artwork(kind, id, size) }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun runAsync(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("permission", e.message, null) }
            } catch (e: Exception) {
                main.post { result.error("media_store", e.message, null) }
            }
        }
    }

    private fun songs(): List<Map<String, Any?>> {
        val collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ARTIST_ID,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.TRACK,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.DISPLAY_NAME,
            @Suppress("DEPRECATION") MediaStore.Audio.Media.DATA,
        )
        val rows = mutableListOf<Map<String, Any?>>()
        resolver.query(
            collection,
            projection,
            "${MediaStore.Audio.Media.IS_MUSIC} != 0",
            null,
            "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC",
        )?.use { c ->
            val idCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            while (c.moveToNext()) {
                val id = c.getLong(idCol)
                rows.add(
                    mapOf(
                        "id" to id,
                        "title" to c.getString(1),
                        "artist" to c.getString(2),
                        "artistId" to c.getLongOrNull(3),
                        "album" to c.getString(4),
                        "albumId" to c.getLongOrNull(5),
                        "durationMs" to c.getLongOrNull(6),
                        "track" to c.getIntOrNull(7),
                        "dateAddedSec" to c.getLongOrNull(8),
                        "displayName" to c.getString(9),
                        "path" to c.getString(10),
                        "uri" to ContentUris.withAppendedId(collection, id).toString(),
                    ),
                )
            }
        }
        return rows
    }

    private fun artwork(kind: String, id: Long, size: Int): ByteArray? {
        val bitmap = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val uri = if (kind == "album") {
                ContentUris.withAppendedId(MediaStore.Audio.Albums.EXTERNAL_CONTENT_URI, id)
            } else {
                ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id)
            }
            try {
                resolver.loadThumbnail(uri, Size(size, size), null)
            } catch (e: Exception) {
                null
            }
        } else {
            legacyArtwork(kind, id, size)
        }
        return bitmap?.let { bmp ->
            ByteArrayOutputStream().use { out ->
                bmp.compress(Bitmap.CompressFormat.JPEG, 90, out)
                out.toByteArray()
            }
        }
    }

    /** Android 7–9: album art lives at a fixed URI; songs fall back to tags. */
    @Suppress("DEPRECATION")
    private fun legacyArtwork(kind: String, id: Long, size: Int): Bitmap? {
        val bytes: ByteArray? = if (kind == "album") {
            val uri = ContentUris.withAppendedId(Uri.parse("content://media/external/audio/albumart"), id)
            try {
                resolver.openInputStream(uri)?.use { it.readBytes() }
            } catch (e: Exception) {
                null
            }
        } else {
            val path = resolver.query(
                ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id),
                arrayOf(MediaStore.Audio.Media.DATA), null, null, null,
            )?.use { c -> if (c.moveToFirst()) c.getString(0) else null }
            path?.let {
                val retriever = MediaMetadataRetriever()
                try {
                    retriever.setDataSource(it)
                    retriever.embeddedPicture
                } catch (e: Exception) {
                    null
                } finally {
                    retriever.release()
                }
            }
        }
        if (bytes == null) return null
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        var sample = 1
        while (bounds.outWidth / (sample * 2) >= size && bounds.outHeight / (sample * 2) >= size) {
            sample *= 2
        }
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
    }

    private fun android.database.Cursor.getLongOrNull(index: Int): Long? =
        if (isNull(index)) null else getLong(index)

    private fun android.database.Cursor.getIntOrNull(index: Int): Int? =
        if (isNull(index)) null else getInt(index)

    companion object {
        const val NAME = "com.zonaetmunna.ondule/media_store"
    }
}
