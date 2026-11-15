import 'package:mlmbuddy/core/utils/instagram_helper.dart';

enum SocialPostCategory {
  mondayMotivation,
  transformationTuesday,
  wellnessWednesday,
  opportunityThursday,
  festiveFriday,
  weekendChallenge,
  communitySunday,
}

class SocialPost {
  final String id;
  final String companyId;
  final int dayOfWeek; // 1 = Mon, 7 = Sun
  final SocialPostCategory category;
  final String title;
  final String hook;
  final String bodyTemplate;
  final String callToAction;
  final List<String> hashtags;
  final String mediaUrl;
  final String suggestedTime;
  final bool isPublishedToday;

  const SocialPost({
    required this.id,
    required this.companyId,
    required this.dayOfWeek,
    required this.category,
    required this.title,
    required this.hook,
    required this.bodyTemplate,
    required this.callToAction,
    required this.hashtags,
    required this.mediaUrl,
    required this.suggestedTime,
    this.isPublishedToday = false,
  });

  String compileCaption({required String distributorName, String? customLink}) {
    return InstagramHelper.buildPostCaption(
      message: '$hook\n\n$bodyTemplate\n\n$callToAction',
      hashtags: hashtags,
      distributorName: distributorName,
      bookingLink: customLink,
    );
  }

  SocialPost copyWith({
    String? id,
    String? companyId,
    int? dayOfWeek,
    SocialPostCategory? category,
    String? title,
    String? hook,
    String? bodyTemplate,
    String? callToAction,
    List<String>? hashtags,
    String? mediaUrl,
    String? suggestedTime,
    bool? isPublishedToday,
  }) {
    return SocialPost(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      category: category ?? this.category,
      title: title ?? this.title,
      hook: hook ?? this.hook,
      bodyTemplate: bodyTemplate ?? this.bodyTemplate,
      callToAction: callToAction ?? this.callToAction,
      hashtags: hashtags ?? this.hashtags,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      suggestedTime: suggestedTime ?? this.suggestedTime,
      isPublishedToday: isPublishedToday ?? this.isPublishedToday,
    );
  }
}
