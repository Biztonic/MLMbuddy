import 'package:mlmbuddy/domain/models/contact_lead.dart';

class OutreachTemplate {
  final String id;
  final String title;
  final PipelineStage stage;
  final String templateText;
  final String? attachmentUrl;

  const OutreachTemplate({
    required this.id,
    required this.title,
    required this.stage,
    required this.templateText,
    this.attachmentUrl,
  });

  String render({
    required String contactName,
    String? productName,
    String? customLink,
  }) {
    final firstName = contactName.split(' ').first;
    return templateText
        .replaceAll('[Name]', firstName)
        .replaceAll('[Product]', productName ?? 'our nutrition range')
        .replaceAll('[Link]', customLink ?? 'https://mlmbuddy.app/p/welcome');
  }

  static List<OutreachTemplate> defaultTemplates() {
    return const [
      // Stage 1: Share
      OutreachTemplate(
        id: 'tpl-share-1',
        title: 'Initial Opportunity / Product Intro',
        stage: PipelineStage.share,
        templateText: 'Hi [Name]! Hope you are having a wonderful week. I came across something exciting regarding [Product] and thought of you. Take a quick look here: [Link] - would love to know what you think!',
      ),
      // Stage 2: Follow-up
      OutreachTemplate(
        id: 'tpl-followup-1',
        title: 'Follow-up 24 Hours: Thoughts?',
        stage: PipelineStage.followUp,
        templateText: 'Hey [Name], just checking in! Did you get a chance to see the details I shared about [Product]? Here is the quick link again: [Link]',
      ),
      OutreachTemplate(
        id: 'tpl-followup-2',
        title: 'Follow-up Testimonial & Limited Offer',
        stage: PipelineStage.followUp,
        templateText: 'Hi [Name]! A client of mine just saw amazing results in their first 2 weeks with [Product]. We also have a special team discount active until Friday: [Link] - let me know if you want me to reserve a pack!',
      ),
      // Stage 3: Convert / Welcome
      OutreachTemplate(
        id: 'tpl-convert-1',
        title: 'Welcome Aboard & Starter Kit',
        stage: PipelineStage.convert,
        templateText: 'Welcome aboard [Name]! So thrilled to have you with us. Here is your starter guide and login portal: [Link]. Let me know when you are free for our 15-min launch orientation!',
      ),
      // Stage 4: Repurchase
      OutreachTemplate(
        id: 'tpl-repurchase-1',
        title: '30-Day Refill & Progress Check-in',
        stage: PipelineStage.repurchase,
        templateText: 'Hey [Name], hope you are feeling great! It has been about 25 days since your [Product] order, so you are likely near the bottom of your pack. Let us re-order now so you do not miss a day: [Link]',
      ),
    ];
  }
}
