package com.example.test_clever_tap

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.clevertap.android.sdk.CleverTapAPI
import android.util.Log
import android.os.Bundle

class CleverTapFirebaseMessagingService : FirebaseMessagingService() {

    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        super.onMessageReceived(remoteMessage)

        Log.d("FCM", "Received FCM message: ${remoteMessage.messageId}")
        Log.d("FCM", "Message data: ${remoteMessage.data}")

        // Check if this is a CleverTap notification
        val isCleverTapNotification = remoteMessage.data.containsKey("wzrk_pn") ||
                remoteMessage.data.containsKey("wzrk_cid") ||
                remoteMessage.data.containsKey("wzrk_dl")

        if (isCleverTapNotification) {
            Log.d("FCM", "This is a CleverTap notification")

            // Convert data map to Bundle for CleverTap
            val extras = Bundle()
            for ((key, value) in remoteMessage.data) {
                extras.putString(key, value)
            }

            val cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)
            if (cleverTap != null) {
                
                // NEW API → Process and render the notification
                CleverTapAPI.processPushNotification(applicationContext, extras)

                Log.d("FCM", "CleverTap notification processed")
            } else {
                Log.e("FCM", "CleverTap instance is null")
            }
        } else {
            Log.d("FCM", "Non-CleverTap FCM message received")
        }
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)

        val cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)
        cleverTap?.pushFcmRegistrationId(token, true)
        Log.d("FCM", "New FCM token sent to CleverTap: $token")
    }
}
