import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';

void main() {
  test('SocialContentProvider loads posts and identifies today recommended post', () async {
    final repo = MockSocialContentRepository();
    final provider = SocialContentProvider(repo);
    await provider.loadPosts('herbalife');

    expect(provider.posts.isNotEmpty, isTrue);
    expect(provider.todayPost, isNotNull);
    expect(provider.todayPost!.dayOfWeek, DateTime.now().weekday);
  });

  test('SocialContentProvider marks post as published and tracks daily social DMO', () async {
    final repo = MockSocialContentRepository();
    final provider = SocialContentProvider(repo);
    await provider.loadPosts('herbalife');

    final post = provider.todayPost!;
    expect(provider.isDailyPostPublished, isFalse);

    await provider.markAsPublished(post.id);
    expect(provider.isDailyPostPublished, isTrue);
    expect(provider.postsPublishedToday, 1);

    // Re-loading posts retains published status
    await provider.loadPosts('herbalife');
    expect(provider.isDailyPostPublished, isTrue);
    expect(provider.postsPublishedToday, 1);
  });
}
