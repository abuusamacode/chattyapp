package com.chattick.app

import android.content.Context
import android.util.Log
import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import com.android.installreferrer.api.ReferrerDetails

/**
 * Reads the Play Store install referrer information for referral attribution.
 * Must be called within 90 seconds of app installation for best results.
 */
class InstallReferrerReader(private val context: Context) {

    companion object {
        private const val TAG = "InstallReferrerReader"
    }

    /**
     * Retrieves the install referrer details from Google Play Store.
     * @param callback Function to be called with the referrer string or null if failed
     */
    fun getInstallReferrer(callback: (String?) -> Unit) {
        val referrerClient = InstallReferrerClient.newBuilder(context).build()

        referrerClient.startConnection(object : InstallReferrerStateListener {
            override fun onInstallReferrerSetupFinished(responseCode: Int) {
                when (responseCode) {
                    InstallReferrerClient.InstallReferrerResponse.OK -> {
                        try {
                            val response: ReferrerDetails = referrerClient.installReferrer
                            val referrerUrl = response.installReferrer
                            val referrerClickTime = response.referrerClickTimestampSeconds
                            val appInstallTime = response.installBeginTimestampSeconds
                            val instantExperienceLaunched = response.googlePlayInstantParam

                            Log.d(TAG, "Install Referrer: $referrerUrl")
                            Log.d(TAG, "Referrer Click Time: $referrerClickTime")
                            Log.d(TAG, "App Install Time: $appInstallTime")
                            Log.d(TAG, "Instant Experience Launched: $instantExperienceLaunched")

                            // Extract referral code from the referrer URL
                            // Expected format: utm_source=chattick&utm_campaign=referral&r=REFERRALCODE
                            val referralCode = extractReferralCode(referrerUrl)

                            callback(referralCode)
                        } catch (e: Exception) {
                            Log.e(TAG, "Error retrieving install referrer details", e)
                            callback(null)
                        } finally {
                            referrerClient.endConnection()
                        }
                    }
                    InstallReferrerClient.InstallReferrerResponse.FEATURE_NOT_SUPPORTED -> {
                        Log.w(TAG, "Install Referrer API not supported on this device")
                        callback(null)
                        referrerClient.endConnection()
                    }
                    InstallReferrerClient.InstallReferrerResponse.SERVICE_UNAVAILABLE -> {
                        Log.w(TAG, "Install Referrer service unavailable")
                        callback(null)
                        referrerClient.endConnection()
                    }
                    else -> {
                        Log.w(TAG, "Install Referrer response code: $responseCode")
                        callback(null)
                        referrerClient.endConnection()
                    }
                }
            }

            override fun onInstallReferrerServiceDisconnected() {
                Log.w(TAG, "Install Referrer service disconnected")
                // Connection to service is lost - can retry connection if needed
            }
        })
    }

    /**
     * Extracts the referral code from the install referrer URL string.
     * Looks for parameter 'r' or 'referralCode' in the URL.
     */
    private fun extractReferralCode(referrerUrl: String): String? {
        try {
            // Parse URL parameters
            val params = referrerUrl.split("&").associate {
                val parts = it.split("=")
                if (parts.size == 2) {
                    parts[0] to parts[1]
                } else {
                    parts[0] to ""
                }
            }

            // Look for 'r' or 'referralCode' parameter
            return params["r"] ?: params["referralCode"]
        } catch (e: Exception) {
            Log.e(TAG, "Error parsing referral code from URL: $referrerUrl", e)
            return null
        }
    }
}
