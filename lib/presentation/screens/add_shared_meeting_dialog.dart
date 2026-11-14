import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/company_meeting.dart';

class AddSharedMeetingDialog extends StatefulWidget {
  final String companyId;
  final Function(CompanyMeeting meeting) onAdd;

  const AddSharedMeetingDialog({super.key, required this.companyId, required this.onAdd});

  @override
  State<AddSharedMeetingDialog> createState() => _AddSharedMeetingDialogState();
}

class _AddSharedMeetingDialogState extends State<AddSharedMeetingDialog> {
  final _titleController = TextEditingController();
  final _speakerController = TextEditingController();
  final _roleController = TextEditingController(text: 'Senior Executive Leader');
  final _urlController = TextEditingController(text: 'https://zoom.us/j/demo');
  final _descController = TextEditingController();
  String _platform = 'Zoom';

  @override
  void dispose() {
    _titleController.dispose();
    _speakerController.dispose();
    _roleController.dispose();
    _urlController.dispose();
    _descController.dispose();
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
                  const Text('Post Team Meeting', style: AppTypography.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Meeting / Webinar Title'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _speakerController,
                decoration: const InputDecoration(labelText: 'Speaker Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _roleController,
                decoration: const InputDecoration(labelText: 'Speaker Pin / Leadership Level'),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                value: _platform,
                decoration: const InputDecoration(labelText: 'Platform'),
                items: const [
                  DropdownMenuItem(value: 'Zoom', child: Text('Zoom')),
                  DropdownMenuItem(value: 'YouTube Live', child: Text('YouTube Live')),
                  DropdownMenuItem(value: 'Google Meet', child: Text('Google Meet')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _platform = val);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(labelText: 'Meeting Link (URL)'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Topic & Description'),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.trim().isEmpty) return;

                    final meeting = CompanyMeeting(
                      id: 'meet_${DateTime.now().microsecondsSinceEpoch}',
                      companyId: widget.companyId,
                      title: _titleController.text.trim(),
                      speaker: _speakerController.text.trim(),
                      role: _roleController.text.trim(),
                      dateTime: DateTime.now().add(const Duration(hours: 4)),
                      platform: _platform,
                      meetingUrl: _urlController.text.trim(),
                      description: _descController.text.trim(),
                      isLive: false,
                    );

                    widget.onAdd(meeting);
                    Navigator.pop(context);
                  },
                  child: const Text('Post Meeting to Company Commons'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
