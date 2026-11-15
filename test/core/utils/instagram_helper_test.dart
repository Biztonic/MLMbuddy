import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/utils/instagram_helper.dart';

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
}
