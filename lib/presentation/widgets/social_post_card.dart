import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';

class SocialPostCard extends StatelessWidget {
  final SocialPost post;
  final VoidCallback onShare;
  final bool isFeatured;

  const SocialPostCard({
    super.key,
    required this.post,
    required this.onShare,
    this.isFeatured = false,
  });

  String _weekdayName(int day) {
    switch (day) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.roundedLg,
        border: Border.all(
          color: isFeatured ? AppColors.instagram : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isFeatured ? 1.5 : 1,
        ),
        boxShadow: isFeatured
            ? [
                BoxShadow(
                  color: AppColors.instagram.withAlpha(25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with day badge
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, top: 12, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isFeatured ? AppColors.instagram : (isDark ? AppColors.slate800 : AppColors.slate100),
                        borderRadius: AppRadius.roundedFull,
                      ),
                      child: Text(
                        _weekdayName(post.dayOfWeek).toUpperCase(),
                        style: AppTypography.label.copyWith(
                          color: isFeatured ? Colors.white : (isDark ? AppColors.slate300 : AppColors.slate700),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Suggested: ${post.suggestedTime}',
                      style: TextStyle(fontSize: 11, color: isDark ? AppColors.slate400 : AppColors.slate500),
                    ),
                  ],
                ),
                if (post.isPublishedToday)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.emerald900.withAlpha(120) : AppColors.emerald50,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded, size: 12, color: isDark ? AppColors.emerald400 : AppColors.emerald600),
                        const SizedBox(width: 4),
                        Text(
                          'POSTED',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.emerald400 : AppColors.emerald600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Content body
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.title, style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text(
                  post.hook,
                  style: AppTypography.bodySmall.copyWith(
                    color: isDark ? AppColors.slate200 : AppColors.slate700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  post.bodyTemplate,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.slate400 : AppColors.slate500),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 4,
                  children: post.hashtags.take(3).map((tag) {
                    return Text(tag, style: const TextStyle(color: AppColors.primary, fontSize: 11));
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Share Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.slate800.withAlpha(140)
                  : (isFeatured ? AppColors.instagram.withAlpha(12) : AppColors.slate50),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.instagram),
                    const SizedBox(width: 6),
                    Text(
                      'Ready for Story / Feed',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.slate300 : AppColors.slate600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.instagram,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 14),
                  label: const Text('Share to Instagram', style: TextStyle(fontSize: 12)),
                  onPressed: onShare,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
