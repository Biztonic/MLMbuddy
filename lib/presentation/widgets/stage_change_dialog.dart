import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

class StageChangeDialog extends StatefulWidget {
  final ContactLead contact;
  final Function(ContactLead updated) onStageChanged;

  const StageChangeDialog({
    super.key,
    required this.contact,
    required this.onStageChanged,
  });

  @override
  State<StageChangeDialog> createState() => _StageChangeDialogState();
}

class _StageChangeDialogState extends State<StageChangeDialog> {
  late PipelineStage _selectedStage;
  bool _isCustomer = false;
  bool _isDownline = false;
  int _repurchaseDays = 30;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedStage = widget.contact.stage;
    _isCustomer = widget.contact.isCustomer;
    _isDownline = widget.contact.isDownline;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Update Stage', style: AppTypography.titleLarge),
                      Text(
                        widget.contact.name,
                        style: const TextStyle(color: AppColors.slate500, fontSize: 13),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Select Next Lifecycle Stage', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              ...PipelineStage.values.map((stage) {
                return RadioListTile<PipelineStage>(
                  value: stage,
                  groupValue: _selectedStage,
                  title: Text(_stageTitle(stage), style: AppTypography.bodyMedium),
                  subtitle: Text(_stageSubtitle(stage), style: AppTypography.bodySmall),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedStage = val);
                  },
                );
              }),
              if (_selectedStage == PipelineStage.convert) ...[
                const Divider(),
                const Text('Conversion Outcome', style: AppTypography.titleMedium),
                CheckboxListTile(
                  title: const Text('Converted as Product Customer', style: AppTypography.bodyMedium),
                  value: _isCustomer,
                  activeColor: AppColors.emerald500,
                  onChanged: (val) => setState(() => _isCustomer = val ?? false),
                ),
                CheckboxListTile(
                  title: const Text('Joined as Downline Distributor', style: AppTypography.bodyMedium),
                  value: _isDownline,
                  activeColor: AppColors.indigo600,
                  onChanged: (val) => setState(() => _isDownline = val ?? false),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Text('Schedule Repurchase in: ', style: AppTypography.bodySmall),
                    DropdownButton<int>(
                      value: _repurchaseDays,
                      items: const [
                        DropdownMenuItem(value: 15, child: Text('15 Days')),
                        DropdownMenuItem(value: 21, child: Text('21 Days')),
                        DropdownMenuItem(value: 30, child: Text('30 Days')),
                        DropdownMenuItem(value: 45, child: Text('45 Days')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _repurchaseDays = val);
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Outcome Note (optional)',
                  hintText: 'e.g. Sent video link, agreed to 30-day challenge...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    DateTime? repurchaseDate;
                    if (_selectedStage == PipelineStage.convert) {
                      repurchaseDate = DateTime.now().add(Duration(days: _repurchaseDays));
                    }

                    final newNotes = _notesController.text.trim().isNotEmpty
                        ? '${widget.contact.notes}\n[${_stageTitle(_selectedStage)}]: ${_notesController.text.trim()}'
                        : widget.contact.notes;

                    final updated = widget.contact.copyWith(
                      stage: _selectedStage,
                      isCustomer: _isCustomer,
                      isDownline: _isDownline,
                      repurchaseDueDate: repurchaseDate ?? widget.contact.repurchaseDueDate,
                      notes: newNotes,
                      lastContactedAt: DateTime.now(),
                    );
                    widget.onStageChanged(updated);
                    Navigator.pop(context);
                  },
                  child: const Text('Save & Advance Pipeline'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _stageTitle(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return '1. Share (Initial Presentation)';
      case PipelineStage.followUp:
        return '2. Follow-up (Nurturing)';
      case PipelineStage.convert:
        return '3. Convert (Joined / Customer)';
      case PipelineStage.repurchase:
        return '4. Repurchase (Refill Loyalty)';
    }
  }

  String _stageSubtitle(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.share:
        return 'Send introductory catalog or sample';
      case PipelineStage.followUp:
        return 'Answer doubts, share testimonials & offers';
      case PipelineStage.convert:
        return 'Register as buyer or recruit downline';
      case PipelineStage.repurchase:
        return 'Check in after 30 days for product re-order';
    }
  }
}
