import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';
import 'package:mlmbuddy/core/tokens/app_radius.dart';
import 'package:mlmbuddy/core/tokens/app_spacing.dart';
import 'package:mlmbuddy/core/tokens/app_typography.dart';
import 'package:mlmbuddy/domain/models/company_offer.dart';

class OfferCard extends StatelessWidget {
  final CompanyOffer offer;
  final VoidCallback onShare;

  const OfferCard({
    super.key,
    required this.offer,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner with discount badge
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.slate800,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
              image: DecorationImage(
                image: NetworkImage(offer.imageUrl),
                fit: BoxFit.cover,
                onError: (_, __) {},
              ),
            ),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
                    gradient: LinearGradient(
                      colors: [Colors.black.withAlpha(120), Colors.transparent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.rose500,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: Text(
                      offer.discountTag,
                      style: AppTypography.label.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.title, style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  offer.description,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.slate600),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Valid until ${dateFormat.format(offer.validUntil)}',
                      style: const TextStyle(fontSize: 11, color: AppColors.slate400),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.share_outlined, size: 14, color: AppColors.slate400),
                        const SizedBox(width: 4),
                        Text(
                          '${offer.shareCount} shares',
                          style: const TextStyle(fontSize: 11, color: AppColors.slate500),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsApp,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                    label: const Text('Share Offer to WhatsApp'),
                    onPressed: onShare,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
