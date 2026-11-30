package com.example.m3expressive.data

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

class ContactDbHelper(context: Context) : SQLiteOpenHelper(context, DATABASE_NAME, null, DATABASE_VERSION) {

    companion object {
        const val DATABASE_NAME = "mlm_buddy_pure.db"
        const val DATABASE_VERSION = 6

        const val TABLE_CONTACTS = "contacts"
        const val COL_ID = "id"
        const val COL_NAME = "name"
        const val COL_SUPPORTING_TEXT = "supporting_text"
        const val COL_PHONE = "phone"
        const val COL_EMAIL = "email"
        const val COL_NOTES = "notes"
        const val COL_IS_FAVORITE = "is_favorite"
        const val COL_CATEGORY = "category"
        const val COL_WARMTH = "warmth"
        const val COL_STAGE = "stage"
        const val COL_NEXT_FOLLOW_UP = "next_follow_up"
        const val COL_CREATED_AT = "created_at"

        const val TABLE_APPOINTMENTS = "appointments"
        const val COL_APT_ID = "apt_id"
        const val COL_APT_CONTACT_ID = "contact_id"
        const val COL_APT_CONTACT_NAME = "contact_name"
        const val COL_APT_CONTACT_PHONE = "contact_phone"
        const val COL_APT_TITLE = "title"
        const val COL_APT_DATE_TIME = "date_time"
        const val COL_APT_DURATION = "duration_mins"
        const val COL_APT_STATUS = "status"
        const val COL_APT_NOTES = "notes"
        const val COL_APT_CREATED_AT = "created_at"

        const val TABLE_EVENTS = "events"
        const val COL_EVT_ID = "evt_id"
        const val COL_EVT_TITLE = "title"
        const val COL_EVT_COMPANY = "company"
        const val COL_EVT_MEETING_TYPE = "meeting_type"
        const val COL_EVT_DATE_TIME = "date_time"
        const val COL_EVT_HOST_NAME = "host_name"
        const val COL_EVT_JOIN_URL = "join_url"
        const val COL_EVT_DESCRIPTION = "description"
        const val COL_EVT_BADGE = "badge"
        const val COL_EVT_CREATED_AT = "created_at"

        const val TABLE_OFFERS = "offers"
        const val COL_OFR_ID = "ofr_id"
        const val COL_OFR_TITLE = "title"
        const val COL_OFR_COMPANY = "company"
        const val COL_OFR_OFFER_CODE = "offer_code"
        const val COL_OFR_VALID_TILL = "valid_till"
        const val COL_OFR_BONUS_PV = "bonus_or_pv"
        const val COL_OFR_DESCRIPTION = "description"
        const val COL_OFR_BADGE = "badge"
        const val COL_OFR_CREATED_AT = "created_at"

        const val TABLE_PRODUCTS = "products"
        const val COL_PROD_ID = "prod_id"
        const val COL_PROD_SKU = "sku"
        const val COL_PROD_TITLE = "title"
        const val COL_PROD_COMPANY = "company"
        const val COL_PROD_CATEGORY = "category"
        const val COL_PROD_MRP = "mrp"
        const val COL_PROD_DP = "dp"
        const val COL_PROD_PV = "pv"
        const val COL_PROD_BV = "bv"
        const val COL_PROD_DESC = "description"
        const val COL_PROD_BENEFITS = "benefits"
        const val COL_PROD_IMG = "image_url"
        const val COL_PROD_UPDATED_BY = "updated_by"
        const val COL_PROD_IS_VERIFIED = "is_verified"
        const val COL_PROD_CREATED_AT = "created_at"

        const val TABLE_TEMPLATES = "templates"
        const val COL_TPL_ID = "tpl_id"
        const val COL_TPL_TITLE = "title"
        const val COL_TPL_COMPANY = "company"
        const val COL_TPL_CATEGORY = "category"
        const val COL_TPL_HEADLINE = "headline"
        const val COL_TPL_BODY = "body_text"
        const val COL_TPL_CTA = "call_to_action"
        const val COL_TPL_COLOR = "color_hex"
        const val COL_TPL_IMAGE_URL = "image_url"
        const val COL_TPL_AUTHOR = "author_name"
        const val COL_TPL_SHARE_COUNT = "share_count"
        const val COL_TPL_CREATED_AT = "created_at"

        const val TABLE_CATALOG_PDFS = "catalog_pdfs"
        const val COL_PDF_ID = "pdf_id"
        const val COL_PDF_REMOTE_ID = "remote_id"
        const val COL_PDF_TITLE = "title"
        const val COL_PDF_COMPANY = "company"
        const val COL_PDF_CATEGORY = "category"
        const val COL_PDF_URL = "pdf_url"
        const val COL_PDF_FILE_NAME = "file_name"
        const val COL_PDF_FILE_SIZE_KB = "file_size_kb"
        const val COL_PDF_PAGE_COUNT = "page_count"
        const val COL_PDF_UPLOADED_BY = "uploaded_by"
        const val COL_PDF_CREATED_AT = "created_at"
    }

    override fun onCreate(db: SQLiteDatabase) {
        val createContactsSql = """
            CREATE TABLE $TABLE_CONTACTS (
                $COL_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_NAME TEXT NOT NULL,
                $COL_SUPPORTING_TEXT TEXT,
                $COL_PHONE TEXT,
                $COL_EMAIL TEXT,
                $COL_NOTES TEXT,
                $COL_IS_FAVORITE INTEGER DEFAULT 0,
                $COL_CATEGORY TEXT DEFAULT 'Prospect',
                $COL_WARMTH TEXT DEFAULT 'Warm',
                $COL_STAGE TEXT DEFAULT 'Target',
                $COL_NEXT_FOLLOW_UP TEXT DEFAULT '',
                $COL_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createContactsSql)

        val createAppointmentsSql = """
            CREATE TABLE $TABLE_APPOINTMENTS (
                $COL_APT_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_APT_CONTACT_ID INTEGER,
                $COL_APT_CONTACT_NAME TEXT NOT NULL,
                $COL_APT_CONTACT_PHONE TEXT,
                $COL_APT_TITLE TEXT NOT NULL,
                $COL_APT_DATE_TIME TEXT NOT NULL,
                $COL_APT_DURATION INTEGER DEFAULT 30,
                $COL_APT_STATUS TEXT DEFAULT 'Confirmed',
                $COL_APT_NOTES TEXT,
                $COL_APT_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createAppointmentsSql)

        val createEventsSql = """
            CREATE TABLE $TABLE_EVENTS (
                $COL_EVT_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_EVT_TITLE TEXT NOT NULL,
                $COL_EVT_COMPANY TEXT NOT NULL,
                $COL_EVT_MEETING_TYPE TEXT NOT NULL,
                $COL_EVT_DATE_TIME TEXT NOT NULL,
                $COL_EVT_HOST_NAME TEXT,
                $COL_EVT_JOIN_URL TEXT,
                $COL_EVT_DESCRIPTION TEXT,
                $COL_EVT_BADGE TEXT DEFAULT 'LIVE',
                $COL_EVT_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createEventsSql)

        val createOffersSql = """
            CREATE TABLE $TABLE_OFFERS (
                $COL_OFR_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_OFR_TITLE TEXT NOT NULL,
                $COL_OFR_COMPANY TEXT NOT NULL,
                $COL_OFR_OFFER_CODE TEXT,
                $COL_OFR_VALID_TILL TEXT,
                $COL_OFR_BONUS_PV TEXT,
                $COL_OFR_DESCRIPTION TEXT,
                $COL_OFR_BADGE TEXT DEFAULT 'SPECIAL OFFER',
                $COL_OFR_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createOffersSql)

        val createProductsSql = """
            CREATE TABLE $TABLE_PRODUCTS (
                $COL_PROD_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_PROD_SKU TEXT NOT NULL,
                $COL_PROD_TITLE TEXT NOT NULL,
                $COL_PROD_COMPANY TEXT NOT NULL,
                $COL_PROD_CATEGORY TEXT DEFAULT 'General',
                $COL_PROD_MRP REAL DEFAULT 0,
                $COL_PROD_DP REAL DEFAULT 0,
                $COL_PROD_PV REAL DEFAULT 0,
                $COL_PROD_BV REAL DEFAULT 0,
                $COL_PROD_DESC TEXT,
                $COL_PROD_BENEFITS TEXT,
                $COL_PROD_IMG TEXT,
                $COL_PROD_UPDATED_BY TEXT DEFAULT 'VIP Leader',
                $COL_PROD_IS_VERIFIED INTEGER DEFAULT 1,
                $COL_PROD_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createProductsSql)

        val createTemplatesSql = """
            CREATE TABLE $TABLE_TEMPLATES (
                $COL_TPL_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_TPL_TITLE TEXT NOT NULL,
                $COL_TPL_COMPANY TEXT NOT NULL,
                $COL_TPL_CATEGORY TEXT DEFAULT 'General',
                $COL_TPL_HEADLINE TEXT NOT NULL,
                $COL_TPL_BODY TEXT NOT NULL,
                $COL_TPL_CTA TEXT,
                $COL_TPL_COLOR INTEGER DEFAULT 0,
                $COL_TPL_IMAGE_URL TEXT DEFAULT '',
                $COL_TPL_AUTHOR TEXT DEFAULT 'VIP Leader',
                $COL_TPL_SHARE_COUNT INTEGER DEFAULT 0,
                $COL_TPL_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createTemplatesSql)

        val createCatalogPdfsSql = """
            CREATE TABLE $TABLE_CATALOG_PDFS (
                $COL_PDF_ID INTEGER PRIMARY KEY AUTOINCREMENT,
                $COL_PDF_REMOTE_ID TEXT DEFAULT '',
                $COL_PDF_TITLE TEXT NOT NULL,
                $COL_PDF_COMPANY TEXT NOT NULL,
                $COL_PDF_CATEGORY TEXT DEFAULT 'Full Catalog',
                $COL_PDF_URL TEXT NOT NULL,
                $COL_PDF_FILE_NAME TEXT DEFAULT 'catalog.pdf',
                $COL_PDF_FILE_SIZE_KB INTEGER DEFAULT 0,
                $COL_PDF_PAGE_COUNT INTEGER DEFAULT 0,
                $COL_PDF_UPLOADED_BY TEXT DEFAULT 'Distributor',
                $COL_PDF_CREATED_AT INTEGER
            )
        """.trimIndent()
        db.execSQL(createCatalogPdfsSql)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 4) {
            db.execSQL("DROP TABLE IF EXISTS $TABLE_EVENTS")
            db.execSQL("DROP TABLE IF EXISTS $TABLE_OFFERS")
        }
        db.execSQL("CREATE TABLE IF NOT EXISTS $TABLE_PRODUCTS (prod_id INTEGER PRIMARY KEY AUTOINCREMENT, sku TEXT NOT NULL, title TEXT NOT NULL, company TEXT NOT NULL, category TEXT DEFAULT 'General', mrp REAL DEFAULT 0, dp REAL DEFAULT 0, pv REAL DEFAULT 0, bv REAL DEFAULT 0, description TEXT, benefits TEXT, image_url TEXT, updated_by TEXT DEFAULT 'VIP Leader', is_verified INTEGER DEFAULT 1, created_at INTEGER)")
        db.execSQL("CREATE TABLE IF NOT EXISTS $TABLE_TEMPLATES (tpl_id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, company TEXT NOT NULL, category TEXT DEFAULT 'General', headline TEXT NOT NULL, body_text TEXT NOT NULL, call_to_action TEXT, color_hex INTEGER DEFAULT 0, image_url TEXT DEFAULT '', author_name TEXT DEFAULT 'VIP Leader', share_count INTEGER DEFAULT 0, created_at INTEGER)")
        if (oldVersion < 6) {
            var hasImageCol = false
            db.rawQuery("PRAGMA table_info($TABLE_TEMPLATES)", null).use { c ->
                val nameIdx = c.getColumnIndex("name")
                while (c.moveToNext()) {
                    if (nameIdx >= 0 && c.getString(nameIdx) == COL_TPL_IMAGE_URL) {
                        hasImageCol = true
                    }
                }
            }
            if (!hasImageCol) {
                db.execSQL("ALTER TABLE $TABLE_TEMPLATES ADD COLUMN $COL_TPL_IMAGE_URL TEXT DEFAULT ''")
            }
            db.execSQL("CREATE TABLE IF NOT EXISTS $TABLE_CATALOG_PDFS ($COL_PDF_ID INTEGER PRIMARY KEY AUTOINCREMENT, $COL_PDF_REMOTE_ID TEXT DEFAULT '', $COL_PDF_TITLE TEXT NOT NULL, $COL_PDF_COMPANY TEXT NOT NULL, $COL_PDF_CATEGORY TEXT DEFAULT 'Full Catalog', $COL_PDF_URL TEXT NOT NULL, $COL_PDF_FILE_NAME TEXT DEFAULT 'catalog.pdf', $COL_PDF_FILE_SIZE_KB INTEGER DEFAULT 0, $COL_PDF_PAGE_COUNT INTEGER DEFAULT 0, $COL_PDF_UPLOADED_BY TEXT DEFAULT 'Distributor', $COL_PDF_CREATED_AT INTEGER)")
        }
    }

    // --- Contacts CRUD ---

    fun insertContact(contact: Contact): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_NAME, contact.name)
            put(COL_SUPPORTING_TEXT, contact.supportingText)
            put(COL_PHONE, contact.phone)
            put(COL_EMAIL, contact.email)
            put(COL_NOTES, contact.notes)
            put(COL_IS_FAVORITE, if (contact.isFavorite) 1 else 0)
            put(COL_CATEGORY, contact.category)
            put(COL_WARMTH, contact.warmth)
            put(COL_STAGE, contact.stage)
            put(COL_NEXT_FOLLOW_UP, contact.nextFollowUp)
            put(COL_CREATED_AT, contact.createdAt)
        }
        return db.insert(TABLE_CONTACTS, null, values)
    }

    fun insertBatchContacts(contacts: List<Contact>): Int {
        val db = writableDatabase
        db.beginTransaction()
        var insertedCount = 0
        try {
            for (contact in contacts) {
                val values = ContentValues().apply {
                    put(COL_NAME, contact.name)
                    put(COL_SUPPORTING_TEXT, contact.supportingText)
                    put(COL_PHONE, contact.phone)
                    put(COL_EMAIL, contact.email)
                    put(COL_NOTES, contact.notes)
                    put(COL_IS_FAVORITE, if (contact.isFavorite) 1 else 0)
                    put(COL_CATEGORY, contact.category)
                    put(COL_WARMTH, contact.warmth)
                    put(COL_STAGE, contact.stage)
                    put(COL_NEXT_FOLLOW_UP, contact.nextFollowUp)
                    put(COL_CREATED_AT, contact.createdAt)
                }
                val id = db.insert(TABLE_CONTACTS, null, values)
                if (id != -1L) insertedCount++
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
        return insertedCount
    }

    fun updateContact(contact: Contact): Int {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_NAME, contact.name)
            put(COL_SUPPORTING_TEXT, contact.supportingText)
            put(COL_PHONE, contact.phone)
            put(COL_EMAIL, contact.email)
            put(COL_NOTES, contact.notes)
            put(COL_IS_FAVORITE, if (contact.isFavorite) 1 else 0)
            put(COL_CATEGORY, contact.category)
            put(COL_WARMTH, contact.warmth)
            put(COL_STAGE, contact.stage)
            put(COL_NEXT_FOLLOW_UP, contact.nextFollowUp)
        }
        return db.update(TABLE_CONTACTS, values, "$COL_ID = ?", arrayOf(contact.id.toString()))
    }

    fun deleteContact(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_CONTACTS, "$COL_ID = ?", arrayOf(id.toString()))
    }

    fun getAllContacts(): List<Contact> {
        val db = readableDatabase
        val cursor = db.query(TABLE_CONTACTS, null, null, null, null, null, "$COL_CREATED_AT DESC")
        return cursorToContactList(cursor)
    }

    fun getFavoriteContacts(): List<Contact> {
        val db = readableDatabase
        val cursor = db.query(TABLE_CONTACTS, null, "$COL_IS_FAVORITE = 1", null, null, null, "$COL_CREATED_AT DESC")
        return cursorToContactList(cursor)
    }

    fun searchContacts(query: String): List<Contact> {
        val db = readableDatabase
        val q = "%$query%"
        val cursor = db.query(
            TABLE_CONTACTS,
            null,
            "$COL_NAME LIKE ? OR $COL_PHONE LIKE ? OR $COL_SUPPORTING_TEXT LIKE ? OR $COL_CATEGORY LIKE ?",
            arrayOf(q, q, q, q),
            null,
            null,
            "$COL_NAME ASC"
        )
        return cursorToContactList(cursor)
    }

    fun clearAllContacts() {
        val db = writableDatabase
        db.delete(TABLE_CONTACTS, null, null)
    }

    private fun cursorToContactList(cursor: Cursor): List<Contact> {
        val list = mutableListOf<Contact>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_ID)
            val nameIdx = cursor.getColumnIndexOrThrow(COL_NAME)
            val supIdx = cursor.getColumnIndexOrThrow(COL_SUPPORTING_TEXT)
            val phoneIdx = cursor.getColumnIndexOrThrow(COL_PHONE)
            val emailIdx = cursor.getColumnIndexOrThrow(COL_EMAIL)
            val notesIdx = cursor.getColumnIndexOrThrow(COL_NOTES)
            val favIdx = cursor.getColumnIndexOrThrow(COL_IS_FAVORITE)
            val catIdx = cursor.getColumnIndexOrThrow(COL_CATEGORY)
            val warmIdx = cursor.getColumnIndexOrThrow(COL_WARMTH)
            val stageIdx = cursor.getColumnIndexOrThrow(COL_STAGE)
            val nextFollIdx = cursor.getColumnIndexOrThrow(COL_NEXT_FOLLOW_UP)
            val createdIdx = cursor.getColumnIndexOrThrow(COL_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    Contact(
                        id = cursor.getLong(idIdx),
                        name = cursor.getString(nameIdx),
                        supportingText = cursor.getString(supIdx) ?: "",
                        phone = cursor.getString(phoneIdx) ?: "",
                        email = cursor.getString(emailIdx) ?: "",
                        notes = cursor.getString(notesIdx) ?: "",
                        isFavorite = cursor.getInt(favIdx) == 1,
                        category = cursor.getString(catIdx) ?: "Prospect",
                        warmth = cursor.getString(warmIdx) ?: "Warm",
                        stage = cursor.getString(stageIdx) ?: "Target",
                        nextFollowUp = cursor.getString(nextFollIdx) ?: "",
                        createdAt = cursor.getLong(createdIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Appointments / Follow-ups CRUD ---

    fun insertAppointment(apt: Appointment): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_APT_CONTACT_ID, apt.contactId)
            put(COL_APT_CONTACT_NAME, apt.contactName)
            put(COL_APT_CONTACT_PHONE, apt.contactPhone)
            put(COL_APT_TITLE, apt.title)
            put(COL_APT_DATE_TIME, apt.dateTime)
            put(COL_APT_DURATION, apt.durationMins)
            put(COL_APT_STATUS, apt.status)
            put(COL_APT_NOTES, apt.notes)
            put(COL_APT_CREATED_AT, apt.createdAt)
        }
        return db.insert(TABLE_APPOINTMENTS, null, values)
    }

    fun updateAppointment(apt: Appointment): Int {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_APT_STATUS, apt.status)
            put(COL_APT_TITLE, apt.title)
            put(COL_APT_DATE_TIME, apt.dateTime)
            put(COL_APT_NOTES, apt.notes)
        }
        return db.update(TABLE_APPOINTMENTS, values, "$COL_APT_ID = ?", arrayOf(apt.id.toString()))
    }

    fun deleteAppointment(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_APPOINTMENTS, "$COL_APT_ID = ?", arrayOf(id.toString()))
    }

    fun getAllAppointments(): List<Appointment> {
        val db = readableDatabase
        val cursor = db.query(TABLE_APPOINTMENTS, null, null, null, null, null, "$COL_APT_CREATED_AT DESC")
        val list = mutableListOf<Appointment>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_APT_ID)
            val cIdIdx = cursor.getColumnIndexOrThrow(COL_APT_CONTACT_ID)
            val nameIdx = cursor.getColumnIndexOrThrow(COL_APT_CONTACT_NAME)
            val phoneIdx = cursor.getColumnIndexOrThrow(COL_APT_CONTACT_PHONE)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_APT_TITLE)
            val dtIdx = cursor.getColumnIndexOrThrow(COL_APT_DATE_TIME)
            val durIdx = cursor.getColumnIndexOrThrow(COL_APT_DURATION)
            val statusIdx = cursor.getColumnIndexOrThrow(COL_APT_STATUS)
            val notesIdx = cursor.getColumnIndexOrThrow(COL_APT_NOTES)
            val createdIdx = cursor.getColumnIndexOrThrow(COL_APT_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    Appointment(
                        id = cursor.getLong(idIdx),
                        contactId = cursor.getLong(cIdIdx),
                        contactName = cursor.getString(nameIdx),
                        contactPhone = cursor.getString(phoneIdx) ?: "",
                        title = cursor.getString(titleIdx),
                        dateTime = cursor.getString(dtIdx),
                        durationMins = cursor.getInt(durIdx),
                        status = cursor.getString(statusIdx) ?: "Confirmed",
                        notes = cursor.getString(notesIdx) ?: "",
                        createdAt = cursor.getLong(createdIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Company Events CRUD ---

    fun insertEvent(event: EventItem): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_EVT_TITLE, event.title)
            put(COL_EVT_COMPANY, event.company)
            put(COL_EVT_MEETING_TYPE, event.meetingType.name)
            put(COL_EVT_DATE_TIME, event.dateTime)
            put(COL_EVT_HOST_NAME, event.hostName)
            put(COL_EVT_JOIN_URL, event.joinUrl)
            put(COL_EVT_DESCRIPTION, event.description)
            put(COL_EVT_BADGE, event.badge)
            put(COL_EVT_CREATED_AT, event.createdAt)
        }
        return db.insert(TABLE_EVENTS, null, values)
    }

    fun deleteEvent(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_EVENTS, "$COL_EVT_ID = ?", arrayOf(id.toString()))
    }

    fun getEvents(companyName: String? = null): List<EventItem> {
        val db = readableDatabase
        val selection = if (!companyName.isNullOrBlank()) "$COL_EVT_COMPANY = ?" else null
        val selectionArgs = if (!companyName.isNullOrBlank()) arrayOf(companyName) else null

        val cursor = db.query(TABLE_EVENTS, null, selection, selectionArgs, null, null, "$COL_EVT_CREATED_AT DESC")
        val list = mutableListOf<EventItem>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_EVT_ID)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_EVT_TITLE)
            val companyIdx = cursor.getColumnIndexOrThrow(COL_EVT_COMPANY)
            val typeIdx = cursor.getColumnIndexOrThrow(COL_EVT_MEETING_TYPE)
            val dtIdx = cursor.getColumnIndexOrThrow(COL_EVT_DATE_TIME)
            val hostIdx = cursor.getColumnIndexOrThrow(COL_EVT_HOST_NAME)
            val urlIdx = cursor.getColumnIndexOrThrow(COL_EVT_JOIN_URL)
            val descIdx = cursor.getColumnIndexOrThrow(COL_EVT_DESCRIPTION)
            val badgeIdx = cursor.getColumnIndexOrThrow(COL_EVT_BADGE)
            val createdIdx = cursor.getColumnIndexOrThrow(COL_EVT_CREATED_AT)

            while (cursor.moveToNext()) {
                val mTypeStr = cursor.getString(typeIdx)
                val mType = try { MeetingType.valueOf(mTypeStr) } catch (e: Exception) { MeetingType.ZOOM }
                list.add(
                    EventItem(
                        id = cursor.getLong(idIdx),
                        title = cursor.getString(titleIdx),
                        company = cursor.getString(companyIdx),
                        meetingType = mType,
                        dateTime = cursor.getString(dtIdx),
                        hostName = cursor.getString(hostIdx) ?: "",
                        joinUrl = cursor.getString(urlIdx) ?: "",
                        description = cursor.getString(descIdx) ?: "",
                        badge = cursor.getString(badgeIdx) ?: "LIVE",
                        createdAt = cursor.getLong(createdIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Company Offers CRUD ---

    fun insertOffer(offer: OfferItem): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_OFR_TITLE, offer.title)
            put(COL_OFR_COMPANY, offer.company)
            put(COL_OFR_OFFER_CODE, offer.offerCode)
            put(COL_OFR_VALID_TILL, offer.validTill)
            put(COL_OFR_BONUS_PV, offer.bonusOrPv)
            put(COL_OFR_DESCRIPTION, offer.description)
            put(COL_OFR_BADGE, offer.badge)
            put(COL_OFR_CREATED_AT, offer.createdAt)
        }
        return db.insert(TABLE_OFFERS, null, values)
    }

    fun deleteOffer(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_OFFERS, "$COL_OFR_ID = ?", arrayOf(id.toString()))
    }

    fun getOffers(companyName: String? = null): List<OfferItem> {
        val db = readableDatabase
        val selection = if (!companyName.isNullOrBlank()) "$COL_OFR_COMPANY = ?" else null
        val selectionArgs = if (!companyName.isNullOrBlank()) arrayOf(companyName) else null

        val cursor = db.query(TABLE_OFFERS, null, selection, selectionArgs, null, null, "$COL_OFR_CREATED_AT DESC")
        val list = mutableListOf<OfferItem>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_OFR_ID)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_OFR_TITLE)
            val companyIdx = cursor.getColumnIndexOrThrow(COL_OFR_COMPANY)
            val codeIdx = cursor.getColumnIndexOrThrow(COL_OFR_OFFER_CODE)
            val validIdx = cursor.getColumnIndexOrThrow(COL_OFR_VALID_TILL)
            val bonusIdx = cursor.getColumnIndexOrThrow(COL_OFR_BONUS_PV)
            val descIdx = cursor.getColumnIndexOrThrow(COL_OFR_DESCRIPTION)
            val badgeIdx = cursor.getColumnIndexOrThrow(COL_OFR_BADGE)
            val createdIdx = cursor.getColumnIndexOrThrow(COL_OFR_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    OfferItem(
                        id = cursor.getLong(idIdx),
                        title = cursor.getString(titleIdx),
                        company = cursor.getString(companyIdx),
                        offerCode = cursor.getString(codeIdx) ?: "",
                        validTill = cursor.getString(validIdx) ?: "",
                        bonusOrPv = cursor.getString(bonusIdx) ?: "",
                        description = cursor.getString(descIdx) ?: "",
                        badge = cursor.getString(badgeIdx) ?: "SPECIAL OFFER",
                        createdAt = cursor.getLong(createdIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Community Products CRUD ---

    fun insertProduct(product: ProductItem): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_PROD_SKU, product.sku)
            put(COL_PROD_TITLE, product.title)
            put(COL_PROD_COMPANY, product.company)
            put(COL_PROD_CATEGORY, product.category)
            put(COL_PROD_MRP, product.mrp)
            put(COL_PROD_DP, product.dp)
            put(COL_PROD_PV, product.pv)
            put(COL_PROD_BV, product.bv)
            put(COL_PROD_DESC, product.description)
            put(COL_PROD_BENEFITS, product.benefits)
            put(COL_PROD_IMG, product.imageUrl)
            put(COL_PROD_UPDATED_BY, product.updatedBy)
            put(COL_PROD_IS_VERIFIED, if (product.isVerified) 1 else 0)
            put(COL_PROD_CREATED_AT, product.createdAt)
        }
        return db.insert(TABLE_PRODUCTS, null, values)
    }

    fun updateProduct(product: ProductItem): Int {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_PROD_TITLE, product.title)
            put(COL_PROD_CATEGORY, product.category)
            put(COL_PROD_MRP, product.mrp)
            put(COL_PROD_DP, product.dp)
            put(COL_PROD_PV, product.pv)
            put(COL_PROD_BV, product.bv)
            put(COL_PROD_DESC, product.description)
            put(COL_PROD_BENEFITS, product.benefits)
            put(COL_PROD_UPDATED_BY, product.updatedBy)
        }
        return db.update(TABLE_PRODUCTS, values, "$COL_PROD_SKU = ? AND $COL_PROD_COMPANY = ?", arrayOf(product.sku, product.company))
    }

    fun deleteProduct(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_PRODUCTS, "$COL_PROD_ID = ?", arrayOf(id.toString()))
    }

    fun getProducts(companyName: String? = null): List<ProductItem> {
        val db = readableDatabase
        val selection = if (!companyName.isNullOrBlank()) "$COL_PROD_COMPANY = ?" else null
        val selectionArgs = if (!companyName.isNullOrBlank()) arrayOf(companyName) else null

        val cursor = db.query(TABLE_PRODUCTS, null, selection, selectionArgs, null, null, "$COL_PROD_TITLE ASC")
        val list = mutableListOf<ProductItem>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_PROD_ID)
            val skuIdx = cursor.getColumnIndexOrThrow(COL_PROD_SKU)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_PROD_TITLE)
            val companyIdx = cursor.getColumnIndexOrThrow(COL_PROD_COMPANY)
            val catIdx = cursor.getColumnIndexOrThrow(COL_PROD_CATEGORY)
            val mrpIdx = cursor.getColumnIndexOrThrow(COL_PROD_MRP)
            val dpIdx = cursor.getColumnIndexOrThrow(COL_PROD_DP)
            val pvIdx = cursor.getColumnIndexOrThrow(COL_PROD_PV)
            val bvIdx = cursor.getColumnIndexOrThrow(COL_PROD_BV)
            val descIdx = cursor.getColumnIndexOrThrow(COL_PROD_DESC)
            val benIdx = cursor.getColumnIndexOrThrow(COL_PROD_BENEFITS)
            val imgIdx = cursor.getColumnIndexOrThrow(COL_PROD_IMG)
            val updIdx = cursor.getColumnIndexOrThrow(COL_PROD_UPDATED_BY)
            val verIdx = cursor.getColumnIndexOrThrow(COL_PROD_IS_VERIFIED)
            val crtIdx = cursor.getColumnIndexOrThrow(COL_PROD_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    ProductItem(
                        id = cursor.getLong(idIdx),
                        sku = cursor.getString(skuIdx),
                        title = cursor.getString(titleIdx),
                        company = cursor.getString(companyIdx),
                        category = cursor.getString(catIdx) ?: "General",
                        mrp = cursor.getDouble(mrpIdx),
                        dp = cursor.getDouble(dpIdx),
                        pv = cursor.getDouble(pvIdx),
                        bv = cursor.getDouble(bvIdx),
                        description = cursor.getString(descIdx) ?: "",
                        benefits = cursor.getString(benIdx) ?: "",
                        imageUrl = cursor.getString(imgIdx) ?: "",
                        updatedBy = cursor.getString(updIdx) ?: "VIP Leader",
                        isVerified = cursor.getInt(verIdx) == 1,
                        createdAt = cursor.getLong(crtIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Templates CRUD ---

    fun insertTemplate(template: TemplateItem): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_TPL_TITLE, template.title)
            put(COL_TPL_COMPANY, template.company)
            put(COL_TPL_CATEGORY, template.category)
            put(COL_TPL_HEADLINE, template.headline)
            put(COL_TPL_BODY, template.bodyText)
            put(COL_TPL_CTA, template.callToAction)
            put(COL_TPL_COLOR, template.primaryColorHex)
            put(COL_TPL_IMAGE_URL, template.imageUrl)
            put(COL_TPL_AUTHOR, template.authorName)
            put(COL_TPL_SHARE_COUNT, template.shareCount)
            put(COL_TPL_CREATED_AT, template.createdAt)
        }
        return db.insert(TABLE_TEMPLATES, null, values)
    }

    fun getTemplates(companyName: String? = null): List<TemplateItem> {
        val db = readableDatabase
        val selection = if (!companyName.isNullOrBlank()) "$COL_TPL_COMPANY = ? OR $COL_TPL_COMPANY = 'All'" else null
        val selectionArgs = if (!companyName.isNullOrBlank()) arrayOf(companyName) else null

        val cursor = db.query(TABLE_TEMPLATES, null, selection, selectionArgs, null, null, "$COL_TPL_CREATED_AT DESC")
        val list = mutableListOf<TemplateItem>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_TPL_ID)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_TPL_TITLE)
            val compIdx = cursor.getColumnIndexOrThrow(COL_TPL_COMPANY)
            val catIdx = cursor.getColumnIndexOrThrow(COL_TPL_CATEGORY)
            val headIdx = cursor.getColumnIndexOrThrow(COL_TPL_HEADLINE)
            val bodyIdx = cursor.getColumnIndexOrThrow(COL_TPL_BODY)
            val ctaIdx = cursor.getColumnIndexOrThrow(COL_TPL_CTA)
            val colIdx = cursor.getColumnIndexOrThrow(COL_TPL_COLOR)
            val imgIdx = cursor.getColumnIndex(COL_TPL_IMAGE_URL)
            val authIdx = cursor.getColumnIndexOrThrow(COL_TPL_AUTHOR)
            val shIdx = cursor.getColumnIndexOrThrow(COL_TPL_SHARE_COUNT)
            val crtIdx = cursor.getColumnIndexOrThrow(COL_TPL_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    TemplateItem(
                        id = cursor.getLong(idIdx),
                        title = cursor.getString(titleIdx),
                        company = cursor.getString(compIdx),
                        category = cursor.getString(catIdx) ?: "General",
                        headline = cursor.getString(headIdx),
                        bodyText = cursor.getString(bodyIdx),
                        callToAction = cursor.getString(ctaIdx) ?: "Contact {{USER_NAME}}: {{USER_PHONE}}",
                        primaryColorHex = cursor.getLong(colIdx),
                        imageUrl = if (imgIdx >= 0) cursor.getString(imgIdx) ?: "" else "",
                        authorName = cursor.getString(authIdx) ?: "VIP Leader",
                        shareCount = cursor.getInt(shIdx),
                        createdAt = cursor.getLong(crtIdx)
                    )
                )
            }
        }
        return list
    }

    // --- Catalog PDFs CRUD ---

    fun insertCatalogPdf(pdf: CatalogPdfItem): Long {
        val db = writableDatabase
        val values = ContentValues().apply {
            put(COL_PDF_REMOTE_ID, pdf.remoteId)
            put(COL_PDF_TITLE, pdf.title)
            put(COL_PDF_COMPANY, pdf.company)
            put(COL_PDF_CATEGORY, pdf.category)
            put(COL_PDF_URL, pdf.pdfUrl)
            put(COL_PDF_FILE_NAME, pdf.fileName)
            put(COL_PDF_FILE_SIZE_KB, pdf.fileSizeKb)
            put(COL_PDF_PAGE_COUNT, pdf.pageCount)
            put(COL_PDF_UPLOADED_BY, pdf.uploadedBy)
            put(COL_PDF_CREATED_AT, pdf.createdAt)
        }
        return db.insert(TABLE_CATALOG_PDFS, null, values)
    }

    fun deleteCatalogPdf(id: Long): Int {
        val db = writableDatabase
        return db.delete(TABLE_CATALOG_PDFS, "$COL_PDF_ID = ?", arrayOf(id.toString()))
    }

    fun getCatalogPdfs(companyName: String? = null): List<CatalogPdfItem> {
        val db = readableDatabase
        val selection = if (!companyName.isNullOrBlank()) "$COL_PDF_COMPANY = ? OR $COL_PDF_COMPANY = 'All'" else null
        val selectionArgs = if (!companyName.isNullOrBlank()) arrayOf(companyName) else null

        val cursor = db.query(TABLE_CATALOG_PDFS, null, selection, selectionArgs, null, null, "$COL_PDF_CREATED_AT DESC")
        val list = mutableListOf<CatalogPdfItem>()
        cursor.use {
            val idIdx = cursor.getColumnIndexOrThrow(COL_PDF_ID)
            val remoteIdx = cursor.getColumnIndexOrThrow(COL_PDF_REMOTE_ID)
            val titleIdx = cursor.getColumnIndexOrThrow(COL_PDF_TITLE)
            val compIdx = cursor.getColumnIndexOrThrow(COL_PDF_COMPANY)
            val catIdx = cursor.getColumnIndexOrThrow(COL_PDF_CATEGORY)
            val urlIdx = cursor.getColumnIndexOrThrow(COL_PDF_URL)
            val fileIdx = cursor.getColumnIndexOrThrow(COL_PDF_FILE_NAME)
            val sizeIdx = cursor.getColumnIndexOrThrow(COL_PDF_FILE_SIZE_KB)
            val pagesIdx = cursor.getColumnIndexOrThrow(COL_PDF_PAGE_COUNT)
            val upIdx = cursor.getColumnIndexOrThrow(COL_PDF_UPLOADED_BY)
            val crtIdx = cursor.getColumnIndexOrThrow(COL_PDF_CREATED_AT)

            while (cursor.moveToNext()) {
                list.add(
                    CatalogPdfItem(
                        id = cursor.getLong(idIdx),
                        remoteId = cursor.getString(remoteIdx) ?: "",
                        title = cursor.getString(titleIdx),
                        company = cursor.getString(compIdx),
                        category = cursor.getString(catIdx) ?: "Full Catalog",
                        pdfUrl = cursor.getString(urlIdx),
                        fileName = cursor.getString(fileIdx) ?: "catalog.pdf",
                        fileSizeKb = cursor.getLong(sizeIdx),
                        pageCount = cursor.getInt(pagesIdx),
                        uploadedBy = cursor.getString(upIdx) ?: "Distributor",
                        createdAt = cursor.getLong(crtIdx)
                    )
                )
            }
        }
        return list
    }
}
