package com.example.m3expressive.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.m3expressive.data.AppStrings
import com.example.m3expressive.data.Contact
import com.example.m3expressive.data.LocalAppLanguage
import com.example.m3expressive.data.tr
import com.example.m3expressive.theme.PillShape
import com.example.m3expressive.ui.ContactViewModel
import com.example.m3expressive.ui.components.ExpressiveListItem
import com.example.m3expressive.ui.components.PipelinePieChart
import com.example.m3expressive.ui.components.StackedPosition

@Composable
fun PipelineScreen(
    viewModel: ContactViewModel,
    onContactClick: (Contact) -> Unit,
    modifier: Modifier = Modifier
) {
    val appLang = LocalAppLanguage.current
    val contacts by viewModel.contacts.collectAsState()
    var selectedStage by remember { mutableStateOf<String?>(null) }

    val filteredContacts = if (selectedStage == null) {
        contacts
    } else {
        contacts.filter { it.stage.equals(selectedStage, ignoreCase = true) }
    }

    LazyColumn(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.surface),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // Pipeline Pie Chart
        item {
            PipelinePieChart(
                contacts = contacts,
                selectedStage = selectedStage,
                onSelectStage = { selectedStage = it }
            )
        }

        // Quick Stage Selector
        item {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                listOf("All", "Target", "Share", "Follow-Up", "Convert", "Repurchase").forEach { st ->
                    val isSelected = (st == "All" && selectedStage == null) || (selectedStage == st)
                    FilterChip(
                        selected = isSelected,
                        onClick = {
                            selectedStage = if (st == "All") null else st
                        },
                        label = {
                            Text(
                                text = AppStrings.localizeStage(appLang, st),
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        },
                        shape = PillShape,
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = MaterialTheme.colorScheme.secondaryContainer,
                            selectedLabelColor = MaterialTheme.colorScheme.onSecondaryContainer
                        )
                    )
                }
            }
        }

        // Header for contacts list
        item {
            val stageDisplay = selectedStage?.let { AppStrings.localizeStage(appLang, it) } ?: tr("all_stages")
            Text(
                text = tr("leads_in_stage", filteredContacts.size, stageDisplay),
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface,
                modifier = Modifier.padding(horizontal = 4.dp)
            )
        }

        if (filteredContacts.isEmpty()) {
            item {
                val stageDisplay = selectedStage?.let { AppStrings.localizeStage(appLang, it) } ?: tr("all_stages")
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(24.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = if (contacts.isEmpty()) tr("import_to_start_pipeline")
                        else tr("no_leads_in_stage", stageDisplay),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        } else {
            itemsIndexed(
                items = filteredContacts,
                key = { _, contact -> contact.id }
            ) { index, contact ->
                val position = when {
                    filteredContacts.size == 1 -> StackedPosition.SINGLE
                    index == 0 -> StackedPosition.TOP
                    index == filteredContacts.size - 1 -> StackedPosition.BOTTOM
                    else -> StackedPosition.MIDDLE
                }

                val localizedStage = AppStrings.localizeStage(appLang, contact.stage)
                ExpressiveListItem(
                    headline = contact.name,
                    supportingText = "$localizedStage • ${contact.phone}",
                    position = position,
                    onClick = { onContactClick(contact) }
                )
            }
        }
    }
}
