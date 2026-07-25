import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/widget_keys.dart';
import '../widgets/daily_game_section.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/wallet_cluster.dart';

/// A deliberately single-screen home (spec: "Ana sayfa dikey olarak
/// aşağı kaydırılmamalı") — a fixed header, a flexible spacer that
/// absorbs whatever room is left, and the Günün Oyunu card + "Hemen
/// Oyna" button pinned just above the bottom nav. No `ListView`/
/// `SingleChildScrollView` anywhere in this layout; every child either
/// sizes to its own content or uses `Expanded`/`Flexible` so a short
/// device (e.g. iPhone SE) shrinks gracefully instead of overflowing.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.trackViewAnalytics = true});

  /// `false` when this screen is rendered as a dimmed, non-interactive
  /// tutorial-step backdrop (see `tutorial_step_config.dart`) rather than
  /// a real visit — otherwise every tutorial step showing Home would fire
  /// a misleading `homeViewed` event for a screen the user never actually
  /// navigated to.
  final bool trackViewAnalytics;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.trackViewAnalytics) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(analyticsServiceProvider).track(AnalyticsEvent.homeViewed());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: homeScreenKey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HomeHeader(),
              const Spacer(),
              const DailyGameSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // The tile-chip BrandLogo, not a plain-text wordmark — the same
        // brand mark used on Welcome/Login/Register, now used everywhere
        // for a consistent identity rather than mixing the two. Unlike
        // `BrandWordmark`'s text (which could just ellipsize), the tiles
        // have a fixed minimum width — `FittedBox` lets it scale down
        // instead of overflowing on the narrowest phone widths, where it
        // and the profile card genuinely don't both fit at full size.
        const Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: BrandLogo(tileSize: 30),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // Flexible+FittedBox (not a fixed-size child) for the same reason
        // as the logo above: on the narrowest supported widths, the
        // wallet cluster and the profile card together don't both fit at
        // full size — this lets the cluster scale down first rather than
        // overflowing, while leaving `ProfileHeaderCard` itself untouched.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: const WalletCluster(),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const ProfileHeaderCard(),
      ],
    );
  }
}
