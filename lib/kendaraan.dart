import 'aturan_parkir.dart';
import 'ber_kunci.dart';
import 'jenis_kendaraan.dart';
import 'kartu_langganan.dart';
import 'pencatat_riwayat.dart';

/// Membersihkan nomor polisi untuk pencarian: tanpa spasi, huruf besar.
String kunciNomorPolisi(String teks) {
  return teks.replaceAll(' ', '').toUpperCase();
}

/// Memeriksa format nomor polisi lalu mengembalikannya dalam bentuk rapi.
///
/// Contoh: `b 1234 xyz` menjadi `B1234XYZ`. Format yang salah menghasilkan
/// [ArgumentError] (kesalahan pemakaian, bukan kegagalan bisnis).
String normalisasiNomorPolisi(String teks) {
  final rapi = kunciNomorPolisi(teks);
  final pola = RegExp(r'^[A-Z]{1,2}[0-9]{1,4}[A-Z]{0,3}$');
  if (!pola.hasMatch(rapi)) {
    throw ArgumentError('Format nomor polisi tidak valid: "$teks".');
  }
  return rapi;
}

/// Induk (superclass abstract) semua kendaraan.
///
/// Kelas ini tidak bisa dibuat objeknya langsung. Anaknya (`Motor`, `Mobil`,
/// `KendaraanListrik`) wajib mengisi: [jenis], [tarifMaksimumHarian], dan
/// [hitungTarif].
abstract class Kendaraan with PencatatRiwayat implements BerKunci {
  /// Membuat kendaraan; [nomorPolisi] diperiksa formatnya.
  Kendaraan(String nomorPolisi, {this.kartu})
      : _nomorPolisi = normalisasiNomorPolisi(nomorPolisi);

  // Field privat (diawali _): hanya bisa diubah lewat setter yang memvalidasi.
  String _nomorPolisi;

  /// Kartu langganan pemilik; `null` jika tidak berlangganan.
  final KartuLangganan? kartu;

  /// Nomor polisi (huruf besar, tanpa spasi).
  String get nomorPolisi => _nomorPolisi;

  /// Mengganti nomor polisi; nilai baru diperiksa dulu formatnya.
  set nomorPolisi(String nilai) {
    _nomorPolisi = normalisasiNomorPolisi(nilai);
    catat('Nomor polisi diganti menjadi $_nomorPolisi');
  }

  @override
  String get kunci => _nomorPolisi;

  /// Jenis kendaraan ini.
  JenisKendaraan get jenis;

  /// Batas tarif untuk setiap 24 jam (aturan karangan K2).
  int get tarifMaksimumHarian;

  /// Tarif untuk [jamTagih] jam (minimal 1), sebelum batas dan potongan.
  int hitungTarif(int jamTagih);

  /// Tarif untuk [jamTagih] jam setelah dibatasi [tarifMaksimumHarian].
  int tarifDenganBatas(int jamTagih) {
    if (jamTagih < 1) {
      throw ArgumentError('jamTagih minimal 1, bukan $jamTagih.');
    }
    // Batas berlaku per 24 jam: 25 jam dihitung sebagai 2 hari.
    final jumlahHari = (jamTagih + AturanParkir.jamPerHari - 1) ~/
        AturanParkir.jamPerHari;
    final batas = tarifMaksimumHarian * jumlahHari;
    final tarif = hitungTarif(jamTagih);
    if (tarif > batas) {
      return batas;
    }
    return tarif;
  }

  /// Deskripsi singkat untuk dicetak.
  String deskripsi() {
    return '${jenis.name} $nomorPolisi';
  }
}
