package com.example.test_clever_tap

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import com.clevertap.android.sdk.CleverTapAPI

class ApplicationClass : Application() {
    
    companion object {
        const val NOTIFICATION_CHANNEL_ID = "CleverTap_Channel"
        const val NOTIFICATION_CHANNEL_NAME = "CleverTap Notifications"
        const val NOTIFICATION_CHANNEL_DESCRIPTION = "Notifications from CleverTap"
    }
    
    override fun onCreate() {
        super.onCreate()
        
        // Create notification channel for Android 8.0+
        createNotificationChannel()
        
        CleverTapAPI.setDebugLevel(CleverTapAPI.LogLevel.VERBOSE)
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIFICATION_CHANNEL_ID,
                NOTIFICATION_CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = NOTIFICATION_CHANNEL_DESCRIPTION
                enableLights(true)
                enableVibration(true)
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }
}