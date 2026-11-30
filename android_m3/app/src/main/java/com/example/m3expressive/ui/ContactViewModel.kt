package com.example.m3expressive.ui

import android.app.Application
import android.content.Context
import android.net.Uri
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.m3expressive.data.AppLanguage
import com.example.m3expressive.data.AppStrings
import com.example.m3expressive.data.Appointment
import com.example.m3expressive.data.CatalogPdfItem
import com.example.m3expressive.data.CompanyDirectory
import com.example.m3expressive.data.Contact
import com.example.m3expressive.data.ContactRepository
import com.example.m3expressive.data.DirectSellingCompany
import com.example.m3expressive.data.EventItem
import com.example.m3expressive.data.FirebaseSyncService
import com.example.m3expressive.data.MeetingType
import com.example.m3expressive.data.OfferItem
import com.example.m3expressive.data.ProductItem
import com.example.m3expressive.data.TemplateItem
import com.example.m3expressive.data.UserProfile
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

enum class ScreenDestination(val label: String) {
    HOME("CRM"),
    PRODUCTS("Catalog"),
    STUDIO("Posters"),
    VAULT("Vault"),
    EVENTS("Events"),
    PIPELINE("Pipeline"),
    SETTINGS("Settings"),
    NETWORK("Network")
}

enum class ConnectedFilter(val label: String) {
    ALL("All"),
    FAVORITE("Favorite"),
    BUTTON_ONE("Target"),
    BUTTON_TWO("Follow-Up")
}

class ContactViewModel(application: Application) : AndroidViewModel(application) {
    private val repository = ContactRepository(application)

    val contacts: StateFlow<List<Contact>> = repository.contacts
    val favorites: StateFlow<List<Contact>> = repository.favorites
    val appointments: StateFlow<List<Appointment>> = repository.appointments
    val events: StateFlow<List<EventItem>> = repository.events
    val offers: StateFlow<List<OfferItem>> = repository.offers
    val products: StateFlow<List<ProductItem>> = repository.products
    val templates: StateFlow<List<TemplateItem>> = repository.templates
    val catalogPdfs: StateFlow<List<CatalogPdfItem>> = repository.catalogPdfs
    val consistencyBasket: StateFlow<List<ProductItem>> = repository.consistencyBasket
    val userProfile: StateFlow<UserProfile> = repository.userProfile
    val currentCompany: StateFlow<DirectSellingCompany?> = repository.currentCompany

    private val _currentScreen = MutableStateFlow(ScreenDestination.HOME)
    val currentScreen: StateFlow<ScreenDestination> = _currentScreen.asStateFlow()

    private val _appLanguage = MutableStateFlow(repository.userPrefManager.getAppLanguage())
    val appLanguage: StateFlow<AppLanguage> = _appLanguage.asStateFlow()

    private val _isUploadingMedia = MutableStateFlow(false)
    val isUploadingMedia: StateFlow<Boolean> = _isUploadingMedia.asStateFlow()

    private val _selectedFilter = MutableStateFlow<ConnectedFilter?>(null)
    val selectedFilter: StateFlow<ConnectedFilter?> = _selectedFilter.asStateFlow()

    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery.asStateFlow()

    private val _searchResults = MutableStateFlow<List<Contact>>(emptyList())
    val searchResults: StateFlow<List<Contact>> = _searchResults.asStateFlow()

    private val _selectedContact = MutableStateFlow<Contact?>(null)
    val selectedContact: StateFlow<Contact?> = _selectedContact.asStateFlow()

    private val _showAddEditSheet = MutableStateFlow(false)
    val showAddEditSheet: StateFlow<Boolean> = _showAddEditSheet.asStateFlow()

    private val _showPhoneImportSheet = MutableStateFlow(false)
    val showPhoneImportSheet: StateFlow<Boolean> = _showPhoneImportSheet.asStateFlow()

    private val _showCompanySelectDialog = MutableStateFlow(false)
    val showCompanySelectDialog: StateFlow<Boolean> = _showCompanySelectDialog.asStateFlow()

    private val _showVipDialog = MutableStateFlow(false)
    val showVipDialog: StateFlow<Boolean> = _showVipDialog.asStateFlow()

    private val _showProfileDialog = MutableStateFlow(false)
    val showProfileDialog: StateFlow<Boolean> = _showProfileDialog.asStateFlow()

    private val _contactToEdit = MutableStateFlow<Contact?>(null)
    val contactToEdit: StateFlow<Contact?> = _contactToEdit.asStateFlow()

    private val _snackbarMessage = MutableStateFlow<String?>(null)
    val snackbarMessage: StateFlow<String?> = _snackbarMessage.asStateFlow()

    init {
        viewModelScope.launch {
            repository.refresh()
            repository.syncFromCloud()
            if (repository.currentCompany.value == null) {
                _showCompanySelectDialog.value = true
            }
        }
    }

    fun selectCompany(company: DirectSellingCompany) {
        viewModelScope.launch {
            repository.setCompany(company)
            _showCompanySelectDialog.value = false
            _snackbarMessage.value = "${AppStrings.get(_appLanguage.value, "direct_selling_company")}: ${company.name}"
            repository.syncFromCloud()
        }
    }

    fun openCompanySelect() {
        _showCompanySelectDialog.value = true
    }

    fun dismissCompanySelect() {
        _showCompanySelectDialog.value = false
    }

    fun openVipDialog() {
        _showVipDialog.value = true
    }

    fun dismissVipDialog() {
        _showVipDialog.value = false
    }

    fun toggleVipStatus() {
        val newStatus = repository.toggleVipStatus()
        _showVipDialog.value = false
        val lang = _appLanguage.value
        _snackbarMessage.value = AppStrings.get(lang, if (newStatus) "vip_leader_active" else "free_plan_label")
    }

    fun openProfileDialog() {
        _showProfileDialog.value = true
    }

    fun dismissProfileDialog() {
        _showProfileDialog.value = false
    }

    fun updateProfile(name: String, phone: String, rank: String) {
        repository.updateUserProfile(name, phone, rank)
        _showProfileDialog.value = false
        _snackbarMessage.value = "${AppStrings.get(_appLanguage.value, "distributor_profile")}: $name"
    }

    fun selectScreen(destination: ScreenDestination) {
        _currentScreen.value = destination
    }

    fun setLanguage(language: AppLanguage) {
        repository.userPrefManager.saveAppLanguage(language)
        _appLanguage.value = language
        _snackbarMessage.value = "${AppStrings.get(language, "app_language_title")}: ${language.nativeName}"
    }

    fun setFilter(filter: ConnectedFilter) {
        _selectedFilter.value = if (_selectedFilter.value == filter) null else filter
    }

    fun onSearchQueryChanged(query: String) {
        _searchQuery.value = query
        viewModelScope.launch {
            _searchResults.value = repository.search(query)
        }
    }

    fun selectContact(contact: Contact?) {
        _selectedContact.value = contact
    }

    fun openAddContact() {
        _contactToEdit.value = null
        _showAddEditSheet.value = true
    }

    fun openEditContact(contact: Contact) {
        _contactToEdit.value = contact
        _showAddEditSheet.value = true
    }

    fun dismissAddEditSheet() {
        _showAddEditSheet.value = false
        _contactToEdit.value = null
    }

    fun openPhoneImportSheet() {
        _showPhoneImportSheet.value = true
    }

    fun dismissPhoneImportSheet() {
        _showPhoneImportSheet.value = false
    }

    fun importContacts(toImport: List<Contact>) {
        viewModelScope.launch {
            val count = repository.importContacts(toImport)
            _showPhoneImportSheet.value = false
            _snackbarMessage.value = AppStrings.format(_appLanguage.value, "import_n_contacts", count)
        }
    }

    fun saveContact(
        name: String,
        supportingText: String,
        phone: String,
        email: String,
        notes: String,
        isFavorite: Boolean,
        category: String,
        warmth: String = "Warm",
        stage: String = "Target",
        nextFollowUp: String = ""
    ): Boolean {
        val lang = _appLanguage.value
        if (name.isBlank()) {
            _snackbarMessage.value = AppStrings.get(lang, "name_required")
            return false
        }

        viewModelScope.launch {
            val toEdit = _contactToEdit.value
            if (toEdit != null) {
                val updated = toEdit.copy(
                    name = name.trim(),
                    supportingText = supportingText.trim(),
                    phone = phone.trim(),
                    email = email.trim(),
                    notes = notes.trim(),
                    isFavorite = isFavorite,
                    category = category,
                    warmth = warmth,
                    stage = stage,
                    nextFollowUp = nextFollowUp
                )
                repository.updateContact(updated)
                _selectedContact.value = updated
                _snackbarMessage.value = AppStrings.get(lang, "save_changes")
            } else {
                val newContact = Contact(
                    name = name.trim(),
                    supportingText = supportingText.trim(),
                    phone = phone.trim(),
                    email = email.trim(),
                    notes = notes.trim(),
                    isFavorite = isFavorite,
                    category = category,
                    warmth = warmth,
                    stage = stage,
                    nextFollowUp = nextFollowUp
                )
                repository.addContact(newContact)
                _snackbarMessage.value = AppStrings.get(lang, "create_contact")
            }
            dismissAddEditSheet()
        }
        return true
    }

    fun toggleFavorite(contact: Contact) {
        viewModelScope.launch {
            repository.toggleFavorite(contact.id)
            val updated = contact.copy(isFavorite = !contact.isFavorite)
            if (_selectedContact.value?.id == contact.id) {
                _selectedContact.value = updated
            }
            _snackbarMessage.value = "${updated.name} • ${AppStrings.get(_appLanguage.value, "mark_favorite")}"
        }
    }

    fun updateStage(contact: Contact, newStage: String) {
        viewModelScope.launch {
            repository.updateStage(contact.id, newStage)
            val updated = contact.copy(stage = newStage)
            if (_selectedContact.value?.id == contact.id) {
                _selectedContact.value = updated
            }
            val lang = _appLanguage.value
            _snackbarMessage.value = "${AppStrings.get(lang, "pipeline_stage")}: ${AppStrings.localizeStage(lang, newStage)}"
        }
    }

    fun updateFollowUp(contact: Contact, followUp: String) {
        viewModelScope.launch {
            repository.updateFollowUp(contact.id, followUp)
            val updated = contact.copy(nextFollowUp = followUp)
            if (_selectedContact.value?.id == contact.id) {
                _selectedContact.value = updated
            }
            _snackbarMessage.value = "${AppStrings.get(_appLanguage.value, "next_followup")}: $followUp"
        }
    }

    fun deleteContact(contact: Contact) {
        viewModelScope.launch {
            repository.deleteContact(contact.id)
            if (_selectedContact.value?.id == contact.id) {
                _selectedContact.value = null
            }
            _snackbarMessage.value = "${AppStrings.get(_appLanguage.value, "delete_btn")}: ${contact.name}"
        }
    }

    // --- Follow-up Reminders (Appointments) ---

    fun bookAppointment(apt: Appointment) {
        viewModelScope.launch {
            repository.addAppointment(apt)
            _snackbarMessage.value = "Follow-up reminder set for ${apt.contactName}"
        }
    }

    fun updateAppointmentStatus(aptId: Long, status: String) {
        viewModelScope.launch {
            repository.updateAppointmentStatus(aptId, status)
            _snackbarMessage.value = "Reminder marked as $status"
        }
    }

    fun deleteAppointment(aptId: Long) {
        viewModelScope.launch {
            repository.deleteAppointment(aptId)
            _snackbarMessage.value = "Reminder deleted"
        }
    }

    // --- Company Events ---

    fun createEvent(
        title: String,
        meetingType: MeetingType,
        dateTime: String,
        hostName: String,
        joinUrl: String,
        description: String
    ): Boolean {
        if (title.isBlank()) {
            _snackbarMessage.value = "Event title is required"
            return false
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"
        val badge = if (meetingType == MeetingType.ZOOM) "ZOOM MEETING" else "WHATSAPP EVENT"

        viewModelScope.launch {
            repository.addEvent(
                EventItem(
                    title = title.trim(),
                    company = companyName,
                    meetingType = meetingType,
                    dateTime = dateTime.trim(),
                    hostName = hostName.trim(),
                    joinUrl = joinUrl.trim(),
                    description = description.trim(),
                    badge = badge
                )
            )
            _snackbarMessage.value = "New event published to $companyName network"
        }
        return true
    }

    fun addEvent(event: EventItem) {
        createEvent(event.title, event.meetingType, event.dateTime, event.hostName, event.joinUrl, event.description)
    }

    fun deleteEvent(eventId: Long) {
        viewModelScope.launch {
            repository.deleteEvent(eventId)
            _snackbarMessage.value = "Event deleted"
        }
    }

    fun addOffer(offer: OfferItem) {
        createOffer(offer.title, offer.offerCode, offer.validTill, offer.bonusOrPv, offer.description)
    }

    fun addTemplate(template: TemplateItem) {
        viewModelScope.launch {
            repository.addTemplate(template)
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "publish_poster_btn")
        }
    }

    fun addProduct(product: ProductItem) {
        viewModelScope.launch {
            repository.addProduct(product)
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "save_product_btn")
        }
    }

    fun updateProduct(product: ProductItem) {
        viewModelScope.launch {
            repository.updateProduct(product)
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "save_product_btn")
        }
    }

    // --- Company Offers ---

    fun createOffer(
        title: String,
        offerCode: String,
        validTill: String,
        bonusOrPv: String,
        description: String
    ): Boolean {
        val lang = _appLanguage.value
        if (title.isBlank()) {
            _snackbarMessage.value = AppStrings.get(lang, "offer_title_label")
            return false
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"

        viewModelScope.launch {
            repository.addOffer(
                OfferItem(
                    title = title.trim(),
                    company = companyName,
                    offerCode = offerCode.trim().uppercase(),
                    validTill = validTill.trim(),
                    bonusOrPv = bonusOrPv.trim(),
                    description = description.trim(),
                    badge = if (bonusOrPv.isNotBlank()) "BONUS SCHEME" else "SPECIAL OFFER"
                )
            )
            _snackbarMessage.value = AppStrings.get(lang, "publish_offer_btn")
        }
        return true
    }

    fun deleteOffer(offerId: Long) {
        viewModelScope.launch {
            repository.deleteOffer(offerId)
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "delete_btn")
        }
    }

    // --- Community Products (Paid Authority) ---

    fun saveProduct(
        sku: String,
        title: String,
        category: String,
        mrp: Double,
        dp: Double,
        pv: Double,
        bv: Double,
        description: String,
        benefits: String,
        isEditing: Boolean = false
    ): Boolean {
        val lang = _appLanguage.value
        if (!userProfile.value.isVip) {
            _showVipDialog.value = true
            _snackbarMessage.value = AppStrings.get(lang, "upgrade_vip_title")
            return false
        }
        if (sku.isBlank() || title.isBlank()) {
            _snackbarMessage.value = "${AppStrings.get(lang, "sku_label")} • ${AppStrings.get(lang, "product_title_label")}"
            return false
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"
        val editorName = "${userProfile.value.name} (${userProfile.value.rank})"

        viewModelScope.launch {
            val product = ProductItem(
                sku = sku.trim().uppercase(),
                title = title.trim(),
                company = companyName,
                category = category.trim(),
                mrp = mrp,
                dp = dp,
                pv = pv,
                bv = bv,
                description = description.trim(),
                benefits = benefits.trim(),
                updatedBy = editorName
            )
            if (isEditing) {
                repository.updateProduct(product)
            } else {
                repository.addProduct(product)
            }
            _snackbarMessage.value = AppStrings.get(lang, "save_product_btn")
        }
        return true
    }

    fun deleteProduct(productId: Long) {
        if (!userProfile.value.isVip) {
            _showVipDialog.value = true
            return
        }
        viewModelScope.launch {
            repository.deleteProduct(productId)
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "delete_btn")
        }
    }

    fun addToBasket(product: ProductItem) {
        repository.addToBasket(product)
        _snackbarMessage.value = "${product.title} • ${AppStrings.get(_appLanguage.value, "consistency_title")}"
    }

    fun removeFromBasket(product: ProductItem) {
        repository.removeFromBasket(product)
    }

    fun clearBasket() {
        repository.clearBasket()
    }

    // --- Social Templates (Open to all users) ---

    fun publishTemplate(
        title: String,
        category: String,
        headline: String,
        bodyText: String,
        callToAction: String,
        imageUrl: String = ""
    ): Boolean {
        if (title.isBlank() || (headline.isBlank() && imageUrl.isBlank())) {
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "template_title_label")
            return false
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"
        val author = "${userProfile.value.name.ifBlank { "Distributor" }} (${userProfile.value.rank.ifBlank { "Leader" }})"

        viewModelScope.launch {
            repository.addTemplate(
                TemplateItem(
                    title = title.trim(),
                    company = companyName,
                    category = category.trim(),
                    headline = headline.trim(),
                    bodyText = bodyText.trim(),
                    callToAction = callToAction.trim(),
                    imageUrl = imageUrl.trim(),
                    authorName = author
                )
            )
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "publish_poster_btn")
        }
        return true
    }

    fun publishImageTemplate(
        context: Context,
        title: String,
        category: String,
        headline: String,
        bodyText: String,
        pickedImageUri: Uri?,
        externalImageUrl: String,
        onComplete: (TemplateItem?) -> Unit = {}
    ) {
        if (title.isBlank()) {
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "template_title_label")
            onComplete(null)
            return
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"
        val author = "${userProfile.value.name.ifBlank { "Distributor" }} (${userProfile.value.rank.ifBlank { "Leader" }})"

        viewModelScope.launch {
            _isUploadingMedia.value = true
            try {
                val resolvedImageUrl = if (pickedImageUri != null) {
                    withContext(Dispatchers.IO) {
                        FirebaseSyncService.uploadPosterImage(context, pickedImageUri, companyName)
                    } ?: ""
                } else {
                    externalImageUrl.trim()
                }

                if (pickedImageUri != null && resolvedImageUrl.isBlank()) {
                    _snackbarMessage.value = AppStrings.get(_appLanguage.value, "pdf_error")
                    onComplete(null)
                    return@launch
                }

                val item = TemplateItem(
                    id = System.currentTimeMillis(),
                    title = title.trim(),
                    company = companyName,
                    category = category.trim(),
                    headline = headline.trim().ifBlank { title.trim() },
                    bodyText = bodyText.trim(),
                    imageUrl = resolvedImageUrl,
                    authorName = author,
                    shareCount = 1
                )
                val insertedId = repository.addTemplate(item)
                val saved = item.copy(id = if (insertedId > 0) insertedId else item.id)
                _snackbarMessage.value = AppStrings.get(_appLanguage.value, "publish_poster_btn")
                onComplete(saved)
            } finally {
                _isUploadingMedia.value = false
            }
        }
    }

    // --- PDF Catalogue Brochures (Open to all users) ---

    fun publishCatalogPdf(
        context: Context,
        title: String,
        category: String,
        pickedUri: Uri?,
        externalUrl: String,
        fileName: String,
        fileSizeKb: Long,
        pageCount: Int,
        onComplete: (Boolean) -> Unit = {}
    ) {
        val lang = _appLanguage.value
        if (title.isBlank()) {
            _snackbarMessage.value = AppStrings.get(lang, "pdf_title_label")
            onComplete(false)
            return
        }
        val companyName = currentCompany.value?.name ?: "Direct Selling"
        val uploader = "${userProfile.value.name.ifBlank { "Distributor" }} (${userProfile.value.rank.ifBlank { "Member" }})"

        viewModelScope.launch {
            _isUploadingMedia.value = true
            try {
                var finalUrl = externalUrl.trim()
                var finalSizeKb = fileSizeKb
                if (pickedUri != null) {
                    val uploaded = withContext(Dispatchers.IO) {
                        FirebaseSyncService.uploadCatalogPdf(context, pickedUri, companyName, fileName)
                    }
                    if (uploaded == null) {
                        _snackbarMessage.value = AppStrings.get(lang, "pdf_error")
                        onComplete(false)
                        return@launch
                    }
                    finalUrl = uploaded.first
                    finalSizeKb = uploaded.second
                }

                if (finalUrl.isBlank()) {
                    _snackbarMessage.value = AppStrings.get(lang, "or_paste_pdf_url")
                    onComplete(false)
                    return@launch
                }

                val pdfItem = CatalogPdfItem(
                    title = title.trim(),
                    company = companyName,
                    category = category.trim().ifBlank { "Full Catalog" },
                    pdfUrl = finalUrl,
                    fileName = fileName.ifBlank { "catalog.pdf" },
                    fileSizeKb = finalSizeKb,
                    pageCount = pageCount,
                    uploadedBy = uploader
                )
                repository.addCatalogPdf(pdfItem)
                _snackbarMessage.value = "${pdfItem.title} • ${AppStrings.get(lang, "publish_pdf_btn")}"
                onComplete(true)
            } finally {
                _isUploadingMedia.value = false
            }
        }
    }

    fun deleteCatalogPdf(pdfId: Long) {
        viewModelScope.launch {
            repository.deleteCatalogPdf(pdfId)
        }
    }

    suspend fun exportCsvData(): String {
        return repository.exportToCsv()
    }

    fun clearAllContacts() {
        viewModelScope.launch {
            repository.clearAll()
            _selectedContact.value = null
            _snackbarMessage.value = AppStrings.get(_appLanguage.value, "clear_btn")
        }
    }

    fun clearSnackbar() {
        _snackbarMessage.value = null
    }
}
