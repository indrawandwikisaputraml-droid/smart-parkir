/// Kontrak untuk benda yang punya kunci unik (mis. nomor polisi atau kode slot).
///
/// Dipakai sebagai batas tipe pada `Repositori<T extends BerKunci>`.
abstract class BerKunci {
  /// Kunci unik benda ini.
  String get kunci;
}
