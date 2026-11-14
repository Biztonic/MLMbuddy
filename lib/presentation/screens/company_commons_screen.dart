import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';
import 'package:mlmbuddy/presentation/screens/add_shared_meeting_dialog.dart';
import 'package:mlmbuddy/presentation/screens/add_shared_offer_dialog.dart';
import 'package:mlmbuddy/presentation/widgets/company_selector_sheet.dart';
import 'package:mlmbuddy/presentation/widgets/meeting_card.dart';
import 'package:mlmbuddy/presentation/widgets/offer_card.dart';

class CompanyCommonsScreen extends StatefulWidget {
  const CompanyCommonsScreen({super.key});

  @override
  State<CompanyCommonsScreen> createState() => _CompanyCommonsScreenState();
}

class _CompanyCommonsScreenState extends State<CompanyCommonsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final commons = context.watch<CompanyCommonsProvider>();
    final company = commons.currentCompany;

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: AppRadius.roundedMd,
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (ctx) => CompanySelectorSheet(
                companies: commons.companies,
                selectedCompanyId: commons.selectedCompanyId,
                onSelect: (id) => commons.setSelectedCompany(id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(company?.name ?? 'Company Commons'),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down_rounded, size: 20),
              ],
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondaryLight,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: [
            Tab(
              icon: const Icon(Icons.local_offer_outlined, size: 18),
              text: 'Offers (${commons.offers.length})',
            ),
            Tab(
              icon: const Icon(Icons.groups_outlined, size: 18),
              text: 'Events (${commons.meetings.length})',
            ),
          ],
        ),
      ),
      body: commons.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Offers Tab
                commons.offers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_offer_outlined, size: 56, color: AppColors.slate400),
                            const SizedBox(height: AppSpacing.md),
                            const Text('No active offers posted yet', style: AppTypography.titleMedium),
                            const SizedBox(height: AppSpacing.xs),
                            const Text('Post an offer below to share with fellow sellers'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: commons.offers.length,
                        itemBuilder: (context, index) {
                          final offer = commons.offers[index];
                          return OfferCard(
                            offer: offer,
                            onShare: () async {
                              final text = '${offer.suggestedScript}\n\n*${offer.title}*\n${offer.description}\nSpecial: ${offer.discountTag}\nDetails: https://mlmbuddy.app/offer/${offer.id}';
                              await WhatsAppHelper.launchWhatsApp(phone: '', message: text);
                            },
                          );
                        },
                      ),

                // Meetings Tab
                commons.meetings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.video_camera_front_outlined, size: 56, color: AppColors.slate400),
                            const SizedBox(height: AppSpacing.md),
                            const Text('No upcoming meetings scheduled', style: AppTypography.titleMedium),
                            const SizedBox(height: AppSpacing.xs),
                            const Text('Post a Zoom or seminar link below'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: commons.meetings.length,
                        itemBuilder: (context, index) {
                          final meeting = commons.meetings[index];
                          return MeetingCard(meeting: meeting);
                        },
                      ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post to Commons'),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Post to Team Commons'),
              content: const Text('What would you like to share with fellow distributors in your company?'),
              actions: [
                TextButton(
                  child: const Text('Post Webinar / Meeting'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (_) => AddSharedMeetingDialog(
                        companyId: commons.selectedCompanyId,
                        onAdd: (m) => commons.addMeeting(m),
                      ),
                    );
                  },
                ),
                ElevatedButton(
                  child: const Text('Post Product Offer'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (_) => AddSharedOfferDialog(
                        companyId: commons.selectedCompanyId,
                        onAdd: (o) => commons.addOffer(o),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
