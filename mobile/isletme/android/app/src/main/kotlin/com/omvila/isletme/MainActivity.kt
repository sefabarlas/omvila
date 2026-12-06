package com.omvila.isletme

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 12+: sistem açılış ekranı sönerek değil hemen kalkar. Flutter'ın ilk karesi aynı görüntüdür
        // (zemin ve ortada amblem); amblemi tasarımdaki yerine Flutter kaydırır (omvila_ui AcilisGirisi).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { view -> view.remove() }
        }
    }
}
