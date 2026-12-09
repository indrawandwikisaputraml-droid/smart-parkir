import 'aturan_parkir.dart';
import 'jenis_kendaraan.dart';
import 'kartu_langganan.dart';
import 'kendaraan.dart';

/// Mobil bermesin: jam pertama lebih mahal, jam berikutnya lebih murah.
class Mobil extends Kendaraan {
  /// Membuat mobil dengan [nomorPolisi] dan [kartu] (boleh kosong).
  Mobil(String nomorPolisi, {KartuLangganan? kartu})
      : super(nomorPolisi, kartu: kartu);

  @override
  JenisKendaraan get jenis => JenisKendaraan.mobil;

  @override
  int get tarifMaksimumHarian => AturanParkir.batasHarianMobil;

  @override
  int hitungTarif(int jamTagih) {
    final jamBerikutnya = jamTagih - 1;
    return AturanParkir.tarifMobilJamPertama +
        AturanParkir.tarifMobilJamBerikutnya * jamBerikutnya;
  }
}
