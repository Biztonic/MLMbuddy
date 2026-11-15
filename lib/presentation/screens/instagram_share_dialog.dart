import 'package:flutter/material.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/core/utils/instagram_helper.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';

class InstagramShareDialog extends StatefulWidget {
  final SocialPost post;
  final String distributorName;
  final Function(String postId) onPublished;

  const InstagramShareDialog({
    super.key,
    required this.post,
    required this.distributorName,
    required this.onPublished,
  });

  @override
  State<InstagramShareDialog> createState() => _InstagramShareDialogState();
}

class _InstagramShareDialogState extends State<InstagramShareDialog> {
  late TextEditingController _captionController;

  @override
  void initState() {
    super.initState();
    final compiled = widget.post.compileCaption(distributorName: widget.distributorName);
    _captionController = TextEditingController(text: compiled);
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surfaceColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Dialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
      backgroundColor: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.camera_alt_rounded, color: AppColors.instagram, size: 22),
                      SizedBox(width: 8),
                      Text('Instagram Post Studio', style: AppTypography.titleLarge),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Visual Creative Mockup
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.roundedLg,
                  color: AppColors.slate900,
                  image: DecorationImage(
                    image: NetworkImage(widget.post.mediaUrl),
                    fit: BoxFit.cover,
                    onError: (_, __) {},
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.roundedLg,
                        gradient: LinearGradient(
                          colors: [Colors.black.withAlpha(150), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Text(
                        widget.post.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              const Text('Generated Caption & Viral Hashtags', style: AppTypography.titleMedium),
              const SizedBox(height: 4),
              const Text(
                'Includes your custom booking link and hashtags to maximize reach.',
                style: TextStyle(color: AppColors.slate500, fontSize: 12),
              ),
              const SizedBox(height: AppSpacing.sm),

              TextField(
                controller: _captionController,
                maxLines: 6,
                decoration: InputDecoration(
                  fillColor: Theme.of(context).brightness == Brightness.dark ? AppColors.slate800 : AppColors.slate100,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: AppRadius.roundedMd, borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.instagram,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
                  ),
                  icon: const Icon(Icons.content_copy_rounded, size: 18),
                  label: const Text(
                    'Copy Caption & Launch Instagram',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () async {
                    final caption = _captionController.text.trim();
                    final launched = await InstagramHelper.copyAndLaunchInstagram(caption);
                    widget.onPublished(widget.post.id);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          launched
                              ? 'Caption copied to clipboard! Opening Instagram...'
                              : 'Caption copied to clipboard! Please open Instagram to paste.',
                        ),
                        backgroundColor: AppColors.instagram,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
