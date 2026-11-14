import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/widgets/warmth_badge.dart';

class ContactDetailScreen extends StatefulWidget {
  final ContactLead contact;
  final Function(ContactLead updated) onUpdate;
  final VoidCallback onWhatsAppLaunch;

  const ContactDetailScreen({
    super.key,
    required this.contact,
    required this.onUpdate,
    required this.onWhatsAppLaunch,
  });

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  late ContactLead _contact;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
    _notesController = TextEditingController(text: _contact.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _saveNotes() {
    final updated = _contact.copyWith(notes: _notesController.text.trim());
    setState(() => _contact = updated);
    widget.onUpdate(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Save Profile Changes',
            onPressed: () {
              _saveNotes();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact profile saved')),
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
            // Header card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.roundedLg,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      _contact.name.isNotEmpty ? _contact.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_contact.name, style: AppTypography.titleLarge),
                        Text(
                          _contact.phone,
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.slate600),
                        ),
                        if (_contact.email != null && _contact.email!.isNotEmpty)
                          Text(
                            _contact.email!,
                            style: AppTypography.bodySmall.copyWith(color: AppColors.slate400),
                          ),
                      ],
                    ),
                  ),
                  WarmthBadge(warmth: _contact.warmth),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Quick Outreach Bar
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsApp,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                    label: const Text('Open WhatsApp'),
                    onPressed: widget.onWhatsAppLaunch,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filledTonal(
                  icon: const Icon(Icons.phone_rounded),
                  tooltip: 'Call Phone',
                  onPressed: () async {
                    final uri = Uri.parse('tel:${_contact.phone.replaceAll(' ', '')}');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Warmth Selector
            const Text('Lead Warmth Level', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<WarmthLevel>(
              segments: const [
                ButtonSegment(value: WarmthLevel.hot, label: Text('🔥 Hot')),
                ButtonSegment(value: WarmthLevel.warm, label: Text('☀️ Warm')),
                ButtonSegment(value: WarmthLevel.cold, label: Text('❄️ Cold')),
              ],
              selected: {_contact.warmth},
              onSelectionChanged: (set) {
                final updated = _contact.copyWith(warmth: set.first);
                setState(() => _contact = updated);
                widget.onUpdate(updated);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Stage Selector
            const Text('Pipeline Lifecycle Stage', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              children: PipelineStage.values.map((stage) {
                final isSelected = _contact.stage == stage;
                return ChoiceChip(
                  label: Text(_stageName(stage)),
                  selected: isSelected,
                  selectedColor: AppColors.primaryContainer,
                  onSelected: (selected) {
                    if (selected) {
                      final updated = _contact.copyWith(
                        stage: stage,
                        repurchaseDueDate: stage == PipelineStage.convert
                            ? DateTime.now().add(const Duration(days: 30))
                            : _contact.repurchaseDueDate,
                      );
                      setState(() => _contact = updated);
                      widget.onUpdate(updated);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // Notes Section
            const Text('Prospect Notes & Objections', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Enter interests, product preferences, objections, family details...',
              ),
              onChanged: (_) => _saveNotes(),
            ),
          ],
        ),
      ),
    );
  }

  String _stageName(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return '1. Share';
      case PipelineStage.followUp:
        return '2. Follow-up';
      case PipelineStage.convert:
        return '3. Convert';
      case PipelineStage.repurchase:
        return '4. Repurchase';
    }
  }
}
