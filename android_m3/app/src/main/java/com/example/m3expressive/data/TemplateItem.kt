package com.example.m3expressive.data

data class TemplateItem(
    val id: Long = 0,
    val title: String,
    val company: String,
    val category: String, // "Morning Motivation", "Product Offer", "BOP Webinar", "Rank Celebration"
    val headline: String,
    val bodyText: String,
    val callToAction: String = "Order / Register with {{USER_NAME}}: {{USER_PHONE}}",
    val primaryColorHex: Long = 0xFF2E6A45,
    val imageUrl: String = "",
    val authorName: String = "Crown Leader",
    val shareCount: Int = 142,
    val createdAt: Long = System.currentTimeMillis()
) {
    fun renderText(userName: String, userPhone: String, userRank: String, companyName: String): String {
        return "$headline\n\n$bodyText\n\n" +
                callToAction
                    .replace("{{USER_NAME}}", userName.ifBlank { "Independent Distributor" })
                    .replace("{{USER_PHONE}}", userPhone.ifBlank { "WhatsApp for details" })
                    .replace("{{USER_RANK}}", userRank.ifBlank { "Distributor" })
                    .replace("{{COMPANY_NAME}}", companyName)
    }
}
