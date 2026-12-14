import 'dart:async';
import 'package:flutter/material.dart';
import 'models/feeder_models.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';
import 'widgets/feed_control_card.dart';
import 'widgets/feed_tank_gauge.dart';
import 'widgets/lcd_control_card.dart';
import 'widgets/low_feed_banner.dart';
import 'widgets/schedule_card.dart';

void main() {
  runApp(const FishFeederApp());
}

class FishFeederApp extends StatefulWidget {
  const FishFeederApp({super.key});

  @override
  State<FishFeederApp> createState() => _FishFeederAppState();
}

class _FishFeederAppState extends State<FishFeederApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _cycleThemeMode() {
    setState(() {
      switch (_themeMode) {
        case ThemeMode.system:
          _themeMode = ThemeMode.dark;
          break;
        case ThemeMode.dark:
          _themeMode = ThemeMode.light;
          break;
        case ThemeMode.light:
          _themeMode = ThemeMode.system;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaFeed IoT',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      home: FeederDashboardPage(
        themeMode: _themeMode,
        onCycleTheme: _cycleThemeMode,
      ),
    );
  }
}

class FeederDashboardPage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  const FeederDashboardPage({
    super.key,
    required this.themeMode,
    required this.onCycleTheme,
  });

  @override
  State<FeederDashboardPage> createState() => _FeederDashboardPageState();
}

class _FeederDashboardPageState extends State<FeederDashboardPage>
    with SingleTickerProviderStateMixin {
  final FirebaseFeederService _service = FirebaseFeederService();
  Timer? _pollingTimer;
  late final AnimationController _onlineDotController;

  bool _isLoading = true;
  bool _isConnected = false;
  String? _errorMessage;

  int _persenPakan = 0;
  double _jarakCm = 0.0;
  String _statusPakan = 'MENUNGGU';
  String _terakhirUpdate = '--:--:--';

  bool _sedangMemberiPakan = false;
  int _durasiServoMs = 1000;
  bool _isAdjustingSlider = false;
  List<JadwalItem> _jadwalList = [];
  LcdConfig _lcdConfig = const LcdConfig();
  bool _sudahNotifMenipis = false;

  @override
  void initState() {
    super.initState();
    _onlineDotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _fetchData();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _fetchData(),
    );
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _onlineDotController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final snapshot = await _service.fetchSnapshot();
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isConnected = true;
        _errorMessage = null;
        _persenPakan = snapshot.persenPakan;
        _jarakCm = snapshot.jarakCm;
        _statusPakan = snapshot.statusPakan;
        _terakhirUpdate = snapshot.terakhirUpdate;
        _sedangMemberiPakan = snapshot.sedangMemberiPakan;
        if (!_isAdjustingSlider) {
          _durasiServoMs = snapshot.durasiServoMs;
        }
        _jadwalList = snapshot.jadwalList;
        _lcdConfig = snapshot.lcdConfig;
      });

      if (snapshot.persenPakan < 20 &&
          !_sudahNotifMenipis &&
          snapshot.hasSensorData) {
        _sudahNotifMenipis = true;
        _tampilkanPesan(
          'Peringatan: Stok pakan menipis ($_persenPakan%)!',
          isError: true,
        );
      } else if (snapshot.persenPakan >= 20) {
        _sudahNotifMenipis = false;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isConnected = false;
        _errorMessage = 'Tidak dapat terhubung ke Firebase. Periksa internetmu.';
      });
    }
  }

  Future<void> _beriPakanSekarang() async {
    setState(() => _sedangMemberiPakan = true);
    try {
      await _service.triggerFeedNow();
      _tampilkanPesan('Perintah beri pakan dikirim ke ESP32!');
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemberiPakan = false);
      _tampilkanPesan('Gagal mengirim perintah: $e', isError: true);
    }
  }

  Future<void> _simpanDurasiServo(int durasiMs) async {
    _isAdjustingSlider = false;
    try {
      await _service.updateServoDuration(durasiMs);
      _tampilkanPesan(
        'Takaran servo disimpan (${(durasiMs / 1000).toStringAsFixed(1)} dtk)',
      );
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan durasi: $e', isError: true);
    }
  }

  Future<void> _tambahJadwal() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Pilih Jam Pakan Otomatis (WIB)',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    final jamStr =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

    try {
      await _service.addSchedule(jamStr);
      _tampilkanPesan('Jadwal $jamStr WIB ditambahkan');
      await _fetchData();
    } catch (e) {
      _tampilkanPesan('Gagal menambah jadwal: $e', isError: true);
    }
  }

  Future<void> _toggleJadwal(JadwalItem item, bool aktifBaru) async {
    try {
      await _service.toggleSchedule(item.id, aktifBaru);
      await _fetchData();
    } catch (e) {
      _tampilkanPesan('Gagal mengubah jadwal: $e', isError: true);
    }
  }

  Future<void> _hapusJadwal(JadwalItem item) async {
    try {
      await _service.deleteSchedule(item.id);
      _tampilkanPesan('Jadwal ${item.jam} WIB dihapus');
      await _fetchData();
    } catch (e) {
      _tampilkanPesan('Gagal menghapus jadwal: $e', isError: true);
    }
  }

  Future<void> _updateLcd({
    bool? backlight,
    String? mode,
    String? pesan,
    bool? pesanAktif,
    bool? animasiIkan,
    String? successMessage,
  }) async {
    final previous = _lcdConfig;
    setState(() {
      _lcdConfig = _lcdConfig.copyWith(
        backlight: backlight,
        mode: mode,
        pesan: pesan,
        pesanAktif: pesanAktif,
        animasiIkan: animasiIkan,
      );
    });
    try {
      await _service.updateLcdConfig(
        backlight: backlight,
        mode: mode,
        pesan: pesan,
        pesanAktif: pesanAktif,
        animasiIkan: animasiIkan,
      );
      if (successMessage != null) {
        _tampilkanPesan(successMessage);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _lcdConfig = previous);
      _tampilkanPesan('Gagal memperbarui LCD: $e', isError: true);
    }
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(pesan)),
            ],
          ),
          backgroundColor:
              isError ? AppTheme.lowDarkRed : AppTheme.primaryOcean,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  IconData _themeIcon() {
    switch (widget.themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
    }
  }

  String _themeTooltip() {
    switch (widget.themeMode) {
      case ThemeMode.system:
        return 'Tema: Ikuti Sistem';
      case ThemeMode.dark:
        return 'Tema: Gelap';
      case ThemeMode.light:
        return 'Tema: Terang';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryOcean, AppTheme.accentTeal],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.water_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AquaFeed IoT',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  'Smart Fish Feeder',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Status koneksi live
          AnimatedBuilder(
            animation: _onlineDotController,
            builder: (context, _) {
              final dotColor = _isConnected
                  ? AppTheme.fullEmerald
                  : (_isLoading ? AppTheme.mediumAmber : AppTheme.lowRed);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: dotColor.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        boxShadow: _isConnected
                            ? [
                                BoxShadow(
                                  color: dotColor.withValues(
                                    alpha: 0.4 + _onlineDotController.value * 0.5,
                                  ),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isLoading
                          ? 'Memuat'
                          : (_isConnected ? 'Online' : 'Offline'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: dotColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: _themeTooltip(),
            onPressed: widget.onCycleTheme,
            icon: Icon(_themeIcon()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: RefreshIndicator(
            onRefresh: _fetchData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // Pesan error koneksi
                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lowRed.withValues(
                        alpha: isDark ? 0.18 : 0.1,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.lowRed.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          color: AppTheme.lowRed,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _fetchData,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),

                // Banner animasi darurat jika pakan < 20%
                LowFeedBanner(
                  visible: _isConnected && _persenPakan < 20,
                  persenPakan: _persenPakan,
                ),

                // Kartu Tangki Pakan Animasi
                FeedTankGaugeCard(
                  persenPakan: _persenPakan,
                  jarakCm: _jarakCm,
                  statusPakan: _statusPakan,
                  terakhirUpdate: _terakhirUpdate,
                  isFeeding: _sedangMemberiPakan,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 16),

                // Kartu Kontrol Manual & Takaran Servo
                FeedControlCard(
                  isFeeding: _sedangMemberiPakan,
                  durasiServoMs: _durasiServoMs,
                  onFeedNow: _beriPakanSekarang,
                  onSliderStart: () => _isAdjustingSlider = true,
                  onDurationChanged: (val) {
                    setState(() => _durasiServoMs = val);
                  },
                  onDurationCommitted: _simpanDurasiServo,
                ),

                const SizedBox(height: 16),

                // Kartu Jadwal Otomatis
                ScheduleCard(
                  jadwalList: _jadwalList,
                  onAddSchedule: _tambahJadwal,
                  onToggleSchedule: _toggleJadwal,
                  onDeleteSchedule: _hapusJadwal,
                ),

                const SizedBox(height: 16),

                // Kartu Kontrol Layar LCD 16x2
                LcdControlCard(
                  config: _lcdConfig,
                  persenPakan: _persenPakan,
                  isFeeding: _sedangMemberiPakan,
                  onBacklightChanged: (val) => _updateLcd(
                    backlight: val,
                    successMessage:
                        val ? 'Backlight LCD dinyalakan' : 'Backlight LCD dimatikan',
                  ),
                  onAnimasiIkanChanged: (val) => _updateLcd(
                    animasiIkan: val,
                    successMessage: val
                        ? 'Animasi ikan diaktifkan'
                        : 'Animasi ikan dinonaktifkan',
                  ),
                  onModeChanged: (mode) => _updateLcd(
                    mode: mode,
                    successMessage: 'Mode LCD diubah ke $mode',
                  ),
                  onSendMessage: (msg) => _updateLcd(
                    pesan: msg,
                    pesanAktif: true,
                    successMessage: 'Pesan dikirim ke LCD 16×2!',
                  ),
                  onClearMessage: () => _updateLcd(
                    pesan: '',
                    pesanAktif: false,
                    successMessage: 'Pesan LCD dihapus',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
