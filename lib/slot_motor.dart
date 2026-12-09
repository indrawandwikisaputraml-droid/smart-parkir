import 'jenis_kendaraan.dart';
import 'slot_parkir.dart';

/// Slot khusus motor.
class SlotMotor extends SlotParkir {
  /// Membuat slot motor dengan [kode].
  SlotMotor(String kode) : super(kode);

  @override
  String get namaJenis => 'motor';

  @override
  List<JenisKendaraan> get jenisDiterima => [JenisKendaraan.motor];
}
