import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/company_meeting.dart';

class MeetingCard extends StatelessWidget {
  final CompanyMeeting meeting;

  const MeetingCard({super.key, required this.meeting});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM dd • hh:mm a');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: meeting.isLive ? AppColors.rose500 : AppColors.zoom.withAlpha(25),
                    borderRadius: AppRadius.roundedFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (meeting.isLive) ...[
                        const Icon(Icons.circle, size: 8, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'HAPPENING NOW',
                          style: AppTypography.label.copyWith(color: Colors.white, fontSize: 10),
                        ),
                      ] else ...[
                        const Icon(Icons.videocam_rounded, size: 12, color: AppColors.zoom),
                        const SizedBox(width: 4),
                        Text(
                          meeting.platform.toUpperCase(),
                          style: AppTypography.label.copyWith(color: AppColors.zoom, fontSize: 10),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  dateFormat.format(meeting.dateTime),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate600),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(meeting.title, style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  '${meeting.speaker} (${meeting.role})',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              meeting.description,
              style: AppTypography.bodySmall.copyWith(color: AppColors.slate600),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: meeting.isLive ? AppColors.rose500 : AppColors.zoom,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.video_call_rounded, size: 18),
                    label: Text(meeting.isLive ? 'Join Live Now' : 'Join on ${meeting.platform}'),
                    onPressed: () async {
                      final uri = Uri.parse(meeting.meetingUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
