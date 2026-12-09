/// Induk semua kegagalan yang *wajar terjadi* di sistem parkir.
///
/// Memakai [Exception] karena kegagalan ini bisa ditangani program
/// (mis. slot penuh). Kesalahan penulisan kode oleh pemrogram, seperti
/// argumen yang salah, memakai [Error] (mis. [ArgumentError]).
abstract class KegagalanParkir implements Exception {
  /// Membuat kegagalan dengan [pesan] yang mudah dibaca.
  const KegagalanParkir(this.pesan);

  /// Penjelasan kegagalan.
  final String pesan;

  /// Kode singkat penanda jenis kegagalan.
  String get kode;

  @override
  String toString() => '$kode: $pesan';
}

/// Kendaraan yang sama dicatat masuk dua kali sebelum keluar.
class KendaraanSudahParkir extends KegagalanParkir {
  /// Membuat kegagalan untuk [nomorPolisi] yang sudah parkir di [kodeSlot].
  KendaraanSudahParkir({required this.nomorPolisi, required this.kodeSlot})
      : super('Kendaraan $nomorPolisi sudah parkir di slot $kodeSlot.');

  /// Nomor polisi kendaraan.
  final String nomorPolisi;

  /// Slot tempat kendaraan itu parkir.
  final String kodeSlot;

  @override
  String get kode => 'KENDARAAN_SUDAH_PARKIR';
}

/// Kendaraan dengan nomor polisi tertentu tidak sedang parkir.
class KendaraanTidakDitemukan extends KegagalanParkir {
  /// Membuat kegagalan untuk [nomorPolisi] yang tidak ditemukan.
  KendaraanTidakDitemukan({required this.nomorPolisi})
      : super('Kendaraan $nomorPolisi tidak ditemukan.');

  /// Nomor polisi yang dicari.
  final String nomorPolisi;

  @override
  String get kode => 'KENDARAAN_TIDAK_DITEMUKAN';
}

/// Slot tidak bisa dipakai (tidak terdaftar, terisi, atau tidak cocok).
class SlotTidakSesuai extends KegagalanParkir {
  /// Membuat kegagalan untuk [kodeSlot] dengan [alasan] penolakan.
  SlotTidakSesuai({required this.kodeSlot, required this.alasan})
      : super('Slot $kodeSlot tidak bisa dipakai: $alasan.');

  /// Slot yang menolak.
  final String kodeSlot;

  /// Alasan penolakan.
  final String alasan;

  @override
  String get kode => 'SLOT_TIDAK_SESUAI';
}

/// Tidak ada slot kosong yang cocok untuk kendaraan.
class SlotPenuh extends KegagalanParkir {
  /// Membuat kegagalan: slot untuk [nomorPolisi] habis.
  SlotPenuh({required this.nomorPolisi})
      : super('Tidak ada slot kosong yang cocok untuk $nomorPolisi.');

  /// Nomor polisi kendaraan yang tidak kebagian slot.
  final String nomorPolisi;

  @override
  String get kode => 'SLOT_PENUH';
}

/// Sensor slot gagal menjawab (rusak atau terlalu lambat).
class SensorGagal extends KegagalanParkir {
  /// Membuat kegagalan sensor pada [kodeSlot] karena [penyebab].
  SensorGagal({required this.kodeSlot, required this.penyebab})
      : super('Sensor slot $kodeSlot gagal: $penyebab.');

  /// Slot yang sensornya gagal.
  final String kodeSlot;

  /// Penyebab kegagalan.
  final String penyebab;

  @override
  String get kode => 'SENSOR_GAGAL';
}
