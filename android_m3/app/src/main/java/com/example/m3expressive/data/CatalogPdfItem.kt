package com.example.m3expressive.data

data class CatalogPdfItem(
    val id: Long = 0,
    val remoteId: String = "",
    val title: String,
    val company: String,
    val category: String = "Full Catalog",
    val pdfUrl: String,
    val fileName: String = "catalog.pdf",
    val fileSizeKb: Long = 0,
    val pageCount: Int = 0,
    val uploadedBy: String = "Distributor",
    val createdAt: Long = System.currentTimeMillis()
)
