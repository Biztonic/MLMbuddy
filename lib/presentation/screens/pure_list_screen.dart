import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/screens/contact_detail_screen.dart';
import 'package:mlmbuddy/presentation/screens/contact_import_sheet.dart';
import 'package:mlmbuddy/presentation/widgets/contact_card.dart';
import 'package:mlmbuddy/presentation/widgets/stage_change_dialog.dart';

class PureListScreen extends StatelessWidget {
  final VoidCallback? onStartOutreach;

  const PureListScreen({super.key, this.onStartOutreach});

  void _openImportSheet(BuildContext context, ContactProvider provider) {
    ContactImportSheet.show(
      context,
      onImport: (raw, warmth, focus) {
        provider.importContacts(
          raw,
          defaultWarmth: warmth,
          defaultFocus: focus,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully imported ${raw.length} contacts to Pure List!'),
            backgroundColor: AppColors.primary,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();
    final outreachProvider = context.watch<OutreachProvider>();
    final socialProvider = context.watch<SocialContentProvider>();
    final appointmentProvider = context.watch<AppointmentProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final contacts = contactProvider.filteredContacts;
    final totalContacts = contactProvider.contacts.length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top DMO Momentum & Search Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daily Momentum (DMO) Card (Pure Velocity CRM Design)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceContainerDark : AppColors.primaryContainer.withAlpha(80),
                        borderRadius: AppRadius.roundedXl,
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.primary.withAlpha(35),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Header: Bolt + Title + Streak Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withAlpha(25),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(Icons.bolt_rounded, size: 18, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Daily Momentum (DMO)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      letterSpacing: -0.2,
                                      color: isDark ? Colors.white : AppColors.slate900,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.primary.withAlpha(40) : AppColors.primaryContainer,
                                  borderRadius: AppRadius.roundedFull,
                                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                                ),
                                child: const Text(
                                  'Day 14 Streak 🔥',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // 3-Pillar Metric Strip
                          Row(
                            children: [
                              // Metric 1: Outreach
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.slate800 : Colors.white,
                                    borderRadius: AppRadius.roundedLg,
                                    border: Border.all(
                                      color: isDark ? AppColors.borderDark : AppColors.slate200,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Outreach',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark ? AppColors.slate400 : AppColors.slate600,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const Icon(Icons.send_rounded, size: 13, color: AppColors.primary),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            '${outreachProvider.completedToday}',
                                            style: TextStyle(
                                              color: isDark ? Colors.white : AppColors.slate900,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            ' / ${outreachProvider.queue.isNotEmpty ? outreachProvider.queue.length : 20}',
                                            style: TextStyle(
                                              color: isDark ? AppColors.slate400 : AppColors.slate500,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      // Progress bar
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: (outreachProvider.completedToday / (outreachProvider.queue.isNotEmpty ? outreachProvider.queue.length : 20)).clamp(0.05, 1.0),
                                          minHeight: 4,
                                          backgroundColor: isDark ? AppColors.slate700 : AppColors.slate200,
                                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Metric 2: Instagram
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.slate800 : Colors.white,
                                    borderRadius: AppRadius.roundedLg,
                                    border: Border.all(
                                      color: isDark ? AppColors.borderDark : AppColors.slate200,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Instagram',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark ? AppColors.slate400 : AppColors.slate600,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppColors.whatsAppDark,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.whatsAppDark),
                                          const SizedBox(width: 4),
                                          Text(
                                            socialProvider.isDailyPostPublished ? 'Done' : 'Ready',
                                            style: const TextStyle(
                                              color: AppColors.whatsAppDark,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Story queue set',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isDark ? AppColors.slate400 : AppColors.slate500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Metric 3: Meets
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.slate800 : Colors.white,
                                    borderRadius: AppRadius.roundedLg,
                                    border: Border.all(
                                      color: isDark ? AppColors.borderDark : AppColors.slate200,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Meets',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark ? AppColors.slate400 : AppColors.slate600,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const Icon(Icons.event_rounded, size: 13, color: AppColors.amber600),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      RichText(
                                        text: TextSpan(
                                          text: '${appointmentProvider.upcomingAppointments.length}',
                                          style: TextStyle(
                                            color: isDark ? Colors.white : AppColors.slate900,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: ' Today',
                                              style: TextStyle(
                                                color: isDark ? AppColors.slate400 : AppColors.slate500,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Next: 4:30 PM',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.amber600,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Target Subtext Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daily Target: 20 reachouts',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.slate400 : AppColors.slate600,
                                ),
                              ),
                              Text(
                                '${20 - outreachProvider.completedToday} remaining today',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // Search Row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search $totalContacts contacts by name, phone, notes...',
                              prefixIcon: const Icon(Icons.search_rounded, size: 20),
                              suffixIcon: contactProvider.searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.cancel_rounded, size: 18),
                                      onPressed: () => contactProvider.setSearchQuery(''),
                                    )
                                  : null,
                              filled: true,
                              fillColor: isDark ? AppColors.slate800 : AppColors.slate100,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.roundedLg,
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (val) => contactProvider.setSearchQuery(val),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Filter Tune Button with Badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.slate800 : AppColors.slate100,
                                borderRadius: AppRadius.roundedLg,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.tune_rounded, size: 20),
                                onPressed: () {
                                  // Quick reset filters or show bottom sheet
                                  if (contactProvider.warmthFilter != null || contactProvider.focusFilter != null) {
                                    contactProvider.setWarmthFilter(null);
                                    contactProvider.setFocusFilter(null);
                                  }
                                },
                              ),
                            ),
                            if (contactProvider.warmthFilter != null || contactProvider.focusFilter != null)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Text(
                                    '1',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // Horizontal Warmth Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            count: totalContacts,
                            isSelected: contactProvider.warmthFilter == null,
                            onSelected: () => contactProvider.setWarmthFilter(null),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          _FilterChip(
                            label: '🔥 Hot Leads',
                            count: contactProvider.hotCount,
                            isSelected: contactProvider.warmthFilter == WarmthLevel.hot,
                            onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.hot),
                            activeBg: AppColors.hotLeadContainer,
                            activeFg: AppColors.onHotLead,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          _FilterChip(
                            label: '☀️ Warm',
                            count: contactProvider.warmCount,
                            isSelected: contactProvider.warmthFilter == WarmthLevel.warm,
                            onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.warm),
                            activeBg: AppColors.warmLeadContainer,
                            activeFg: AppColors.onWarmLead,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          _FilterChip(
                            label: '❄️ Cold',
                            count: contactProvider.coldCount,
                            isSelected: contactProvider.warmthFilter == WarmthLevel.cold,
                            onSelected: () => contactProvider.setWarmthFilter(WarmthLevel.cold),
                            activeBg: AppColors.coldLeadContainer,
                            activeFg: AppColors.onColdLead,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Secondary Focus Track Segmented Pill Toggle
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.slate800 : AppColors.slate100,
                        borderRadius: AppRadius.roundedLg,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TrackSegment(
                              label: 'All ($totalContacts)',
                              isSelected: contactProvider.focusFilter == null,
                              onTap: () => contactProvider.setFocusFilter(null),
                            ),
                          ),
                          Expanded(
                            child: _TrackSegment(
                              label: '📦 Product Buyers (${contactProvider.productCount})',
                              isSelected: contactProvider.focusFilter == FocusArea.product,
                              onTap: () => contactProvider.setFocusFilter(FocusArea.product),
                            ),
                          ),
                          Expanded(
                            child: _TrackSegment(
                              label: '💼 Recruits (${contactProvider.businessCount})',
                              isSelected: contactProvider.focusFilter == FocusArea.business,
                              onTap: () => contactProvider.setFocusFilter(FocusArea.business),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // Import Phone Contacts CTA Banner (Stitch Screen Feature)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceContainerDark : AppColors.primaryContainer.withAlpha(70),
                        borderRadius: AppRadius.roundedXl,
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.primary.withAlpha(40),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: AppRadius.roundedMd,
                            ),
                            child: const Icon(
                              Icons.contact_phone_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Import Phone Contacts',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                Text(
                                  '+ Batch sync from your phone address book',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text(
                              'Sync',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            onPressed: () => _openImportSheet(context, contactProvider),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // Active Prospects Section Title & Sort
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Active Prospects',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '• ${contactProvider.hotCount} Needs Attention',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.slate400 : AppColors.slate500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Sort: Priority',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Contact Cards List
            if (contacts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.contact_phone_outlined, size: 56, color: AppColors.slate400),
                      const SizedBox(height: AppSpacing.md),
                      const Text('No contacts found matching filter', style: AppTypography.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Tap the Sync button to import phone contacts',
                        style: TextStyle(color: AppColors.slate500, fontSize: 13),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Import Contacts Now'),
                        onPressed: () => _openImportSheet(context, contactProvider),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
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
                      onMoveStage: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => StageChangeDialog(
                            contact: contact,
                            onStageChanged: (updated) {
                              contactProvider.updateContact(updated);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Updated ${contact.name} to ${_stageName(updated.stage)}')),
                              );
                            },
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
                  childCount: contacts.length,
                ),
              ),

            // Bottom Spacing for Nav Bar
            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }

  static String _stageName(PipelineStage s) {
    switch (s) {
      case PipelineStage.share:
        return 'Stage 1: Share';
      case PipelineStage.followUp:
        return 'Stage 2: Follow-up';
      case PipelineStage.convert:
        return 'Stage 3: Converted';
      case PipelineStage.repurchase:
        return 'Stage 4: Repurchase';
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onSelected;
  final Color? activeBg;
  final Color? activeFg;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onSelected,
    this.activeBg,
    this.activeFg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: AppRadius.roundedFull,
      onTap: onSelected,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (activeBg ?? AppColors.primaryContainer)
              : (isDark ? AppColors.slate800 : AppColors.slate100),
          borderRadius: AppRadius.roundedFull,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? (activeFg ?? AppColors.primary)
                    : (isDark ? AppColors.slate300 : AppColors.slate700),
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? (activeFg != null ? activeFg!.withAlpha(30) : AppColors.primary.withAlpha(30))
                    : (isDark ? AppColors.slate700 : AppColors.slate200),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected
                      ? (activeFg ?? AppColors.primary)
                      : (isDark ? AppColors.slate300 : AppColors.slate600),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackSegment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TrackSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: AppRadius.roundedMd,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? (isDark ? AppColors.slate700 : Colors.white) : Colors.transparent,
          borderRadius: AppRadius.roundedMd,
          boxShadow: isSelected && !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.slate400 : AppColors.slate600),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            fontSize: 11,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}
