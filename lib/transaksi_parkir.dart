import 'aturan_parkir.dart';
import 'kendaraan.dart';
import 'slot_parkir.dart';

/// Catatan satu kunjungan parkir: dari kendaraan masuk sampai keluar.
class TransaksiParkir implements Comparable<TransaksiParkir> {
  /// Membuat transaksi baru yang dimulai pada [waktuMasuk].
  TransaksiParkir({
    required this.kendaraan,
    required this.slot,
    required this.waktuMasuk,
  });

  /// Kendaraan yang parkir.
  final Kendaraan kendaraan;

  /// Slot yang dipakai.
  final SlotParkir slot;

  /// Waktu kendaraan masuk.
  final DateTime waktuMasuk;

  // Field privat: diisi hanya lewat selesaikan().
  DateTime? _waktuKeluar;
  int? _tarifBayar;

  /// Waktu keluar; `null` jika kendaraan masih parkir.
  DateTime? get waktuKeluar => _waktuKeluar;

  /// Tarif yang dibayar; `null` jika kendaraan masih parkir.
  int? get tarifBayar => _tarifBayar;

  /// Apakah kendaraan sudah keluar.
  bool get selesai => _waktuKeluar != null;

  /// Menghitung jam yang ditagih dari [durasi], dibulatkan ke atas.
  ///
  /// Aturan wajib W2: dibulatkan ke atas per jam (61 menit menjadi 2 jam).
  /// Aturan karangan K1: minimal [AturanParkir.jamMinimum] jam.
  static int jamTagih(Duration durasi) {
    final detik = durasi.inSeconds;
    var jam = detik ~/ 3600;
    if (detik % 3600 != 0) {
      jam = jam + 1;
    }
    if (jam < AturanParkir.jamMinimum) {
      jam = AturanParkir.jamMinimum;
    }
    return jam;
  }

  /// Menutup transaksi saat kendaraan keluar pada [waktuKeluar] dengan [tarif].
  void selesaikan({required DateTime waktuKeluar, required int tarif}) {
    if (selesai) {
      throw StateError('Transaksi ${kendaraan.nomorPolisi} sudah selesai.');
    }
    if (waktuKeluar.isBefore(waktuMasuk)) {
      throw ArgumentError('Waktu keluar tidak boleh sebelum waktu masuk.');
    }
    if (tarif < 0) {
      throw ArgumentError('Tarif tidak boleh negatif.');
    }
    _waktuKeluar = waktuKeluar;
    _tarifBayar = tarif;
  }

  /// Urutan alami transaksi: yang masuk lebih dulu berada di depan.
  @override
  int compareTo(TransaksiParkir other) {
    return waktuMasuk.compareTo(other.waktuMasuk);
  }
}
