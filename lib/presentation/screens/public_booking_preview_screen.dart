import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/appointment.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';

class PublicBookingPreviewScreen extends StatefulWidget {
  final AppointmentProvider provider;

  const PublicBookingPreviewScreen({super.key, required this.provider});

  @override
  State<PublicBookingPreviewScreen> createState() => _PublicBookingPreviewScreenState();
}

class _PublicBookingPreviewScreenState extends State<PublicBookingPreviewScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  List<BookingSlot> _availableSlots = [];
  BookingSlot? _selectedSlot;
  bool _isLoadingSlots = false;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadSlots() async {
    setState(() => _isLoadingSlots = true);
    final slots = await widget.provider.fetchAvailableSlots(_selectedDate);
    setState(() {
      _availableSlots = slots;
      _selectedSlot = null;
      _isLoadingSlots = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMM dd');
    final timeFormat = DateFormat('hh:mm a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Booking Page Preview'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Container(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'https://mlmbuddy.app/book/@${widget.provider.distributorUsername}',
              style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Distributor Profile Banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
                borderRadius: AppRadius.roundedLg,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text('A', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.primary)),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Book 1-on-1 Consultation', style: AppTypography.titleLarge),
                        Text(
                          '30-Min Wellness & Business Discovery Session',
                          style: TextStyle(color: AppColors.slate600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Date Picker Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Select Date: ${dateFormat.format(_selectedDate)}', style: AppTypography.titleMedium),
                TextButton.icon(
                  icon: const Icon(Icons.calendar_month_rounded, size: 18),
                  label: const Text('Change Date'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                      await _loadSlots();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Available Slots Grid
            const Text('Available Times', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            if (_isLoadingSlots)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableSlots.map((slot) {
                  final isSelected = _selectedSlot == slot;
                  final timeLabel = timeFormat.format(slot.dateTime);

                  return ChoiceChip(
                    label: Text(timeLabel),
                    selected: isSelected,
                    avatar: slot.isAvailable
                        ? null
                        : const Icon(Icons.block_rounded, size: 14, color: AppColors.slate400),
                    selectedColor: AppColors.primaryContainer,
                    onSelected: slot.isAvailable
                        ? (sel) => setState(() => _selectedSlot = sel ? slot : null)
                        : null,
                  );
                }).toList(),
              ),
            const SizedBox(height: AppSpacing.lg),

            // Lead Form
            const Text('Your Contact Details', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. Rahul Sharma'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'WhatsApp Phone Number *', hintText: 'e.g. +91 98765 43210'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'What would you like to discuss?', hintText: 'e.g. Weight loss plan, starting business...'),
            ),
            const SizedBox(height: AppSpacing.lg),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.event_available_rounded),
                label: const Text('Confirm Appointment Booking'),
                onPressed: _selectedSlot == null
                    ? null
                    : () async {
                        if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please fill name and phone number')),
                          );
                          return;
                        }

                        await widget.provider.bookAppointment(
                          clientName: _nameController.text.trim(),
                          clientPhone: _phoneController.text.trim(),
                          notes: _notesController.text.trim(),
                          slotTime: _selectedSlot!.dateTime,
                        );

                        if (!context.mounted) return;
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Appointment Confirmed! 🎉'),
                            content: Text(
                              'Meeting booked with ${widget.provider.distributorUsername} on ${dateFormat.format(_selectedSlot!.dateTime)} at ${timeFormat.format(_selectedSlot!.dateTime)}.\nA calendar confirmation has been registered.',
                            ),
                            actions: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.pop(context);
                                },
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        );
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
