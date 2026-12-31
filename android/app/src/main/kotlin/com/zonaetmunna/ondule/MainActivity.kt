package com.zonaetmunna.ondule

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine

// audio_service needs its own activity base class so the media session and
// the Flutter engine stay connected while music plays in the background.
class MainActivity : AudioServiceActivity() {
    private var mediaStore: MediaStoreChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        mediaStore = MediaStoreChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            applicationContext.contentResolver,
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        mediaStore?.dispose()
        mediaStore = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
