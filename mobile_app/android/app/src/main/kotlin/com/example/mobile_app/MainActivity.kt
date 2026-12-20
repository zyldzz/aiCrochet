package com.example.mobile_app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // image_picker, sistem fotoğraf seçicisine renk vermeye izin vermiyor.
    // Seçici açılırken uygulamanın rengini ekliyoruz (Android 15+, eskiler yok sayar).
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
        if (intent.action == "android.provider.action.PICK_IMAGES") {
            intent.putExtra("android.provider.extra.PICK_IMAGES_ACCENT_COLOR", 0xFF8E2C5AL)
        }
        super.startActivityForResult(intent, requestCode, options)
    }
}
