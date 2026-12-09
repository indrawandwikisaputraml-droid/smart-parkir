import 'kegagalan_parkir.dart';

/// Hasil membaca sensor satu slot: berhasil (ada [terisi]) atau gagal
/// (ada [kegagalan]).
class HasilBacaSensor {
  /// Membuat hasil untuk [kodeSlot].
  HasilBacaSensor({required this.kodeSlot, this.terisi, this.kegagalan});

  /// Kode slot yang dibaca.
  final String kodeSlot;

  /// Status terisi menurut sensor; `null` jika pembacaan gagal.
  final bool? terisi;

  /// Penyebab gagal; `null` jika pembacaan berhasil.
  final KegagalanParkir? kegagalan;

  /// Apakah pembacaan berhasil.
  bool get berhasil => kegagalan == null;
}
