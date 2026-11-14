import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

class WarmthBadge extends StatelessWidget {
  final WarmthLevel warmth;
  final bool compact;

  const WarmthBadge({
    super.key,
    required this.warmth,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (warmth) {
      case WarmthLevel.hot:
        bg = AppColors.hotLeadContainer;
        fg = AppColors.onHotLead;
        label = 'HOT';
        icon = Icons.local_fire_department_rounded;
        break;
      case WarmthLevel.warm:
        bg = AppColors.warmLeadContainer;
        fg = AppColors.onWarmLead;
        label = 'WARM';
        icon = Icons.wb_sunny_rounded;
        break;
      case WarmthLevel.cold:
        bg = AppColors.coldLeadContainer;
        fg = AppColors.onColdLead;
        label = 'COLD';
        icon = Icons.ac_unit_rounded;
        break;
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.roundedFull,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 3),
            Text(
              label,
              style: AppTypography.label.copyWith(color: fg, fontSize: 9),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.label.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
