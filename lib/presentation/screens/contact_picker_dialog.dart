import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

class ContactPickerDialog extends StatefulWidget {
  final Function(List<RawPhoneContact> selected, WarmthLevel warmth, FocusArea focus) onImport;

  const ContactPickerDialog({super.key, required this.onImport});

  @override
  State<ContactPickerDialog> createState() => _ContactPickerDialogState();
}

class _ContactPickerDialogState extends State<ContactPickerDialog> {
  WarmthLevel _selectedWarmth = WarmthLevel.warm;
  FocusArea _selectedFocus = FocusArea.product;
  String _searchQuery = '';

  // Realistic phone address book entries
  final List<RawPhoneContact> _phoneContacts = [
    const RawPhoneContact(name: 'Sunita Mehra', phone: '+91 99001 12233', email: 'sunita@example.com'),
    const RawPhoneContact(name: 'Karan Malhotra', phone: '+91 98112 23344', email: 'karan@example.com'),
    const RawPhoneContact(name: 'Neelam Aggarwal', phone: '+91 97223 34455', email: 'neelam@example.com'),
    const RawPhoneContact(name: 'Manish Pandey', phone: '+91 96334 45566', email: 'manish@example.com'),
    const RawPhoneContact(name: 'Pooja Bhatia', phone: '+91 95445 56677', email: 'pooja@example.com'),
    const RawPhoneContact(name: 'Rahul Deshmukh', phone: '+91 94556 67788', email: 'rahul@example.com'),
    const RawPhoneContact(name: 'Divya Sen', phone: '+91 93667 78899', email: 'divya@example.com'),
    const RawPhoneContact(name: 'Abhishek Saxena', phone: '+91 92778 89900', email: 'abhishek@example.com'),
  ];

  final Set<String> _selectedPhoneNumbers = {};

  List<RawPhoneContact> get _filteredContacts {
    if (_searchQuery.isEmpty) return _phoneContacts;
    final q = _searchQuery.toLowerCase();
    return _phoneContacts.where((c) => c.name.toLowerCase().contains(q) || c.phone.contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Import Contacts', style: AppTypography.titleLarge),
                      Text(
                        'Select from phone address book',
                        style: TextStyle(color: AppColors.slate500, fontSize: 13),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search address book...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  filled: true,
                  fillColor: isDark ? AppColors.slate800 : AppColors.slate100,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.roundedMd,
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Tagging Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<WarmthLevel>(
                      value: _selectedWarmth,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Warmth',
                        isDense: true,
                        fillColor: isDark ? AppColors.slate800 : AppColors.slate100,
                        filled: true,
                        border: OutlineInputBorder(borderRadius: AppRadius.roundedMd, borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: WarmthLevel.hot, child: Text('🔥 Hot', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: WarmthLevel.warm, child: Text('☀️ Warm', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: WarmthLevel.cold, child: Text('❄️ Cold', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedWarmth = val);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<FocusArea>(
                      value: _selectedFocus,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Track',
                        isDense: true,
                        fillColor: isDark ? AppColors.slate800 : AppColors.slate100,
                        filled: true,
                        border: OutlineInputBorder(borderRadius: AppRadius.roundedMd, borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: FocusArea.product, child: Text('📦 Product', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: FocusArea.business, child: Text('💼 Business', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedFocus = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_selectedPhoneNumbers.length} contacts selected',
                    style: AppTypography.label.copyWith(color: AppColors.primary),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_selectedPhoneNumbers.length == _filteredContacts.length) {
                          _selectedPhoneNumbers.clear();
                        } else {
                          _selectedPhoneNumbers.addAll(_filteredContacts.map((c) => c.phone));
                        }
                      });
                    },
                    child: Text(
                      _selectedPhoneNumbers.length == _filteredContacts.length ? 'Deselect All' : 'Select All',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: _filteredContacts.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final contact = _filteredContacts[index];
                    final isSelected = _selectedPhoneNumbers.contains(contact.phone);
                    return CheckboxListTile(
                      value: isSelected,
                      dense: true,
                      title: Text(contact.name, style: AppTypography.bodyMedium),
                      subtitle: Text(contact.phone, style: AppTypography.bodySmall),
                      activeColor: AppColors.primary,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedPhoneNumbers.add(contact.phone);
                          } else {
                            _selectedPhoneNumbers.remove(contact.phone);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_task_rounded, size: 18),
                  label: Text('Import ${_selectedPhoneNumbers.length} to Pure List'),
                  onPressed: _selectedPhoneNumbers.isEmpty
                      ? null
                      : () {
                          final selected = _phoneContacts
                              .where((c) => _selectedPhoneNumbers.contains(c.phone))
                              .toList();
                          widget.onImport(selected, _selectedWarmth, _selectedFocus);
                          Navigator.pop(context);
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
