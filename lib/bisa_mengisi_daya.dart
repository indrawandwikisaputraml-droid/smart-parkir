/// Kontrak (interface) kecil: kemampuan mengisi daya.
///
/// Hanya dipakai oleh kendaraan listrik, bukan oleh semua kendaraan.
abstract class BisaMengisiDaya {
  /// `true` jika pengemudi ingin mengisi daya selama parkir.
  bool get menginginkanIsiDaya;
}

/// Apakah [kendaraan] ingin mengisi daya?
///
/// Kendaraan yang tidak punya kemampuan isi daya (motor, mobil biasa)
/// otomatis dijawab `false`. Parameternya bertipe `Object` supaya Dart
/// mengizinkan pemeriksaan `is` langsung diikuti pemakaian anggotanya.
bool butuhIsiDaya(Object kendaraan) {
  if (kendaraan is BisaMengisiDaya) {
    return kendaraan.menginginkanIsiDaya;
  }
  return false;
}
