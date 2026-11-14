import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/mlm_company.dart';

class CompanySelectorSheet extends StatelessWidget {
  final List<MlmCompany> companies;
  final String selectedCompanyId;
  final Function(String companyId) onSelect;

  const CompanySelectorSheet({
    super.key,
    required this.companies,
    required this.selectedCompanyId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Your MLM Company', style: AppTypography.titleLarge),
                    Text(
                      'Unlocks brand-specific offers, training, and Zoom events',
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
            const SizedBox(height: AppSpacing.md),
            ...companies.map((company) {
              final isSelected = company.id == selectedCompanyId;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.indigo50 : AppColors.slate50,
                  borderRadius: AppRadius.roundedLg,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.slate200,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? AppColors.primary : AppColors.slate300,
                    child: Text(
                      company.name[0],
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.slate700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    company.name,
                    style: AppTypography.titleMedium.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.slate900,
                    ),
                  ),
                  subtitle: Text(
                    '${company.category} • "${company.tagLine}"',
                    style: AppTypography.bodySmall,
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    onSelect(company.id);
                    Navigator.pop(context);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
