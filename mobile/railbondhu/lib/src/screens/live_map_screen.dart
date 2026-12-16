import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/nav_provider.dart';

/// Screen 8 — Live Train Tracking Map.
///
/// Leaflet/flutter_map with route line, station markers, custom train marker
/// with direction. Bottom information sheet shows status, next station, ETA,
/// speed, confidence, freshness. Recenter/zoom controls and OSM attribution.
class LiveMapScreen extends ConsumerStatefulWidget {
  const LiveMapScreen({super.key, required this.trainId});

  final String trainId;

  @override
  ConsumerState<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends ConsumerState<LiveMapScreen> {
  late final MapController _mapController;
  double _progress = 0.0;
  Timer? _tickTimer;

  // Demo train position data.
  TrainStatus _status = TrainStatus.onTime;
  String _nextStation = 'Cumilla';
  String _eta = '10:42 AM';
  double _speed = 68.0;
  double _freshness = 0.95; // 0..1, 1 = fresh, 0 = stale
  String _confidence = 'estimated';
  String _source = 'demo';
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    // Simulate a valid fix arriving periodically.
    _tickTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      setState(() {
        _progress = (_progress + 0.15).clamp(0.0, 0.97);
        _lastUpdate = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // Route polyline (fallback Dhaka→Chattogram via Joydebpur, Tangail).
  final List<LatLng> _route = [
    LatLng(23.73518, 90.42605), // Dhaka
    LatLng(23.99825, 90.42078), // Joydebpur
    LatLng(24.27388, 89.93768), // Tangail
    LatLng(22.3328, 91.8228), // Chattogram
  ];

  LatLng _pointAt(List<LatLng> route, double progress) {
    if (route.isEmpty) return LatLng(23.73518, 90.42605);
    final index = (route.length * progress).clamp(0, route.length - 1).toInt();
    return route[index];
  }

  String _getFreshnessLabel() {
    final l10n = AppLocalizations.of(context)!;
    return l10n.staleBn;
  }

  Color _getFreshnessColor() {
    final colors = RBColors.of(context);
    if (_freshness > 0.8) return colors.success;
    if (_freshness > 0.5) return colors.warning;
    return colors.onSurfaceDim;
  }

  String _formatTimeDiff() {
    final now = DateTime.now();
    final diff = now.difference(_lastUpdate);

    if (diff.inSeconds < 60) {
      return '${(diff.inSeconds % 60)}s';
    } else if (diff.inMinutes < 60) {
      return '${(diff.inMinutes % 60)}m';
    } else {
      return '${diff.inHours}h';
    }
  }

  String get _confidenceLabel {
    switch (_confidence) {
      case 'operator':
        return 'Operator-provided';
      case 'passenger':
        return 'Passenger-reported';
      case 'estimated':
      default:
        return 'Estimated';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    final trainPos = _pointAt(_route, _progress);

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Map occupies the majority of the screen.
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: trainPos,
              initialZoom: 8,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              // OSM base layer with attribution.
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'app.railbondhu.railbondhu',
              ),
              // Route line (background casing).
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _route,
                    color: colors.primary.withValues(alpha: 0.25),
                    strokeWidth: 9,
                  ),
                ],
              ),
              // Station markers.
              MarkerLayer(
                markers: [
                  for (final station in ['dhaka', 'joydebpur', 'tangail', 'chittagong'])
                    Marker(
                      point: LatLng(23.73518, 90.42605),
                      width: 22,
                      height: 22,
                      child: Container(),
                    ),
                ],
              ),
              // Train marker.
              MarkerLayer(
                markers: [
                  Marker(
                    point: trainPos,
                    width: 118,
                    height: 78,
                    child: Container(),
                  ),
                ],
              ),
            ],
          ),
          // Top overlay: train identity + tracking state.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Card(
              elevation: 0,
              margin: const EdgeInsets.fromLTRB(RBSpace.m, RBSpace.m, RBSpace.m, 0),
              child: Padding(
                padding: const EdgeInsets.all(RBSpace.m),
                child: Row(
                  children: [
                    const Icon(Icons.train, color: Colors.blue, size: 20),
                    const SizedBox(width: RBSpace.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sonar Bangla Express',
                            style: RBTypography.body(context).copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '#726 · Intercity · Dhaka → Chattogram',
                            style: RBTypography.caption(context).copyWith(
                              color: colors.onSurfaceMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    RBStatusChip(status: _status),
                  ],
                ),
              ),
            ),
          ),
          // Floating map controls (zoom, recenter).
          Positioned(
            right: RBSpace.m,
            top: 110,
            child: Column(
              children: [
                _MapButton(
                  icon: Icons.zoom_in,
                  onTap: () => _mapController.move(trainPos, 9),
                ),
                const SizedBox(height: RBSpace.s),
                _MapButton(
                  icon: Icons.zoom_out,
                  onTap: () => _mapController.move(trainPos, 7),
                ),
                const SizedBox(height: RBSpace.s),
                _MapButton(
                  icon: Icons.my_location,
                  color: colors.accent,
                  onTap: () {
                    _mapController.move(trainPos, 8);
                  },
                ),
              ],
            ),
          ),
          // Bottom live-status sheet.
          Positioned(
            left: RBSpace.m,
            right: RBSpace.m,
            bottom: RBSpace.m,
            child: Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(RBSpace.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Data freshness and source indicator.
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getFreshnessColor(),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: RBSpace.s),
                        Expanded(
                          child: Text(
                            _confidenceLabel,
                            style: RBTypography.caption(context).copyWith(
                              color: colors.onSurfaceMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: RBSpace.s),
                        Text(
                          _source == 'demo' ? l10n.demoDataBn : l10n.liveBn,
                          style: RBTypography.caption(context).copyWith(
                            color: colors.onSurfaceDim,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Status line: next station, ETA, speed.
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.nextStationBn,
                                style: RBTypography.caption(context)
                                    .copyWith(color: colors.onSurfaceDim),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _nextStation,
                                style: RBTypography.body(context).copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                l10n.etaBn,
                                style: RBTypography.caption(context)
                                    .copyWith(color: colors.onSurfaceDim),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _eta,
                                style: RBTypography.body(context).copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.speedBn,
                                style: RBTypography.caption(context)
                                    .copyWith(color: colors.onSurfaceDim),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_speed.toInt()} ${l10n.kmphBn}',
                                style: RBTypography.body(context).copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Progress bar showing journey progress.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(RBRadius.full),
                      child: LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: colors.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation(colors.accent),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: RBSpace.xs),
                    // Last update timestamp.
                    Text(
                      '${l10n.lastUpdatedBn}: ${_formatTimeDiff()}',
                      style: RBTypography.caption(context).copyWith(
                        color: colors.onSurfaceDim,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void _initState() {
    super.initState();
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return Material(
      color: color ?? colors.surface,
      borderRadius: BorderRadius.circular(RBRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(RBRadius.sm),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: colors.onSurface, size: 22),
        ),
      ),
    );
  }
}