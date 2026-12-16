import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tokens.dart';

/// A generic labeled chip for status / freshness badges.
///
/// Shows a leading dot (glyph signal), a label (text signal), and a colored
/// fill — redundant encoding so color is never the only signal.
class RBLabeledChip extends StatelessWidget {
  const RBLabeledChip({
    super.key,
    required this.label,
    this.color,
    this.onColor,
    this.isSelected = false,
    this.onTap,
    this.semanticsLabel,
  });

  /// Display text (English or Bangla).
  final String label;

  /// Fill color override; defaults to [RBColors.accent] when selected.
  final Color? color;

  /// Text color override.
  final Color? onColor;
  final bool isSelected;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final fill = isSelected ? (color ?? colors.accent) : colors.surfaceElevated;
    final text =
        onColor ?? (isSelected ? colors.onAccent : colors.onSurfaceMuted);
    final border = Border.all(
      color: isSelected ? (color ?? colors.accent) : colors.hairline,
      width: 1,
    );

    final chip = Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(RBRadius.full),
        border: border,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: RBSpace.m,
        vertical: RBSpace.s,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Glyph signal: dot fills when selected.
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isSelected ? text : colors.onSurfaceDim,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: RBSpace.s),
          Text(
            label,
            style: RBTypography.caption(
              context,
              color: text,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    final touch = SizedBox(height: kRBTouchTarget, child: chip);

    if (onTap == null) return touch;

    return Semantics(
      label: semanticsLabel ?? label,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RBRadius.full),
        child: touch,
      ),
    );
  }
}

/// Train status chip with redundant encoding: glyph + label + color.
///
/// Status is a canonical value; color is derived last through a semantic slot.
class RBStatusChip extends StatelessWidget {
  const RBStatusChip({super.key, required this.status, this.label, this.onTap});

  /// Canonical status value — color is derived from this, never read from it.
  final TrainStatus status;

  /// Override label; defaults to a localized-ish status word.
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final view = _statusView(status, colors);

    final chip = Container(
      decoration: BoxDecoration(
        color: view.fill,
        borderRadius: BorderRadius.circular(RBRadius.full),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: RBSpace.m,
        vertical: RBSpace.s,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Signal 1: glyph differs per status.
          Icon(view.icon, size: 12, color: view.onColor),
          const SizedBox(width: RBSpace.s),
          // Signal 2: label (text).
          Text(
            label ?? view.label,
            style: RBTypography.caption(
              context,
              color: view.onColor,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    final touch = SizedBox(height: kRBTouchTarget, child: chip);

    if (onTap == null) return touch;

    return Semantics(
      label: '${label ?? view.label} status',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RBRadius.full),
        child: touch,
      ),
    );
  }
}

/// Canonical train status — color is derived from this value object.
enum TrainStatus { onTime, delayed, early, unknown }

/// Derives all visual signals for a status — color last, never first.
class _StatusView {
  const _StatusView({
    required this.icon,
    required this.label,
    required this.fill,
    required this.onColor,
  });
  final IconData icon;
  final String label;
  final Color fill;
  final Color onColor;
}

_StatusView _statusView(TrainStatus status, RBColors colors) {
  switch (status) {
    case TrainStatus.onTime:
      return _StatusView(
        icon: Icons.check_circle,
        label: 'On time',
        fill: colors.success.withValues(alpha: 0.12),
        onColor: colors.success,
      );
    case TrainStatus.delayed:
      return _StatusView(
        icon: Icons.access_time,
        label: 'Delayed',
        fill: colors.warning.withValues(alpha: 0.12),
        onColor: colors.warning,
      );
    case TrainStatus.early:
      return _StatusView(
        icon: Icons.arrow_forward,
        label: 'Early',
        fill: colors.info.withValues(alpha: 0.12),
        onColor: colors.info,
      );
    case TrainStatus.unknown:
      return _StatusView(
        icon: Icons.help_outline,
        label: 'Unknown',
        fill: colors.surfaceElevated,
        onColor: colors.onSurfaceDim,
      );
  }
}

/// Train identity row with number, name, status chip, and bookmark.
///
/// Dumb widget: receives data and callbacks, renders only.
class RBTrainCard extends StatelessWidget {
  const RBTrainCard({
    super.key,
    required this.trainNumber,
    required this.trainName,
    this.trainNameBn,
    required this.status,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.onTap,
  });

  final String trainNumber;
  final String trainName;

  /// Bangla train name; rendered with NotoSansBengali when provided.
  final String? trainNameBn;
  final TrainStatus status;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    final card = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RBRadius.md),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(RBRadius.md),
          border: Border.all(color: colors.hairline, width: 1),
          boxShadow: [RBElevation.sm],
        ),
        padding: const EdgeInsets.all(RBSpace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Identity row: number + name + bookmark.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: RBSpace.s,
                              vertical: RBSpace.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(RBRadius.sm),
                            ),
                            child: Text(
                              trainNumber,
                              style: RBTypography.mono(
                                context,
                                color: colors.primary,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: RBSpace.s),
                          Expanded(
                            child: Text(
                              trainName,
                              style:
                                  RBTypography.body(
                                    context,
                                    color: colors.onSurface,
                                  ).copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (trainNameBn != null && trainNameBn!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: RBSpace.xs),
                          child: Text(
                            trainNameBn!,
                            style: RBTypography.bangla(
                              context,
                              color: colors.onSurfaceMuted,
                              size: 14,
                              weight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: RBSpace.m),
                // Bookmark — 44px touch target.
                _BookmarkButton(
                  isBookmarked: isBookmarked,
                  onTap: onBookmarkToggle,
                ),
              ],
            ),
            const SizedBox(height: RBSpace.m),
            // Status chip.
            RBStatusChip(status: status),
          ],
        ),
      ),
    );

    // Semantics: merge number + name + status into one readable unit.
    return Semantics(
      container: true,
      label:
          'Train $trainNumber, $trainName. Status: ${_statusLabel(status)}. '
          '${isBookmarked ? 'Bookmarked' : 'Not bookmarked'}.',
      child: card,
    );
  }

  String _statusLabel(TrainStatus status) {
    switch (status) {
      case TrainStatus.onTime:
        return 'On time';
      case TrainStatus.delayed:
        return 'Delayed';
      case TrainStatus.early:
        return 'Early';
      case TrainStatus.unknown:
        return 'Unknown';
    }
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({required this.isBookmarked, required this.onTap});

  final bool isBookmarked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return Semantics(
      label: isBookmarked ? 'Remove bookmark' : 'Bookmark',
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: kRBTouchTarget,
          height: kRBTouchTarget,
          child: Icon(
            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: isBookmarked ? colors.accent : colors.onSurfaceDim,
            size: 24,
          ),
        ),
      ),
    );
  }
}

/// A single station row in a journey schedule.
///
/// Leading time, station name (EN/BN), optional platform and status dot.
class RBStationRow extends StatelessWidget {
  const RBStationRow({
    super.key,
    required this.time,
    required this.station,
    this.stationBn,
    this.platform,
    this.status,
    this.isCurrent = false,
    this.isPassed = false,
  });

  final String time;
  final String station;
  final String? stationBn;
  final String? platform;
  final TrainStatus? status;
  final bool isCurrent;
  final bool isPassed;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    final statusView = status != null ? _statusView(status!, colors) : null;

    return SizedBox(
      height: kRBTouchTarget,
      child: Row(
        children: [
          // Time — monospace so columns align.
          SizedBox(
            width: 64,
            child: Text(
              time,
              style:
                  RBTypography.mono(
                    context,
                    color: isPassed ? colors.onSurfaceDim : colors.onSurface,
                  ).copyWith(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
            ),
          ),
          const SizedBox(width: RBSpace.m),
          // Station name + Bangla.
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station,
                  style:
                      RBTypography.body(
                        context,
                        color: isPassed
                            ? colors.onSurfaceDim
                            : colors.onSurface,
                      ).copyWith(
                        fontWeight: isCurrent
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 15,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (stationBn != null && stationBn!.isNotEmpty)
                  Text(
                    stationBn!,
                    style: RBTypography.bangla(
                      context,
                      color: colors.onSurfaceMuted,
                      size: 12,
                      weight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // Platform badge.
          if (platform != null && platform!.isNotEmpty) ...[
            const SizedBox(width: RBSpace.s),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: RBSpace.s,
                vertical: RBSpace.xs,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(RBRadius.sm),
              ),
              child: Text(
                platform!,
                style: RBTypography.caption(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(width: RBSpace.s),
          // Status dot (glyph signal) + label.
          if (statusView != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: statusView.onColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: RBSpace.s),
            Text(
              statusView.label,
              style: RBTypography.caption(
                context,
                color: statusView.onColor,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          // Current-train indicator.
          if (isCurrent) ...[
            const SizedBox(width: RBSpace.s),
            Icon(Icons.live_tv, size: 16, color: colors.accent),
          ],
        ],
      ),
    );
  }
}

/// Brand app bar with optional back, title, and trailing actions.
class RBAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RBAppBar({
    super.key,
    this.title,
    this.titleBn,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.centerTitle = false,
  });

  final String? title;
  final String? titleBn;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kRBTouchTarget + 16);

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    final titleWidget = <Widget>[];
    if (title != null && title!.isNotEmpty) {
      titleWidget.add(
        Text(
          title!,
          style: RBTypography.heading3(context)
              .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      );
    }
    if (titleBn != null && titleBn!.isNotEmpty) {
      titleWidget.addAll([
        const SizedBox(width: RBSpace.s),
        Text(
          titleBn!,
          style: RBTypography.bangla(
            context,
            color: RBColors.of(context).onSurfaceMuted,
            size: 14,
            weight: FontWeight.w500,
          ),
        ),
      ]);
    }

    return AppBar(
      backgroundColor: colors.background,
      foregroundColor: colors.onSurface,
      elevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: titleWidget.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: titleWidget),
      actions: actions,
      titleSpacing: 0,
    );
  }
}

/// Bottom navigation with active teal accent.
///
/// Destinations are rendered as icon + label; active state uses the accent
/// color and weight. 44px touch targets per destination.
class RBBottomNav extends StatelessWidget {
  const RBBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<RBBottomNavItem> items;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: items
          .map(
            (item) => BottomNavigationBarItem(
              icon: _NavIcon(
                icon: item.icon,
                active: currentItemIndex(items, item) == currentIndex,
              ),
              label: item.label,
            ),
          )
          .toList(),
    );
  }

  int currentItemIndex(List<RBBottomNavItem> list, RBBottomNavItem item) =>
      list.indexOf(item);
}

class RBBottomNavItem {
  const RBBottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.active});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return Semantics(
      button: true,
      child: SizedBox(
        width: kRBTouchTarget,
        height: kRBTouchTarget,
        child: Icon(
          icon,
          color: active ? colors.accent : colors.onSurfaceDim,
          size: 24,
        ),
      ),
    );
  }
}

// ── Empty / error / loading / offline states ──────────────────────────

/// Generic empty state: icon + title + optional subtitle + optional action.
class RBEmptyState extends StatelessWidget {
  const RBEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.titleBn,
    this.subtitle,
    this.subtitleBn,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? titleBn;
  final String? subtitle;
  final String? subtitleBn;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: colors.onSurfaceDim),
          const SizedBox(height: RBSpace.l),
          Text(
            title,
            style: RBTypography.heading3(context)
                .copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          if (titleBn != null && titleBn!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.xs),
            Text(
              titleBn!,
              style: RBTypography.bangla(
                context,
                color: colors.onSurfaceMuted,
                size: 16,
                weight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.s),
            Text(
              subtitle!,
              style: RBTypography.bodySmall(context),
              textAlign: TextAlign.center,
            ),
          ],
          if (subtitleBn != null && subtitleBn!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.xs),
            Text(
              subtitleBn!,
              style: RBTypography.bangla(
                context,
                color: colors.onSurfaceDim,
                size: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: RBSpace.xl), action!],
        ],
      ),
    );
  }
}

/// Error state: icon + title + subtitle + retry action.
class RBErrorState extends StatelessWidget {
  const RBErrorState({
    super.key,
    required this.title,
    this.titleBn,
    this.subtitle,
    this.subtitleBn,
    required this.onRetry,
  });

  final String title;
  final String? titleBn;
  final String? subtitle;
  final String? subtitleBn;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: colors.error),
          const SizedBox(height: RBSpace.l),
          Text(
            title,
            style: RBTypography.heading3(context)
                .copyWith(fontWeight: FontWeight.w700, color: colors.error),
            textAlign: TextAlign.center,
          ),
          if (titleBn != null && titleBn!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.xs),
            Text(
              titleBn!,
              style: RBTypography.bangla(
                context,
                color: colors.onSurfaceMuted,
                size: 16,
                weight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.s),
            Text(
              subtitle!,
              style: RBTypography.bodySmall(context),
              textAlign: TextAlign.center,
            ),
          ],
          if (subtitleBn != null && subtitleBn!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.xs),
            Text(
              subtitleBn!,
              style: RBTypography.bangla(
                context,
                color: colors.onSurfaceDim,
                size: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: RBSpace.xl),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

/// Loading state: spinner + optional message.
class RBLoadingState extends StatelessWidget {
  const RBLoadingState({super.key, this.message, this.messageBn});

  final String? message;
  final String? messageBn;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(colors.accent),
            ),
          ),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.m),
            Text(
              message!,
              style: RBTypography.bodySmall(context),
              textAlign: TextAlign.center,
            ),
          ],
          if (messageBn != null && messageBn!.isNotEmpty) ...[
            const SizedBox(height: RBSpace.xs),
            Text(
              messageBn!,
              style: RBTypography.bangla(
                context,
                color: colors.onSurfaceDim,
                size: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Offline state: icon + message + optional retry.
class RBOfflineState extends StatelessWidget {
  const RBOfflineState({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 64, color: colors.onSurfaceDim),
          const SizedBox(height: RBSpace.l),
          Text(
            'You are offline',
            style: RBTypography.heading3(context)
                .copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: RBSpace.xs),
          Text(
            'আপনি অফলাইনে আছেন',
            style: RBTypography.bangla(
              context,
              color: colors.onSurfaceMuted,
              size: 16,
              weight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: RBSpace.s),
          Text(
            'স সংরক্ষিত তথ্য দেখানো হচ্ছে। লাইভ আপডেট বন্ধ।',
            style: RBTypography.bodySmall(context),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: RBSpace.xl),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}

// ── Journey progress bar ──────────────────────────────────────────────

/// Linear journey progress: passed / active / upcoming segments.
///
/// Each station along the route is a node; the line between nodes colors by
/// segment state (passed = success, active = accent, upcoming = hairline).
class RBProgressBar extends StatelessWidget {
  const RBProgressBar({
    super.key,
    required this.stations,
    required this.currentIndex,
  });

  /// Ordered station names (EN).
  final List<String> stations;

  /// Index of the currently active station.
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final count = stations.length.clamp(0, stations.length);
    if (count < 2) return const SizedBox.shrink();

    final current = currentIndex.clamp(0, count - 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Station labels row.
        Row(
          children: List.generate(count, (i) {
            final passed = i < current;
            final active = i == current;
            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stations[i],
                    style:
                        RBTypography.caption(
                          context,
                          color: _labelColor(passed, active, colors),
                        ).copyWith(
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: RBSpace.s),
        // Line with nodes.
        Row(
          children: List.generate(count, (i) {
            final isLast = i == count - 1;
            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ProgressNode(passed: i < current, active: i == current),
                  if (!isLast)
                    Expanded(
                      child: _ProgressSegment(
                        passed: i < current,
                        active: i == current,
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Color _labelColor(bool passed, bool active, RBColors colors) {
    if (active) return colors.accent;
    if (passed) return colors.success;
    return colors.onSurfaceDim;
  }
}

class _ProgressNode extends StatelessWidget {
  const _ProgressNode({required this.passed, required this.active});

  final bool passed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final color = active
        ? colors.accent
        : (passed ? colors.success : colors.onSurfaceDim);
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: active ? Border.all(color: colors.background, width: 2) : null,
      ),
    );
  }
}

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({required this.passed, required this.active});

  final bool passed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final color = active
        ? colors.accent
        : (passed ? colors.success : colors.hairline);
    return Container(height: 3, color: color);
  }
}

// ── Route line: passed / active / upcoming styling ────────────────────

/// Vertical route line showing station states: passed, active, upcoming.
///
/// Used in train detail / live tracking to show which stations have been
/// passed, which is current, and which are upcoming.
class RBRouteLine extends StatelessWidget {
  const RBRouteLine({
    super.key,
    required this.stations,
    required this.currentIndex,
  });

  final List<String> stations;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final count = stations.length.clamp(0, stations.length);
    if (count == 0) return const SizedBox.shrink();
    final current = currentIndex.clamp(0, count - 1);

    return Column(
      children: List.generate(count, (i) {
        final passed = i < current;
        final active = i == current;
        final isLast = i == count - 1;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Connector line from previous station.
                if (i > 0) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: passed
                                ? colors.success
                                : active
                                ? colors.accent
                                : colors.hairline,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                // Station node.
                _RouteNode(passed: passed, active: active),
              ],
            ),
            // Station name below node.
            Padding(
              padding: const EdgeInsets.only(
                left: 12,
                top: RBSpace.s,
                bottom: RBSpace.s,
              ),
              child: Text(
                stations[i],
                style: RBTypography.bodySmall(context).copyWith(
                  color: active ? colors.accent : colors.onSurfaceMuted,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (!isLast) const SizedBox(height: RBSpace.s),
          ],
        );
      }),
    );
  }
}

class _RouteNode extends StatelessWidget {
  const _RouteNode({required this.passed, required this.active});

  final bool passed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final color = active
        ? colors.accent
        : (passed ? colors.success : colors.onSurfaceDim);
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: active ? Border.all(color: colors.background, width: 2) : null,
      ),
    );
  }
}
