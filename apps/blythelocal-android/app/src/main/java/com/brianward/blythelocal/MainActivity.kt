package com.brianward.blythelocal

import android.graphics.Color as AndroidColor
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(AndroidColor.TRANSPARENT, AndroidColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(AndroidColor.TRANSPARENT, AndroidColor.TRANSPARENT)
        )
        super.onCreate(savedInstanceState)
        Site.cacheDir = cacheDir
        Account.start(applicationContext)
        Words.start(applicationContext)
        // The build machine starts the app on a given screen to take its picture.
        val demo = intent?.getStringExtra("demo") ?: ""
        setContent { AppRoot(demo) }
    }
}
