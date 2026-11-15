import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';

void main() {
  test('MockSocialContentRepository provides company-scoped 7-day social posts', () async {
    final repo = MockSocialContentRepository();
    final posts = await repo.getPostsForCompany('herbalife');

    expect(posts.isNotEmpty, isTrue);
    expect(posts.any((p) => p.category == SocialPostCategory.mondayMotivation), isTrue);
    expect(posts.any((p) => p.category == SocialPostCategory.transformationTuesday), isTrue);
    expect(posts.every((p) => p.hashtags.isNotEmpty), isTrue);
  });

  test('MockSocialContentRepository returns post matching current day of week', () async {
    final repo = MockSocialContentRepository();
    final today = DateTime.now().weekday; // 1 = Mon, 7 = Sun
    final post = await repo.getRecommendedPostForDay('herbalife', today);

    expect(post, isNotNull);
    expect(post!.dayOfWeek, today);
  });
}
