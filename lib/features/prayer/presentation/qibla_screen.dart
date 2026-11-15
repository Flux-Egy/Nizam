import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/system_compass.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/qibla.dart';

/// A compass that points to the Kaaba.
///
/// The direction itself is pure maths from the saved location; the phone's
/// compass only turns the dial. Without a compass the bearing is still
/// shown as a number of degrees from north.
class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  /// Within this many degrees, the phone counts as facing the Qibla.
  static const double tolerance = 5;

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  StreamSubscription<CompassReading>? _subscription;
  CompassReading? _reading;
  bool _noCompass = false;
  bool _wasFacing = false;

  /// Smoothed heading, as a unit vector so 359° and 1° average to 0°.
  double _x = 0;
  double _y = 0;

  @override
  void initState() {
    super.initState();
    final location = ref.read(settingsProvider).prayerLocation;
    if (location == null) return;
    _subscription = ref
        .read(compassSourceProvider)(location.latitude, location.longitude)
        .listen(_onReading, onError: (Object _) {
          if (mounted) setState(() => _noCompass = true);
        });
  }

  void _onReading(CompassReading reading) {
    const rad = math.pi / 180;
    final first = _reading == null;
    // A light low-pass filter so the dial does not jitter.
    const k = 0.25;
    final x = math.cos(reading.heading * rad);
    final y = math.sin(reading.heading * rad);
    _x = first ? x : _x + (x - _x) * k;
    _y = first ? y : _y + (y - _y) * k;
    final smoothed = (math.atan2(_y, _x) / rad + 360) % 360;
    if (!mounted) return;
    setState(() {
      _reading = CompassReading(heading: smoothed, accuracy: reading.accuracy);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final location = ref.watch(settingsProvider.select((s) => s.prayerLocation));

    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.qiblaTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.qiblaNeedsLocation, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.prayerSettings),
                  icon: const Icon(Icons.place_outlined),
                  label: Text(l10n.chooseCity),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final qibla = qiblaBearing(location.latitude, location.longitude);
    final distance = distanceToKaabaKm(location.latitude, location.longitude);
    final reading = _reading;
    final turn = reading == null ? null : turnTowardsQibla(qibla, reading.heading);
    final facing = turn != null && turn.abs() <= QiblaScreen.tolerance;
    if (facing && !_wasFacing) HapticFeedback.mediumImpact();
    _wasFacing = facing;

    final String guidance;
    if (_noCompass) {
      guidance = l10n.qiblaNoCompass;
    } else if (turn == null) {
      guidance = l10n.qiblaWaiting;
    } else if (facing) {
      guidance = l10n.qiblaFacing;
    } else if (turn > 0) {
      guidance = l10n.qiblaTurnRight(turn.round());
    } else {
      guidance = l10n.qiblaTurnLeft((-turn).round());
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.qiblaTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Column(
              children: [
                Text(
                  guidance,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: facing ? context.colors.success : null,
                  ),
                ),
                const SizedBox(height: 16),
                // The dial is always laid out left-to-right: east is on the
                // right of a compass in every language.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _Dial(
                      heading: reading?.heading ?? 0,
                      qibla: qibla,
                      facing: facing,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.qiblaBearing(qibla.round()),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.qiblaDistance(distance.round(), location.name),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (reading?.needsCalibration ?? false) ...[
            const SizedBox(height: 14),
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.screen_rotation_alt_rounded, color: scheme.error),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.qiblaCalibrate)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            l10n.qiblaHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The compass rose, turned so north points north, with the Kaaba marked on
/// its rim at the Qibla bearing. The phone's own direction is the fixed
/// pointer at the top.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.heading,
    required this.qibla,
    required this.facing,
  });

  final double heading;
  final double qibla;
  final bool facing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = facing ? context.colors.success : scheme.primary;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest.shortestSide;
        final radius = size / 2;
        const rad = math.pi / 180;
        final qiblaAngle = qibla * rad;
        return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedRotation(
              turns: -heading / 360,
              duration: const Duration(milliseconds: 200),
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RosePainter(
                          ring: scheme.outlineVariant,
                          tick: scheme.onSurfaceVariant,
                          north: scheme.error,
                          qibla: accent,
                          qiblaAngle: qiblaAngle,
                        ),
                      ),
                    ),
                    for (final (label, angle) in [
                      ('N', 0.0),
                      ('E', 90.0),
                      ('S', 180.0),
                      ('W', 270.0),
                    ])
                      Positioned(
                        left: radius + (radius - 34) * math.sin(angle * rad) - 10,
                        top: radius - (radius - 34) * math.cos(angle * rad) - 12,
                        width: 20,
                        height: 24,
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: label == 'N'
                                  ? scheme.error
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: radius + (radius - 70) * math.sin(qiblaAngle) - 18,
                      top: radius - (radius - 70) * math.cos(qiblaAngle) - 18,
                      width: 36,
                      height: 36,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.mosque_rounded,
                          size: 20,
                          color: context.colors.onFill(accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The phone's direction: straight up.
            Align(
              alignment: Alignment.topCenter,
              child: Icon(Icons.arrow_drop_down_rounded, size: 44, color: accent),
            ),
          ],
        );
      },
    );
  }
}

class _RosePainter extends CustomPainter {
  _RosePainter({
    required this.ring,
    required this.tick,
    required this.north,
    required this.qibla,
    required this.qiblaAngle,
  });

  final Color ring;
  final Color tick;
  final Color north;
  final Color qibla;
  final double qiblaAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 12;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ring,
    );
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (var deg = 0; deg < 360; deg += 10) {
      final a = deg * math.pi / 180;
      final major = deg % 90 == 0;
      final length = major ? 14.0 : 7.0;
      final dir = Offset(math.sin(a), -math.cos(a));
      tickPaint
        ..color = deg == 0 ? north : tick
        ..strokeWidth = major ? 3 : 1.5;
      canvas.drawLine(
        center + dir * radius,
        center + dir * (radius - length),
        tickPaint,
      );
    }
    // A line from the centre towards the Kaaba.
    final dir = Offset(math.sin(qiblaAngle), -math.cos(qiblaAngle));
    canvas.drawLine(
      center,
      center + dir * (radius - 52),
      Paint()
        ..color = qibla
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 6, Paint()..color = qibla);
  }

  @override
  bool shouldRepaint(_RosePainter old) =>
      old.ring != ring ||
      old.tick != tick ||
      old.north != north ||
      old.qibla != qibla ||
      old.qiblaAngle != qiblaAngle;
}
