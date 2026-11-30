package com.example.m3expressive.data

enum class MeetingType(val label: String) {
    ZOOM("Zoom Meeting"),
    WHATSAPP("WhatsApp Event")
}

data class EventItem(
    val id: Long = 0,
    val title: String,
    val company: String,
    val meetingType: MeetingType = MeetingType.ZOOM,
    val dateTime: String,
    val hostName: String = "",
    val joinUrl: String = "",
    val description: String = "",
    val badge: String = "LIVE",
    val createdAt: Long = System.currentTimeMillis()
)

data class OfferItem(
    val id: Long = 0,
    val title: String,
    val company: String,
    val offerCode: String = "",
    val validTill: String = "",
    val bonusOrPv: String = "",
    val description: String = "",
    val badge: String = "SPECIAL OFFER",
    val createdAt: Long = System.currentTimeMillis()
)
