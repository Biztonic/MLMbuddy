import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/screens/contact_detail_screen.dart';
import 'package:mlmbuddy/presentation/widgets/contact_card.dart';
import 'package:mlmbuddy/presentation/widgets/stage_change_dialog.dart';

class PipelineScreen extends StatefulWidget {
  final VoidCallback? onStartOutreach;

  const PipelineScreen({super.key, this.onStartOutreach});

  @override
  State<PipelineScreen> createState() => _PipelineScreenState();
}

class _PipelineScreenState extends State<PipelineScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();
    final allContacts = contactProvider.contacts;

    final shareLeads = allContacts.where((c) => c.stage == PipelineStage.share).toList();
    final followUpLeads = allContacts.where((c) => c.stage == PipelineStage.followUp).toList();
    final convertLeads = allContacts.where((c) => c.stage == PipelineStage.convert).toList();
    final repurchaseLeads = allContacts.where((c) => c.stage == PipelineStage.repurchase).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Pipeline'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondaryLight,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: '1. Share (${shareLeads.length})'),
            Tab(text: '2. Follow-up (${followUpLeads.length})'),
            Tab(text: '3. Convert (${convertLeads.length})'),
            Tab(text: '4. Repurchase (${repurchaseLeads.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _StageLeadList(
            stage: PipelineStage.share,
            title: 'Stage 1: Share & Introduce',
            subtitle: 'New prospects to send company presentation, catalog, or sample.',
            badgeColor: AppColors.stageShare,
            leads: shareLeads,
            onContactTap: (c) => _openContact(context, c, contactProvider),
            onAdvanceStage: (c) => _openStageChange(context, c, contactProvider),
          ),
          _StageLeadList(
            stage: PipelineStage.followUp,
            title: 'Stage 2: Follow-up & Nurture',
            subtitle: 'Prospects who received info. Follow up within 24h to 72h.',
            badgeColor: AppColors.stageFollowUp,
            leads: followUpLeads,
            onContactTap: (c) => _openContact(context, c, contactProvider),
            onAdvanceStage: (c) => _openStageChange(context, c, contactProvider),
          ),
          _StageLeadList(
            stage: PipelineStage.convert,
            title: 'Stage 3: Converted & Onboarded',
            subtitle: 'Won customers and new business partners. Start mentorship!',
            badgeColor: AppColors.stageConvert,
            leads: convertLeads,
            onContactTap: (c) => _openContact(context, c, contactProvider),
            onAdvanceStage: (c) => _openStageChange(context, c, contactProvider),
          ),
          _StageLeadList(
            stage: PipelineStage.repurchase,
            title: 'Stage 4: Repurchase & Retention',
            subtitle: 'Loyalty refill alerts (25-30 days post-order). Keep customers active!',
            badgeColor: AppColors.stageRepurchase,
            leads: repurchaseLeads,
            onContactTap: (c) => _openContact(context, c, contactProvider),
            onAdvanceStage: (c) => _openStageChange(context, c, contactProvider),
          ),
        ],
      ),
      floatingActionButton: widget.onStartOutreach != null
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.whatsAppDark,
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Start Rapid Outreach'),
              onPressed: widget.onStartOutreach,
            )
          : null,
    );
  }

  void _openContact(BuildContext context, ContactLead contact, ContactProvider provider) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContactDetailScreen(
          contact: contact,
          onUpdate: (updated) => provider.updateContact(updated),
          onWhatsAppLaunch: () {},
        ),
      ),
    );
  }

  void _openStageChange(BuildContext context, ContactLead contact, ContactProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => StageChangeDialog(
        contact: contact,
        onStageChanged: (updated) => provider.updateContact(updated),
      ),
    );
  }
}

class _StageLeadList extends StatelessWidget {
  final PipelineStage stage;
  final String title;
  final String subtitle;
  final Color badgeColor;
  final List<ContactLead> leads;
  final Function(ContactLead) onContactTap;
  final Function(ContactLead) onAdvanceStage;

  const _StageLeadList({
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.badgeColor,
    required this.leads,
    required this.onContactTap,
    required this.onAdvanceStage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Stage Description Banner
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(20),
            borderRadius: AppRadius.roundedLg,
            border: Border.all(color: badgeColor.withAlpha(40)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(color: badgeColor),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(color: AppColors.slate600),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: leads.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline_rounded, size: 48, color: AppColors.slate400),
                      const SizedBox(height: AppSpacing.sm),
                      Text('No leads in $title', style: AppTypography.bodyMedium),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: leads.length,
                  itemBuilder: (context, index) {
                    final lead = leads[index];
                    return Stack(
                      children: [
                        ContactCard(
                          contact: lead,
                          onTap: () => onContactTap(lead),
                          onWhatsAppTap: () => onAdvanceStage(lead),
                        ),
                        Positioned(
                          right: 28,
                          bottom: 18,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                            label: const Text('Move Stage', style: TextStyle(fontSize: 11)),
                            onPressed: () => onAdvanceStage(lead),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
