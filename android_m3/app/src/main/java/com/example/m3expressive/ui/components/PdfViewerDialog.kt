package com.example.m3expressive.ui.components

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color as AndroidColor
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.widget.Toast
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.PictureAsPdf
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.ZoomIn
import androidx.compose.material.icons.rounded.ZoomOut
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.FileProvider
import com.example.m3expressive.data.CatalogPdfItem
import com.example.m3expressive.data.tr
import com.example.m3expressive.theme.PillShape
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL

object PdfTools {
    fun inspectLocalPdf(context: Context, uri: Uri): Pair<Int, Long> {
        return try {
            val sizeKb = context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { afd ->
                (afd.length / 1024L).coerceAtLeast(1L)
            } ?: 0L
            val pageCount = context.contentResolver.openFileDescriptor(uri, "r")?.use { pfd ->
                PdfRenderer(pfd).use { it.pageCount }
            } ?: 0
            Pair(pageCount, sizeKb)
        } catch (_: Exception) {
            Pair(0, 0L)
        }
    }

    suspend fun cachePdfLocally(context: Context, pdfUrl: String, fileName: String): File? = withContext(Dispatchers.IO) {
        try {
            val dir = File(context.cacheDir, "pdf_cache").apply { mkdirs() }
            val safeName = "${pdfUrl.hashCode()}_${fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")}"
            val outFile = File(dir, if (safeName.endsWith(".pdf", true)) safeName else "$safeName.pdf")
            if (outFile.exists() && outFile.length() > 100) return@withContext outFile

            if (pdfUrl.startsWith("content://") || pdfUrl.startsWith("file://")) {
                context.contentResolver.openInputStream(Uri.parse(pdfUrl))?.use { input ->
                    FileOutputStream(outFile).use { output -> input.copyTo(output) }
                }
            } else {
                val conn = URL(pdfUrl).openConnection() as HttpURLConnection
                conn.connectTimeout = 15_000
                conn.readTimeout = 30_000
                conn.instanceFollowRedirects = true
                conn.connect()
                if (conn.responseCode in 200..299) {
                    conn.inputStream.use { input ->
                        FileOutputStream(outFile).use { output -> input.copyTo(output) }
                    }
                }
                conn.disconnect()
            }
            if (outFile.exists() && outFile.length() > 0) outFile else null
        } catch (_: Exception) {
            null
        }
    }

    fun sharePdf(context: Context, pdfItem: CatalogPdfItem, cachedFile: File?) {
        try {
            if (cachedFile != null && cachedFile.exists()) {
                val uri = FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", cachedFile)
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "application/pdf"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    putExtra(Intent.EXTRA_SUBJECT, pdfItem.title)
                    putExtra(Intent.EXTRA_TEXT, "${pdfItem.title} (${pdfItem.company})")
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                context.startActivity(Intent.createChooser(intent, pdfItem.title))
            } else {
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, "${pdfItem.title} (${pdfItem.company})\n${pdfItem.pdfUrl}")
                }
                context.startActivity(Intent.createChooser(intent, pdfItem.title))
            }
        } catch (e: Exception) {
            Toast.makeText(context, e.message ?: "Share failed", Toast.LENGTH_SHORT).show()
        }
    }
}

@Composable
fun PdfViewerDialog(
    pdfItem: CatalogPdfItem,
    onDismiss: () -> Unit
) {
    val context = LocalContext.current
    var cachedFile by remember(pdfItem.pdfUrl) { mutableStateOf<File?>(null) }
    var isLoading by remember(pdfItem.pdfUrl) { mutableStateOf(true) }
    var loadError by remember(pdfItem.pdfUrl) { mutableStateOf(false) }
    var pageCount by remember(pdfItem.pdfUrl) { mutableIntStateOf(0) }
    var zoomScale by remember { mutableFloatStateOf(1f) }

    var pfd by remember { mutableStateOf<ParcelFileDescriptor?>(null) }
    var renderer by remember { mutableStateOf<PdfRenderer?>(null) }
    val renderMutex = remember { Mutex() }

    LaunchedEffect(pdfItem.pdfUrl) {
        isLoading = true
        loadError = false
        val file = PdfTools.cachePdfLocally(context, pdfItem.pdfUrl, pdfItem.fileName)
        if (file != null && file.exists()) {
            try {
                val descriptor = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
                val pdfRenderer = PdfRenderer(descriptor)
                cachedFile = file
                pfd = descriptor
                renderer = pdfRenderer
                pageCount = pdfRenderer.pageCount
                if (pageCount <= 0) loadError = true
            } catch (_: Exception) {
                loadError = true
            }
        } else {
            loadError = true
        }
        isLoading = false
    }

    DisposableEffect(renderer, pfd) {
        onDispose {
            try { renderer?.close() } catch (_: Exception) {}
            try { pfd?.close() } catch (_: Exception) {}
        }
    }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier.fillMaxSize(),
            color = Color(0xFF1F2421)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .statusBarsPadding()
            ) {
                // Top Reader App Bar
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(MaterialTheme.colorScheme.primary)
                        .padding(horizontal = 8.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    IconButton(onClick = onDismiss) {
                        Icon(
                            imageVector = Icons.Rounded.Close,
                            contentDescription = tr("close_btn"),
                            tint = Color.White
                        )
                    }

                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = pdfItem.title,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = Color.White,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                        if (pageCount > 0) {
                            Text(
                                text = "${pdfItem.company} • ${tr("pdf_page_counter", 1, pageCount).replace("1 / ", "")} pages",
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onPrimaryContainer,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }

                    IconButton(
                        onClick = {
                            zoomScale = when {
                                zoomScale < 1.4f -> 1.5f
                                zoomScale < 1.9f -> 2.0f
                                else -> 1.0f
                            }
                        }
                    ) {
                        Icon(
                            imageVector = if (zoomScale > 1.0f) Icons.Rounded.ZoomOut else Icons.Rounded.ZoomIn,
                            contentDescription = tr("pdf_zoom_label"),
                            tint = Color.White
                        )
                    }

                    IconButton(onClick = { PdfTools.sharePdf(context, pdfItem, cachedFile) }) {
                        Icon(
                            imageVector = Icons.Rounded.Share,
                            contentDescription = tr("share_pdf_btn"),
                            tint = Color.White
                        )
                    }
                }

                // Body
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth(),
                    contentAlignment = Alignment.Center
                ) {
                    when {
                        isLoading -> {
                            Column(
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(12.dp)
                            ) {
                                CircularProgressIndicator(color = MaterialTheme.colorScheme.onPrimaryContainer)
                                Text(
                                    text = tr("pdf_loading"),
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = Color.White
                                )
                            }
                        }
                        loadError || renderer == null -> {
                            Column(
                                modifier = Modifier.padding(24.dp),
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(12.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.PictureAsPdf,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onPrimaryContainer,
                                    modifier = Modifier.size(48.dp)
                                )
                                Text(
                                    text = tr("pdf_error"),
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = Color.White
                                )
                                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                    Button(
                                        onClick = { PdfTools.sharePdf(context, pdfItem, cachedFile) },
                                        shape = PillShape
                                    ) {
                                        Icon(Icons.Rounded.Share, contentDescription = null, modifier = Modifier.size(16.dp))
                                        Spacer(modifier = Modifier.width(6.dp))
                                        Text(tr("share_pdf_btn"))
                                    }
                                    Button(
                                        onClick = onDismiss,
                                        shape = PillShape
                                    ) {
                                        Text(tr("close_btn"))
                                    }
                                }
                            }
                        }
                        else -> {
                            val activeRenderer = renderer!!
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .then(
                                        if (zoomScale > 1.05f) Modifier.horizontalScroll(rememberScrollState()) else Modifier
                                    )
                            ) {
                                LazyColumn(
                                    modifier = Modifier
                                        .fillMaxSize()
                                        .padding(horizontal = if (zoomScale > 1.05f) 8.dp else 12.dp),
                                    contentPadding = PaddingValues(vertical = 12.dp),
                                    verticalArrangement = Arrangement.spacedBy(12.dp)
                                ) {
                                    items(count = pageCount, key = { it }) { pageIndex ->
                                        PdfPageCard(
                                            renderer = activeRenderer,
                                            renderMutex = renderMutex,
                                            pageIndex = pageIndex,
                                            totalPages = pageCount,
                                            zoomScale = zoomScale
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun PdfPageCard(
    renderer: PdfRenderer,
    renderMutex: Mutex,
    pageIndex: Int,
    totalPages: Int,
    zoomScale: Float
) {
    var pageBitmap by remember(pageIndex) { mutableStateOf<ImageBitmap?>(null) }
    var aspectRatio by remember(pageIndex) { mutableFloatStateOf(0.707f) }

    LaunchedEffect(pageIndex, renderer) {
        withContext(Dispatchers.IO) {
            renderMutex.withLock {
                try {
                    renderer.openPage(pageIndex).use { page ->
                        val targetWidth = 1080
                        val targetHeight = ((page.height.toFloat() / page.width.coerceAtLeast(1)) * targetWidth).toInt().coerceAtLeast(1)
                        aspectRatio = targetWidth.toFloat() / targetHeight.toFloat()
                        val bmp = Bitmap.createBitmap(targetWidth, targetHeight, Bitmap.Config.ARGB_8888)
                        Canvas(bmp).drawColor(AndroidColor.WHITE)
                        page.render(bmp, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                        pageBitmap = bmp.asImageBitmap()
                    }
                } catch (_: Exception) {
                    // Ignore recycled/closed race
                }
            }
        }
    }

    Column(
        modifier = if (zoomScale > 1.05f) Modifier.width((360 * zoomScale).dp) else Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        Surface(
            shape = RoundedCornerShape(8.dp),
            color = Color.White,
            shadowElevation = 2.dp,
            modifier = Modifier
                .fillMaxWidth()
                .aspectRatio(aspectRatio)
        ) {
            val bmp = pageBitmap
            if (bmp != null) {
                Image(
                    bitmap = bmp,
                    contentDescription = tr("pdf_page_counter", pageIndex + 1, totalPages),
                    contentScale = ContentScale.Fit,
                    modifier = Modifier.fillMaxSize()
                )
            } else {
                Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    CircularProgressIndicator(modifier = Modifier.size(28.dp))
                }
            }
        }
        Text(
            text = tr("pdf_page_counter", pageIndex + 1, totalPages),
            style = MaterialTheme.typography.labelSmall,
            fontFamily = FontFamily.Monospace,
            color = Color.White.copy(alpha = 0.8f),
            modifier = Modifier.align(Alignment.CenterHorizontally)
        )
    }
}
