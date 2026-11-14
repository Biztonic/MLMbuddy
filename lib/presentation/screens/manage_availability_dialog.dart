import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';

class ManageAvailabilityDialog extends StatefulWidget {
  final AppointmentProvider provider;

  const ManageAvailabilityDialog({super.key, required this.provider});

  @override
  State<ManageAvailabilityDialog> createState() => _ManageAvailabilityDialogState();
}

class _ManageAvailabilityDialogState extends State<ManageAvailabilityDialog> {
  late int _duration;

  @override
  void initState() {
    super.initState();
    _duration = widget.provider.slotDurationMinutes;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Manage Working Hours', style: AppTypography.titleLarge),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Meeting Slot Length', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 20, label: Text('20 min')),
                ButtonSegment(value: 30, label: Text('30 min')),
                ButtonSegment(value: 45, label: Text('45 min')),
                ButtonSegment(value: 60, label: Text('60 min')),
              ],
              selected: {_duration},
              onSelectionChanged: (set) {
                setState(() => _duration = set.first);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Active Booking Days', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            const Wrap(
              spacing: 6,
              children: [
                Chip(label: Text('Mon')),
                Chip(label: Text('Tue')),
                Chip(label: Text('Wed')),
                Chip(label: Text('Thu')),
                Chip(label: Text('Fri')),
                Chip(label: Text('Sat')),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Daily Availability Window: 10:00 AM – 07:00 PM', style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.provider.updateAvailabilityConfig(durationMinutes: _duration);
                  Navigator.pop(context);
                },
                child: const Text('Save Availability'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
