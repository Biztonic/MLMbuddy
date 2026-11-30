package com.example.m3expressive.ui.components

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.net.Uri
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.Base64
import android.widget.Toast
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.State
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.core.content.FileProvider
import com.example.m3expressive.data.TemplateItem
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL

object MediaBitmapLoader {
    suspend fun loadRawBitmap(context: Context, source: String): Bitmap? = withContext(Dispatchers.IO) {
        if (source.isBlank()) return@withContext null
        try {
            when {
                source.startsWith("data:image", ignoreCase = true) -> {
                    val base64Part = source.substringAfter("base64,", "")
                    if (base64Part.isBlank()) return@withContext null
                    val bytes = Base64.decode(base64Part, Base64.DEFAULT)
                    BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                }
                source.startsWith("content://") || source.startsWith("file://") -> {
                    val uri = Uri.parse(source)
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
                    var sample = 1
                    while (bounds.outWidth / sample > 1280 || bounds.outHeight / sample > 1280) sample *= 2
                    val opts = BitmapFactory.Options().apply { inSampleSize = sample }
                    context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, opts) }
                }
                source.startsWith("http://") || source.startsWith("https://") -> {
                    val cacheDir = File(context.cacheDir, "poster_cache").apply { mkdirs() }
                    val file = File(cacheDir, "${source.hashCode()}.jpg")
                    if (!file.exists() || file.length() == 0L) {
                        val conn = URL(source).openConnection() as HttpURLConnection
                        conn.connectTimeout = 10_000
                        conn.readTimeout = 20_000
                        conn.instanceFollowRedirects = true
                        conn.connect()
                        if (conn.responseCode in 200..299) {
                            conn.inputStream.use { input ->
                                FileOutputStream(file).use { output -> input.copyTo(output) }
                            }
                        }
                        conn.disconnect()
                    }
                    if (file.exists() && file.length() > 0) {
                        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                        BitmapFactory.decodeFile(file.absolutePath, bounds)
                        var sample = 1
                        while (bounds.outWidth / sample > 1280 || bounds.outHeight / sample > 1280) sample *= 2
                        val opts = BitmapFactory.Options().apply { inSampleSize = sample }
                        BitmapFactory.decodeFile(file.absolutePath, opts)
                    } else null
                }
                else -> null
            }
        } catch (_: Exception) {
            null
        }
    }
}

@Composable
fun rememberAsyncImageBitmap(source: String): State<Pair<ImageBitmap?, Boolean>> {
    val context = LocalContext.current
    val state = remember(source) { mutableStateOf<Pair<ImageBitmap?, Boolean>>(Pair(null, source.isNotBlank())) }

    LaunchedEffect(source) {
        if (source.isBlank()) {
            state.value = Pair(null, false)
        } else {
            state.value = Pair(null, true)
            val bmp = MediaBitmapLoader.loadRawBitmap(context, source)
            state.value = Pair(bmp?.asImageBitmap(), false)
        }
    }
    return state
}

object PosterBitmapRenderer {
    suspend fun shareCompositePoster(
        context: Context,
        template: TemplateItem,
        tagCompany: String,
        tagName: String,
        tagRank: String,
        tagPhone: String,
        connectLabel: String,
        renderedHeadline: String,
        renderedBody: String,
        shareTitle: String
    ) {
        val fullCaption = "$renderedHeadline\n\n$renderedBody\n\n$connectLabel\n$tagPhone"
        try {
            val file = withContext(Dispatchers.IO) {
                val width = 1080
                val height = 1350
                val outBmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(outBmp)

                val bgBitmap = MediaBitmapLoader.loadRawBitmap(context, template.imageUrl)
                if (bgBitmap != null) {
                    // Center-crop image across 1080x1350 canvas
                    val scale = maxOf(width.toFloat() / bgBitmap.width, height.toFloat() / bgBitmap.height)
                    val sw = bgBitmap.width * scale
                    val sh = bgBitmap.height * scale
                    val left = (width - sw) / 2f
                    val top = (height - sh) / 2f
                    canvas.drawBitmap(bgBitmap, null, RectF(left, top, left + sw, top + sh), Paint(Paint.FILTER_BITMAP_FLAG))

                    // Subtle top & bottom gradient scrims for crisp readability over uploaded images
                    val scrimPaint = Paint().apply {
                        shader = LinearGradient(
                            0f, 0f, 0f, height.toFloat(),
                            intArrayOf(Color.argb(130, 12, 42, 24), Color.argb(40, 0, 0, 0), Color.argb(230, 10, 38, 22)),
                            floatArrayOf(0f, 0.45f, 1f),
                            Shader.TileMode.CLAMP
                        )
                    }
                    canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), scrimPaint)
                } else {
                    val bgPaint = Paint().apply {
                        shader = LinearGradient(
                            0f, 0f, 0f, height.toFloat(),
                            Color.parseColor("#12512F"),
                            Color.parseColor("#2E6A45"),
                            Shader.TileMode.CLAMP
                        )
                    }
                    canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), bgPaint)
                }

                // Top Company Pill
                val badgePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#2E6A45") }
                val badgeTextPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.parseColor("#A8E8B9")
                    textSize = 36f
                    typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
                }
                val companyWidth = badgeTextPaint.measureText(tagCompany)
                val pillRect = RectF(64f, 64f, 64f + companyWidth + 64f, 134f)
                canvas.drawRoundRect(pillRect, 36f, 36f, badgePaint)
                canvas.drawText(tagCompany, 96f, 112f, badgeTextPaint)

                // Headline + Body positioned cleanly above footer
                val headlinePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.WHITE
                    textSize = 58f
                    typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
                    setShadowLayer(8f, 0f, 2f, Color.argb(140, 0, 0, 0))
                }
                val bodyPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.parseColor("#E6F4EA")
                    textSize = 38f
                    typeface = Typeface.create(Typeface.DEFAULT, Typeface.NORMAL)
                    setShadowLayer(6f, 0f, 2f, Color.argb(140, 0, 0, 0))
                }

                val textStartY = if (bgBitmap != null) 790f else 420f
                canvas.save()
                canvas.translate(64f, textStartY)
                val headlineLayout = StaticLayout.Builder.obtain(renderedHeadline, 0, renderedHeadline.length, headlinePaint, width - 128)
                    .setMaxLines(3)
                    .build()
                headlineLayout.draw(canvas)
                canvas.translate(0f, headlineLayout.height + 24f)
                if (renderedBody.isNotBlank()) {
                    val bodyLayout = StaticLayout.Builder.obtain(renderedBody, 0, renderedBody.length, bodyPaint, width - 128)
                        .setAlignment(Layout.Alignment.ALIGN_NORMAL)
                        .setMaxLines(4)
                        .build()
                    bodyLayout.draw(canvas)
                }
                canvas.restore()

                // Bottom Distributor Dynamic Tag Footer Card
                val footerCard = RectF(48f, height - 210f, width - 48f, height - 48f)
                val footerBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.argb(225, 18, 81, 47)
                }
                canvas.drawRoundRect(footerCard, 28f, 28f, footerBgPaint)

                val namePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.WHITE
                    textSize = 36f
                    typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
                }
                val phonePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = Color.parseColor("#A8E8B9")
                    textSize = 32f
                    typeface = Typeface.MONOSPACE
                }
                canvas.drawText(connectLabel, 84f, height - 134f, namePaint)
                canvas.drawText(tagPhone, 84f, height - 82f, phonePaint)

                val outDir = File(context.cacheDir, "shared_posters").apply { mkdirs() }
                val outFile = File(outDir, "poster_${System.currentTimeMillis()}.jpg")
                FileOutputStream(outFile).use { out ->
                    outBmp.compress(Bitmap.CompressFormat.JPEG, 92, out)
                }
                outBmp.recycle()
                outFile
            }

            val uri = FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", file)
            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = "image/jpeg"
                putExtra(Intent.EXTRA_STREAM, uri)
                putExtra(Intent.EXTRA_TEXT, fullCaption)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            context.startActivity(Intent.createChooser(sendIntent, shareTitle))
        } catch (e: Exception) {
            val fallback = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, fullCaption)
            }
            context.startActivity(Intent.createChooser(fallback, shareTitle))
            Toast.makeText(context, e.message ?: "Shared caption", Toast.LENGTH_SHORT).show()
        }
    }
}
