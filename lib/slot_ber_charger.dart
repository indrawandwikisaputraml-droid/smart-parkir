import 'jenis_kendaraan.dart';
import 'menyediakan_charger.dart';
import 'slot_parkir.dart';

/// Slot yang punya charger; hanya menerima kendaraan listrik.
class SlotBerCharger extends SlotParkir implements MenyediakanCharger {
  /// Membuat slot ber-charger dengan [kode] dan daya [dayaKw] (bawaan 7 kW).
  SlotBerCharger(String kode, {this.dayaKw = 7}) : super(kode);

  @override
  final int dayaKw;

  @override
  String get namaJenis => 'ber-charger';

  @override
  List<JenisKendaraan> get jenisDiterima => [JenisKendaraan.listrik];
}
