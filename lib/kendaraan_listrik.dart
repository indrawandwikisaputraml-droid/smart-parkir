import 'aturan_parkir.dart';
import 'bisa_mengisi_daya.dart';
import 'jenis_kendaraan.dart';
import 'kartu_langganan.dart';
import 'kendaraan.dart';

/// Kendaraan listrik: tarif dasar, ditambah biaya jika mengisi daya.
class KendaraanListrik extends Kendaraan implements BisaMengisiDaya {
  /// Membuat kendaraan listrik.
  ///
  /// Isi [menginginkanIsiDaya] dengan `true` jika ingin mengisi daya; kendaraan
  /// itu lalu wajib memakai slot ber-charger.
  KendaraanListrik(
    String nomorPolisi, {
    KartuLangganan? kartu,
    this.menginginkanIsiDaya = false,
  }) : super(nomorPolisi, kartu: kartu);

  @override
  final bool menginginkanIsiDaya;

  @override
  JenisKendaraan get jenis => JenisKendaraan.listrik;

  @override
  int get tarifMaksimumHarian => AturanParkir.batasHarianListrik;

  @override
  int hitungTarif(int jamTagih) {
    var tarifPerJam = AturanParkir.tarifListrikPerJam;
    if (menginginkanIsiDaya) {
      tarifPerJam = tarifPerJam + AturanParkir.biayaIsiDayaPerJam;
    }
    return tarifPerJam * jamTagih;
  }

  @override
  String deskripsi() {
    final keteranganIsiDaya = menginginkanIsiDaya ? 'ya' : 'tidak';
    return '${super.deskripsi()} (isi daya: $keteranganIsiDaya)';
  }
}
