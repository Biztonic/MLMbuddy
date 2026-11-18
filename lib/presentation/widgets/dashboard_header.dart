import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/widgets/company_selector_sheet.dart';

class DashboardHeader extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final VoidCallback? onOpenSocialHub;
  final bool showStats;

  const DashboardHeader({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.onOpenSocialHub,
    this.showStats = true,
  });

  @override
  Widget build(BuildContext context) {
    final commons = context.watch<CompanyCommonsProvider>();
    final contacts = context.watch<ContactProvider>();
    final outreach = context.watch<OutreachProvider>();
    final social = context.watch<SocialContentProvider>();
    final appointments = context.watch<AppointmentProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.surfaceDark : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDarkMode ? AppColors.borderDark : AppColors.borderLight,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                // Brand mark
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: AppRadius.roundedMd,
                  ),
                  child: const Icon(Icons.hub_rounded, size: 20, color: Colors.white),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MLM BUDDY', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2)),
                    InkWell(
                      borderRadius: AppRadius.roundedSm,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (ctx) => CompanySelectorSheet(
                            companies: commons.companies,
                            selectedCompanyId: commons.selectedCompanyId,
                            onSelect: (id) {
                              commons.setSelectedCompany(id);
                              contacts.setCompany(id);
                              social.loadPosts(id);
                            },
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            commons.currentCompany?.name ?? 'Select Company',
                            style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, size: 16, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (onOpenSocialHub != null)
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined, size: 20, color: AppColors.instagram),
                    tooltip: 'Daily Social Post Studio',
                    onPressed: onOpenSocialHub,
                  ),
                IconButton(
                  icon: Icon(isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 20),
                  tooltip: 'Toggle Theme',
                  onPressed: onToggleTheme,
                ),
              ],
            ),
            if (showStats) ...[
              const SizedBox(height: AppSpacing.sm),

              // Quick DMO Momentum Stats Row
              Row(
                children: [
                  _StatBadge(
                    label: 'Outreach',
                    value: '${outreach.completedToday}/${outreach.queue.length}',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  _StatBadge(
                    label: '📸 Instagram',
                    value: social.isDailyPostPublished ? 'Done' : 'Pending',
                    color: social.isDailyPostPublished ? AppColors.emerald600 : AppColors.instagram,
                  ),
                  const SizedBox(width: 8),
                  _StatBadge(
                    label: '📅 Meets',
                    value: '${appointments.upcomingAppointments.length}',
                    color: AppColors.amber600,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: AppRadius.roundedMd,
          border: Border.all(color: color.withAlpha(35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: AppTypography.label.copyWith(color: color, fontSize: 10),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
