import 'jenis_kendaraan.dart';
import 'slot_parkir.dart';

/// Slot mobil; boleh juga dipakai kendaraan listrik yang tidak mengisi daya.
class SlotMobil extends SlotParkir {
  /// Membuat slot mobil dengan [kode].
  SlotMobil(String kode) : super(kode);

  @override
  String get namaJenis => 'mobil';

  @override
  List<JenisKendaraan> get jenisDiterima =>
      [JenisKendaraan.mobil, JenisKendaraan.listrik];
}
