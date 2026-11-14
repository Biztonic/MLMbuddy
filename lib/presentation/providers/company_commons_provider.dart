import 'package:flutter/foundation.dart';
import 'package:mlmbuddy/domain/models/company_meeting.dart';
import 'package:mlmbuddy/domain/models/company_offer.dart';
import 'package:mlmbuddy/domain/models/mlm_company.dart';
import 'package:mlmbuddy/domain/repositories/company_commons_repository.dart';

class CompanyCommonsProvider extends ChangeNotifier {
  final CompanyCommonsRepository _repository;

  List<MlmCompany> _companies = [];
  String _selectedCompanyId = 'herbalife';
  List<CompanyOffer> _offers = [];
  List<CompanyMeeting> _meetings = [];
  bool _isLoading = false;

  CompanyCommonsProvider(this._repository) {
    _init();
  }

  List<MlmCompany> get companies => _companies;
  String get selectedCompanyId => _selectedCompanyId;
  List<CompanyOffer> get offers => _offers;
  List<CompanyMeeting> get meetings => _meetings;
  bool get isLoading => _isLoading;

  MlmCompany? get currentCompany {
    try {
      return _companies.firstWhere((c) => c.id == _selectedCompanyId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();
    _companies = await _repository.getCompanies();
    await _loadCompanyContent();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setSelectedCompany(String companyId) async {
    _selectedCompanyId = companyId;
    _isLoading = true;
    notifyListeners();
    await _loadCompanyContent();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadCompanyContent() async {
    _offers = await _repository.getOffers(_selectedCompanyId);
    _meetings = await _repository.getMeetings(_selectedCompanyId);
  }

  Future<void> addOffer(CompanyOffer offer) async {
    await _repository.addOffer(offer);
    await _loadCompanyContent();
    notifyListeners();
  }

  Future<void> addMeeting(CompanyMeeting meeting) async {
    await _repository.addMeeting(meeting);
    await _loadCompanyContent();
    notifyListeners();
  }
}
