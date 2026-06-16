import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

enum _BillingPlan { monthly, yearly }

/// Subscription upgrade screen with plan comparison and pricing.
class SubscriptionScreen extends StatefulWidget {
  /// Creates the subscription screen.
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  _BillingPlan _selectedPlan = _BillingPlan.yearly;

  static const _features = [
    _FeatureComparison(
      icon: Icons.devices_rounded,
      title: 'Device count',
      free: '2',
      pro: '10',
    ),
    _FeatureComparison(
      icon: Icons.public_rounded,
      title: 'Countries',
      free: '8',
      pro: '60+',
    ),
    _FeatureComparison(
      icon: Icons.speed_rounded,
      title: 'Speed',
      free: 'Standard',
      pro: 'Ultra-fast',
    ),
    _FeatureComparison(
      icon: Icons.lock_rounded,
      title: 'Logs policy',
      free: 'Zero logs',
      pro: 'Zero logs',
    ),
    _FeatureComparison(
      icon: Icons.warning_amber_rounded,
      title: 'Kill Switch',
      free: 'Basic',
      pro: 'Advanced',
    ),
    _FeatureComparison(
      icon: Icons.support_agent_rounded,
      title: 'Priority support',
      free: 'No',
      pro: 'Yes',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Header(onBack: () => Navigator.of(context).maybePop()),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
              sliver: SliverToBoxAdapter(
                child: _FeatureTable(features: _features),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: _PricingCard(
                        title: 'Monthly',
                        price: r'$9.99',
                        period: 'per month',
                        selected: _selectedPlan == _BillingPlan.monthly,
                        onTap: () {
                          setState(() => _selectedPlan = _BillingPlan.monthly);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PricingCard(
                        title: 'Yearly',
                        price: r'$59.99',
                        period: 'per year',
                        selected: _selectedPlan == _BillingPlan.yearly,
                        saveBadge: 'Save 40%',
                        showRibbon: true,
                        onTap: () {
                          setState(() => _selectedPlan = _BillingPlan.yearly);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryLight,
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusLg),
                          boxShadow: AppDimensions.primaryGlow,
                        ),
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.transparent,
                            shadowColor: AppColors.transparent,
                          ),
                          child: const Text('Start 7-Day Free Trial'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Restore Purchase'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'After the 7-day trial, your selected plan renews automatically unless cancelled at least 24 hours before renewal. Prices may vary by region.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 24, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF151A3A),
            Color(0xFF0A0E1A),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Go Pro', style: AppTextStyles.displayLarge),
                const SizedBox(height: 10),
                Text(
                  'Unlock every location, faster routes, and advanced protection for all your devices.',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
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

class _FeatureTable extends StatelessWidget {
  const _FeatureTable({required this.features});

  final List<_FeatureComparison> features;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDimensions.surfaceDecoration(
        radius: AppDimensions.radiusXl,
        boxShadow: AppDimensions.shadowSm,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text('Feature', style: AppTextStyles.titleMedium),
                ),
                Expanded(
                  child: Text(
                    'Free',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleMedium,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Pro',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...features.asMap().entries.map((entry) {
            final index = entry.key;
            final feature = entry.value;
            return _FeatureRow(feature: feature)
                .animate(delay: (index * 45).ms)
                .fadeIn(duration: 260.ms)
                .slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
          }),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final _FeatureComparison feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(feature.icon, size: 19, color: AppColors.primaryLight),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(feature.title, style: AppTextStyles.bodyMedium),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              feature.free,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              feature.pro,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({
    required this.title,
    required this.price,
    required this.period,
    required this.selected,
    required this.onTap,
    this.saveBadge,
    this.showRibbon = false,
  });

  final String title;
  final String price;
  final String period;
  final bool selected;
  final VoidCallback onTap;
  final String? saveBadge;
  final bool showRibbon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
              border: Border.all(
                color: selected ? AppColors.primaryLight : AppColors.cardBorder,
                width: selected ? 1.6 : 1,
              ),
              boxShadow:
                  selected ? AppDimensions.primaryGlow : AppDimensions.shadowSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: AppTextStyles.titleLarge),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: selected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              key: ValueKey('selected'),
                              color: AppColors.primaryLight,
                              size: 20,
                            )
                          : const SizedBox(
                              key: ValueKey('empty'),
                              width: 20,
                              height: 20,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(price, style: AppTextStyles.displayMedium),
                const SizedBox(height: 4),
                Text(period, style: AppTextStyles.bodySmall),
                if (saveBadge != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.14),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      saveBadge!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showRibbon)
            Positioned(
              top: -9,
              right: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Text(
                  'Most Popular',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.background,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeatureComparison {
  const _FeatureComparison({
    required this.icon,
    required this.title,
    required this.free,
    required this.pro,
  });

  final IconData icon;
  final String title;
  final String free;
  final String pro;
}
