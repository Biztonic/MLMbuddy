package com.example.m3expressive.data

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.util.Base64
import android.util.Log
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreSettings
import com.google.firebase.firestore.PersistentCacheSettings
import com.google.firebase.firestore.Query
import com.google.firebase.storage.FirebaseStorage
import com.google.firebase.storage.StorageMetadata
import kotlinx.coroutines.tasks.await
import java.io.ByteArrayOutputStream

object FirebaseSyncService {
    private const val TAG = "FirebaseSyncService"

    val storage: FirebaseStorage by lazy {
        FirebaseStorage.getInstance()
    }

    val firestore: FirebaseFirestore by lazy {
        val db = FirebaseFirestore.getInstance()
        try {
            val settings = FirebaseFirestoreSettings.Builder()
                .setLocalCacheSettings(PersistentCacheSettings.newBuilder().build())
                .build()
            db.firestoreSettings = settings
        } catch (e: Exception) {
            Log.w(TAG, "Firestore settings already configured: ${e.message}")
        }
        db
    }

    val auth: FirebaseAuth by lazy {
        FirebaseAuth.getInstance()
    }

    suspend fun ensureAuthenticated() {
        if (auth.currentUser == null) {
            try {
                auth.signInAnonymously().await()
                Log.d(TAG, "Signed in anonymously to Firebase: ${auth.currentUser?.uid}")
            } catch (e: Exception) {
                Log.w(TAG, "Anonymous auth failed (running offline): ${e.message}")
            }
        }
    }

    private fun normalizeCompanyId(companyName: String): String {
        return companyName.lowercase()
            .replace(Regex("[^a-z0-9]"), "_")
            .trim('_')
            .ifBlank { "general" }
    }

    // --- Events Sync ---

    suspend fun publishEventToFirebase(event: EventItem): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(event.company)
            val docRef = firestore.collection("companies")
                .document(companyId)
                .collection("events")
                .document()

            val data = hashMapOf(
                "title" to event.title,
                "company" to event.company,
                "meetingType" to event.meetingType.name,
                "dateTime" to event.dateTime,
                "hostName" to event.hostName,
                "joinUrl" to event.joinUrl,
                "description" to event.description,
                "badge" to event.badge,
                "createdAt" to event.createdAt,
                "authorUid" to (auth.currentUser?.uid ?: "anonymous")
            )

            docRef.set(data).await()
            docRef.id
        } catch (e: Exception) {
            Log.e(TAG, "Failed to publish event to Firebase: ${e.message}")
            null
        }
    }

    suspend fun fetchEventsFromFirebase(companyName: String): List<EventItem> {
        return try {
            val companyId = normalizeCompanyId(companyName)
            val snapshot = firestore.collection("companies")
                .document(companyId)
                .collection("events")
                .orderBy("createdAt", Query.Direction.DESCENDING)
                .limit(50)
                .get()
                .await()

            snapshot.documents.mapNotNull { doc ->
                try {
                    val mTypeStr = doc.getString("meetingType") ?: "ZOOM"
                    val mType = try { MeetingType.valueOf(mTypeStr) } catch (e: Exception) { MeetingType.ZOOM }
                    EventItem(
                        id = doc.id.hashCode().toLong(),
                        title = doc.getString("title") ?: "",
                        company = doc.getString("company") ?: companyName,
                        meetingType = mType,
                        dateTime = doc.getString("dateTime") ?: "",
                        hostName = doc.getString("hostName") ?: "",
                        joinUrl = doc.getString("joinUrl") ?: "",
                        description = doc.getString("description") ?: "",
                        badge = doc.getString("badge") ?: "LIVE",
                        createdAt = doc.getLong("createdAt") ?: System.currentTimeMillis()
                    )
                } catch (e: Exception) {
                    null
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    // --- Offers Sync ---

    suspend fun publishOfferToFirebase(offer: OfferItem): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(offer.company)
            val docRef = firestore.collection("companies")
                .document(companyId)
                .collection("offers")
                .document()

            val data = hashMapOf(
                "title" to offer.title,
                "company" to offer.company,
                "offerCode" to offer.offerCode,
                "validTill" to offer.validTill,
                "bonusOrPv" to offer.bonusOrPv,
                "description" to offer.description,
                "badge" to offer.badge,
                "createdAt" to offer.createdAt,
                "authorUid" to (auth.currentUser?.uid ?: "anonymous")
            )

            docRef.set(data).await()
            docRef.id
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchOffersFromFirebase(companyName: String): List<OfferItem> {
        return try {
            val companyId = normalizeCompanyId(companyName)
            val snapshot = firestore.collection("companies")
                .document(companyId)
                .collection("offers")
                .orderBy("createdAt", Query.Direction.DESCENDING)
                .limit(50)
                .get()
                .await()

            snapshot.documents.mapNotNull { doc ->
                try {
                    OfferItem(
                        id = doc.id.hashCode().toLong(),
                        title = doc.getString("title") ?: "",
                        company = doc.getString("company") ?: companyName,
                        offerCode = doc.getString("offerCode") ?: "",
                        validTill = doc.getString("validTill") ?: "",
                        bonusOrPv = doc.getString("bonusOrPv") ?: "",
                        description = doc.getString("description") ?: "",
                        badge = doc.getString("badge") ?: "SPECIAL OFFER",
                        createdAt = doc.getLong("createdAt") ?: System.currentTimeMillis()
                    )
                } catch (e: Exception) {
                    null
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    // --- Community Products Sync ---

    suspend fun publishProductToFirebase(product: ProductItem): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(product.company)
            val docRef = firestore.collection("companies")
                .document(companyId)
                .collection("products")
                .document(product.sku.ifBlank { System.currentTimeMillis().toString() })

            val data = hashMapOf(
                "sku" to product.sku,
                "title" to product.title,
                "company" to product.company,
                "category" to product.category,
                "mrp" to product.mrp,
                "dp" to product.dp,
                "pv" to product.pv,
                "bv" to product.bv,
                "description" to product.description,
                "benefits" to product.benefits,
                "imageUrl" to product.imageUrl,
                "updatedBy" to product.updatedBy,
                "isVerified" to product.isVerified,
                "createdAt" to product.createdAt
            )

            docRef.set(data).await()
            Log.d(TAG, "Published product ${product.sku} to Firestore")
            docRef.id
        } catch (e: Exception) {
            Log.e(TAG, "Failed to publish product to Firebase: ${e.message}")
            null
        }
    }

    suspend fun fetchProductsFromFirebase(companyName: String): List<ProductItem> {
        return try {
            val companyId = normalizeCompanyId(companyName)
            val snapshot = firestore.collection("companies")
                .document(companyId)
                .collection("products")
                .limit(100)
                .get()
                .await()

            snapshot.documents.mapNotNull { doc ->
                try {
                    ProductItem(
                        id = doc.id.hashCode().toLong(),
                        sku = doc.getString("sku") ?: doc.id,
                        title = doc.getString("title") ?: "",
                        company = doc.getString("company") ?: companyName,
                        category = doc.getString("category") ?: "General",
                        mrp = doc.getDouble("mrp") ?: 0.0,
                        dp = doc.getDouble("dp") ?: 0.0,
                        pv = doc.getDouble("pv") ?: 0.0,
                        bv = doc.getDouble("bv") ?: 0.0,
                        description = doc.getString("description") ?: "",
                        benefits = doc.getString("benefits") ?: "",
                        imageUrl = doc.getString("imageUrl") ?: "",
                        updatedBy = doc.getString("updatedBy") ?: "VIP Leader",
                        isVerified = doc.getBoolean("isVerified") ?: true,
                        createdAt = doc.getLong("createdAt") ?: System.currentTimeMillis()
                    )
                } catch (e: Exception) {
                    null
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    // --- Community Templates Sync ---

    suspend fun uploadPosterImage(context: Context, uri: Uri, companyName: String): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(companyName)
            val jpegBytes = compressImageUri(context, uri, maxDimension = 1280, quality = 82)
                ?: return null

            try {
                val safeName = "poster_${System.currentTimeMillis()}.jpg"
                val ref = storage.reference.child("posters/$companyId/$safeName")
                val meta = StorageMetadata.Builder().setContentType("image/jpeg").build()
                ref.putBytes(jpegBytes, meta).await()
                val downloadUri = ref.downloadUrl.await()
                Log.d(TAG, "Uploaded poster image to Storage: $downloadUri")
                downloadUri.toString()
            } catch (storageError: Exception) {
                Log.w(TAG, "Firebase Storage unavailable, attempting compact base64 fallback: ${storageError.message}")
                val compactBytes = compressImageUri(context, uri, maxDimension = 720, quality = 65) ?: return null
                if (compactBytes.size <= 450_000) {
                    "data:image/jpeg;base64," + Base64.encodeToString(compactBytes, Base64.NO_WRAP)
                } else {
                    null
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to process poster image: ${e.message}")
            null
        }
    }

    private fun compressImageUri(context: Context, uri: Uri, maxDimension: Int, quality: Int): ByteArray? {
        return try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, bounds)
            }
            var sampleSize = 1
            while (bounds.outWidth / sampleSize > maxDimension * 2 || bounds.outHeight / sampleSize > maxDimension * 2) {
                sampleSize *= 2
            }
            val decodeOpts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
            val rawBitmap = context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, decodeOpts)
            } ?: return null

            val ratio = minOf(
                maxDimension.toFloat() / rawBitmap.width.coerceAtLeast(1),
                maxDimension.toFloat() / rawBitmap.height.coerceAtLeast(1),
                1f
            )
            val scaled = if (ratio < 1f) {
                Bitmap.createScaledBitmap(
                    rawBitmap,
                    (rawBitmap.width * ratio).toInt().coerceAtLeast(1),
                    (rawBitmap.height * ratio).toInt().coerceAtLeast(1),
                    true
                )
            } else {
                rawBitmap
            }
            val out = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.JPEG, quality, out)
            if (scaled !== rawBitmap) rawBitmap.recycle()
            out.toByteArray()
        } catch (e: Exception) {
            Log.e(TAG, "Bitmap compression failed: ${e.message}")
            null
        }
    }

    suspend fun publishTemplateToFirebase(template: TemplateItem): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(template.company)
            val docRef = firestore.collection("companies")
                .document(companyId)
                .collection("templates")
                .document()

            val data = hashMapOf(
                "title" to template.title,
                "company" to template.company,
                "category" to template.category,
                "headline" to template.headline,
                "bodyText" to template.bodyText,
                "callToAction" to template.callToAction,
                "primaryColorHex" to template.primaryColorHex,
                "imageUrl" to template.imageUrl,
                "authorName" to template.authorName,
                "shareCount" to template.shareCount,
                "createdAt" to template.createdAt,
                "authorUid" to (auth.currentUser?.uid ?: "anonymous")
            )

            docRef.set(data).await()
            docRef.id
        } catch (e: Exception) {
            Log.e(TAG, "Failed to publish template: ${e.message}")
            null
        }
    }

    suspend fun fetchTemplatesFromFirebase(companyName: String): List<TemplateItem> {
        return try {
            val companyId = normalizeCompanyId(companyName)
            val snapshot = firestore.collection("companies")
                .document(companyId)
                .collection("templates")
                .orderBy("createdAt", Query.Direction.DESCENDING)
                .limit(50)
                .get()
                .await()

            snapshot.documents.mapNotNull { doc ->
                try {
                    TemplateItem(
                        id = doc.id.hashCode().toLong(),
                        title = doc.getString("title") ?: "",
                        company = doc.getString("company") ?: companyName,
                        category = doc.getString("category") ?: "General",
                        headline = doc.getString("headline") ?: "",
                        bodyText = doc.getString("bodyText") ?: "",
                        callToAction = doc.getString("callToAction") ?: "Contact {{USER_NAME}}: {{USER_PHONE}}",
                        primaryColorHex = doc.getLong("primaryColorHex") ?: 0xFF2E6A45,
                        imageUrl = doc.getString("imageUrl") ?: "",
                        authorName = doc.getString("authorName") ?: "VIP Leader",
                        shareCount = (doc.getLong("shareCount") ?: 0).toInt(),
                        createdAt = doc.getLong("createdAt") ?: System.currentTimeMillis()
                    )
                } catch (e: Exception) {
                    null
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    // --- Catalog PDF Brochures Sync ---

    suspend fun uploadCatalogPdf(
        context: Context,
        uri: Uri,
        companyName: String,
        fileName: String
    ): Pair<String, Long>? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(companyName)
            val bytes = context.contentResolver.openInputStream(uri)?.use { it.readBytes() }
                ?: return null
            val sizeKb = (bytes.size / 1024L).coerceAtLeast(1L)
            val sanitizedName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_").ifBlank { "catalog.pdf" }
            val ref = storage.reference.child("catalog_pdfs/$companyId/${System.currentTimeMillis()}_$sanitizedName")
            val metadata = StorageMetadata.Builder().setContentType("application/pdf").build()
            ref.putBytes(bytes, metadata).await()
            val downloadUrl = ref.downloadUrl.await().toString()
            Log.d(TAG, "Uploaded PDF catalogue ($sizeKb KB) to $downloadUrl")
            Pair(downloadUrl, sizeKb)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to upload PDF catalogue to Storage: ${e.message}")
            null
        }
    }

    suspend fun publishCatalogPdfToFirebase(pdf: CatalogPdfItem): String? {
        return try {
            ensureAuthenticated()
            val companyId = normalizeCompanyId(pdf.company)
            val docRef = firestore.collection("companies")
                .document(companyId)
                .collection("catalog_pdfs")
                .document()

            val data = hashMapOf(
                "title" to pdf.title,
                "company" to pdf.company,
                "category" to pdf.category,
                "pdfUrl" to pdf.pdfUrl,
                "fileName" to pdf.fileName,
                "fileSizeKb" to pdf.fileSizeKb,
                "pageCount" to pdf.pageCount,
                "uploadedBy" to pdf.uploadedBy,
                "createdAt" to pdf.createdAt,
                "authorUid" to (auth.currentUser?.uid ?: "anonymous")
            )

            docRef.set(data).await()
            Log.d(TAG, "Published PDF catalogue ${docRef.id} to Firestore")
            docRef.id
        } catch (e: Exception) {
            Log.e(TAG, "Failed to publish PDF catalogue to Firestore: ${e.message}")
            null
        }
    }

    suspend fun fetchCatalogPdfsFromFirebase(companyName: String): List<CatalogPdfItem> {
        return try {
            val companyId = normalizeCompanyId(companyName)
            val snapshot = firestore.collection("companies")
                .document(companyId)
                .collection("catalog_pdfs")
                .orderBy("createdAt", Query.Direction.DESCENDING)
                .limit(50)
                .get()
                .await()

            snapshot.documents.mapNotNull { doc ->
                try {
                    val url = doc.getString("pdfUrl") ?: ""
                    if (url.isBlank()) return@mapNotNull null
                    CatalogPdfItem(
                        id = doc.id.hashCode().toLong(),
                        remoteId = doc.id,
                        title = doc.getString("title") ?: "Product Catalogue",
                        company = doc.getString("company") ?: companyName,
                        category = doc.getString("category") ?: "Full Catalog",
                        pdfUrl = url,
                        fileName = doc.getString("fileName") ?: "catalog.pdf",
                        fileSizeKb = doc.getLong("fileSizeKb") ?: 0L,
                        pageCount = (doc.getLong("pageCount") ?: 0L).toInt(),
                        uploadedBy = doc.getString("uploadedBy") ?: "Distributor",
                        createdAt = doc.getLong("createdAt") ?: System.currentTimeMillis()
                    )
                } catch (e: Exception) {
                    null
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }
}
