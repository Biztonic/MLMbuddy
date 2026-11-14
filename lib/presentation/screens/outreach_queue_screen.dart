import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/widgets/rapid_runner_hud.dart';
import 'package:mlmbuddy/presentation/widgets/warmth_badge.dart';

class OutreachQueueScreen extends StatelessWidget {
  const OutreachQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final outreach = context.watch<OutreachProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapid Outreach Engine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rebuild Queue',
            onPressed: () => outreach.buildQueue(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Momentum Banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.indigo900, AppColors.indigo700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.roundedXl,
                boxShadow: const [
                  BoxShadow(color: Color(0x301E1B4B), blurRadius: 16, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.emerald500.withAlpha(50),
                          borderRadius: AppRadius.roundedFull,
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.bolt_rounded, size: 14, color: AppColors.emerald500),
                            SizedBox(width: 4),
                            Text(
                              'DAILY ACTION ENGINE',
                              style: TextStyle(
                                color: AppColors.emerald500,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Done Today: ${outreach.completedToday}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${outreach.queue.length} Contacts Ready for Outreach',
                    style: AppTypography.displayMedium.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Consistent outreach is the secret to network marketing. Knock out 20 personalized follow-ups in under 2 minutes directly from your personal WhatsApp.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.whatsApp,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 24),
                      label: const Text(
                        'Launch Speed Runner',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      onPressed: outreach.queue.isEmpty
                          ? null
                          : () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (ctx) => const RapidRunnerHUD(),
                              );
                            },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Queue List Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Contacts in Line', style: AppTypography.titleLarge),
                Text(
                  '${outreach.queue.length} Total',
                  style: const TextStyle(color: AppColors.slate500, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            if (outreach.queue.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                alignment: Alignment.center,
                child: const Text('All follow-ups complete for today!'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: outreach.queue.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lead = outreach.queue[index];
                  final isCurrent = index == outreach.currentIndex;

                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.indigo50
                          : (Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface),
                      borderRadius: AppRadius.roundedLg,
                      border: Border.all(
                        color: isCurrent ? AppColors.primary : AppColors.borderLight,
                        width: isCurrent ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: isCurrent ? AppColors.primary : AppColors.slate200,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isCurrent ? Colors.white : AppColors.slate700,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(lead.name, style: AppTypography.titleMedium),
                              Text(
                                '${_stageLabel(lead.stage)} • ${lead.phone}',
                                style: AppTypography.bodySmall.copyWith(color: AppColors.slate500),
                              ),
                            ],
                          ),
                        ),
                        WarmthBadge(warmth: lead.warmth, compact: true),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  String _stageLabel(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return 'Share';
      case PipelineStage.followUp:
        return 'Follow-up';
      case PipelineStage.convert:
        return 'Converted';
      case PipelineStage.repurchase:
        return 'Repurchase';
    }
  }
}
