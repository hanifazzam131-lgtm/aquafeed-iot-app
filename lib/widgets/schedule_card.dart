import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/feeder_models.dart';

class ScheduleCard extends StatelessWidget {
  final List<JadwalItem> jadwalList;
  final VoidCallback onAddSchedule;
  final void Function(JadwalItem item, bool aktif) onToggleSchedule;
  final void Function(JadwalItem item) onDeleteSchedule;

  const ScheduleCard({
    super.key,
    required this.jadwalList,
    required this.onAddSchedule,
    required this.onToggleSchedule,
    required this.onDeleteSchedule,
  });

  JadwalItem? _cariJadwalBerikutnya() {
    final aktifList = jadwalList.where((j) => j.aktif).toList();
    if (aktifList.isEmpty) return null;

    final now = TimeOfDay.now();
    final nowMenit = now.hour * 60 + now.minute;

    for (final item in aktifList) {
      if (item.totalMenit > nowMenit) return item;
    }
    return aktifList.first;
  }

  IconData _iconWaktu(int jam) {
    if (jam >= 5 && jam < 11) return Icons.wb_sunny_rounded;
    if (jam >= 11 && jam < 15) return Icons.light_mode_rounded;
    if (jam >= 15 && jam < 18) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  String _labelWaktu(int jam) {
    if (jam >= 5 && jam < 11) return 'Pagi';
    if (jam >= 11 && jam < 15) return 'Siang';
    if (jam >= 15 && jam < 18) return 'Sore';
    return 'Malam';
  }

  Future<void> _konfirmasiHapus(BuildContext context, JadwalItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Jadwal?'),
        content: Text('Jadwal pakan otomatis pukul ${item.jam} WIB akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onDeleteSchedule(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nextSchedule = _cariJadwalBerikutnya();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        Icons.alarm_rounded,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jadwal Otomatis',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (nextSchedule != null)
                          Text(
                            'Berikutnya: ${nextSchedule.jam} WIB',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: onAddSchedule,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (jadwalList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 26,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : const Color(0xFFF5F8FC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.schedule_send_rounded,
                        size: 30,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum Ada Jadwal Pakan',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tambahkan jam makan rutin agar ESP32 memberi pakan otomatis meski HP tidak dibuka.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: jadwalList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = jadwalList[index];
                  final isNext = nextSchedule?.id == item.id;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: item.aktif
                          ? (isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : const Color(0xFFF2F8FF))
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.025)
                              : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isNext
                            ? theme.colorScheme.primary.withValues(alpha: 0.45)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: (item.aktif
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant)
                                .withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _iconWaktu(item.jamAngka),
                            size: 20,
                            color: item.aktif
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    item.jam,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: item.aktif
                                          ? theme.colorScheme.onSurface
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'WIB',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${_labelWaktu(item.jamAngka)} • ${item.aktif ? "Aktif" : "Nonaktif"}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: item.aktif
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: item.aktif,
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            onToggleSchedule(item, val);
                          },
                        ),
                        IconButton(
                          tooltip: 'Hapus jadwal',
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red.shade400,
                            size: 21,
                          ),
                          onPressed: () => _konfirmasiHapus(context, item),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
