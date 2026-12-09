import 'aturan_parkir.dart';

/// Kartu langganan parkir: memberi potongan tarif selama masih berlaku.
class KartuLangganan {
  /// Kartu mahasiswa (potongan diatur di `AturanParkir.potonganMahasiswa`).
  KartuLangganan.mahasiswa({
    required this.nomorKartu,
    required this.berlakuHingga,
  }) : persenPotongan = AturanParkir.potonganMahasiswa;

  /// Kartu dosen (potongan diatur di `AturanParkir.potonganDosen`).
  KartuLangganan.dosen({required this.nomorKartu, required this.berlakuHingga})
      : persenPotongan = AturanParkir.potonganDosen;

  /// Nomor kartu.
  final String nomorKartu;

  /// Tanggal terakhir kartu berlaku.
  final DateTime berlakuHingga;

  /// Besar potongan, mis. 0.25 berarti 25%.
  final double persenPotongan;

  /// Apakah kartu masih berlaku pada waktu [pada].
  bool masihBerlaku(DateTime pada) {
    return !pada.isAfter(berlakuHingga);
  }

  /// Mengembalikan [tarif] setelah dipotong.
  ///
  /// Jika kartu sudah kedaluwarsa, tarif tidak dipotong (aturan karangan K3).
  int terapkanPotongan(int tarif, DateTime pada) {
    if (!masihBerlaku(pada)) {
      return tarif;
    }
    return (tarif * (1 - persenPotongan)).round();
  }
}
