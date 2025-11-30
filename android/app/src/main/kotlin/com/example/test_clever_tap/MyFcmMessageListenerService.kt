package com.example.test_clever_tap

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.clevertap.android.sdk.pushnotification.fcm.CTFcmMessageHandler

class MyFcmMessageListenerService : FirebaseMessagingService() {

    override fun onMessageReceived(message: RemoteMessage) {
        // Automatically handles CleverTap push notifications
        CTFcmMessageHandler()
            .createNotification(applicationContext, message)
    }
}
