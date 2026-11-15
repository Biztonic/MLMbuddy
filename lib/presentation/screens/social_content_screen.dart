import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/screens/instagram_share_dialog.dart';
import 'package:mlmbuddy/presentation/widgets/social_post_card.dart';

class SocialContentScreen extends StatelessWidget {
  const SocialContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final social = context.watch<SocialContentProvider>();
    final todayPost = social.todayPost;
    final allPosts = social.filteredPosts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Instagram & Social Content Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Content Plan',
            onPressed: () => social.loadPosts(social.companyId),
          ),
        ],
      ),
      body: social.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Header for Today's Recommended Post
                  if (todayPost != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome_rounded, color: AppColors.instagram, size: 18),
                              SizedBox(width: 6),
                              Text('Today\'s Post', style: AppTypography.titleLarge),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.instagram.withAlpha(20),
                              borderRadius: AppRadius.roundedFull,
                            ),
                            child: Text(
                              social.isDailyPostPublished ? 'PUBLISHED TODAY' : 'READY TO SHARE',
                              style: AppTypography.label.copyWith(color: AppColors.instagram),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SocialPostCard(
                      post: todayPost,
                      isFeatured: true,
                      onShare: () => _openShareDialog(context, todayPost, social),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // 7-Day Strategy Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('7-Day Content Schedule', style: AppTypography.titleLarge),
                        Text(
                          '${allPosts.length} Prompts',
                          style: const TextStyle(color: AppColors.slate500, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All Schedule'),
                          selected: social.selectedCategory == null,
                          onSelected: (_) => social.setCategoryFilter(null),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('⚡ Motivation'),
                          selected: social.selectedCategory == SocialPostCategory.mondayMotivation,
                          onSelected: (_) => social.setCategoryFilter(
                            social.selectedCategory == SocialPostCategory.mondayMotivation
                                ? null
                                : SocialPostCategory.mondayMotivation,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('🔥 Transformation'),
                          selected: social.selectedCategory == SocialPostCategory.transformationTuesday,
                          onSelected: (_) => social.setCategoryFilter(
                            social.selectedCategory == SocialPostCategory.transformationTuesday
                                ? null
                                : SocialPostCategory.transformationTuesday,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('💼 Opportunity'),
                          selected: social.selectedCategory == SocialPostCategory.opportunityThursday,
                          onSelected: (_) => social.setCategoryFilter(
                            social.selectedCategory == SocialPostCategory.opportunityThursday
                                ? null
                                : SocialPostCategory.opportunityThursday,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Full Schedule List
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: allPosts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final post = allPosts[index];
                      return SocialPostCard(
                        post: post,
                        isFeatured: false,
                        onShare: () => _openShareDialog(context, post, social),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  void _openShareDialog(BuildContext context, SocialPost post, SocialContentProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => InstagramShareDialog(
        post: post,
        distributorName: provider.distributorName,
        onPublished: (id) => provider.markAsPublished(id),
      ),
    );
  }
}
