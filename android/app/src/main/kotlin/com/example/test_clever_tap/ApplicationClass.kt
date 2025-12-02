package com.example.test_clever_tap

import android.app.Application
import com.clevertap.android.sdk.CleverTapAPI

class ApplicationClass : Application() {
    override fun onCreate() {
        super.onCreate()
        CleverTapAPI.setDebugLevel(CleverTapAPI.LogLevel.VERBOSE)
    }
}