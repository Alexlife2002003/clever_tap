package com.example.test_clever_tap

import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall // <-- REQUIRED IMPORT
import com.clevertap.android.sdk.CleverTapAPI
import com.clevertap.android.sdk.CleverTapInstanceConfig
import com.clevertap.android.sdk.inbox.CTInboxStyleConfig // <-- REQUIRED IMPORT for newInboxStyleConfig and setters
import org.json.JSONObject

class MainActivity: FlutterActivity() {
    private val CHANNEL = "clevertap_flutter"
    private var cleverTap: CleverTapAPI? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initializing CleverTap here or relying on the "initialize" call is fine,
        // but ensuring the instance exists before MethodChannel setup is safer.
        cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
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

    // ... (All other methods remain the same) ...

    private fun initializeCleverTap(call: MethodCall, result: MethodChannel.Result) {
        try {
            // Correctly using the argument type inference <String>
            val accountId = call.argument<String>("accountId")
            val accountToken = call.argument<String>("accountToken")
            val region = call.argument<String>("region")
            
            if (accountId != null && accountToken != null) {
                val config = CleverTapInstanceConfig.createInstance(applicationContext, accountId, accountToken)
                // Fix for Unresolved reference 'setRegion' (line 51 in original log)
                region?.let { config.setRegion(it) } 
                config.setDebugLevel(CleverTapAPI.LogLevel.VERBOSE)
                
                // Note: Calling getDefaultInstance here will return the instance set up by the manifest/config
                cleverTap = CleverTapAPI.getDefaultInstance(applicationContext)
                result.success(true)
            } else {
                result.error("INVALID_PARAMS", "Account ID and Token are required", null)
            }
        } catch (e: Exception) {
            result.error("INIT_ERROR", e.message, null)
        }
    }

    private fun recordEvent(call: MethodCall, result: MethodChannel.Result) {
        try {
            val eventName = call.argument<String>("eventName")
            // Correctly casting to Map<String, Any>
            val eventData = call.argument<Map<String, Any>>("eventData") 
            
            if (eventName != null) {
                // If eventData is null, passing null to pushEvent is acceptable
                cleverTap?.pushEvent(eventName, eventData) 
                result.success(true)
            } else {
                result.error("INVALID_PARAMS", "Event name is required", null)
            }
        } catch (e: Exception) {
            result.error("EVENT_ERROR", e.message, null)
        }
    }

    private fun setUserProfile(call: MethodCall, result: MethodChannel.Result) {
        try {
            // The argument must be cast as a single Map<String, Any>
            val profileData = call.argument<Map<String, Any>>("profileData")
            // This is how to fix the "Too many arguments for 'fun pushProfile...'" errors (lines 85-91 in original log)
            // You should use the single pushProfile(map) or use map.forEach as you have below,
            // but ensure the value is the correct type.
            profileData?.forEach { (key, value) ->
                // Your current implementation of iterating and pushing individual keys is acceptable, 
                // but the value needs to be an Any type supported by CleverTap.
                // Note: The original log errors were likely due to the MethodCall and pushProfile method signature conflicts.
                cleverTap?.pushProfile(key, value)
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("PROFILE_ERROR", e.message, null)
        }
    }
    
    private fun onUserLogin(call: MethodCall, result: MethodChannel.Result) {
        try {
            // Correctly casting to Map<String, Any>
            val profileData = call.argument<Map<String, Any>>("profileData")
            if (profileData != null) {
                cleverTap?.onUserLogin(profileData)
                result.success(true)
            } else {
                result.error("INVALID_PARAMS", "Profile data is required", null)
            }
        } catch (e: Exception) {
            result.error("LOGIN_ERROR", e.message, null)
        }
    }

    private fun pushProfile(call: MethodCall, result: MethodChannel.Result) {
        setUserProfile(call, result)
    }

    private fun initializeInbox(result: MethodChannel.Result) {
        try {
            cleverTap?.initializeInbox()
            result.success(true)
        } catch (e: Exception) {
            result.error("INBOX_ERROR", e.message, null)
        }
    }

    private fun showInbox(result: MethodChannel.Result) {
        try {
            // Fix for Unresolved reference 'newInboxStyleConfig' and other setters (lines 129-134 in original log)
            // The import com.clevertap.android.sdk.inbox.CTInboxStyleConfig fixes this.
            val styleConfig: CTInboxStyleConfig? = cleverTap?.newInboxStyleConfig()?.apply {
                // arrayOf() creates a String Array expected by setTabNames
                setTabNames(arrayOf("Promotions", "Offers", "Others")) 
                setNavBarTitle("Your Inbox")
                setNavBarTitleColor("#FFFFFF")
                setNavBarColor("#000000")
                setInboxBackgroundColor("#FFFFFF")
            }
            
            cleverTap?.showAppInbox(styleConfig)
            result.success(true)
        } catch (e: Exception) {
            result.error("SHOW_INBOX_ERROR", e.message, null)
        }
    }

    private fun getInboxMessageCount(result: MethodChannel.Result) {
        try {
            val count = cleverTap?.allInboxMessages?.size ?: 0
            result.success(count)
        } catch (e: Exception) {
            result.error("COUNT_ERROR", e.message, null)
        }
    }

    private fun getInboxUnreadCount(result: MethodChannel.Result) {
        try {
            val count = cleverTap?.unreadInboxMessages?.size ?: 0
            result.success(count)
        } catch (e: Exception) {
            result.error("UNREAD_COUNT_ERROR", e.message, null)
        }
    }

    private fun setPushToken(call: MethodCall, result: MethodChannel.Result) {
        try {
            val token = call.argument<String>("token")
            if (token != null) {
                // Fix for Argument type mismatch (line 166 in original log)
                // The MethodCall import and explicit type <String> resolves this
                cleverTap?.pushFcmRegistrationId(token, true)
                result.success(true)
            } else {
                result.error("INVALID_PARAMS", "Token is required", null)
            }
        } catch (e: Exception) {
            result.error("TOKEN_ERROR", e.message, null)
        }
    }

    private fun recordChargedEvent(call: MethodCall, result: MethodChannel.Result) {
        try {
            // Correctly casting to Map<String, Any>
            val details = call.argument<Map<String, Any>>("details") 
            // Correctly casting to List<Map<String, Any>>
            val items = call.argument<List<Map<String, Any>>>("items") 
            
            if (details != null && items != null) {
                cleverTap?.pushChargedEvent(details, items)
                result.success(true)
            } else {
                result.error("INVALID_PARAMS", "Details and items are required", null)
            }
        } catch (e: Exception) {
            result.error("CHARGED_EVENT_ERROR", e.message, null)
        }
    }
}