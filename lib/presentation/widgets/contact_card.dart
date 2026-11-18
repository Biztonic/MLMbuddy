import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

class ContactCard extends StatelessWidget {
  final ContactLead contact;
  final VoidCallback onTap;
  final VoidCallback onWhatsAppTap;
  final VoidCallback? onPhoneTap;
  final VoidCallback? onMoveStage;

  const ContactCard({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onWhatsAppTap,
    this.onPhoneTap,
    this.onMoveStage,
  });

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  String _stageLabel(PipelineStage stage) {
    switch (stage) {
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

  Color _railColor(WarmthLevel warmth) {
    switch (warmth) {
      case WarmthLevel.hot:
        return AppColors.hotLead;
      case WarmthLevel.warm:
        return AppColors.warmLead;
      case WarmthLevel.cold:
        return AppColors.coldLead;
    }
  }

  Color _avatarBgColor(WarmthLevel warmth, bool isDark) {
    switch (warmth) {
      case WarmthLevel.hot:
        return isDark ? AppColors.hotLead.withAlpha(50) : AppColors.hotLeadContainer;
      case WarmthLevel.warm:
        return isDark ? AppColors.warmLead.withAlpha(50) : AppColors.warmLeadContainer;
      case WarmthLevel.cold:
        return isDark ? AppColors.coldLead.withAlpha(50) : AppColors.coldLeadContainer;
    }
  }

  Color _avatarTextColor(WarmthLevel warmth) {
    switch (warmth) {
      case WarmthLevel.hot:
        return AppColors.onHotLead;
      case WarmthLevel.warm:
        return AppColors.onWarmLead;
      case WarmthLevel.cold:
        return AppColors.onColdLead;
    }
  }

  String _suggestedAction(ContactLead c) {
    if (c.stage == PipelineStage.share) {
      return c.focus == FocusArea.business ? 'Send Zoom rally link' : 'Send product brochure';
    } else if (c.stage == PipelineStage.followUp) {
      return c.focus == FocusArea.business ? 'Follow-up on earnings call' : 'Check sample feedback';
    } else if (c.stage == PipelineStage.convert) {
      return 'Send welcome kit & invoice';
    } else {
      return '30-day refill reminder';
    }
  }

  String _formattedLastContact(DateTime? dt) {
    if (dt == null) return 'Never contacted';
    final diff = DateTime.now().difference(dt);
    if (diff.inHours < 1) return 'Just now';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final railColor = _railColor(contact.warmth);
    final avatarBg = _avatarBgColor(contact.warmth, isDark);
    final avatarText = _avatarTextColor(contact.warmth);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerDark : Colors.white,
        borderRadius: AppRadius.roundedXl,
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.slate200,
          width: 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 4px Status Rail (Pure Velocity CRM Design System)
            Container(
              width: 5,
              color: railColor,
            ),

            // Card Body Content
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Avatar, Name + Badge, Phone, 3-dots Menu
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Initials Avatar
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: avatarBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials(contact.name),
                              style: TextStyle(
                                color: avatarText,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Name and Phone
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        contact.name,
                                        style: AppTypography.titleMedium.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    _WarmthPill(warmth: contact.warmth),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  contact.phone,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: isDark ? AppColors.slate400 : AppColors.slate500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 3-dots Menu
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert_rounded,
                              size: 20,
                              color: isDark ? AppColors.slate400 : AppColors.slate500,
                            ),
                            padding: EdgeInsets.zero,
                            shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
                            onSelected: (val) {
                              if (val == 'details') onTap();
                              if (val == 'stage' && onMoveStage != null) onMoveStage!();
                              if (val == 'call' && onPhoneTap != null) onPhoneTap!();
                              if (val == 'whatsapp') onWhatsAppTap();
                            },
                            itemBuilder: (ctx) => [
                              const PopupMenuItem(
                                value: 'details',
                                child: Row(
                                  children: [
                                    Icon(Icons.person_outline_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('View Lead Details'),
                                  ],
                                ),
                              ),
                              if (onMoveStage != null)
                                const PopupMenuItem(
                                  value: 'stage',
                                  child: Row(
                                    children: [
                                      Icon(Icons.swap_horiz_rounded, size: 18),
                                      SizedBox(width: 8),
                                      Text('Move Pipeline Stage'),
                                    ],
                                  ),
                                ),
                              const PopupMenuItem(
                                value: 'whatsapp',
                                child: Row(
                                  children: [
                                    Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.whatsAppDark),
                                    SizedBox(width: 8),
                                    Text('WhatsApp Chat'),
                                  ],
                                ),
                              ),
                              if (onPhoneTap != null)
                                const PopupMenuItem(
                                  value: 'call',
                                  child: Row(
                                    children: [
                                      Icon(Icons.phone_outlined, size: 18),
                                      SizedBox(width: 8),
                                      Text('Call Contact'),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Stage & Focus Badges
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer.withAlpha(isDark ? 50 : 255),
                              borderRadius: AppRadius.roundedSm,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sync_alt_rounded, size: 12, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  _stageLabel(contact.stage),
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.slate800 : AppColors.slate100,
                              borderRadius: AppRadius.roundedSm,
                            ),
                            child: Text(
                              contact.focus == FocusArea.product ? '📦 Product Buyer' : '💼 Business Recruit',
                              style: AppTypography.label.copyWith(
                                color: isDark ? AppColors.slate300 : AppColors.slate700,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Notes Excerpt Box
                      if (contact.notes.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.slate800.withAlpha(120) : AppColors.slate50,
                            borderRadius: AppRadius.roundedMd,
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.slate200,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.sticky_note_2_rounded,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '"${contact.notes}"',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontStyle: FontStyle.italic,
                                    color: isDark ? AppColors.slate300 : AppColors.slate700,
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: AppSpacing.sm),

                      // Meta Row: Time & Suggested Action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.history_rounded,
                                size: 13,
                                color: isDark ? AppColors.slate400 : AppColors.slate500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formattedLastContact(contact.lastContactedAt),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.slate400 : AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.task_alt_rounded,
                                  size: 13,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _suggestedAction(contact),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Full Action Buttons Row
                      Row(
                        children: [
                          // 1-Tap WhatsApp Trigger (Primary action)
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.whatsAppDark,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
                              ),
                              icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                              label: const Text(
                                'WhatsApp Chat',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                              onPressed: onWhatsAppTap,
                            ),
                          ),
                          if (onPhoneTap != null) ...[
                            const SizedBox(width: 8),
                            // Quick Phone Call Button
                            Container(
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.slate800 : AppColors.slate100,
                                borderRadius: AppRadius.roundedLg,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.phone_rounded, size: 18),
                                color: isDark ? AppColors.slate300 : AppColors.slate700,
                                tooltip: 'Call Contact',
                                onPressed: onPhoneTap,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarmthPill extends StatelessWidget {
  final WarmthLevel warmth;

  const _WarmthPill({required this.warmth});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (warmth) {
      case WarmthLevel.hot:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? AppColors.hotLead.withAlpha(40) : AppColors.hotLeadContainer,
            borderRadius: AppRadius.roundedFull,
          ),
          child: const Text(
            '🔥 HOT',
            style: TextStyle(
              color: AppColors.onHotLead,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        );
      case WarmthLevel.warm:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? AppColors.warmLead.withAlpha(40) : AppColors.warmLeadContainer,
            borderRadius: AppRadius.roundedFull,
          ),
          child: const Text(
            '☀️ WARM',
            style: TextStyle(
              color: AppColors.onWarmLead,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        );
      case WarmthLevel.cold:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? AppColors.coldLead.withAlpha(40) : AppColors.coldLeadContainer,
            borderRadius: AppRadius.roundedFull,
          ),
          child: const Text(
            '❄️ COLD',
            style: TextStyle(
              color: AppColors.onColdLead,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        );
    }
  }
}
