import 'package:mlmbuddy/domain/models/company_meeting.dart';
import 'package:mlmbuddy/domain/models/company_offer.dart';
import 'package:mlmbuddy/domain/models/mlm_company.dart';

abstract class CompanyCommonsRepository {
  Future<List<MlmCompany>> getCompanies();
  Future<List<CompanyOffer>> getOffers(String companyId);
  Future<List<CompanyMeeting>> getMeetings(String companyId);
  Future<void> addOffer(CompanyOffer offer);
  Future<void> addMeeting(CompanyMeeting meeting);
}
