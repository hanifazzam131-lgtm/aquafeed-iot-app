import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/feeder_models.dart';

class FirebaseFeederService {
  static const String baseUrl =
      'https://pakan-ikan-iot-72140-default-rtdb.asia-southeast1.firebasedatabase.app';

  Future<FeederSnapshot> fetchSnapshot() async {
    final response = await http
        .get(Uri.parse('$baseUrl/feeder.json'))
        .timeout(const Duration(seconds: 6));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final dynamic raw = jsonDecode(response.body);
    final Map<String, dynamic> data =
        raw is Map<String, dynamic> ? raw : <String, dynamic>{};

    final sensor = data['sensor'] is Map<String, dynamic>
        ? data['sensor'] as Map<String, dynamic>
        : <String, dynamic>{};
    final kontrol = data['kontrol'] is Map<String, dynamic>
        ? data['kontrol'] as Map<String, dynamic>
        : <String, dynamic>{};
    final jadwalRaw = data['jadwal'] is Map<String, dynamic>
        ? data['jadwal'] as Map<String, dynamic>
        : <String, dynamic>{};
    final lcdRaw = data['lcd'] is Map<String, dynamic>
        ? data['lcd'] as Map<String, dynamic>
        : <String, dynamic>{};

    final int persenBaru =
        ((sensor['persen_pakan'] as num?)?.toInt() ?? 0).clamp(0, 100);
    final double jarakBaru = (sensor['jarak_cm'] as num?)?.toDouble() ?? 0.0;
    final String statusBaru = (sensor['status'] as String?) ??
        (persenBaru < 20 ? 'PAKAN MENIPIS' : 'AMAN');
    final String updateBaru =
        (sensor['terakhir_update'] as String?) ?? '--:--:--';

    final bool manualFlag = kontrol['beri_pakan_sekarang'] == true;
    final int durasiBaru =
        ((kontrol['durasi_buka_servo_ms'] as num?)?.toInt() ?? 1000)
            .clamp(200, 5000);

    final List<JadwalItem> parsedJadwal = [];
    jadwalRaw.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        parsedJadwal.add(
          JadwalItem(
            id: key,
            jam: (value['jam'] as String?) ?? '00:00',
            aktif: value['aktif'] == true,
          ),
        );
      }
    });
    parsedJadwal.sort((a, b) => a.jam.compareTo(b.jam));

    final String rawMode = (lcdRaw['mode'] as String?) ?? 'AUTO';
    const validModes = {'AUTO', 'STOK', 'IKAN', 'PESAN'};
    final LcdConfig lcdConfig = LcdConfig(
      backlight: lcdRaw.containsKey('backlight') ? lcdRaw['backlight'] == true : true,
      mode: validModes.contains(rawMode) ? rawMode : 'AUTO',
      pesan: (lcdRaw['pesan'] as String?) ?? '',
      pesanAktif: lcdRaw['pesan_aktif'] == true,
      animasiIkan: lcdRaw.containsKey('animasi_ikan')
          ? lcdRaw['animasi_ikan'] == true
          : true,
    );

    return FeederSnapshot(
      persenPakan: persenBaru,
      jarakCm: jarakBaru,
      statusPakan: statusBaru,
      terakhirUpdate: updateBaru,
      sedangMemberiPakan: manualFlag,
      durasiServoMs: durasiBaru,
      jadwalList: parsedJadwal,
      hasSensorData: sensor.isNotEmpty,
      lcdConfig: lcdConfig,
    );
  }

  Future<void> triggerFeedNow() async {
    final res = await http
        .patch(
          Uri.parse('$baseUrl/feeder/kontrol.json'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'beri_pakan_sekarang': true}),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }

  Future<void> updateServoDuration(int durasiMs) async {
    final res = await http
        .patch(
          Uri.parse('$baseUrl/feeder/kontrol.json'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'durasi_buka_servo_ms': durasiMs}),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }

  Future<void> addSchedule(String jam) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/feeder/jadwal.json'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'jam': jam, 'aktif': true}),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }

  Future<void> toggleSchedule(String id, bool aktif) async {
    final res = await http
        .patch(
          Uri.parse('$baseUrl/feeder/jadwal/$id.json'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'aktif': aktif}),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }

  Future<void> deleteSchedule(String id) async {
    final res = await http
        .delete(Uri.parse('$baseUrl/feeder/jadwal/$id.json'))
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }

  Future<void> updateLcdConfig({
    bool? backlight,
    String? mode,
    String? pesan,
    bool? pesanAktif,
    bool? animasiIkan,
  }) async {
    final Map<String, dynamic> payload = {};
    if (backlight != null) payload['backlight'] = backlight;
    if (mode != null) payload['mode'] = mode;
    if (pesan != null) payload['pesan'] = pesan;
    if (pesanAktif != null) payload['pesan_aktif'] = pesanAktif;
    if (animasiIkan != null) payload['animasi_ikan'] = animasiIkan;
    if (payload.isEmpty) return;

    final res = await http
        .patch(
          Uri.parse('$baseUrl/feeder/lcd.json'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }
}
