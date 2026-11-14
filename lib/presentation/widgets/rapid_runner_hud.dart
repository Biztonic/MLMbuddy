import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/widgets/warmth_badge.dart';

class RapidRunnerHUD extends StatelessWidget {
  const RapidRunnerHUD({super.key});

  @override
  Widget build(BuildContext context) {
    final outreach = context.watch<OutreachProvider>();
    final contact = outreach.currentContact;

    if (outreach.isQueueFinished || contact == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_rounded, size: 64, color: AppColors.emerald500),
            const SizedBox(height: AppSpacing.md),
            const Text('Outreach Queue Complete!', style: AppTypography.displayMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'You successfully completed ${outreach.completedToday} follow-ups today. Great work maintaining momentum!',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.slate600),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      );
    }

    final message = outreach.renderCurrentMessage();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.indigo50,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: Text(
                      'Runner ${outreach.currentIndex + 1} of ${outreach.queue.length}',
                      style: AppTypography.label.copyWith(color: AppColors.primary),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Prospect Identity Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: AppRadius.roundedLg,
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryContainer,
                      child: Text(
                        contact.name[0].toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(contact.name, style: AppTypography.titleMedium),
                          Text(contact.phone, style: AppTypography.bodySmall),
                          if (contact.notes.isNotEmpty)
                            Text(
                              contact.notes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.slate500),
                            ),
                        ],
                      ),
                    ),
                    WarmthBadge(warmth: contact.warmth),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Template Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Message Template', style: AppTypography.titleMedium),
                  DropdownButton<String>(
                    value: outreach.selectedTemplate?.id,
                    isDense: true,
                    items: outreach.templates.map((t) {
                      return DropdownMenuItem(
                        value: t.id,
                        child: Text(t.title, style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (id) {
                      if (id != null) {
                        final t = outreach.templates.firstWhere((item) => item.id == id);
                        outreach.selectTemplate(t);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              // Message Preview Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.whatsAppContainer.withAlpha(80),
                  borderRadius: AppRadius.roundedMd,
                  border: Border.all(color: AppColors.whatsApp.withAlpha(60)),
                ),
                child: Text(
                  message,
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.slate800, height: 1.4),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Action Trigger Button: 1-Tap WhatsApp
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsApp,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 20),
                  label: const Text(
                    '1-Tap Send on WhatsApp',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () async {
                    await outreach.launchWhatsAppForCurrent();
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Outcome Chips (Speed advance to next)
              const Text('Mark Outcome & Next:', style: AppTypography.label),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.emerald600),
                    label: const Text('Sent & Next (+3d)'),
                    onPressed: () => outreach.markCurrentAndAdvance(
                      newStage: PipelineStage.followUp,
                      note: 'Sent follow-up via WhatsApp runner',
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.verified_rounded, size: 16, color: AppColors.indigo600),
                    label: const Text('Converted!'),
                    onPressed: () => outreach.markCurrentAndAdvance(
                      newStage: PipelineStage.convert,
                      note: 'Converted during outreach runner!',
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.snooze_rounded, size: 16, color: AppColors.amber600),
                    label: const Text('Snooze'),
                    onPressed: () => outreach.skipCurrent(),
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
