import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import 'qibla_provider.dart';
import 'widgets/calibration_overlay.dart';
import 'widgets/compass_widget.dart';
import 'widgets/static_bearing.dart';

class _CrosshairPainter extends CustomPainter {
  final bool isDark;
  const _CrosshairPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? AppColors.sage : AppColors.deepGreen)
          .withValues(alpha: 0.18)
      ..strokeWidth = 1.0;

    // Vertical line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    // Horizontal line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CrosshairPainter old) => old.isDark != isDark;
}

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      ref.read(qiblaProvider.notifier).retryAfterSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(qiblaProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    final normalizedBearing = state.qiblaOffset != null
        ? (state.qiblaOffset! % 360).toStringAsFixed(1)
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text('Qibla Compass', style: theme.textTheme.bodyLarge),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Full-screen crosshair lines (fixed, not rotating)
          Positioned.fill(
            child: CustomPaint(
              painter: _CrosshairPainter(isDark: isDark),
            ),
          ),
          if (state.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (state.needsLocationPermission)
            _LocationPermissionPrompt(
              onGrant: () => ref.read(qiblaProvider.notifier).requestLocationPermission(),
            )
          else if (!state.hasMagnetometer)
            StaticBearing(
              bearing: state.staticBearing!,
              compassDirection: state.compassDirection!,
            )
          else
            Column(
              children: [
                const Spacer(),
                CompassWidget(
                  qiblaDirection: state.qiblaDirection ?? 0,
                  compassHeading: state.compassHeading ?? 0,
                  qiblaOffset: state.qiblaOffset ?? 0,
                  isAligned: state.isAligned,
                ),
                const Spacer(),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextButton(
                      onPressed: () =>
                          ref.read(qiblaProvider.notifier).showCalibration(),
                      style: TextButton.styleFrom(
                        foregroundColor: primaryColor,
                      ),
                      child: const Text('Calibrate'),
                    ),
                  ),
                ),
              ],
            ),
          if (state.needsCalibration)
            CalibrationOverlay(
              onDismiss: () =>
                  ref.read(qiblaProvider.notifier).dismissCalibration(),
            ),
        ],
      ),
    );
  }
}

class _LocationPermissionPrompt extends StatelessWidget {
  final VoidCallback onGrant;
  const _LocationPermissionPrompt({required this.onGrant});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Location access needed',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.sage : AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The Qibla compass needs your location to calculate the correct direction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onGrant,
              icon: const Icon(Icons.my_location, size: 18),
              label: const Text('Enable Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sage,
                foregroundColor: AppColors.cream,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
