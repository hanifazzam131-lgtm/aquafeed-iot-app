import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FeedTankGaugeCard extends StatefulWidget {
  final int persenPakan;
  final double jarakCm;
  final String statusPakan;
  final String terakhirUpdate;
  final bool isFeeding;
  final bool isLoading;

  const FeedTankGaugeCard({
    super.key,
    required this.persenPakan,
    required this.jarakCm,
    required this.statusPakan,
    required this.terakhirUpdate,
    required this.isFeeding,
    required this.isLoading,
  });

  @override
  State<FeedTankGaugeCard> createState() => _FeedTankGaugeCardState();
}

class _FeedTankGaugeCardState extends State<FeedTankGaugeCard>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _pulseController;
  late final AnimationController _pelletController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _pelletController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isFeeding) {
      _pelletController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant FeedTankGaugeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFeeding && !_pelletController.isAnimating) {
      _pelletController.repeat();
    } else if (!widget.isFeeding && _pelletController.isAnimating) {
      _pelletController.stop();
      _pelletController.reset();
    }

    // Sesuaikan kecepatan gelombang berdasarkan kondisi pakan
    final targetDuration = widget.persenPakan < 20
        ? const Duration(milliseconds: 1500)
        : (widget.persenPakan < 50
            ? const Duration(milliseconds: 2200)
            : const Duration(milliseconds: 3000));
    if (_waveController.duration != targetDuration) {
      _waveController.duration = targetDuration;
      _waveController.repeat();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    _pelletController.dispose();
    super.dispose();
  }

  String _subtitleKondisi(int persen) {
    if (widget.isFeeding) return 'Katup terbuka, pakan sedang dituangkan...';
    if (persen < 20) return 'Stok kritis! Segera isi ulang wadah pakan.';
    if (persen < 50) return 'Stok mulai berkurang, siapkan isi ulang.';
    if (persen >= 80) return 'Wadah pakan penuh & kondisi sangat optimal.';
    return 'Stok pakan masih aman untuk beberapa hari.';
  }

  IconData _statusIcon(int persen) {
    if (widget.isFeeding) return Icons.water_drop_rounded;
    if (persen < 20) return Icons.warning_amber_rounded;
    if (persen < 50) return Icons.inventory_2_rounded;
    return Icons.verified_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = AppTheme.statusColor(widget.persenPakan);
    final isLow = widget.persenPakan < 20;
    final isFull = widget.persenPakan >= 50;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header kartu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _statusIcon(widget.persenPakan),
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Stok Wadah Pakan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    widget.isLoading ? 'MEMUAT' : widget.statusPakan,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Area utama: Tangki Animasi + Angka & Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Tangki Pakan Animasi
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    end: widget.persenPakan.clamp(0, 100) / 100.0,
                  ),
                  duration: const Duration(milliseconds: 850),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedFill, _) {
                    return AnimatedBuilder(
                      animation: Listenable.merge([
                        _waveController,
                        _pulseController,
                        _pelletController,
                      ]),
                      builder: (context, _) {
                        final glowAlpha = isLow
                            ? 0.18 + (_pulseController.value * 0.28)
                            : (isFull
                                ? 0.12 + (_pulseController.value * 0.08)
                                : 0.14);
                        return Column(
                          children: [
                            Container(
                              width: 116,
                              height: 158,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: statusColor.withValues(
                                      alpha: glowAlpha,
                                    ),
                                    blurRadius: isLow ? 22 : 16,
                                    spreadRadius: isLow ? 2 : 0,
                                  ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: _FeedTankPainter(
                                  fillLevel: animatedFill,
                                  wavePhase: _waveController.value * 2 * math.pi,
                                  pulseValue: _pulseController.value,
                                  gradientColors:
                                      AppTheme.tankGradient(widget.persenPakan),
                                  isDark: isDark,
                                  isLow: isLow,
                                  isFull: isFull,
                                ),
                              ),
                            ),
                            // Corong / nozzle bawah + animasi pelet jatuh saat feeding
                            SizedBox(
                              width: 72,
                              height: 24,
                              child: CustomPaint(
                                painter: _NozzlePelletPainter(
                                  isFeeding: widget.isFeeding,
                                  progress: _pelletController.value,
                                  isDark: isDark,
                                  accentColor: statusColor,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),

                const SizedBox(width: 20),

                // Informasi Persentase & Detail Sensor
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(end: widget.persenPakan),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$value',
                                style: TextStyle(
                                  fontSize: 54,
                                  fontWeight: FontWeight.w900,
                                  color: statusColor,
                                  height: 1,
                                  letterSpacing: -2,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '%',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          _subtitleKondisi(widget.persenPakan),
                          key: ValueKey(
                            '${widget.isFeeding}_${widget.persenPakan ~/ 20}',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _MetricMiniRow(
                        icon: Icons.straighten_rounded,
                        label: 'Jarak Sensor',
                        value: '${widget.jarakCm.toStringAsFixed(1)} cm',
                      ),
                      const SizedBox(height: 8),
                      _MetricMiniRow(
                        icon: Icons.schedule_rounded,
                        label: 'Update',
                        value: widget.terakhirUpdate,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricMiniRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricMiniRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xFFF3F7FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedTankPainter extends CustomPainter {
  final double fillLevel;
  final double wavePhase;
  final double pulseValue;
  final List<Color> gradientColors;
  final bool isDark;
  final bool isLow;
  final bool isFull;

  _FeedTankPainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.pulseValue,
    required this.gradientColors,
    required this.isDark,
    required this.isLow,
    required this.isFull,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));

    // Latar belakang tabung kaca
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF0C1524) : const Color(0xFFEAF2FA);
    canvas.drawRRect(rrect, bgPaint);

    // Clip isi tabung
    canvas.save();
    canvas.clipRRect(rrect);

    final clampedFill = fillLevel.clamp(0.0, 1.0);
    final liquidTop = size.height * (1.0 - clampedFill);
    final waveAmp = clampedFill <= 0.02
        ? 0.0
        : (isLow ? 5.5 : (isFull ? 4.2 : 5.0));

    // Gelombang belakang (lebih transparan)
    final backWavePath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = liquidTop +
          math.sin((x / size.width * 2 * math.pi) - wavePhase + 1.2) *
              (waveAmp * 0.85);
      backWavePath.lineTo(x, y);
    }
    backWavePath
      ..lineTo(size.width, size.height)
      ..close();

    final backPaint = Paint()
      ..color = gradientColors.first.withValues(alpha: 0.4);
    canvas.drawPath(backWavePath, backPaint);

    // Gelombang utama dengan gradasi
    final frontWavePath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = liquidTop +
          math.sin((x / size.width * 2 * math.pi) + wavePhase) * waveAmp;
      frontWavePath.lineTo(x, y);
    }
    frontWavePath
      ..lineTo(size.width, size.height)
      ..close();

    final liquidPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: gradientColors,
      ).createShader(Rect.fromLTWH(0, liquidTop - 10, size.width, size.height));
    canvas.drawPath(frontWavePath, liquidPaint);

    // Partikel animasi di dalam tangki
    if (clampedFill > 0.08) {
      final particlePaint = Paint()..style = PaintingStyle.fill;
      if (isFull) {
        // Gelembung / kilau naik halus saat penuh
        for (int i = 0; i < 6; i++) {
          final t = ((wavePhase / (2 * math.pi)) + i * 0.19) % 1.0;
          final px = 18.0 + ((i * 29) % (size.width - 36));
          final py = size.height - (t * (size.height - liquidTop - 8));
          if (py > liquidTop + 6) {
            particlePaint.color =
                Colors.white.withValues(alpha: (1.0 - t) * 0.45);
            canvas.drawCircle(Offset(px, py), 2.2 + (i % 3), particlePaint);
          }
        }
      } else if (isLow) {
        // Denyut merah peringatan di bagian kosong tabung saat low
        final warnOverlay = Paint()
          ..color = AppTheme.lowRed.withValues(alpha: 0.06 + pulseValue * 0.1);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, liquidTop),
          warnOverlay,
        );
      } else {
        // Titik-titik pelet halus saat sedang
        for (int i = 0; i < 5; i++) {
          final t = ((wavePhase / (2 * math.pi)) + i * 0.23) % 1.0;
          final px = 20.0 + ((i * 23) % (size.width - 40));
          final py =
              liquidTop + 14 + ((i * 19 + t * 10) % math.max(12, size.height - liquidTop - 20));
          particlePaint.color = Colors.white.withValues(alpha: 0.28);
          canvas.drawCircle(Offset(px, py), 2.0, particlePaint);
        }
      }
    }

    // Garis takaran tipis di sisi kanan
    final tickPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.16)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final ratio in [0.2, 0.5, 0.8]) {
      final y = size.height * (1.0 - ratio);
      canvas.drawLine(
        Offset(size.width - 16, y),
        Offset(size.width - 7, y),
        tickPaint,
      );
    }

    // Efek kilau kaca vertikal di sisi kiri
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: isDark ? 0.16 : 0.45),
          Colors.white.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(10, 12, 12, size.height - 24));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 14, 9, size.height - 28),
        const Radius.circular(8),
      ),
      glossPaint,
    );

    canvas.restore();

    // Bingkai luar tabung
    final borderColor = isLow
        ? AppTheme.lowRed.withValues(alpha: 0.55 + pulseValue * 0.4)
        : (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : const Color(0xFFC4D7EA));
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isLow ? 2.4 : 2.0
      ..color = borderColor;
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _FeedTankPainter oldDelegate) {
    return oldDelegate.fillLevel != fillLevel ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isLow != isLow;
  }
}

class _NozzlePelletPainter extends CustomPainter {
  final bool isFeeding;
  final double progress;
  final bool isDark;
  final Color accentColor;

  _NozzlePelletPainter({
    required this.isFeeding,
    required this.progress,
    required this.isDark,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Bentuk corong mini di bawah tangki
    final nozzlePath = Path()
      ..moveTo(size.width * 0.22, 0)
      ..lineTo(size.width * 0.78, 0)
      ..lineTo(size.width * 0.64, 9)
      ..lineTo(size.width * 0.36, 9)
      ..close();

    final nozzlePaint = Paint()
      ..color = isFeeding
          ? accentColor
          : (isDark ? const Color(0xFF283852) : const Color(0xFFC4D7EA));
    canvas.drawPath(nozzlePath, nozzlePaint);

    // Animasi butiran pelet jatuh saat katup terbuka
    if (isFeeding) {
      final pelletPaint = Paint()..color = const Color(0xFFF59E0B);
      for (int i = 0; i < 4; i++) {
        final t = (progress + i * 0.25) % 1.0;
        final x = size.width * 0.5 + math.sin(i * 2.4) * 7;
        final y = 10 + t * (size.height - 10);
        pelletPaint.color =
            const Color(0xFFF59E0B).withValues(alpha: (1.0 - t).clamp(0.2, 1.0));
        canvas.drawCircle(Offset(x, y), 2.6, pelletPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NozzlePelletPainter oldDelegate) {
    return oldDelegate.isFeeding != isFeeding ||
        oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark;
  }
}
