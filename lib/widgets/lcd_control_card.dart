import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/feeder_models.dart';
import '../theme/app_theme.dart';

class LcdControlCard extends StatefulWidget {
  final LcdConfig config;
  final int persenPakan;
  final bool isFeeding;
  final ValueChanged<bool> onBacklightChanged;
  final ValueChanged<bool> onAnimasiIkanChanged;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<String> onSendMessage;
  final VoidCallback onClearMessage;

  const LcdControlCard({
    super.key,
    required this.config,
    required this.persenPakan,
    required this.isFeeding,
    required this.onBacklightChanged,
    required this.onAnimasiIkanChanged,
    required this.onModeChanged,
    required this.onSendMessage,
    required this.onClearMessage,
  });

  @override
  State<LcdControlCard> createState() => _LcdControlCardState();
}

class _LcdControlCardState extends State<LcdControlCard> {
  late final TextEditingController _msgController;
  late final FocusNode _msgFocusNode;

  @override
  void initState() {
    super.initState();
    _msgController = TextEditingController(text: widget.config.pesan);
    _msgFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant LcdControlCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_msgFocusNode.hasFocus &&
        widget.config.pesan != oldWidget.config.pesan &&
        _msgController.text != widget.config.pesan) {
      _msgController.text = widget.config.pesan;
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    _msgFocusNode.dispose();
    super.dispose();
  }

  (String, String) _previewLines() {
    if (widget.isFeeding) {
      return ('>> FEEDING! <<  ', '><o>   ::   <o><');
    }

    final mode = widget.config.mode;
    final activeMsg = _msgController.text.trim().isNotEmpty
        ? _msgController.text.trim()
        : widget.config.pesan.trim();

    if (mode == 'IKAN') {
      return ('~   AquaFeed   ~', '   ><o>  o      ');
    }

    if (mode == 'PESAN') {
      final line2 = activeMsg.isEmpty
          ? 'Tidak ada pesan '
          : (activeMsg.length > 16 ? activeMsg.substring(0, 16) : activeMsg);
      return ('Pesan:    WIB   ', line2.padRight(16));
    }

    // AUTO atau STOK
    final filled = ((widget.persenPakan / 10).round()).clamp(0, 10);
    final bar = '${'#' * filled}${'-' * (10 - filled)}';
    final tag = widget.persenPakan < 20
        ? 'LO'
        : (widget.persenPakan < 50 ? 'MD' : 'OK');
    final persenStr = '${widget.persenPakan}%'.padLeft(4);
    return ('WIB Live  $persenStr  ', '[$bar] $tag*');
  }

  void _submitMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) {
      widget.onClearMessage();
      return;
    }
    _msgFocusNode.unfocus();
    widget.onSendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final (line1, line2) = _previewLines();
    final blOn = widget.config.backlight;

    const modes = [
      ('AUTO', 'Auto Slide', Icons.autorenew_rounded),
      ('STOK', 'Stok', Icons.bar_chart_rounded),
      ('IKAN', 'Ikan', Icons.set_meal_rounded),
      ('PESAN', 'Pesan', Icons.message_rounded),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(
                      alpha: isDark ? 0.2 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.monitor_rounded,
                    color: AppTheme.accentTeal,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Layar LCD 16×2',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Mode animasi, backlight & pesan kustom',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (blOn ? AppTheme.fullEmerald : Colors.grey)
                        .withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    blOn ? 'ON' : 'OFF',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: blOn ? AppTheme.fullEmerald : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Mini Preview LCD 16x2
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1722),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: blOn
                      ? AppTheme.accentTeal.withValues(alpha: 0.45)
                      : Colors.grey.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: blOn
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0B4F8C), Color(0xFF0A66B5)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF1A222B), Color(0xFF151C24)],
                        ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: blOn
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0EA5E9).withValues(alpha: 0.25),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line1,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: blOn
                            ? const Color(0xFFE0F7FF)
                            : Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      line2,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: blOn
                            ? const Color(0xFFBAE6FD)
                            : Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Mode Tampilan
            Text(
              'Mode Tampilan LCD',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: modes.map((entry) {
                final (value, label, icon) = entry;
                final selected = widget.config.mode == value;
                return ChoiceChip(
                  avatar: Icon(
                    icon,
                    size: 16,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppTheme.primaryOcean,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                  onSelected: (_) => widget.onModeChanged(value),
                );
              }).toList(),
            ),

            const SizedBox(height: 12),

            // Switch Backlight & Animasi Ikan
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Lampu Latar (Backlight)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              subtitle: const Text(
                'Matikan saat malam jika terlalu terang',
                style: TextStyle(fontSize: 12),
              ),
              value: widget.config.backlight,
              onChanged: widget.onBacklightChanged,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Slide Animasi Ikan Berenang',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              subtitle: const Text(
                'Tampilkan akuarium mini saat Mode Auto',
                style: TextStyle(fontSize: 12),
              ),
              value: widget.config.animasiIkan,
              onChanged: widget.onAnimasiIkanChanged,
            ),

            const Divider(height: 22),

            // Input Pesan Kustom
            Text(
              'Pesan Kustom ke LCD',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Maks 32 huruf/angka (otomatis berjalan jika > 16 karakter)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _msgController,
              focusNode: _msgFocusNode,
              maxLength: 32,
              textInputAction: TextInputAction.send,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[ -~]')),
              ],
              onSubmitted: (_) => _submitMessage(),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Contoh: Jangan lupa isi pakan!',
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : const Color(0xFFF3F7FB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                prefixIcon: const Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _submitMessage,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryOcean,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text(
                      'Kirim ke LCD',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (widget.config.pesanAktif ||
                    widget.config.pesan.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      _msgController.clear();
                      _msgFocusNode.unfocus();
                      widget.onClearMessage();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.lowRed,
                      side: BorderSide(
                        color: AppTheme.lowRed.withValues(alpha: 0.5),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Hapus'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
