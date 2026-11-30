package com.example.m3expressive.data

data class Appointment(
    val id: Long = 0,
    val contactId: Long = 0,
    val contactName: String,
    val contactPhone: String = "",
    val title: String = "1-on-1 Discovery Call",
    val dateTime: String = "Today, 3:00 PM",
    val durationMins: Int = 30,
    val status: String = "Confirmed", // "Confirmed", "Completed", "Cancelled"
    val notes: String = "",
    val createdAt: Long = System.currentTimeMillis()
)
