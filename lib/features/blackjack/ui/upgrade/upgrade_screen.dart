import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bjt_colors.dart';
import '../../../../theme/bjt_text_styles.dart';
import '../../shared/gradient_button.dart';

class UpgradeScreen extends StatelessWidget {
  const UpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BjtColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              // Close
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: BjtColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: BjtColors.textSecondary, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: BjtColors.brandGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: BjtColors.accentPink.withOpacity(0.35),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('✦',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ),
              const SizedBox(height: 20),

              // Heading
              Text('Go Pro', style: BjtTextStyles.headingXL),
              const SizedBox(height: 8),
              Text(
                'Level up your blackjack game',
                style: BjtTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Features list
              ..._features.map((f) => _FeatureRow(text: f)),
              const SizedBox(height: 32),

              // Pricing
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BjtColors.surfaceDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: BjtColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    Text(
                      '\$4.99 / month',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: BjtColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'or \$29.99 / year (save 50%)',
                      style: BjtTextStyles.body14
                          .copyWith(color: BjtColors.accentGold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Trial CTA
              GradientButton(
                label: 'Start 7-day free trial',
                onTap: () {
                  // Mock tap — wire up IAP here in production
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('IAP not wired — demo only'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Restore purchase',
                  style: BjtTextStyles.body14
                      .copyWith(color: BjtColors.textMuted),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Cancel any time. No commitment.',
                style: BjtTextStyles.label,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  static const _features = [
    'Unlimited puzzles every day',
    'Ranked mode & global leaderboard',
    'Pro achievements to earn',
    '1000s of hand scenarios',
    'Speed drills & advanced training',
  ];
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: BjtColors.success.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                color: BjtColors.success, size: 14),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: BjtColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
