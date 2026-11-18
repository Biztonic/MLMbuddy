import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

class ContactImportSheet extends StatefulWidget {
  final Function(List<RawPhoneContact> selected, WarmthLevel warmth, FocusArea focus) onImport;

  const ContactImportSheet({super.key, required this.onImport});

  static Future<void> show(
    BuildContext context, {
    required Function(List<RawPhoneContact> selected, WarmthLevel warmth, FocusArea focus) onImport,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ContactImportSheet(onImport: onImport),
    );
  }

  @override
  State<ContactImportSheet> createState() => _ContactImportSheetState();
}

class _ContactImportSheetState extends State<ContactImportSheet> {
  WarmthLevel _selectedWarmth = WarmthLevel.hot;
  FocusArea _selectedFocus = FocusArea.product;
  String _searchQuery = '';

  // Realistic phone address book entries with metadata tags matching Stitch screen
  final List<Map<String, dynamic>> _deviceContacts = [
    {
      'contact': const RawPhoneContact(name: 'Sunita Mehra', phone: '+91 99001 12233', email: 'sunita@example.com'),
      'tag': 'Matched',
      'isWhatsApp': true,
    },
    {
      'contact': const RawPhoneContact(name: 'Karan Malhotra', phone: '+91 98112 23344', email: 'karan@example.com'),
      'tag': 'Recently added',
      'isWhatsApp': true,
    },
    {
      'contact': const RawPhoneContact(name: 'Neelam Aggarwal', phone: '+91 97223 34455', email: 'neelam@example.com'),
      'tag': 'WhatsApp user',
      'isWhatsApp': true,
    },
    {
      'contact': const RawPhoneContact(name: 'Manish Pandey', phone: '+91 96334 45566', email: 'manish@example.com'),
      'tag': 'New lead',
      'isWhatsApp': false,
    },
    {
      'contact': const RawPhoneContact(name: 'Pooja Bhatia', phone: '+91 95445 56677', email: 'pooja@example.com'),
      'tag': 'Matched',
      'isWhatsApp': true,
    },
    {
      'contact': const RawPhoneContact(name: 'Rahul Deshmukh', phone: '+91 94556 67788', email: 'rahul@example.com'),
      'tag': 'WhatsApp user',
      'isWhatsApp': true,
    },
    {
      'contact': const RawPhoneContact(name: 'Divya Sen', phone: '+91 93667 78899', email: 'divya@example.com'),
      'tag': 'Recently added',
      'isWhatsApp': false,
    },
    {
      'contact': const RawPhoneContact(name: 'Abhishek Saxena', phone: '+91 92778 89900', email: 'abhishek@example.com'),
      'tag': 'Matched',
      'isWhatsApp': true,
    },
  ];

  late final Set<String> _selectedPhones;

  @override
  void initState() {
    super.initState();
    // Default select first 3 contacts matching Stitch preview
    _selectedPhones = {
      '+91 99001 12233',
      '+91 98112 23344',
      '+91 97223 34455',
    };
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  List<Map<String, dynamic>> get _filteredEntries {
    if (_searchQuery.isEmpty) return _deviceContacts;
    final q = _searchQuery.toLowerCase();
    return _deviceContacts.where((entry) {
      final c = entry['contact'] as RawPhoneContact;
      return c.name.toLowerCase().contains(q) || c.phone.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entries = _filteredEntries;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate700 : AppColors.slate300,
                  borderRadius: AppRadius.roundedFull,
                ),
              ),
              const SizedBox(height: 12),

              // Header Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: AppRadius.roundedMd,
                      ),
                      child: const Icon(
                        Icons.contacts_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Import from Address Book',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            'Sync contacts directly to your Pure List pipeline',
                            style: TextStyle(
                              color: AppColors.slate500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark ? AppColors.slate800 : AppColors.slate100,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search device contacts...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: isDark ? AppColors.slate800 : AppColors.slate100,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.roundedLg,
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Preset Controls Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    // Default Warmth
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Default Warmth:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.slate400 : AppColors.slate600,
                          ),
                        ),
                        Row(
                          children: [
                            _ChoicePill(
                              label: '🔥 Hot',
                              isSelected: _selectedWarmth == WarmthLevel.hot,
                              selectedBg: AppColors.hotLeadContainer,
                              selectedFg: AppColors.onHotLead,
                              onTap: () => setState(() => _selectedWarmth = WarmthLevel.hot),
                            ),
                            const SizedBox(width: 6),
                            _ChoicePill(
                              label: '☀️ Warm',
                              isSelected: _selectedWarmth == WarmthLevel.warm,
                              selectedBg: AppColors.warmLeadContainer,
                              selectedFg: AppColors.onWarmLead,
                              onTap: () => setState(() => _selectedWarmth = WarmthLevel.warm),
                            ),
                            const SizedBox(width: 6),
                            _ChoicePill(
                              label: '❄️ Cold',
                              isSelected: _selectedWarmth == WarmthLevel.cold,
                              selectedBg: AppColors.coldLeadContainer,
                              selectedFg: AppColors.onColdLead,
                              onTap: () => setState(() => _selectedWarmth = WarmthLevel.cold),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Focus Track
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Focus Track:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.slate400 : AppColors.slate600,
                          ),
                        ),
                        Row(
                          children: [
                            _ChoicePill(
                              label: '📦 Product Buyer',
                              isSelected: _selectedFocus == FocusArea.product,
                              selectedBg: AppColors.primaryContainer,
                              selectedFg: AppColors.primary,
                              onTap: () => setState(() => _selectedFocus = FocusArea.product),
                            ),
                            const SizedBox(width: 6),
                            _ChoicePill(
                              label: '💼 Business Recruit',
                              isSelected: _selectedFocus == FocusArea.business,
                              selectedBg: AppColors.primaryContainer,
                              selectedFg: AppColors.primary,
                              onTap: () => setState(() => _selectedFocus = FocusArea.business),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Device Contacts Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Device Contacts (${_selectedPhones.length} selected)',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () {
                        setState(() {
                          if (_selectedPhones.length == entries.length) {
                            _selectedPhones.clear();
                          } else {
                            _selectedPhones.addAll(entries.map((e) => (e['contact'] as RawPhoneContact).phone));
                          }
                        });
                      },
                      child: Text(
                        _selectedPhones.length == entries.length ? 'Select None' : 'Select All',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Scrollable List of Contacts
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    final contact = item['contact'] as RawPhoneContact;
                    final tag = item['tag'] as String;
                    final isWhatsApp = item['isWhatsApp'] as bool;
                    final isSelected = _selectedPhones.contains(contact.phone);

                    return InkWell(
                      borderRadius: AppRadius.roundedLg,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedPhones.remove(contact.phone);
                          } else {
                            _selectedPhones.add(contact.phone);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? (isSelected ? AppColors.primary.withAlpha(25) : AppColors.slate800)
                              : (isSelected ? AppColors.primaryContainer.withAlpha(50) : AppColors.slate50),
                          borderRadius: AppRadius.roundedLg,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary.withAlpha(100)
                                : (isDark ? AppColors.borderDark : AppColors.slate200),
                            width: isSelected ? 1.5 : 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Initials Avatar
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.slate700 : AppColors.slate200,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _initials(contact.name),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            // Name & Subtitle
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          contact.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isWhatsApp) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified_rounded,
                                          size: 14,
                                          color: AppColors.whatsAppDark,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${contact.phone} • $tag',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? AppColors.slate400 : AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Custom Rounded Checkbox
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : AppColors.slate400,
                                  width: 1.5,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Sticky Bottom Import CTA
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
                    ),
                    icon: const Icon(Icons.download_done_rounded, size: 20),
                    label: Text(
                      'Import ${_selectedPhones.length} Selected Contacts to Pure List',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    onPressed: _selectedPhones.isEmpty
                        ? null
                        : () {
                            final selected = _deviceContacts
                                .map((e) => e['contact'] as RawPhoneContact)
                                .where((c) => _selectedPhones.contains(c.phone))
                                .toList();
                            widget.onImport(selected, _selectedWarmth, _selectedFocus);
                            Navigator.pop(context);
                          },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final Color selectedFg;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.isSelected,
    required this.selectedBg,
    required this.selectedFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: AppRadius.roundedFull,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedBg
              : (isDark ? AppColors.slate800 : AppColors.slate100),
          borderRadius: AppRadius.roundedFull,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? selectedFg
                : (isDark ? AppColors.slate300 : AppColors.slate600),
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
