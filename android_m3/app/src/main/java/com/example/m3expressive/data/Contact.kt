package com.example.m3expressive.data

enum class NurtureStage(val key: String, val title: String) {
    TARGET("Target", "Target"),
    SHARE("Share", "Share"),
    FOLLOW_UP("Follow-Up", "Follow-Up"),
    CONVERT("Convert", "Convert"),
    REPURCHASE("Repurchase", "Repurchase")
}

/**
 * Direct Selling / MLM Contact & Prospect Entity
 */
data class Contact(
    val id: Long = 0,
    val name: String,
    val supportingText: String,
    val phone: String = "",
    val email: String = "",
    val notes: String = "",
    val isFavorite: Boolean = false,
    val category: String = "Prospect", // "Prospect", "Customer", "Team", "Button"
    val warmth: String = "Warm",       // "Hot", "Warm", "Cold"
    val stage: String = "Target",      // "Target", "Share", "Follow-Up", "Convert", "Repurchase"
    val nextFollowUp: String = "",     // e.g. "Today", "Tomorrow", "In 3 Days"
    val createdAt: Long = System.currentTimeMillis()
)
