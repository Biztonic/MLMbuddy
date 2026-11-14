import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/screens/contact_detail_screen.dart';
import 'package:mlmbuddy/presentation/screens/contact_picker_dialog.dart';
import 'package:mlmbuddy/presentation/widgets/contact_card.dart';

class PureListScreen extends StatelessWidget {
  final VoidCallback? onStartOutreach;

  const PureListScreen({super.key, this.onStartOutreach});

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();
    final contacts = contactProvider.filteredContacts;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Search & Quick Stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search by name, phone, or notes...',
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: contactProvider.searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, size: 18),
                                    onPressed: () => contactProvider.setSearchQuery(''),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          onChanged: (val) => contactProvider.setSearchQuery(val),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        tooltip: 'Import Phone Contacts',
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => ContactPickerDialog(
                              onImport: (raw, warmth, focus) {
                                contactProvider.importContacts(
                                  raw,
                                  defaultWarmth: warmth,
                                  defaultFocus: focus,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Imported ${raw.length} contacts to Pure List')),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Warmth Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All (${contactProvider.contacts.length})',
                          isSelected: contactProvider.warmthFilter == null,
                          onSelected: () => contactProvider.setWarmthFilter(null),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: '🔥 Hot (${contactProvider.hotCount})',
                          isSelected: contactProvider.warmthFilter == WarmthLevel.hot,
                          onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.hot),
                          activeColor: AppColors.hotLeadContainer,
                          activeTextColor: AppColors.onHotLead,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: '☀️ Warm (${contactProvider.warmCount})',
                          isSelected: contactProvider.warmthFilter == WarmthLevel.warm,
                          onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.warm),
                          activeColor: AppColors.warmLeadContainer,
                          activeTextColor: AppColors.onWarmLead,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: '❄️ Cold (${contactProvider.coldCount})',
                          isSelected: contactProvider.warmthFilter == WarmthLevel.cold,
                          onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.cold),
                          activeColor: AppColors.coldLeadContainer,
                          activeTextColor: AppColors.onColdLead,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main List
            Expanded(
              child: contacts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.contact_phone_outlined, size: 56, color: AppColors.slate400),
                          const SizedBox(height: AppSpacing.md),
                          const Text('No contacts found', style: AppTypography.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            'Tap the top right button to import phone contacts',
                            style: TextStyle(color: AppColors.slate500, fontSize: 13),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Import Contacts Now'),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => ContactPickerDialog(
                                  onImport: (raw, warmth, focus) {
                                    contactProvider.importContacts(raw, defaultWarmth: warmth, defaultFocus: focus);
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return ContactCard(
                          contact: contact,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ContactDetailScreen(
                                  contact: contact,
                                  onUpdate: (updated) => contactProvider.updateContact(updated),
                                  onWhatsAppLaunch: () async {
                                    final text = 'Hi ${contact.name.split(' ').first}! Hope you are having a wonderful day.';
                                    await WhatsAppHelper.launchWhatsApp(phone: contact.phone, message: text);
                                  },
                                ),
                              ),
                            );
                          },
                          onWhatsAppTap: () async {
                            final text = 'Hi ${contact.name.split(' ').first}! Hope you are having a wonderful day.';
                            await WhatsAppHelper.launchWhatsApp(phone: contact.phone, message: text);
                          },
                          onPhoneTap: () async {
                            final uri = Uri.parse('tel:${contact.phone.replaceAll(' ', '')}');
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.contact_phone_rounded),
        label: const Text('Import Contacts'),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => ContactPickerDialog(
              onImport: (raw, warmth, focus) {
                contactProvider.importContacts(
                  raw,
                  defaultWarmth: warmth,
                  defaultFocus: focus,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Imported ${raw.length} contacts to Pure List')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final Color? activeColor;
  final Color? activeTextColor;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.activeColor,
    this.activeTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: AppTypography.label.copyWith(
          color: isSelected
              ? (activeTextColor ?? AppColors.primary)
              : AppColors.textSecondaryLight,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: AppColors.slate100,
      selectedColor: activeColor ?? AppColors.primaryContainer,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    );
  }
}
