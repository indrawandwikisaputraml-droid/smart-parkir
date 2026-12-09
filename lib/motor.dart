import 'aturan_parkir.dart';
import 'jenis_kendaraan.dart';
import 'kartu_langganan.dart';
import 'kendaraan.dart';

/// Sepeda motor: tarif sama setiap jam.
class Motor extends Kendaraan {
  /// Membuat motor dengan [nomorPolisi] dan [kartu] (boleh kosong).
  Motor(String nomorPolisi, {KartuLangganan? kartu})
      : super(nomorPolisi, kartu: kartu);

  @override
  JenisKendaraan get jenis => JenisKendaraan.motor;

  @override
  int get tarifMaksimumHarian => AturanParkir.batasHarianMotor;

  @override
  int hitungTarif(int jamTagih) {
    return AturanParkir.tarifMotorPerJam * jamTagih;
  }
}
