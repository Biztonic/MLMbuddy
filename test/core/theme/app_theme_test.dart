import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/theme/app_theme.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';

void main() {
  test('AppTheme generates valid Material 3 theme with brand tokens', () {
    final lightTheme = AppTheme.lightTheme;
    expect(lightTheme.useMaterial3, isTrue);
    expect(lightTheme.colorScheme.primary, AppColors.primary);
    expect(lightTheme.cardTheme.elevation, 0);

    final darkTheme = AppTheme.darkTheme;
    expect(darkTheme.useMaterial3, isTrue);
    expect(darkTheme.colorScheme.primary, AppColors.primaryLight);

    expect(AppSpacing.md, 16.0);
    expect(AppRadius.md, 12.0);
    expect(AppColors.hotLead, isNotNull);
    expect(AppColors.warmLead, isNotNull);
    expect(AppColors.coldLead, isNotNull);
  });
}
