package com.example.m3expressive.data

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.withContext

class ContactRepository(context: Context) {
    private val dbHelper = ContactDbHelper(context.applicationContext)
    val prefManager = CompanyPreferenceManager(context.applicationContext)
    val userPrefManager = UserPreferenceManager(context.applicationContext)

    private val _contacts = MutableStateFlow<List<Contact>>(emptyList())
    val contacts: StateFlow<List<Contact>> = _contacts.asStateFlow()

    private val _favorites = MutableStateFlow<List<Contact>>(emptyList())
    val favorites: StateFlow<List<Contact>> = _favorites.asStateFlow()

    private val _appointments = MutableStateFlow<List<Appointment>>(emptyList())
    val appointments: StateFlow<List<Appointment>> = _appointments.asStateFlow()

    private val _events = MutableStateFlow<List<EventItem>>(emptyList())
    val events: StateFlow<List<EventItem>> = _events.asStateFlow()

    private val _offers = MutableStateFlow<List<OfferItem>>(emptyList())
    val offers: StateFlow<List<OfferItem>> = _offers.asStateFlow()

    private val _products = MutableStateFlow<List<ProductItem>>(emptyList())
    val products: StateFlow<List<ProductItem>> = _products.asStateFlow()

    private val _templates = MutableStateFlow<List<TemplateItem>>(emptyList())
    val templates: StateFlow<List<TemplateItem>> = _templates.asStateFlow()

    private val _catalogPdfs = MutableStateFlow<List<CatalogPdfItem>>(emptyList())
    val catalogPdfs: StateFlow<List<CatalogPdfItem>> = _catalogPdfs.asStateFlow()

    private val _consistencyBasket = MutableStateFlow<List<ProductItem>>(emptyList())
    val consistencyBasket: StateFlow<List<ProductItem>> = _consistencyBasket.asStateFlow()

    private val _userProfile = MutableStateFlow(userPrefManager.getUserProfile())
    val userProfile: StateFlow<UserProfile> = _userProfile.asStateFlow()

    private val _currentCompany = MutableStateFlow<DirectSellingCompany?>(prefManager.getSelectedCompany())
    val currentCompany: StateFlow<DirectSellingCompany?> = _currentCompany.asStateFlow()

    suspend fun refresh() = withContext(Dispatchers.IO) {
        val all = dbHelper.getAllContacts()
        val favs = dbHelper.getFavoriteContacts()
        val apts = dbHelper.getAllAppointments()
        val companyName = _currentCompany.value?.name ?: ""
        val evts = dbHelper.getEvents(if (companyName.isNotBlank()) companyName else null)
        val ofrs = dbHelper.getOffers(if (companyName.isNotBlank()) companyName else null)
        val prods = dbHelper.getProducts(if (companyName.isNotBlank()) companyName else null)
        val tpls = dbHelper.getTemplates(if (companyName.isNotBlank()) companyName else null)
        val pdfs = dbHelper.getCatalogPdfs(if (companyName.isNotBlank()) companyName else null)

        _contacts.value = all
        _favorites.value = favs
        _appointments.value = apts
        _events.value = evts
        _offers.value = ofrs
        _products.value = prods
        _templates.value = tpls
        _catalogPdfs.value = pdfs
        _userProfile.value = userPrefManager.getUserProfile()
    }

    suspend fun setCompany(company: DirectSellingCompany) = withContext(Dispatchers.IO) {
        prefManager.setSelectedCompany(company)
        _currentCompany.value = company
        val existingEvts = dbHelper.getEvents(company.name)
        if (existingEvts.isEmpty()) {
            seedCompanyData(company)
        }
        refresh()
    }

    private fun seedCompanyData(company: DirectSellingCompany) {
        // Seed default events
        dbHelper.insertEvent(
            EventItem(
                title = "${company.name} Weekly Business Plan (BOP)",
                company = company.name,
                meetingType = MeetingType.ZOOM,
                dateTime = "Tue & Thu • 8:00 PM IST",
                hostName = "Diamond Leadership Council",
                joinUrl = "https://zoom.us/j/8899221133",
                description = "Bring prospects to understand the compensation plan and rank advancement roadmap.",
                badge = "ZOOM WEBINAR"
            )
        )
        dbHelper.insertEvent(
            EventItem(
                title = "Product Masterclass & WhatsApp Health Talk",
                company = company.name,
                meetingType = MeetingType.WHATSAPP,
                dateTime = "Saturday • 11:30 AM IST",
                hostName = "Senior Wellness Director",
                joinUrl = "https://chat.whatsapp.com/invite/MLMProductVIP",
                description = "Live interactive WhatsApp session on ${company.popularProducts} with customer testimonials.",
                badge = "WHATSAPP EVENT"
            )
        )

        // Seed default offers
        dbHelper.insertOffer(
            OfferItem(
                title = "100 PV Consistency Scheme Bonus",
                company = company.name,
                offerCode = "CONSIST100",
                validTill = "Valid till 14th of this month",
                bonusOrPv = "₹1,200 Product Voucher Free",
                description = "Complete minimum 100 PV order before the 14th to qualify for 4-month consistency reward.",
                badge = "MONTHLY SCHEME"
            )
        )

        // Seed default products
        val sampleProducts = listOf(
            ProductItem(
                sku = "PRD-01",
                title = "${company.name} Daily Wellness & Energy",
                company = company.name,
                category = "Health Nutrition",
                mrp = 550.0,
                dp = 450.0,
                pv = 15.0,
                bv = 270.0,
                description = "Triple-concentrated natural botanical formulation for immunity, stamina, and cellular protection.",
                benefits = "Boosts energy • Zero artificial chemicals • High absorption rate"
            ),
            ProductItem(
                sku = "PRD-02",
                title = "${company.name} Pure Herbal Care Complex",
                company = company.name,
                category = "Personal Care",
                mrp = 320.0,
                dp = 260.0,
                pv = 8.5,
                bv = 153.0,
                description = "Clinically tested gentle personal care formulation enriched with organic plant extracts.",
                benefits = "Deep nourishment • Dermatologically certified • Long-lasting freshness"
            ),
            ProductItem(
                sku = "PRD-03",
                title = "${company.name} High-Yield Bio Booster",
                company = company.name,
                category = "Agriculture & Home",
                mrp = 750.0,
                dp = 600.0,
                pv = 22.0,
                bv = 396.0,
                description = "High-potency organic activator designed to maximize efficiency and yield.",
                benefits = "Cost-effective • High volume points • Fast re-order product"
            )
        )
        for (p in sampleProducts) {
            dbHelper.insertProduct(p)
        }

        // Seed default social poster templates
        val sampleTemplates = listOf(
            TemplateItem(
                title = "Morning Mindset & Financial Freedom",
                company = company.name,
                category = "Morning Motivation",
                headline = "🌟 Build Your Own Dreams or Someone Will Hire You to Build Theirs!",
                bodyText = "Direct selling gives you the power to earn residual income on your own schedule with zero startup risk.",
                callToAction = "👉 Learn how to start part-time with {{COMPANY_NAME}}:\nConnect with {{USER_NAME}} ({{USER_RANK}})\nWhatsApp: {{USER_PHONE}}",
                primaryColorHex = 0xFF2E6A45,
                shareCount = 384
            ),
            TemplateItem(
                title = "Special Consistency 100 PV Announcement",
                company = company.name,
                category = "Product Offer",
                headline = "🔥 Limited-Period Monthly Consistency Voucher!",
                bodyText = "Place your orders this week and receive exclusive gift vouchers plus direct wellness counseling.",
                callToAction = "📦 Place your direct order today:\nContact {{USER_NAME}}\nPhone / WhatsApp: {{USER_PHONE}}",
                primaryColorHex = 0xFF1B5E20,
                shareCount = 512
            ),
            TemplateItem(
                title = "Weekly Live Zoom Opportunity Meeting",
                company = company.name,
                category = "BOP Webinar",
                headline = "🎯 Live 45-Min Discovery Session: Work From Anywhere",
                bodyText = "Discover the business plan, product testimonials, and leadership roadmap with top national achievers.",
                callToAction = "🎟️ Request Free Zoom Pass:\nMessage {{USER_NAME}} on WhatsApp: {{USER_PHONE}}",
                primaryColorHex = 0xFF0D47A1,
                shareCount = 275
            )
        )
        for (t in sampleTemplates) {
            dbHelper.insertTemplate(t)
        }
    }

    // --- Contacts CRUD ---

    suspend fun addContact(contact: Contact): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertContact(contact)
        refresh()
        id
    }

    suspend fun importContacts(contactList: List<Contact>): Int = withContext(Dispatchers.IO) {
        val count = dbHelper.insertBatchContacts(contactList)
        refresh()
        count
    }

    suspend fun updateContact(contact: Contact): Boolean = withContext(Dispatchers.IO) {
        val count = dbHelper.updateContact(contact)
        refresh()
        count > 0
    }

    suspend fun deleteContact(id: Long): Boolean = withContext(Dispatchers.IO) {
        val count = dbHelper.deleteContact(id)
        refresh()
        count > 0
    }

    suspend fun toggleFavorite(id: Long) = withContext(Dispatchers.IO) {
        val current = _contacts.value.find { it.id == id }
        if (current != null) {
            dbHelper.updateContact(current.copy(isFavorite = !current.isFavorite))
            refresh()
        }
    }

    suspend fun updateStage(id: Long, newStage: String) = withContext(Dispatchers.IO) {
        val current = _contacts.value.find { it.id == id }
        if (current != null) {
            dbHelper.updateContact(current.copy(stage = newStage))
            refresh()
        }
    }

    suspend fun updateFollowUp(id: Long, followUpDate: String) = withContext(Dispatchers.IO) {
        val current = _contacts.value.find { it.id == id }
        if (current != null) {
            dbHelper.updateContact(current.copy(nextFollowUp = followUpDate))
            refresh()
        }
    }

    suspend fun search(query: String): List<Contact> = withContext(Dispatchers.IO) {
        if (query.isBlank()) {
            _contacts.value
        } else {
            dbHelper.searchContacts(query.trim())
        }
    }

    suspend fun clearAll() = withContext(Dispatchers.IO) {
        dbHelper.clearAllContacts()
        refresh()
    }

    // --- Appointments ---

    suspend fun addAppointment(apt: Appointment): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertAppointment(apt)
        refresh()
        id
    }

    suspend fun updateAppointmentStatus(aptId: Long, newStatus: String) = withContext(Dispatchers.IO) {
        val current = _appointments.value.find { it.id == aptId }
        if (current != null) {
            dbHelper.updateAppointment(current.copy(status = newStatus))
            refresh()
        }
    }

    suspend fun deleteAppointment(aptId: Long) = withContext(Dispatchers.IO) {
        dbHelper.deleteAppointment(aptId)
        refresh()
    }

    // --- Events ---

    suspend fun addEvent(event: EventItem): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertEvent(event)
        refresh()
        try {
            FirebaseSyncService.publishEventToFirebase(event)
        } catch (e: Exception) {
            // Keep local
        }
        id
    }

    suspend fun deleteEvent(id: Long) = withContext(Dispatchers.IO) {
        dbHelper.deleteEvent(id)
        refresh()
    }

    // --- Offers ---

    suspend fun addOffer(offer: OfferItem): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertOffer(offer)
        refresh()
        try {
            FirebaseSyncService.publishOfferToFirebase(offer)
        } catch (e: Exception) {
            // Keep local
        }
        id
    }

    suspend fun deleteOffer(id: Long) = withContext(Dispatchers.IO) {
        dbHelper.deleteOffer(id)
        refresh()
    }

    // --- Community Products (Paid Authority) ---

    suspend fun addProduct(product: ProductItem): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertProduct(product)
        refresh()
        try {
            FirebaseSyncService.publishProductToFirebase(product)
        } catch (e: Exception) {
            // Keep local
        }
        id
    }

    suspend fun updateProduct(product: ProductItem): Boolean = withContext(Dispatchers.IO) {
        val count = dbHelper.updateProduct(product)
        refresh()
        try {
            FirebaseSyncService.publishProductToFirebase(product)
        } catch (e: Exception) {
            // Keep local
        }
        count > 0
    }

    suspend fun deleteProduct(id: Long): Boolean = withContext(Dispatchers.IO) {
        val count = dbHelper.deleteProduct(id)
        refresh()
        count > 0
    }

    // --- Templates (Social Posters) ---

    suspend fun addTemplate(template: TemplateItem): Long = withContext(Dispatchers.IO) {
        val id = dbHelper.insertTemplate(template)
        refresh()
        try {
            FirebaseSyncService.publishTemplateToFirebase(template)
        } catch (e: Exception) {
            // Keep local
        }
        id
    }

    // --- Catalog PDFs ---

    suspend fun addCatalogPdf(pdf: CatalogPdfItem): Long = withContext(Dispatchers.IO) {
        var toStore = pdf
        try {
            val remoteId = FirebaseSyncService.publishCatalogPdfToFirebase(pdf)
            if (!remoteId.isNullOrBlank()) {
                toStore = pdf.copy(remoteId = remoteId)
            }
        } catch (_: Exception) {
            // Keep local even if offline
        }
        val id = dbHelper.insertCatalogPdf(toStore)
        refresh()
        id
    }

    suspend fun deleteCatalogPdf(id: Long) = withContext(Dispatchers.IO) {
        dbHelper.deleteCatalogPdf(id)
        refresh()
    }

    // --- 100 PV Consistency Basket ---

    fun addToBasket(product: ProductItem) {
        val current = _consistencyBasket.value.toMutableList()
        current.add(product)
        _consistencyBasket.value = current
    }

    fun removeFromBasket(product: ProductItem) {
        val current = _consistencyBasket.value.toMutableList()
        current.remove(product)
        _consistencyBasket.value = current
    }

    fun clearBasket() {
        _consistencyBasket.value = emptyList()
    }

    // --- User Profile & VIP Status ---

    fun toggleVipStatus(): Boolean {
        val newStatus = userPrefManager.toggleVipStatus()
        _userProfile.value = userPrefManager.getUserProfile()
        return newStatus
    }

    fun updateUserProfile(name: String, phone: String, rank: String) {
        val current = userPrefManager.getUserProfile()
        val updated = current.copy(name = name.trim(), phone = phone.trim(), rank = rank.trim())
        userPrefManager.saveUserProfile(updated)
        _userProfile.value = updated
    }

    suspend fun syncFromCloud() = withContext(Dispatchers.IO) {
        val company = _currentCompany.value ?: return@withContext
        try {
            // Sync Events
            val remoteEvents = FirebaseSyncService.fetchEventsFromFirebase(company.name)
            val localEvents = dbHelper.getEvents(company.name)
            val localTitles = localEvents.map { it.title.trim().lowercase() }.toSet()
            for (evt in remoteEvents) {
                if (!localTitles.contains(evt.title.trim().lowercase())) {
                    dbHelper.insertEvent(evt)
                }
            }

            // Sync Offers
            val remoteOffers = FirebaseSyncService.fetchOffersFromFirebase(company.name)
            val localOffers = dbHelper.getOffers(company.name)
            val localOfferCodes = localOffers.map { it.offerCode.trim().lowercase() }.toSet()
            for (ofr in remoteOffers) {
                if (ofr.offerCode.isNotBlank() && !localOfferCodes.contains(ofr.offerCode.trim().lowercase())) {
                    dbHelper.insertOffer(ofr)
                }
            }

            // Sync Products
            val remoteProducts = FirebaseSyncService.fetchProductsFromFirebase(company.name)
            val localProducts = dbHelper.getProducts(company.name)
            val localSkus = localProducts.map { it.sku.trim().lowercase() }.toSet()
            for (p in remoteProducts) {
                if (!localSkus.contains(p.sku.trim().lowercase())) {
                    dbHelper.insertProduct(p)
                }
            }

            // Sync Templates
            val remoteTemplates = FirebaseSyncService.fetchTemplatesFromFirebase(company.name)
            val localTemplates = dbHelper.getTemplates(company.name)
            val localTemplateKeys = localTemplates.map { "${it.title.trim().lowercase()}|${it.imageUrl.take(40)}" }.toSet()
            for (t in remoteTemplates) {
                val key = "${t.title.trim().lowercase()}|${t.imageUrl.take(40)}"
                if (!localTemplateKeys.contains(key)) {
                    dbHelper.insertTemplate(t)
                }
            }

            // Sync Catalog PDFs
            val remotePdfs = FirebaseSyncService.fetchCatalogPdfsFromFirebase(company.name)
            val localPdfs = dbHelper.getCatalogPdfs(company.name)
            val localPdfKeys = localPdfs.map { it.pdfUrl.trim().lowercase() }.toSet()
            for (pdf in remotePdfs) {
                if (!localPdfKeys.contains(pdf.pdfUrl.trim().lowercase())) {
                    dbHelper.insertCatalogPdf(pdf)
                }
            }

            refresh()
        } catch (e: Exception) {
            // Gracefully ignore network errors
        }
    }

    suspend fun exportToCsv(): String = withContext(Dispatchers.IO) {
        val list = _contacts.value
        val sb = StringBuilder()
        sb.append("ID,Name,Headline,Phone,Email,Category,Warmth,Stage,NextFollowUp,Notes\n")
        for (c in list) {
            sb.append("${c.id},")
            sb.append("\"${c.name.replace("\"", "\"\"")}\",")
            sb.append("\"${c.supportingText.replace("\"", "\"\"")}\",")
            sb.append("\"${c.phone}\",")
            sb.append("\"${c.email}\",")
            sb.append("\"${c.category}\",")
            sb.append("\"${c.warmth}\",")
            sb.append("\"${c.stage}\",")
            sb.append("\"${c.nextFollowUp}\",")
            sb.append("\"${c.notes.replace("\"", "\"\"")}\"\n")
        }
        sb.toString()
    }
}
