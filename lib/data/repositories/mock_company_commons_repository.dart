import 'package:mlmbuddy/domain/models/company_meeting.dart';
import 'package:mlmbuddy/domain/models/company_offer.dart';
import 'package:mlmbuddy/domain/models/mlm_company.dart';
import 'package:mlmbuddy/domain/repositories/company_commons_repository.dart';

class MockCompanyCommonsRepository implements CompanyCommonsRepository {
  final List<MlmCompany> _companies = [
    const MlmCompany(
      id: 'herbalife',
      name: 'Herbalife Nutrition',
      tagLine: 'Making the world healthier and happier',
      category: 'Health, Wellness & Weight Management',
    ),
    const MlmCompany(
      id: 'vestige',
      name: 'Vestige Marketing',
      tagLine: 'Wish You Wellth',
      category: 'Health Supplements & Personal Care',
    ),
    const MlmCompany(
      id: 'amway',
      name: 'Amway',
      tagLine: 'Helping people live better, healthier lives',
      category: 'Nutrition, Beauty & Home Care',
    ),
    const MlmCompany(
      id: 'modicare',
      name: 'Modicare',
      tagLine: 'Azadi for Every Indian',
      category: 'FMCG, Wellness & Cosmetics',
    ),
    const MlmCompany(
      id: 'forever',
      name: 'Forever Living Products',
      tagLine: 'The Aloe Vera Company',
      category: 'Aloe Vera & Bee Products',
    ),
  ];

  final List<CompanyOffer> _offers = [];
  final List<CompanyMeeting> _meetings = [];

  MockCompanyCommonsRepository() {
    _seedCommons();
  }

  void _seedCommons() {
    final now = DateTime.now();

    // Herbalife Offers
    _offers.addAll([
      CompanyOffer(
        id: 'offer-hl-1',
        companyId: 'herbalife',
        title: '30-Day Breakfast Challenge Kit',
        description: 'Formula 1 Shake (Kulfi/Mango) + Personalized Protein Powder + Afresh Energy Drink bundle with complimentary shaker.',
        discountTag: 'SAVE 20%',
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
        validUntil: now.add(const Duration(days: 14)),
        shareCount: 142,
        suggestedScript: 'Hey [Name], our 30-Day Healthy Breakfast Challenge kicked off today! Check out this kit to feel more energized all morning:',
      ),
      CompanyOffer(
        id: 'offer-hl-2',
        companyId: 'herbalife',
        title: 'Skin Glow Collagen Booster Combo',
        description: 'Herbalife Skin Booster with Hydrolyzed Fish Collagen and Vitamins C & B complex. Limited festive edition pack.',
        discountTag: 'BUY 2 GET 1',
        imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=600&q=80',
        validUntil: now.add(const Duration(days: 7)),
        shareCount: 89,
        suggestedScript: 'Hi [Name]! Have you seen our new hydrolyzed collagen booster? Skin glow in 30 days:',
      ),
      // Vestige Offers
      CompanyOffer(
        id: 'offer-ves-1',
        companyId: 'vestige',
        title: 'Immunity Shield Health Pack',
        description: 'Spirulina, Noni, and Aloe Vera capsule combo pack with extra PV/BV bonus for distributors.',
        discountTag: '15% EXTRA PV',
        imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=600&q=80',
        validUntil: now.add(const Duration(days: 20)),
        shareCount: 95,
        suggestedScript: 'Hi [Name], boost your daily immunity naturally with our certified organic trio bundle:',
      ),
    ]);

    // Meetings & Webinars
    _meetings.addAll([
      CompanyMeeting(
        id: 'meet-hl-1',
        companyId: 'herbalife',
        title: 'Mega Wellness & Business Opportunity Seminar',
        speaker: 'Dr. Sunil Mehta (President\'s Team)',
        role: 'Senior Executive Leader & Nutritionist',
        dateTime: now.add(const Duration(hours: 3)),
        platform: 'Zoom',
        meetingUrl: 'https://zoom.us/j/81234567890',
        description: 'Discover how 2 hours/day can build financial freedom with healthy nutrition habits. Bring your prospective recruits!',
        isLive: true,
      ),
      CompanyMeeting(
        id: 'meet-hl-2',
        companyId: 'herbalife',
        title: 'Product Masterclass: Digestive Health & Cleansing',
        speaker: 'Dr. Ananya Rao',
        role: 'Advisory Board Member',
        dateTime: now.add(const Duration(days: 2, hours: 4)),
        platform: 'YouTube Live',
        meetingUrl: 'https://youtube.com/live/wellness-demo',
        description: 'In-depth clinical look at Active Fiber Complex and Simply Probiotic benefits for active adults.',
      ),
      CompanyMeeting(
        id: 'meet-ves-1',
        companyId: 'vestige',
        title: 'Success Summit: Blueprint to Crown Director',
        speaker: 'Ramesh Balasubramanian',
        role: 'Universal Crown Director',
        dateTime: now.add(const Duration(days: 1, hours: 2)),
        platform: 'Zoom',
        meetingUrl: 'https://zoom.us/j/98765432100',
        description: 'Actionable goal-setting and downline recruitment strategies for the upcoming financial quarter.',
      ),
    ]);
  }

  @override
  Future<List<MlmCompany>> getCompanies() async {
    return _companies;
  }

  @override
  Future<List<CompanyOffer>> getOffers(String companyId) async {
    return _offers.where((o) => o.companyId == companyId).toList();
  }

  @override
  Future<List<CompanyMeeting>> getMeetings(String companyId) async {
    return _meetings.where((m) => m.companyId == companyId).toList();
  }

  @override
  Future<void> addOffer(CompanyOffer offer) async {
    _offers.insert(0, offer);
  }

  @override
  Future<void> addMeeting(CompanyMeeting meeting) async {
    _meetings.insert(0, meeting);
  }
}
