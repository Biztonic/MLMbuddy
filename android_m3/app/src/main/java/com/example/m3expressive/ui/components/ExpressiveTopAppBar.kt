package com.example.m3expressive.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Chat
import androidx.compose.material.icons.rounded.ArrowDropDown
import androidx.compose.material.icons.rounded.Business
import androidx.compose.material.icons.rounded.ContactPhone
import androidx.compose.material.icons.rounded.DeleteSweep
import androidx.compose.material.icons.rounded.Menu
import androidx.compose.material.icons.rounded.MoreVert
import androidx.compose.material.icons.rounded.Share
import androidx.compose.ui.text.style.TextOverflow
import com.example.m3expressive.data.tr
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import com.example.m3expressive.theme.DialogShape
import com.example.m3expressive.theme.PillShape

/**
 * M3 Expressive Top App Bar
 * - 64dp tall on surface
 * - Extended behind the status bar (padded by system statusBars inset)
 * - Title in titleLarge with Company Pill Badge
 * - 48dp icon buttons on each side (menu on left, more_vert on right)
 */
@Composable
fun ExpressiveTopAppBar(
    title: String = "Title",
    companyName: String? = null,
    onMenuClick: () -> Unit,
    onCompanyClick: (() -> Unit)? = null,
    onImportPhoneClick: (() -> Unit)? = null,
    onSocialHubClick: (() -> Unit)? = null,
    onExportClick: (() -> Unit)? = null,
    onClearContacts: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    var menuExpanded by remember { mutableStateOf(false) }
    val statusBarInset = WindowInsets.statusBars.asPaddingValues().calculateTopPadding()

    Box(
        modifier = modifier
            .fillMaxWidth()
            .background(MaterialTheme.colorScheme.surface)
            .padding(top = statusBarInset)
            .height(64.dp)
            .padding(horizontal = 4.dp),
        contentAlignment = Alignment.CenterStart
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // 48dp Menu Icon Button on the left
            IconButton(
                onClick = onMenuClick,
                modifier = Modifier.size(48.dp)
            ) {
                Icon(
                    imageVector = Icons.Rounded.Menu,
                    contentDescription = "Menu",
                    tint = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.size(24.dp)
                )
            }

            Spacer(modifier = Modifier.size(8.dp))

            // Title and Company badge
            Column(
                modifier = Modifier.weight(1f)
            ) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                if (!companyName.isNullOrBlank() && onCompanyClick != null) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier
                            .clip(PillShape)
                            .clickable { onCompanyClick() }
                            .padding(vertical = 1.dp)
                    ) {
                        Text(
                            text = companyName,
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.primary,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.weight(1f, fill = false)
                        )
                        Icon(
                            imageVector = Icons.Rounded.ArrowDropDown,
                            contentDescription = tr("change_company"),
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(16.dp)
                        )
                    }
                }
            }

            // Optional Quick Import button (48dp)
            if (onImportPhoneClick != null) {
                IconButton(
                    onClick = onImportPhoneClick,
                    modifier = Modifier.size(48.dp)
                ) {
                    Icon(
                        imageVector = Icons.Rounded.ContactPhone,
                        contentDescription = tr("import_phone_btn"),
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(24.dp)
                    )
                }
            }

            // 48dp More_vert Icon Button on the right
            Box {
                IconButton(
                    onClick = { menuExpanded = true },
                    modifier = Modifier.size(48.dp)
                ) {
                    Icon(
                        imageVector = Icons.Rounded.MoreVert,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.size(24.dp)
                    )
                }

                DropdownMenu(
                    expanded = menuExpanded,
                    onDismissRequest = { menuExpanded = false },
                    shape = DialogShape
                ) {
                    if (onCompanyClick != null) {
                        DropdownMenuItem(
                            text = { Text(tr("change_company_short", companyName ?: tr("none_selected"))) },
                            leadingIcon = {
                                Icon(Icons.Rounded.Business, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                            },
                            onClick = {
                                menuExpanded = false
                                onCompanyClick()
                            }
                        )
                    }

                    if (onImportPhoneClick != null) {
                        DropdownMenuItem(
                            text = { Text(tr("import_phone_btn")) },
                            leadingIcon = {
                                Icon(Icons.Rounded.ContactPhone, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                            },
                            onClick = {
                                menuExpanded = false
                                onImportPhoneClick()
                            }
                        )
                    }

                    if (onSocialHubClick != null) {
                        DropdownMenuItem(
                            text = { Text(tr("drawer_settings")) },
                            leadingIcon = {
                                Icon(Icons.AutoMirrored.Rounded.Chat, contentDescription = null, tint = MaterialTheme.colorScheme.secondary)
                            },
                            onClick = {
                                menuExpanded = false
                                onSocialHubClick()
                            }
                        )
                    }

                    if (onExportClick != null) {
                        DropdownMenuItem(
                            text = { Text(tr("export_csv_full")) },
                            leadingIcon = {
                                Icon(Icons.Rounded.Share, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                            },
                            onClick = {
                                menuExpanded = false
                                onExportClick()
                            }
                        )
                    }

                    if (onClearContacts != null) {
                        DropdownMenuItem(
                            text = { Text(tr("clear_list")) },
                            leadingIcon = {
                                Icon(Icons.Rounded.DeleteSweep, contentDescription = null, tint = MaterialTheme.colorScheme.error)
                            },
                            onClick = {
                                menuExpanded = false
                                onClearContacts()
                            }
                        )
                    }
                }
            }
        }
    }
}
