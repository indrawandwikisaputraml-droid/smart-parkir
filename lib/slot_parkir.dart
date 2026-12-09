import 'ber_kunci.dart';
import 'bisa_mengisi_daya.dart';
import 'jenis_kendaraan.dart';
import 'kegagalan_parkir.dart';
import 'kendaraan.dart';
import 'menyediakan_charger.dart';
import 'pencatat_riwayat.dart';

/// Induk (superclass abstract) semua slot parkir.
///
/// Slot menjaga aturan penempatan: slot hanya boleh diisi satu kendaraan,
/// dan hanya kendaraan yang cocok dengan jenis slot.
abstract class SlotParkir
    with PencatatRiwayat
    implements BerKunci, Comparable<SlotParkir> {
  /// Membuat slot dengan [kode] unik, mis. `M-01`.
  SlotParkir(this.kode);

  /// Kode slot.
  final String kode;

  // Field privat: isi slot hanya berubah lewat tempati() dan kosongkan().
  Kendaraan? _kendaraan;

  /// Nama jenis slot untuk laporan, mis. `motor`.
  String get namaJenis;

  /// Jenis kendaraan yang secara ukuran muat di slot ini.
  List<JenisKendaraan> get jenisDiterima;

  /// Apakah slot sedang terisi.
  bool get terisi => _kendaraan != null;

  /// Kendaraan yang sedang parkir di slot ini; `null` jika kosong.
  Kendaraan? get kendaraan => _kendaraan;

  @override
  String get kunci => kode;

  /// Alasan [calon] tidak boleh memakai slot ini; `null` jika boleh.
  ///
  /// Aturan wajib W1: kendaraan listrik yang ingin mengisi daya hanya boleh
  /// di slot ber-charger.
  String? alasanTidakCocok(Kendaraan calon) {
    if (!jenisDiterima.contains(calon.jenis)) {
      return 'slot $namaJenis tidak menerima ${calon.jenis.name}';
    }
    final slotIniCharger = this is MenyediakanCharger;
    if (butuhIsiDaya(calon) && !slotIniCharger) {
      return 'kendaraan yang ingin mengisi daya wajib di slot ber-charger';
    }
    return null;
  }

  /// Apakah [calon] boleh memakai slot ini (tanpa melihat terisi atau tidak).
  bool bisaMenampung(Kendaraan calon) {
    return alasanTidakCocok(calon) == null;
  }

  /// Menempatkan [calon] di slot ini.
  ///
  /// Melempar [SlotTidakSesuai] jika slot sudah terisi atau tidak cocok.
  void tempati(Kendaraan calon) {
    final penghuni = _kendaraan;
    if (penghuni != null) {
      throw SlotTidakSesuai(
        kodeSlot: kode,
        alasan: 'sedang ditempati ${penghuni.nomorPolisi}',
      );
    }
    final alasan = alasanTidakCocok(calon);
    if (alasan != null) {
      throw SlotTidakSesuai(kodeSlot: kode, alasan: alasan);
    }
    _kendaraan = calon;
    catat('Ditempati ${calon.nomorPolisi}');
  }

  /// Mengosongkan slot dan mengembalikan kendaraan yang tadi parkir.
  ///
  /// Melempar [StateError] jika slot memang sudah kosong (salah pakai kode).
  Kendaraan kosongkan() {
    final penghuni = _kendaraan;
    if (penghuni == null) {
      throw StateError('Slot $kode sudah kosong.');
    }
    _kendaraan = null;
    catat('Dikosongkan dari ${penghuni.nomorPolisi}');
    return penghuni;
  }

  /// Urutan alami slot: berdasarkan kode (A-01 sebelum M-01).
  @override
  int compareTo(SlotParkir other) {
    return kode.compareTo(other.kode);
  }
}
