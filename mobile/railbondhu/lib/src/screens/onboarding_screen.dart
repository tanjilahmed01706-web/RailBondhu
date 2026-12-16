import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';

/// Screen 2 — Onboarding.
///
/// Three-page walkthrough explaining the value proposition of RailBondhu.
/// No GPS or notification permissions are requested during onboarding.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;

  static const List<_Page> _pages = [
    _Page(
      title: 'Track Trains in Real-Time',
      titleBn: 'রিয়েল-টাইমে ট্রেন ট্র্যাক করুন',
      body: 'Get live location, schedule and ETA of Bangladesh trains.',
      bodyBn: 'বাংলাদেশের ট্রেনের লাইভ অবস্থান, সময়সূচি ও ETA পান।',
    ),
    _Page(
      title: 'Plan Every Journey',
      titleBn: 'প্রতিটি যাত্রা পরিকল্পনা করুন',
      body: 'Search routes, check timetables and save your favourite trains.',
      bodyBn: 'রুট খুঁজুন, সময়সূচি দেখুন এবং প্রিয় ট্রেন সংরক্ষণ করুন।',
    ),
    _Page(
      title: 'Stay Updated, Travel Smart',
      titleBn: 'আপডেট থাকুন, স্মার্ট ভ্রমণ করুন',
      body: 'Smart alerts for delays and arrivals — in Bangla and English.',
      bodyBn: 'বিলম্ব ও আগমনের স্মার্ট অ্যালার্ট — বাংলায় ও ইংরেজিতে।',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final page = _pages[_page];

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip control — only shown on pages 0 and 1.
            if (_page < 2)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ref.read(navProvider.notifier).go(AppRoutes.home);
                  },
                  child: Text(l10n.skipBn),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(RBSpace.m),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Page indicator dots.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => Container(
                          width: i == _page ? 26 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(
                            horizontal: RBSpace.xs / 2,
                          ),
                          decoration: BoxDecoration(
                            color: i == _page
                                ? colors.accent
                                : colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(RBRadius.full),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: RBSpace.xl),
                    Text(
                      page.title,
                      textAlign: TextAlign.center,
                      style: RBTypography.heading2(context),
                    ),
                    const SizedBox(height: RBSpace.m),
                    Text(
                      page.titleBn,
                      textAlign: TextAlign.center,
                      style: RBTypography.bangla(
                        context,
                        color: colors.accent,
                        size: 20,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: RBSpace.l),
                    Text(
                      page.body,
                      textAlign: TextAlign.center,
                      style: RBTypography.body(context),
                    ),
                    const SizedBox(height: RBSpace.s),
                    Text(
                      page.bodyBn,
                      textAlign: TextAlign.center,
                      style: RBTypography.bangla(context),
                    ),
                  ],
                ),
              ),
            ),
            // Action bar.
            Padding(
              padding: const EdgeInsets.all(RBSpace.m),
              child: SizedBox(
                width: double.infinity,
                height: kRBTouchTarget,
                child: FilledButton(
                  onPressed: () {
                    if (_page < _pages.length - 1) {
                      setState(() => _page++);
                    } else {
                      ref
                          .read(navProvider.notifier)
                          .go(AppRoutes.home);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _page < _pages.length - 1
                            ? l10n.nextBn
                            : l10n.getStartedBn,
                      ),
                      const SizedBox(width: RBSpace.s),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page {
  const _Page({
    required this.title,
    required this.titleBn,
    required this.body,
    required this.bodyBn,
  });

  final String title;
  final String titleBn;
  final String body;
  final String bodyBn;
}