package com.example.m3expressive.data

data class ProductItem(
    val id: Long = 0,
    val sku: String,
    val title: String,
    val company: String,
    val category: String,
    val mrp: Double,
    val dp: Double,
    val pv: Double,
    val bv: Double,
    val description: String = "",
    val benefits: String = "",
    val imageUrl: String = "",
    val updatedBy: String = "VIP Leader",
    val isVerified: Boolean = true,
    val createdAt: Long = System.currentTimeMillis()
) {
    val retailProfit: Double get() = (mrp - dp).coerceAtLeast(0.0)
    val profitPercentage: Int get() = if (dp > 0) ((retailProfit / dp) * 100).toInt() else 0
}
