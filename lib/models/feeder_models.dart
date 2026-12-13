enum FeedLevel { low, medium, full }

class JadwalItem {
  final String id;
  final String jam;
  final bool aktif;

  const JadwalItem({
    required this.id,
    required this.jam,
    required this.aktif,
  });

  int get totalMenit {
    final parts = jam.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  int get jamAngka {
    final parts = jam.split(':');
    if (parts.isEmpty) return 0;
    return int.tryParse(parts[0]) ?? 0;
  }
}

class FeederSnapshot {
  final int persenPakan;
  final double jarakCm;
  final String statusPakan;
  final String terakhirUpdate;
  final bool sedangMemberiPakan;
  final int durasiServoMs;
  final List<JadwalItem> jadwalList;
  final bool hasSensorData;

  const FeederSnapshot({
    required this.persenPakan,
    required this.jarakCm,
    required this.statusPakan,
    required this.terakhirUpdate,
    required this.sedangMemberiPakan,
    required this.durasiServoMs,
    required this.jadwalList,
    required this.hasSensorData,
  });

  FeedLevel get level {
    if (persenPakan < 20) return FeedLevel.low;
    if (persenPakan < 50) return FeedLevel.medium;
    return FeedLevel.full;
  }
}
