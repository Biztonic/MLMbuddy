import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';
import 'package:mlmbuddy/domain/models/appointment.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/screens/manage_availability_dialog.dart';
import 'package:mlmbuddy/presentation/screens/public_booking_preview_screen.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appointmentProvider = context.watch<AppointmentProvider>();
    final appointments = appointmentProvider.appointments;
    final dateFormat = DateFormat('EEE, MMM dd • hh:mm a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments & Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Manage Working Hours',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => ManageAvailabilityDialog(provider: appointmentProvider),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Public Booking Link Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.indigo800, AppColors.indigo600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.roundedLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'YOUR PUBLIC BOOKING LINK',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.emerald500,
                          borderRadius: AppRadius.roundedFull,
                        ),
                        child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'mlmbuddy.app/book/@${appointmentProvider.distributorUsername}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Put this link in your WhatsApp or Instagram bio so prospects and downlines can self-book appointments.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Preview Page'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PublicBookingPreviewScreen(provider: appointmentProvider),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Share Link'),
                        onPressed: () async {
                          final text = 'Hey! You can check my available consultation slots and book a 1-on-1 meeting with me here:\nhttps://mlmbuddy.app/book/@${appointmentProvider.distributorUsername}';
                          await WhatsAppHelper.launchWhatsApp(phone: '', message: text);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Scheduled Meetings Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Scheduled Meetings', style: AppTypography.titleLarge),
                Text('${appointments.length} Total', style: const TextStyle(color: AppColors.slate500, fontSize: 13)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            if (appointments.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                alignment: Alignment.center,
                child: const Text('No appointments booked yet. Share your link!'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: appointments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final apt = appointments[index];
                  final isCompleted = apt.status == AppointmentStatus.completed;

                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
                      borderRadius: AppRadius.roundedLg,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(dateFormat.format(apt.scheduledAt), style: AppTypography.titleMedium),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isCompleted ? AppColors.slate100 : AppColors.emerald50,
                                borderRadius: AppRadius.roundedFull,
                              ),
                              child: Text(
                                isCompleted ? 'COMPLETED' : 'CONFIRMED',
                                style: AppTypography.label.copyWith(
                                  color: isCompleted ? AppColors.slate500 : AppColors.emerald600,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${apt.clientName} • ${apt.clientPhone}',
                          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (apt.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            apt.notes,
                            style: AppTypography.bodySmall.copyWith(color: AppColors.slate600),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton.filledTonal(
                              icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                              color: AppColors.whatsAppDark,
                              tooltip: 'WhatsApp Client',
                              onPressed: () async {
                                final text = 'Hi ${apt.clientName}, looking forward to our appointment scheduled for ${dateFormat.format(apt.scheduledAt)}!';
                                await WhatsAppHelper.launchWhatsApp(phone: apt.clientPhone, message: text);
                              },
                            ),
                            const SizedBox(width: 8),
                            if (!isCompleted)
                              TextButton.icon(
                                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                                label: const Text('Mark Done'),
                                onPressed: () {
                                  appointmentProvider.updateStatus(apt.id, AppointmentStatus.completed);
                                },
                              ),
                          ],
                        ),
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
}
