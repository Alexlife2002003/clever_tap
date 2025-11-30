package com.example.test_clever_tap

import androidx.annotation.NonNull
import android.app.NotificationManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall
import com.clevertap.android.sdk.CleverTapAPI
import com.clevertap.android.sdk.CleverTapInstanceConfig
import java.util.HashMap
import java.util.ArrayList

class MainActivity: FlutterActivity() {

    private val CHANNEL = "clevertap_flutter"
    private var cleverTap: CleverTapAPI? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // REQUIRED — Notification channel for Android 8+
        CleverTapAPI.createNotificationChannel(
            applicationContext,
            "clevertap_default",
            "CleverTap",
            "CleverTap Notifications",
            NotificationManager.IMPORTANCE_HIGH,
            true
        )

        // This method does NOT exist in your SDK — removed
        // CleverTapAPI.requestPushPermission(this, null)

        // CleverTap device readiness (older versions do automatically) — removed
        // cleverTap?.notifyDeviceReady(applicationContext)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, 
            CHANNEL
        ).setMethodCallHandler { call, result ->
            handleMethodCall(call, result)
        }
    }

    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> initializeCleverTap(call, result)
            "recordEvent" -> recordEvent(call, result)
            "setUserProfile" -> setUserProfile(call, result)
            "onUserLogin" -> onUserLogin(call, result)
            "pushProfile" -> pushProfile(call, result)
            "initializeInbox" -> initializeInbox(result)
            "showInbox" -> showInbox(result)
            "getInboxMessageCount" -> getInboxMessageCount(result)
            "getInboxUnreadCount" -> getInboxUnreadCount(result)
            "setPushToken" -> setPushToken(call, result)
            "recordChargedEvent" -> recordChargedEvent(call, result)
            else -> result.notImplemented()
        }
    }

    private fun initializeCleverTap(call: MethodCall, result: MethodChannel.Result) {
        val accountId = call.argument<String>("accountId")
        val accountToken = call.argument<String>("accountToken")

        if (accountId != null && accountToken != null) {
            val config = CleverTapInstanceConfig.createInstance(
                applicationContext,
                accountId,
                accountToken
            )

            config.setDebugLevel(CleverTapAPI.LogLevel.VERBOSE)
            cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)
            result.success(true)
        } else {
            result.error("INVALID_PARAMS", "Account ID and Token required", null)
        }
    }

    private fun recordEvent(call: MethodCall, result: MethodChannel.Result) {
        val eventName = call.argument<String>("eventName")
        val eventData = call.argument<Map<String, Any>>("eventData")
        val map = eventData?.let { HashMap(it) }

        if (eventName != null) {
            cleverTap?.pushEvent(eventName, map)
            result.success(true)
        } else result.error("INVALID_PARAMS", "Event name required", null)
    }

    private fun setUserProfile(call: MethodCall, result: MethodChannel.Result) {
        val profile = call.argument<Map<String, Any>>("profileData")
        if (profile != null) {
            cleverTap?.pushProfile(HashMap(profile))
            result.success(true)
        } else result.error("INVALID_PARAMS", "Profile required", null)
    }

    private fun onUserLogin(call: MethodCall, result: MethodChannel.Result) {
        val profile = call.argument<Map<String, Any>>("profileData")
        if (profile != null) {
            cleverTap?.onUserLogin(HashMap(profile))
            result.success(true)
        } else result.error("INVALID_PARAMS", "Profile required", null)
    }

    private fun pushProfile(call: MethodCall, result: MethodChannel.Result) =
        setUserProfile(call, result)

    private fun initializeInbox(result: MethodChannel.Result) {
        cleverTap?.initializeInbox()
        result.success(true)
    }

    private fun showInbox(result: MethodChannel.Result) {
        cleverTap?.showAppInbox(null)
        result.success(true)
    }

    private fun getInboxMessageCount(result: MethodChannel.Result) {
        result.success(cleverTap?.allInboxMessages?.size ?: 0)
    }

    private fun getInboxUnreadCount(result: MethodChannel.Result) {
        result.success(cleverTap?.unreadInboxMessages?.size ?: 0)
    }

    private fun setPushToken(call: MethodCall, result: MethodChannel.Result) {
        val token = call.argument<String>("token")
        if (token != null) {
            cleverTap?.pushFcmRegistrationId(token, true)
            result.success(true)
        } else result.error("INVALID_PARAMS", "Token required", null)
    }

    private fun recordChargedEvent(call: MethodCall, result: MethodChannel.Result) {
        val details = call.argument<Map<String, Any>>("details")
        val items = call.argument<List<Map<String, Any>>>("items")

        if (details != null && items != null) {
            cleverTap?.pushChargedEvent(
                HashMap(details),
                ArrayList(items.map { HashMap(it) })
            )
            result.success(true)
        } else {
            result.error("INVALID_PARAMS", "Details & items required", null)
        }
    }
}
