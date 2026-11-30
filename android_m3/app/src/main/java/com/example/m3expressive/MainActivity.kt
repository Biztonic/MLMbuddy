package com.example.m3expressive

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.MenuBook
import androidx.compose.material.icons.rounded.Badge
import androidx.compose.material.icons.rounded.Business
import androidx.compose.material.icons.rounded.Campaign
import androidx.compose.material.icons.rounded.ContactPhone
import androidx.compose.material.icons.rounded.Event
import androidx.compose.material.icons.rounded.Groups
import androidx.compose.material.icons.rounded.Inventory2
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.PieChart
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalDrawerSheet
import androidx.compose.material3.ModalNavigationDrawer
import androidx.compose.material3.NavigationDrawerItem
import androidx.compose.material3.NavigationDrawerItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.rememberDrawerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.m3expressive.data.AppStrings
import com.example.m3expressive.data.LocalAppLanguage
import com.example.m3expressive.data.tr
import com.example.m3expressive.theme.DialogShape
import com.example.m3expressive.theme.M3ExpressiveTheme
import com.example.m3expressive.theme.PillShape
import com.example.m3expressive.ui.ContactViewModel
import com.example.m3expressive.ui.ScreenDestination
import com.example.m3expressive.ui.components.ExpressiveNavigationBar
import com.example.m3expressive.ui.components.ExpressiveTopAppBar
import com.example.m3expressive.ui.screens.AddEditContactSheet
import com.example.m3expressive.ui.screens.CompanySelectDialog
import com.example.m3expressive.ui.screens.ContactDetailScreen
import com.example.m3expressive.ui.screens.EventsOffersScreen
import com.example.m3expressive.ui.screens.HomeScreen
import com.example.m3expressive.ui.screens.NetworkHubScreen
import com.example.m3expressive.ui.screens.ObjectionVaultScreen
import com.example.m3expressive.ui.screens.PhoneContactImportSheet
import com.example.m3expressive.ui.screens.PipelineScreen
import com.example.m3expressive.ui.screens.ProductsScreen
import com.example.m3expressive.ui.screens.ProfileEditDialog
import com.example.m3expressive.ui.screens.SettingsScreen
import com.example.m3expressive.ui.screens.TemplateStudioScreen
import com.example.m3expressive.ui.screens.VipUpgradeDialog
import kotlinx.coroutines.launch

private val GoldPrimary = Color(0xFFD48806)
private val GoldContainer = Color(0xFFFFF1D6)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        setContent {
            M3ExpressiveTheme {
                MainAppScreen()
            }
        }
    }
}

@Composable
fun MainAppScreen(
    viewModel: ContactViewModel = viewModel()
) {
    val context = LocalContext.current
    val currentScreen by viewModel.currentScreen.collectAsState()
    val currentCompany by viewModel.currentCompany.collectAsState()
    val userProfile by viewModel.userProfile.collectAsState()
    val showCompanySelectDialog by viewModel.showCompanySelectDialog.collectAsState()
    val showVipDialog by viewModel.showVipDialog.collectAsState()
    val showProfileDialog by viewModel.showProfileDialog.collectAsState()
    val selectedContact by viewModel.selectedContact.collectAsState()
    val showAddEditSheet by viewModel.showAddEditSheet.collectAsState()
    val showPhoneImportSheet by viewModel.showPhoneImportSheet.collectAsState()
    val contactToEdit by viewModel.contactToEdit.collectAsState()
    val snackbarMessage by viewModel.snackbarMessage.collectAsState()
    val appLanguage by viewModel.appLanguage.collectAsState()

    val snackbarHostState = remember { SnackbarHostState() }
    val drawerState = rememberDrawerState(initialValue = androidx.compose.material3.DrawerValue.Closed)
    val scope = rememberCoroutineScope()

    // Handle snackbar notifications
    LaunchedEffect(snackbarMessage) {
        snackbarMessage?.let { msg ->
            snackbarHostState.showSnackbar(
                message = msg,
                duration = SnackbarDuration.Short
            )
            viewModel.clearSnackbar()
        }
    }

    // Intercept back navigation when on secondary tab
    BackHandler(enabled = selectedContact == null && currentScreen != ScreenDestination.HOME) {
        viewModel.selectScreen(ScreenDestination.HOME)
    }

    CompositionLocalProvider(LocalAppLanguage provides appLanguage) {
        ModalNavigationDrawer(
            drawerState = drawerState,
            gesturesEnabled = selectedContact == null,
            drawerContent = {
                ModalDrawerSheet(
                    drawerShape = DialogShape, // 28dp M3 Expressive outer corners
                    drawerContainerColor = MaterialTheme.colorScheme.surfaceContainerLow,
                    modifier = Modifier.padding(end = 48.dp)
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .verticalScroll(rememberScrollState())
                    ) {
                        val statusBarInset = WindowInsets.statusBars.asPaddingValues().calculateTopPadding()
                        Spacer(modifier = Modifier.height(statusBarInset + 16.dp))

                        // Profile Header Card in Drawer
                        Column(modifier = Modifier.padding(horizontal = 24.dp, vertical = 8.dp)) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = tr("app_title"),
                                        style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.Bold),
                                        color = MaterialTheme.colorScheme.onSurface,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                    Spacer(modifier = Modifier.height(2.dp))
                                    Text(
                                        text = currentCompany?.name ?: tr("platform_subtitle"),
                                        style = MaterialTheme.typography.bodyMedium,
                                        color = MaterialTheme.colorScheme.primary,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                }

                                Spacer(modifier = Modifier.width(8.dp))

                                // VIP Badge
                                Surface(
                                    onClick = {
                                        scope.launch { drawerState.close() }
                                        viewModel.openVipDialog()
                                    },
                                    shape = PillShape,
                                    color = if (userProfile.isVip) GoldContainer else MaterialTheme.colorScheme.surfaceContainerHigh
                                ) {
                                    Row(
                                        verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                                    ) {
                                        Icon(
                                            imageVector = Icons.Rounded.WorkspacePremium,
                                            contentDescription = null,
                                            tint = if (userProfile.isVip) GoldPrimary else MaterialTheme.colorScheme.onSurfaceVariant,
                                            modifier = Modifier.size(16.dp)
                                        )
                                        Spacer(modifier = Modifier.width(4.dp))
                                        Text(
                                            text = if (userProfile.isVip) tr("vip_badge") else tr("free_badge"),
                                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                            color = if (userProfile.isVip) GoldPrimary else MaterialTheme.colorScheme.onSurfaceVariant,
                                            maxLines = 1
                                        )
                                    }
                                }
                            }

                            Spacer(modifier = Modifier.height(8.dp))

                            // Distributor identity row
                            Surface(
                                onClick = {
                                    scope.launch { drawerState.close() }
                                    viewModel.openProfileDialog()
                                },
                                shape = PillShape,
                                color = MaterialTheme.colorScheme.surfaceContainer
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
                                ) {
                                    Icon(
                                        imageVector = Icons.Rounded.Person,
                                        contentDescription = null,
                                        tint = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.size(16.dp)
                                    )
                                    Spacer(modifier = Modifier.width(6.dp))
                                    Text(
                                        text = "${userProfile.name} • ${userProfile.rank}",
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurface,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                }
                            }
                        }

                        Spacer(modifier = Modifier.height(12.dp))
                        HorizontalDivider(
                            color = MaterialTheme.colorScheme.outlineVariant,
                            modifier = Modifier.padding(horizontal = 24.dp)
                        )
                        Spacer(modifier = Modifier.height(12.dp))

                        val navItems = listOf(
                            Triple(ScreenDestination.HOME, Icons.Rounded.Groups, tr("drawer_crm")),
                            Triple(ScreenDestination.PRODUCTS, Icons.Rounded.Inventory2, tr("drawer_catalog")),
                            Triple(ScreenDestination.STUDIO, Icons.Rounded.Campaign, tr("drawer_posters")),
                            Triple(ScreenDestination.VAULT, Icons.AutoMirrored.Rounded.MenuBook, tr("drawer_vault")),
                            Triple(ScreenDestination.EVENTS, Icons.Rounded.Event, tr("drawer_events")),
                            Triple(ScreenDestination.PIPELINE, Icons.Rounded.PieChart, tr("drawer_pipeline")),
                            Triple(ScreenDestination.SETTINGS, Icons.Rounded.Settings, tr("drawer_settings"))
                        )

                        navItems.forEach { (dest, icon, label) ->
                            val selected = currentScreen == dest
                            NavigationDrawerItem(
                                icon = { Icon(imageVector = icon, contentDescription = label) },
                                label = { Text(label, style = MaterialTheme.typography.labelLarge, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                                selected = selected,
                                onClick = {
                                    viewModel.selectScreen(dest)
                                    scope.launch { drawerState.close() }
                                },
                                shape = PillShape,
                                colors = NavigationDrawerItemDefaults.colors(
                                    selectedContainerColor = MaterialTheme.colorScheme.secondaryContainer,
                                    selectedTextColor = MaterialTheme.colorScheme.onSecondaryContainer,
                                    selectedIconColor = MaterialTheme.colorScheme.onSecondaryContainer,
                                    unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant,
                                    unselectedIconColor = MaterialTheme.colorScheme.onSurfaceVariant
                                ),
                                modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(12.dp))
                        HorizontalDivider(
                            color = MaterialTheme.colorScheme.outlineVariant,
                            modifier = Modifier.padding(horizontal = 24.dp)
                        )
                        Spacer(modifier = Modifier.height(12.dp))

                        // VIP Leader Upgrade Item
                        NavigationDrawerItem(
                            icon = { Icon(imageVector = Icons.Rounded.WorkspacePremium, contentDescription = null, tint = GoldPrimary) },
                            label = { Text(if (userProfile.isVip) tr("vip_leader_active") else tr("vip_leader_upgrade"), style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold), maxLines = 1, overflow = TextOverflow.Ellipsis) },
                            selected = false,
                            onClick = {
                                scope.launch { drawerState.close() }
                                viewModel.openVipDialog()
                            },
                            shape = PillShape,
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                        )

                        // Edit Profile Item
                        NavigationDrawerItem(
                            icon = { Icon(imageVector = Icons.Rounded.Badge, contentDescription = null) },
                            label = { Text(tr("edit_profile"), style = MaterialTheme.typography.labelLarge, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                            selected = false,
                            onClick = {
                                scope.launch { drawerState.close() }
                                viewModel.openProfileDialog()
                            },
                            shape = PillShape,
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                        )

                        // Switch Company Drawer Item
                        NavigationDrawerItem(
                            icon = { Icon(imageVector = Icons.Rounded.Business, contentDescription = null) },
                            label = { Text(tr("change_company"), style = MaterialTheme.typography.labelLarge, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                            selected = false,
                            onClick = {
                                scope.launch { drawerState.close() }
                                viewModel.openCompanySelect()
                            },
                            shape = PillShape,
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                        )

                        // Quick Action Drawer Items
                        NavigationDrawerItem(
                            icon = { Icon(imageVector = Icons.Rounded.ContactPhone, contentDescription = null) },
                            label = { Text(tr("import_phone"), style = MaterialTheme.typography.labelLarge, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                            selected = false,
                            onClick = {
                                scope.launch { drawerState.close() }
                                viewModel.openPhoneImportSheet()
                            },
                            shape = PillShape,
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                        )

                        NavigationDrawerItem(
                            icon = { Icon(imageVector = Icons.Rounded.Share, contentDescription = null) },
                            label = { Text(tr("export_csv"), style = MaterialTheme.typography.labelLarge, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                            selected = false,
                            onClick = {
                                scope.launch {
                                    drawerState.close()
                                    val csv = viewModel.exportCsvData()
                                    val sendIntent = Intent().apply {
                                        action = Intent.ACTION_SEND
                                        putExtra(Intent.EXTRA_TEXT, csv)
                                        putExtra(Intent.EXTRA_SUBJECT, "MLM_Buddy_Pure_List.csv")
                                        type = "text/csv"
                                    }
                                    context.startActivity(Intent.createChooser(sendIntent, AppStrings.get(appLanguage, "export_csv_btn")))
                                }
                            },
                            shape = PillShape,
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                        )

                        Spacer(modifier = Modifier.height(24.dp))
                    }
                }
            }
        ) {
            Scaffold(
                topBar = {
                    if (selectedContact == null && (currentScreen == ScreenDestination.PIPELINE || currentScreen == ScreenDestination.SETTINGS)) {
                        val screenTitle = when (currentScreen) {
                            ScreenDestination.PIPELINE -> tr("pipeline_title")
                            ScreenDestination.SETTINGS -> tr("settings_title")
                            else -> ""
                        }

                        ExpressiveTopAppBar(
                            title = screenTitle,
                            companyName = currentCompany?.name,
                            onMenuClick = {
                                scope.launch {
                                    if (drawerState.isClosed) drawerState.open() else drawerState.close()
                                }
                            },
                            onCompanyClick = {
                                viewModel.openCompanySelect()
                            },
                            onImportPhoneClick = {
                                viewModel.openPhoneImportSheet()
                            },
                            onSocialHubClick = {
                                viewModel.selectScreen(ScreenDestination.SETTINGS)
                            },
                            onExportClick = {
                                scope.launch {
                                    val csv = viewModel.exportCsvData()
                                    val sendIntent = Intent().apply {
                                        action = Intent.ACTION_SEND
                                        putExtra(Intent.EXTRA_TEXT, csv)
                                        putExtra(Intent.EXTRA_SUBJECT, "MLM_Buddy_Pure_List.csv")
                                        type = "text/csv"
                                    }
                                    context.startActivity(Intent.createChooser(sendIntent, AppStrings.get(appLanguage, "export_csv_btn")))
                                }
                            },
                            onClearContacts = {
                                viewModel.clearAllContacts()
                            }
                        )
                    }
                },
            bottomBar = {
                if (selectedContact == null && currentScreen != ScreenDestination.SETTINGS) {
                    ExpressiveNavigationBar(
                        currentDestination = currentScreen,
                        onNavigate = { viewModel.selectScreen(it) }
                    )
                }
            },
            snackbarHost = {
                SnackbarHost(hostState = snackbarHostState)
            },
            containerColor = MaterialTheme.colorScheme.surface
        ) { innerPadding ->
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding)
            ) {
                if (selectedContact != null) {
                    ContactDetailScreen(
                        contact = selectedContact!!,
                        viewModel = viewModel,
                        onBack = { viewModel.selectContact(null) }
                    )
                } else {
                    AnimatedContent(
                        targetState = currentScreen,
                        transitionSpec = {
                            if (targetState.ordinal > initialState.ordinal) {
                                (slideInHorizontally(
                                    animationSpec = spring(
                                        dampingRatio = Spring.DampingRatioMediumBouncy,
                                        stiffness = Spring.StiffnessMediumLow
                                    )
                                ) { width -> width / 4 } + fadeIn()).togetherWith(
                                    slideOutHorizontally(
                                        animationSpec = spring(
                                            dampingRatio = Spring.DampingRatioNoBouncy,
                                            stiffness = Spring.StiffnessMediumLow
                                        )
                                    ) { width -> -width / 4 } + fadeOut()
                                )
                            } else {
                                (slideInHorizontally(
                                    animationSpec = spring(
                                        dampingRatio = Spring.DampingRatioMediumBouncy,
                                        stiffness = Spring.StiffnessMediumLow
                                    )
                                ) { width -> -width / 4 } + fadeIn()).togetherWith(
                                    slideOutHorizontally(
                                        animationSpec = spring(
                                            dampingRatio = Spring.DampingRatioNoBouncy,
                                            stiffness = Spring.StiffnessMediumLow
                                        )
                                    ) { width -> width / 4 } + fadeOut()
                                )
                            }
                        },
                        label = "ScreenTransition"
                    ) { screen ->
                        when (screen) {
                            ScreenDestination.HOME -> HomeScreen(
                                viewModel = viewModel,
                                onContactClick = { viewModel.selectContact(it) },
                                onMenuClick = { scope.launch { drawerState.open() } }
                            )
                            ScreenDestination.PRODUCTS -> ProductsScreen(
                                viewModel = viewModel,
                                onMenuClick = { scope.launch { drawerState.open() } }
                            )
                            ScreenDestination.STUDIO -> TemplateStudioScreen(
                                viewModel = viewModel,
                                onMenuClick = { scope.launch { drawerState.open() } }
                            )
                            ScreenDestination.VAULT, ScreenDestination.NETWORK -> ObjectionVaultScreen(
                                viewModel = viewModel,
                                onMenuClick = { scope.launch { drawerState.open() } }
                            )
                            ScreenDestination.EVENTS -> EventsOffersScreen(
                                viewModel = viewModel,
                                onMenuClick = { scope.launch { drawerState.open() } }
                            )
                            ScreenDestination.PIPELINE -> PipelineScreen(
                                viewModel = viewModel,
                                onContactClick = { viewModel.selectContact(it) }
                            )
                            ScreenDestination.SETTINGS -> SettingsScreen(
                                viewModel = viewModel
                            )
                        }
                    }
                }

                // Add / Edit Contact Modal Bottom Sheet
                if (showAddEditSheet) {
                    AddEditContactSheet(
                        contactToEdit = contactToEdit,
                        onDismiss = { viewModel.dismissAddEditSheet() },
                        onSave = { name, supportingText, phone, email, notes, isFavorite, category, warmth, stage, nextFollowUp ->
                            viewModel.saveContact(
                                name = name,
                                supportingText = supportingText,
                                phone = phone,
                                email = email,
                                notes = notes,
                                isFavorite = isFavorite,
                                category = category,
                                warmth = warmth,
                                stage = stage,
                                nextFollowUp = nextFollowUp
                            )
                        }
                    )
                }

                // Phone Contact Import Modal Bottom Sheet
                if (showPhoneImportSheet) {
                    PhoneContactImportSheet(
                        viewModel = viewModel,
                        onDismiss = { viewModel.dismissPhoneImportSheet() }
                    )
                }

                // Company Selection Dialog (Startup / Switcher)
                if (showCompanySelectDialog) {
                    CompanySelectDialog(
                        currentSelected = currentCompany,
                        onCompanySelected = { viewModel.selectCompany(it) },
                        onDismiss = { viewModel.dismissCompanySelect() }
                    )
                }

                // VIP Upgrade Dialog
                if (showVipDialog) {
                    VipUpgradeDialog(
                        userProfile = userProfile,
                        onToggleVip = { viewModel.toggleVipStatus() },
                        onDismiss = { viewModel.dismissVipDialog() }
                    )
                }

                // Profile Edit Dialog
                if (showProfileDialog) {
                    ProfileEditDialog(
                        userProfile = userProfile,
                        onSaveProfile = { name, phone, rank ->
                            viewModel.updateProfile(name, phone, rank)
                        },
                        onDismiss = { viewModel.dismissProfileDialog() }
                    )
                }
            }
        }
        }
    }
}
