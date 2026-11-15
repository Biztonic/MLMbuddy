import 'package:mlmbuddy/domain/models/social_post.dart';
import 'package:mlmbuddy/domain/repositories/social_content_repository.dart';

class MockSocialContentRepository implements SocialContentRepository {
  final List<SocialPost> _posts = [];

  MockSocialContentRepository() {
    _seedPosts();
  }

  void _seedPosts() {
    _posts.addAll([
      // Monday Motivation (Day 1)
      const SocialPost(
        id: 'post-mon-1',
        companyId: 'herbalife',
        dayOfWeek: 1,
        category: SocialPostCategory.mondayMotivation,
        title: 'Monday Mindset: Clean Nutrition & Focus',
        hook: '⚡ You do not need a new year to start fresh—you just need a Monday.',
        bodyTemplate: 'Starting week strong with 24g of high quality plant protein and natural green tea antioxidants. Energy levels are peaking, zero midday brain fog.',
        callToAction: 'Drop a "READY" below or message me to start your customized 30-Day Breakfast program this week!',
        hashtags: ['#MondayMotivation', '#HerbalifeNutrition', '#HealthyActiveLifestyle', '#MorningRoutine', '#CleanEating'],
        mediaUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '08:30 AM',
      ),
      // Transformation Tuesday (Day 2)
      const SocialPost(
        id: 'post-tue-1',
        companyId: 'herbalife',
        dayOfWeek: 2,
        category: SocialPostCategory.transformationTuesday,
        title: 'Transformation Story: -8kg in 60 Days',
        hook: '🔥 Small daily disciplines lead to massive 60-day results!',
        bodyTemplate: 'Shoutout to Sneha who replaced her sugary morning chai with our shake combo. Lost 8kg, dropped 2 waist sizes, and gained unstoppable confidence.',
        callToAction: 'Ready for your own before-and-after story? Tap the link to book your free 1-on-1 wellness evaluation.',
        hashtags: ['#TransformationTuesday', '#WeightLossJourney', '#ConsistencyWins', '#BeforeAndAfter', '#WellnessCoach'],
        mediaUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '12:30 PM',
      ),
      // Wellness Wednesday (Day 3)
      const SocialPost(
        id: 'post-wed-1',
        companyId: 'herbalife',
        dayOfWeek: 3,
        category: SocialPostCategory.wellnessWednesday,
        title: 'Digestive Health & Hydration Secrets',
        hook: '💧 75% of people are chronically dehydrated without realizing it.',
        bodyTemplate: 'Drinking enough water isn’t just about thirst—it powers your metabolism, clears your skin, and curbs junk cravings. Add a splash of Herbal Aloe for optimal gut balance.',
        callToAction: 'How many liters have you had today? Comment your water count below! 👇',
        hashtags: ['#WellnessWednesday', '#GutHealth', '#HydrationGoals', '#AloeVera', '#NutritionTips'],
        mediaUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '03:00 PM',
      ),
      // Opportunity Thursday (Day 4)
      const SocialPost(
        id: 'post-thu-1',
        companyId: 'herbalife',
        dayOfWeek: 4,
        category: SocialPostCategory.opportunityThursday,
        title: 'Financial Independence: 2 Hours a Day',
        hook: '💼 What if you spent the 2 hours you spend scrolling social media building an extra stream of income?',
        bodyTemplate: 'Direct selling lets you build a flexible health and mentorship business from your smartphone. No inventory hoarding, no 9-to-5 boss.',
        callToAction: 'Our leadership team is hosting a private live Zoom webinar tonight. DM me "OPPORTUNITY" for the access pass!',
        hashtags: ['#WorkFromPhone', '#SideHustlePro', '#DirectSelling', '#PassiveIncome', '#EntrepreneurMindset'],
        mediaUrl: 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '06:30 PM',
      ),
      // Festive Friday (Day 5)
      const SocialPost(
        id: 'post-fri-1',
        companyId: 'herbalife',
        dayOfWeek: 5,
        category: SocialPostCategory.festiveFriday,
        title: 'Weekend Flash Offer: Immunity & Collagen Pack',
        hook: '🎁 Exclusive Flash Offer for my community this weekend!',
        bodyTemplate: 'Order our Festive Collagen Booster + Afresh Energy bundle before Sunday midnight and get a complimentary shaker bottle and customized meal guide.',
        callToAction: 'Limited to the first 10 orders! Click the link in bio to claim your discount.',
        hashtags: ['#FridayVibes', '#SpecialOffer', '#CollagenGlow', '#HealthyLiving', '#BundleDeal'],
        mediaUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '07:00 PM',
      ),
      // Weekend Challenge (Day 6)
      const SocialPost(
        id: 'post-sat-1',
        companyId: 'herbalife',
        dayOfWeek: 6,
        category: SocialPostCategory.weekendChallenge,
        title: 'Saturday Sweat & 10,000 Steps Challenge',
        hook: '👟 Weekend calories don’t count? Actually, weekend consistency is what separates winners.',
        bodyTemplate: 'Lacing up for our team 10k steps community challenge. Grab a friend, stay hydrated, and fuel up with lean protein.',
        callToAction: 'Who is hitting their workout today? Drop a 🏃‍♂️ in the comments!',
        hashtags: ['#WeekendWorkout', '#10000Steps', '#HealthyActiveLifestyle', '#SweatSession', '#FitnessCommunity'],
        mediaUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '09:00 AM',
      ),
      // Community Sunday (Day 7)
      const SocialPost(
        id: 'post-sun-1',
        companyId: 'herbalife',
        dayOfWeek: 7,
        category: SocialPostCategory.communitySunday,
        title: 'Sunday Meal Prep & Goal Setting',
        hook: '🌱 Failing to plan is planning to fail.',
        bodyTemplate: 'Spend 20 minutes tonight prepping your breakfast shakes and scheduling your workouts for the week ahead. Your future self will thank you on Friday.',
        callToAction: 'Let’s crush this week together. Tap my booking link to lock in your consultation slot for the upcoming week!',
        hashtags: ['#SundayReset', '#MealPrepSunday', '#GoalSetting', '#MindsetMatters', '#NewWeekNewGoals'],
        mediaUrl: 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '06:00 PM',
      ),

      // Vestige Posts
      const SocialPost(
        id: 'post-vestige-mon-1',
        companyId: 'vestige',
        dayOfWeek: 1,
        category: SocialPostCategory.mondayMotivation,
        title: 'Vestige Morning Immunity: Spirulina Boost',
        hook: '🌿 Natural vitality begins with pure green nutrition.',
        bodyTemplate: 'Supercharge your mornings with Vestige Spirulina—nature’s richest source of organic protein, iron, and daily antioxidants. Keep your family energetic all day.',
        callToAction: 'Message me or tap the link to get your monthly wellness pack!',
        hashtags: ['#VestigeMarketing', '#VestigeSpirulina', '#DailyWellness', '#HealthyLiving', '#ImmunityBoost'],
        mediaUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '08:30 AM',
      ),
      const SocialPost(
        id: 'post-vestige-thu-1',
        companyId: 'vestige',
        dayOfWeek: 4,
        category: SocialPostCategory.opportunityThursday,
        title: 'Vestige Atmanirbhar Success Plan',
        hook: '🚀 Build financial freedom on your own terms with India’s leading direct selling team.',
        bodyTemplate: 'Learn how thousands of passionate entrepreneurs are building passive monthly royalty income with Vestige products. Zero inventory risk, full mentoring.',
        callToAction: 'DM "VESTIGE" or book a 15-minute business orientation with me today!',
        hashtags: ['#VestigeSuccess', '#AtmanirbharPlan', '#DirectSellingIndia', '#PassiveIncome', '#Entrepreneurship'],
        mediaUrl: 'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '07:00 PM',
      ),

      // Amway Posts
      const SocialPost(
        id: 'post-amway-mon-1',
        companyId: 'amway',
        dayOfWeek: 1,
        category: SocialPostCategory.mondayMotivation,
        title: 'Amway Nutrilite: Optimal Health Daily',
        hook: '🌱 From seed to supplement, pure plant power in every tablet.',
        bodyTemplate: 'Fuel your active lifestyle with Nutrilite All Plant Protein and Daily Multivitamins. Certified organic farming with clinical science.',
        callToAction: 'Book your free nutritional assessment today through the link in my bio!',
        hashtags: ['#AmwayNutrilite', '#OptimalHealth', '#PlantBasedProtein', '#LiveHealthy', '#NutriliteDaily'],
        mediaUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '08:30 AM',
      ),
      const SocialPost(
        id: 'post-amway-thu-1',
        companyId: 'amway',
        dayOfWeek: 4,
        category: SocialPostCategory.opportunityThursday,
        title: 'Amway Business Owner Journey',
        hook: '💼 Partner with the world’s #1 direct selling enterprise.',
        bodyTemplate: 'Step into global entrepreneurship with world-class nutrition, beauty, and home essentials. Be your own boss with proven training.',
        callToAction: 'Tap my link to discover how you can start your ABO journey this week!',
        hashtags: ['#AmwayOpportunity', '#BeYourOwnBoss', '#EntrepreneurLifestyle', '#GlobalBusiness', '#ABO'],
        mediaUrl: 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '07:00 PM',
      ),

      // General Direct Selling Posts
      const SocialPost(
        id: 'post-gen-wed-1',
        companyId: 'general',
        dayOfWeek: 3,
        category: SocialPostCategory.wellnessWednesday,
        title: 'Consistency Beats Motivation Every Time',
        hook: '💡 1% better every single day creates 37x growth in a year.',
        bodyTemplate: 'Stay hydrated, keep moving, and feed your mind with inspiring ideas. Small habits compound into extraordinary health and wealth.',
        callToAction: 'Double tap if you are committed to your weekly goals!',
        hashtags: ['#DailyHabits', '#GrowthMindset', '#SelfImprovement', '#WellnessJourney', '#DisciplineEqualsFreedom'],
        mediaUrl: 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?auto=format&fit=crop&w=800&q=80',
        suggestedTime: '01:00 PM',
      ),
    ]);
  }

  @override
  Future<List<SocialPost>> getPostsForCompany(String companyId) async {
    return _posts.where((p) => p.companyId == companyId || p.companyId == 'general').toList();
  }

  @override
  Future<SocialPost?> getRecommendedPostForDay(String companyId, int dayOfWeek) async {
    final companyPosts = await getPostsForCompany(companyId);
    try {
      return companyPosts.firstWhere((p) => p.dayOfWeek == dayOfWeek);
    } catch (_) {
      return companyPosts.isNotEmpty ? companyPosts.first : null;
    }
  }

  @override
  Future<void> markPostPublished(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(isPublishedToday: true);
    }
  }
}
