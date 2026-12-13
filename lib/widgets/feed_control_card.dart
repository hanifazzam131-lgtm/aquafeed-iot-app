import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class FeedControlCard extends StatefulWidget {
  final bool isFeeding;
  final int durasiServoMs;
  final VoidCallback onFeedNow;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<int> onDurationCommitted;
  final VoidCallback onSliderStart;

  const FeedControlCard({
    super.key,
    required this.isFeeding,
    required this.durasiServoMs,
    required this.onFeedNow,
    required this.onDurationChanged,
    required this.onDurationCommitted,
    required this.onSliderStart,
  });

  @override
  State<FeedControlCard> createState() => _FeedControlCardState();
}

class _FeedControlCardState extends State<FeedControlCard> {
  bool _isPressed = false;

  static const _presets = [
    (label: 'Sedikit', ms: 600, icon: Icons.grain_rounded),
    (label: 'Sedang', ms: 1200, icon: Icons.blur_on_rounded),
    (label: 'Banyak', ms: 2500, icon: Icons.scatter_plot_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondsText = (widget.durasiServoMs / 1000).toStringAsFixed(1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Kontrol & Takaran Pakan',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tombol Hero "Beri Pakan Sekarang"
            GestureDetector(
              onTapDown: widget.isFeeding
                  ? null
                  : (_) => setState(() => _isPressed = true),
              onTapUp: widget.isFeeding
                  ? null
                  : (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: widget.isFeeding
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      widget.onFeedNow();
                    },
              child: AnimatedScale(
                scale: _isPressed ? 0.97 : 1.0,
                duration: const Duration(milliseconds: 120),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.isFeeding
                          ? [AppTheme.mediumAmber, AppTheme.mediumOrange]
                          : [AppTheme.primaryOcean, AppTheme.accentTeal],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: (widget.isFeeding
                                ? AppTheme.mediumOrange
                                : AppTheme.primaryOcean)
                            .withValues(alpha: 0.32),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: widget.isFeeding
                            ? const SizedBox(
                                key: ValueKey('loading'),
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.set_meal_rounded,
                                key: ValueKey('icon'),
                                color: Colors.white,
                                size: 22,
                              ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.isFeeding
                            ? 'Katup Sedang Terbuka...'
                            : 'Beri Pakan Sekarang',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Header Durasi Servo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Durasi Buka Katup',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.durasiServoMs} ms ($secondsText dtk)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Preset Takaran Cepat
            Row(
              children: _presets.map((preset) {
                final isSelected = (widget.durasiServoMs - preset.ms).abs() <= 50;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: preset == _presets.last ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onDurationChanged(preset.ms);
                        widget.onDurationCommitted(preset.ms);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary.withValues(
                                  alpha: isDark ? 0.24 : 0.12,
                                )
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.04)
                                  : const Color(0xFFF3F7FC)),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 1.4,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              preset.icon,
                              size: 18,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preset.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 6),

            Slider(
              value: widget.durasiServoMs.toDouble().clamp(200, 5000),
              min: 200,
              max: 5000,
              divisions: 48,
              label: '${widget.durasiServoMs} ms',
              onChangeStart: (_) => widget.onSliderStart(),
              onChanged: (val) => widget.onDurationChanged(val.round()),
              onChangeEnd: (val) => widget.onDurationCommitted(val.round()),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '0.2 dtk',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Atur lama bukaan servo sesuai porsi',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '5.0 dtk',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
