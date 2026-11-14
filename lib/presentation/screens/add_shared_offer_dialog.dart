import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/company_offer.dart';

class AddSharedOfferDialog extends StatefulWidget {
  final String companyId;
  final Function(CompanyOffer offer) onAdd;

  const AddSharedOfferDialog({super.key, required this.companyId, required this.onAdd});

  @override
  State<AddSharedOfferDialog> createState() => _AddSharedOfferDialogState();
}

class _AddSharedOfferDialogState extends State<AddSharedOfferDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _discountController = TextEditingController(text: 'SAVE 20%');
  final _scriptController = TextEditingController(text: 'Hi [Name], check out this exciting offer:');

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _discountController.dispose();
    _scriptController.dispose();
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
                  const Text('Post Company Offer', style: AppTypography.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Offer Title'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Product Details & Bundle Description'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _discountController,
                decoration: const InputDecoration(labelText: 'Badge Tag (e.g. 20% OFF, BUY 1 GET 1)'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _scriptController,
                decoration: const InputDecoration(labelText: 'Suggested WhatsApp Message'),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.trim().isEmpty) return;

                    final offer = CompanyOffer(
                      id: 'offer_${DateTime.now().microsecondsSinceEpoch}',
                      companyId: widget.companyId,
                      title: _titleController.text.trim(),
                      description: _descController.text.trim(),
                      discountTag: _discountController.text.trim(),
                      imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
                      validUntil: DateTime.now().add(const Duration(days: 14)),
                      suggestedScript: _scriptController.text.trim(),
                    );

                    widget.onAdd(offer);
                    Navigator.pop(context);
                  },
                  child: const Text('Publish Offer to Team Commons'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
