import 'format_rupiah.dart';
import 'kendaraan.dart';
import 'menyediakan_charger.dart';
import 'slot_parkir.dart';
import 'transaksi_parkir.dart';

/// Pembuat laporan parkir. Kelas ini hanya membaca data, tidak mengubahnya.
class LaporanParkir {
  /// Membuat laporan dari daftar [_slot] dan kunjungan selesai [_transaksi].
  LaporanParkir(this._slot, this._transaksi);

  final List<SlotParkir> _slot;
  final List<TransaksiParkir> _transaksi;

  /// Nama semua jenis slot yang ada, tanpa pengulangan.
  Set<String> daftarJenisSlot() {
    // map mengambil nama jenis tiap slot, toSet membuang yang kembar.
    return _slot.map((slot) => slot.namaJenis).toSet();
  }

  /// Banyak slot berjenis [namaJenis].
  int jumlahSlot(String namaJenis) {
    return _slot.where((slot) => slot.namaJenis == namaJenis).length;
  }

  /// Banyak slot berjenis [namaJenis] yang sedang terisi.
  int jumlahTerisi(String namaJenis) {
    return _slot
        .where((slot) => slot.namaJenis == namaJenis && slot.terisi)
        .length;
  }

  /// Persentase keterisian slot berjenis [namaJenis] (0 sampai 100).
  double persenKeterisian(String namaJenis) {
    final total = jumlahSlot(namaJenis);
    if (total == 0) {
      return 0;
    }
    return jumlahTerisi(namaJenis) * 100 / total;
  }

  /// Total daya semua charger (kW).
  int totalDayaCharger() {
    // whereType hanya mengambil slot yang punya kemampuan charger.
    final slotCharger = _slot.whereType<MenyediakanCharger>();
    // fold menjumlahkan semuanya, mulai dari 0.
    return slotCharger.fold<int>(0, (total, slot) => total + slot.dayaKw);
  }

  /// Banyak kendaraan yang keluar pada [tanggal].
  int jumlahKeluar(DateTime tanggal) {
    var jumlah = 0;
    for (final transaksi in _transaksi) {
      if (_hariSama(transaksi.waktuKeluar, tanggal)) {
        jumlah = jumlah + 1;
      }
    }
    return jumlah;
  }

  /// Total pendapatan dari kendaraan yang keluar pada [tanggal].
  int pendapatanHarian(DateTime tanggal) {
    var total = 0;
    for (final transaksi in _transaksi) {
      if (_hariSama(transaksi.waktuKeluar, tanggal)) {
        total = total + (transaksi.tarifBayar ?? 0);
      }
    }
    return total;
  }

  /// FITUR KHAS 1: banyak kunjungan untuk tiap jam masuk (kunci 0 sampai 23).
  Map<int, int> kunjunganPerJam() {
    final hitung = <int, int>{};
    for (final transaksi in _transaksi) {
      final jam = transaksi.waktuMasuk.hour;
      hitung[jam] = (hitung[jam] ?? 0) + 1;
    }
    return hitung;
  }

  /// FITUR KHAS 1: jam masuk tersibuk; `null` jika belum ada kunjungan.
  ///
  /// Jika ada jam yang kunjungannya sama banyak, dipilih jam yang lebih awal.
  int? jamTersibuk() {
    final hitung = kunjunganPerJam();
    int? jamTerbaik;
    var terbanyak = 0;
    for (final entri in hitung.entries) {
      final lebihBanyak = entri.value > terbanyak;
      final samaTapiLebihAwal = entri.value == terbanyak &&
          jamTerbaik != null &&
          entri.key < jamTerbaik;
      if (lebihBanyak || samaTapiLebihAwal) {
        jamTerbaik = entri.key;
        terbanyak = entri.value;
      }
    }
    return jamTerbaik;
  }

  /// FITUR KHAS 2: semua kunjungan selesai milik [nomorPolisi], terlama dulu.
  List<TransaksiParkir> riwayatKendaraan(String nomorPolisi) {
    final kunci = kunciNomorPolisi(nomorPolisi);
    final hasil = <TransaksiParkir>[];
    for (final transaksi in _transaksi) {
      if (transaksi.kendaraan.kunci == kunci) {
        hasil.add(transaksi);
      }
    }
    hasil.sort(); // memakai compareTo milik TransaksiParkir
    return hasil;
  }

  /// FITUR KHAS 2: total biaya yang pernah dibayar [nomorPolisi].
  int totalBiayaKendaraan(String nomorPolisi) {
    var total = 0;
    for (final transaksi in riwayatKendaraan(nomorPolisi)) {
      total = total + (transaksi.tarifBayar ?? 0);
    }
    return total;
  }

  /// Laporan teks lengkap untuk [tanggal], siap dicetak.
  String cetak(DateTime tanggal) {
    final teks = StringBuffer();
    teks.writeln('=== LAPORAN PARKIR ${_teksTanggal(tanggal)} ===');
    teks.writeln('Keterisian slot saat ini:');
    for (final jenis in daftarJenisSlot()) {
      final nama = jenis.padRight(12);
      final persen = persenKeterisian(jenis).toStringAsFixed(1);
      teks.writeln(
        '  $nama: ${jumlahTerisi(jenis)}/${jumlahSlot(jenis)} ($persen%)',
      );
    }
    teks.writeln('Kendaraan keluar hari ini : ${jumlahKeluar(tanggal)}');
    final pendapatan = formatRupiah(pendapatanHarian(tanggal));
    teks.writeln('Pendapatan harian         : $pendapatan');
    final puncak = jamTersibuk();
    if (puncak == null) {
      teks.writeln('Jam masuk tersibuk        : -');
    } else {
      final jam = puncak.toString().padLeft(2, '0');
      teks.writeln('Jam masuk tersibuk        : $jam:00');
    }
    return teks.toString();
  }

  // Apakah [waktu] jatuh pada hari yang sama dengan [tanggal]?
  bool _hariSama(DateTime? waktu, DateTime tanggal) {
    if (waktu == null) {
      return false;
    }
    return waktu.year == tanggal.year &&
        waktu.month == tanggal.month &&
        waktu.day == tanggal.day;
  }

  String _teksTanggal(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
  }
}
