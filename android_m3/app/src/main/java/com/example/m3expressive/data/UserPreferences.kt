package com.example.m3expressive.data

import android.content.Context
import android.content.SharedPreferences

data class UserProfile(
    val name: String = "Distributor",
    val phone: String = "",
    val rank: String = "Independent Distributor",
    val isVip: Boolean = false,
    val vipPlanName: String = "Free Member"
)

class UserPreferenceManager(context: Context) {
    private val prefs: SharedPreferences = context.getSharedPreferences("mlm_buddy_user_prefs", Context.MODE_PRIVATE)

    companion object {
        private const val KEY_NAME = "user_name"
        private const val KEY_PHONE = "user_phone"
        private const val KEY_RANK = "user_rank"
        private const val KEY_IS_VIP = "is_vip_leader"
        private const val KEY_PLAN_NAME = "vip_plan_name"
        private const val KEY_APP_LANGUAGE = "app_language"
    }

    fun getAppLanguage(): AppLanguage {
        return AppLanguage.fromCode(prefs.getString(KEY_APP_LANGUAGE, AppLanguage.ENGLISH.code))
    }

    fun saveAppLanguage(language: AppLanguage) {
        prefs.edit().putString(KEY_APP_LANGUAGE, language.code).apply()
    }

    fun getUserProfile(): UserProfile {
        return UserProfile(
            name = prefs.getString(KEY_NAME, "Direct Seller") ?: "Direct Seller",
            phone = prefs.getString(KEY_PHONE, "") ?: "",
            rank = prefs.getString(KEY_RANK, "Independent Distributor") ?: "Independent Distributor",
            isVip = prefs.getBoolean(KEY_IS_VIP, false),
            vipPlanName = prefs.getString(KEY_PLAN_NAME, "Free Member") ?: "Free Member"
        )
    }

    fun saveUserProfile(profile: UserProfile) {
        prefs.edit()
            .putString(KEY_NAME, profile.name)
            .putString(KEY_PHONE, profile.phone)
            .putString(KEY_RANK, profile.rank)
            .putBoolean(KEY_IS_VIP, profile.isVip)
            .putString(KEY_PLAN_NAME, profile.vipPlanName)
            .apply()
    }

    fun toggleVipStatus(): Boolean {
        val current = prefs.getBoolean(KEY_IS_VIP, false)
        val newStatus = !current
        prefs.edit()
            .putBoolean(KEY_IS_VIP, newStatus)
            .putString(KEY_PLAN_NAME, if (newStatus) "VIP Leader Pro" else "Free Member")
            .apply()
        return newStatus
    }
}
