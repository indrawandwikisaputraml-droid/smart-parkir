import 'kendaraan.dart';

/// Menjumlahkan tarif semua kendaraan di [daftar] untuk [jamTagih] jam.
///
/// Fungsi ini hanya tahu tipe `Kendaraan`. Cara hitung tiap jenis ditentukan
/// oleh masing-masing anak kelas (polimorfisme), jadi tidak perlu
/// `if (k is Motor) ... else if (k is Mobil) ...`.
int estimasiTotalTarif(List<Kendaraan> daftar, int jamTagih) {
  var total = 0;
  for (final kendaraan in daftar) {
    total = total + kendaraan.tarifDenganBatas(jamTagih);
  }
  return total;
}
