import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/widgets/warmth_badge.dart';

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

  String _stageLabel(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return '1. Share';
      case PipelineStage.followUp:
        return '2. Follow-up';
      case PipelineStage.convert:
        return '3. Converted';
      case PipelineStage.repurchase:
        return '4. Repurchase';
    }
  }

  Color _stageColor(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return AppColors.blue600;
      case PipelineStage.followUp:
        return AppColors.amber600;
      case PipelineStage.convert:
        return AppColors.emerald600;
      case PipelineStage.repurchase:
        return AppColors.indigo600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stageColor = _stageColor(contact.stage);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.name,
                          style: AppTypography.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          contact.phone,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WarmthBadge(warmth: contact.warmth),
                ],
              ),
              if (contact.notes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: AppRadius.roundedSm,
                    border: Border.all(color: AppColors.slate200, width: 0.5),
                  ),
                  child: Text(
                    contact.notes,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.slate600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: stageColor.withAlpha(25),
                          borderRadius: AppRadius.roundedFull,
                          border: Border.all(color: stageColor.withAlpha(50)),
                        ),
                        child: Text(
                          _stageLabel(contact.stage),
                          style: AppTypography.label.copyWith(
                            color: stageColor,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      if (onMoveStage != null) ...[
                        const SizedBox(width: 6),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          ),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 14),
                          label: const Text('Move', style: TextStyle(fontSize: 11)),
                          onPressed: onMoveStage,
                        ),
                      ],
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onPhoneTap,
                        icon: const Icon(Icons.phone_outlined, size: 18),
                        color: AppColors.slate600,
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Call Contact',
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: onWhatsAppTap,
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        color: AppColors.whatsAppDark,
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Message on WhatsApp',
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
