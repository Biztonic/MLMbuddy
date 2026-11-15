import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class InstagramHelper {
  InstagramHelper._();

  static String buildPostCaption({
    required String message,
    required List<String> hashtags,
    required String distributorName,
    String? bookingLink,
  }) {
    final link = bookingLink ?? 'https://mlmbuddy.app/book/@$distributorName';
    return '$message\n\n💬 DM @$distributorName or tap link to book 1-on-1: $link\n\n${hashtags.join(' ')}';
  }

  static Uri buildInstagramStoryUri() {
    return Uri(scheme: 'instagram', host: 'camera');
  }

  static Uri buildInstagramShareUri() {
    return Uri(scheme: 'instagram', host: 'share');
  }

  static Uri buildInstagramWebUri() {
    return Uri.https('www.instagram.com', '/');
  }

  /// Copies text to clipboard and launches Instagram
  static Future<bool> copyAndLaunchInstagram(String caption) async {
    await Clipboard.setData(ClipboardData(text: caption));

    final storyUri = buildInstagramStoryUri();
    if (await canLaunchUrl(storyUri)) {
      return await launchUrl(storyUri, mode: LaunchMode.externalApplication);
    }

    final shareUri = buildInstagramShareUri();
    if (await canLaunchUrl(shareUri)) {
      return await launchUrl(shareUri, mode: LaunchMode.externalApplication);
    }

    final webUri = buildInstagramWebUri();
    if (await canLaunchUrl(webUri)) {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }

    return false;
  }
}
