import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/utils/instagram_helper.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';

void main() {
  test('InstagramHelper formats caption with hashtags and provides intent URI', () {
    final caption = InstagramHelper.buildPostCaption(
      message: 'Start your Monday with high energy and proper nutrition!',
      hashtags: ['#HealthyHabits', '#MorningRoutine', '#WellnessGoals'],
      distributorName: 'Alex',
    );

    expect(caption, contains('Start your Monday'));
    expect(caption, contains('#HealthyHabits'));
    expect(caption, contains('Alex'));
  });

  test('InstagramHelper returns valid Instagram URI schemes', () {
    final storyUri = InstagramHelper.buildInstagramStoryUri();
    expect(storyUri.scheme, 'instagram');
    expect(storyUri.host, 'camera');

    final webFallback = InstagramHelper.buildInstagramWebUri();
    expect(webFallback.scheme, 'https');
    expect(webFallback.host, 'www.instagram.com');
  });

  test('SocialPost compileCaption delegates cleanly to InstagramHelper format', () {
    const post = SocialPost(
      id: 'test_post_1',
      companyId: 'herbalife',
      dayOfWeek: 1,
      category: SocialPostCategory.mondayMotivation,
      title: 'Monday Title',
      hook: 'Great Monday!',
      bodyTemplate: 'Time to crush goals.',
      callToAction: 'Book with me today.',
      hashtags: ['#Monday', '#Goals'],
      mediaUrl: 'https://example.com/img.jpg',
      suggestedTime: '09:00 AM',
    );

    final caption = post.compileCaption(distributorName: 'rohan_fit');
    expect(caption, contains('Great Monday!'));
    expect(caption, contains('Time to crush goals.'));
    expect(caption, contains('Book with me today.'));
    expect(caption, contains('https://mlmbuddy.app/book/@rohan_fit'));
    expect(caption, contains('#Monday #Goals'));
  });
}
