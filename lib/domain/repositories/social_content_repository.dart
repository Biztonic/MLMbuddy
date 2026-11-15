import 'package:mlmbuddy/domain/models/social_post.dart';

abstract class SocialContentRepository {
  Future<List<SocialPost>> getPostsForCompany(String companyId);
  Future<SocialPost?> getRecommendedPostForDay(String companyId, int dayOfWeek);
  Future<void> markPostPublished(String postId);
}
