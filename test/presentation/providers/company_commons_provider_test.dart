import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_company_commons_repository.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';

void main() {
  test('CompanyCommonsProvider loads company-scoped offers and meetings', () async {
    final repo = MockCompanyCommonsRepository();
    final provider = CompanyCommonsProvider(repo);
    await provider.setSelectedCompany('herbalife');

    expect(provider.offers.isNotEmpty, isTrue);
    expect(provider.meetings.isNotEmpty, isTrue);
    expect(provider.offers.every((o) => o.companyId == 'herbalife'), isTrue);
    expect(provider.meetings.every((m) => m.companyId == 'herbalife'), isTrue);
  });

  test('CompanyCommonsProvider switches company and refreshes content', () async {
    final repo = MockCompanyCommonsRepository();
    final provider = CompanyCommonsProvider(repo);
    await provider.setSelectedCompany('vestige');

    expect(provider.selectedCompanyId, 'vestige');
    expect(provider.offers.every((o) => o.companyId == 'vestige'), isTrue);
  });
}
