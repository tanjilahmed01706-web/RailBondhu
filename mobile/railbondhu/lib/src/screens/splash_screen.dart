import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/nav_provider.dart';

/// Screen 1 — Splash / launch.
///
/// Full-screen deep navy background with the centered RailBondhu brand mark
/// (logo image + bilingual wordmark + tagline) and a loading indicator.
/// After a brief startup delay the router's redirect guard decides where to
/// route next (onboarding first-launch, home otherwise).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    // Give the brand a moment to register, then hand off to the router guard.
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Brand mark — logo image with a fallback glyph so the brand is
            // always recognizable even when the asset is missing.
            Image.asset(
              'assets/images/railbondhu_logo.webp',
              width: 150,
              height: 150,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(RBRadius.md),
                ),
                child: const Icon(Icons.directions_railway, size: 64),
              ),
            ),
            SizedBox(height: RBSpace.l),
            // Bilingual wordmark.
            Text(
              l10n.appTitleBn,
              style: RBTypography.heading2(context).copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: RBSpace.xs),
            Text(
              l10n.appTitleBn,
              style: RBTypography.bangla(
                context,
                color: colors.accent,
                size: 20,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: RBSpace.s),
            // Tagline.
            Text(
              l10n.taglineBn,
              style: RBTypography.body(context).copyWith(
                color: colors.onSurfaceMuted,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: RBSpace.xl),
            if (_ready)
              SizedBox(
                width: 120,
                height: 4,
                child: LinearProgressIndicator(
                  value: null,
                  backgroundColor: colors.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(colors.accent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}