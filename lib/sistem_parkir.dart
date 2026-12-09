import 'dart:async';

import 'bisa_mengisi_daya.dart';
import 'hasil_baca_sensor.dart';
import 'kegagalan_parkir.dart';
import 'kendaraan.dart';
import 'laporan_parkir.dart';
import 'menyediakan_charger.dart';
import 'repositori.dart';
import 'sensor_slot.dart';
import 'slot_parkir.dart';
import 'transaksi_parkir.dart';

/// Pengelola utama parkir: kendaraan masuk dan keluar, tarif, dan sensor.
///
/// Sensor diberikan dari luar lewat constructor (bertipe kontrak
/// `SensorSlot`), jadi kelas ini tidak peduli sensornya asli atau palsu.
class SistemParkir {
  /// Membuat sistem dengan [sensor] dan batas waktu tunggu sensor
  /// [batasWaktuSensor] (bawaan 1 detik).
  SistemParkir({
    required SensorSlot sensor,
    this.batasWaktuSensor = const Duration(seconds: 1),
  }) : _sensor = sensor;

  final SensorSlot _sensor;

  /// Sensor yang menjawab lebih lama dari ini dianggap gagal.
  final Duration batasWaktuSensor;

  // Semua slot, disimpan di Repositori (Map) supaya cepat dicari lewat kode.
  final Repositori<SlotParkir> _slot = Repositori<SlotParkir>();

  // Kendaraan yang sedang parkir; kuncinya nomor polisi.
  final Map<String, TransaksiParkir> _aktif = {};

  // Kunjungan yang sudah selesai.
  final List<TransaksiParkir> _selesai = [];

  /// Seluruh slot yang terdaftar.
  List<SlotParkir> get daftarSlot => _slot.semua;

  /// Kunjungan yang sudah selesai (salinan).
  List<TransaksiParkir> get transaksiSelesai =>
      List<TransaksiParkir>.from(_selesai);

  /// Mendaftarkan [slot] baru.
  void tambahSlot(SlotParkir slot) {
    _slot.tambah(slot);
  }

  /// Mencatat [kendaraan] masuk pada waktu [pada] (bawaan: sekarang).
  ///
  /// Jika [kodeSlot] diisi, kendaraan ditaruh di slot itu. Jika tidak, sistem
  /// memilih slot kosong yang cocok dengan kode terkecil.
  ///
  /// Melempar [KendaraanSudahParkir] (aturan W3), [SlotTidakSesuai], atau
  /// [SlotPenuh].
  TransaksiParkir masuk(
    Kendaraan kendaraan, {
    String? kodeSlot,
    DateTime? pada,
  }) {
    final waktu = pada ?? DateTime.now();

    // Aturan W3: kendaraan yang sama tidak boleh masuk dua kali.
    final sedangParkir = _aktif[kendaraan.kunci];
    if (sedangParkir != null) {
      throw KendaraanSudahParkir(
        nomorPolisi: kendaraan.nomorPolisi,
        kodeSlot: sedangParkir.slot.kode,
      );
    }

    // Tentukan slot: pilihan pengguna, atau dipilihkan sistem.
    final SlotParkir slot;
    if (kodeSlot == null) {
      slot = _pilihSlotOtomatis(kendaraan);
    } else {
      slot = _ambilSlot(kodeSlot);
    }

    slot.tempati(kendaraan); // melempar kegagalan jika tidak boleh
    final transaksi = TransaksiParkir(
      kendaraan: kendaraan,
      slot: slot,
      waktuMasuk: waktu,
    );
    _aktif[kendaraan.kunci] = transaksi;
    kendaraan.catat('Masuk ke slot ${slot.kode}');
    return transaksi;
  }

  /// Mencatat kendaraan ber-[nomorPolisi] keluar pada waktu [pada], lalu
  /// menghitung tarifnya.
  ///
  /// Urutan hitung tarif:
  /// 1. jam dibulatkan ke atas (minimal 1 jam),
  /// 2. dibatasi tarif maksimum harian,
  /// 3. dipotong kartu langganan jika masih berlaku.
  ///
  /// Melempar [KendaraanTidakDitemukan] jika kendaraan tidak sedang parkir.
  TransaksiParkir keluar(String nomorPolisi, {DateTime? pada}) {
    final waktu = pada ?? DateTime.now();

    final kunci = kunciNomorPolisi(nomorPolisi);
    final transaksi = _aktif[kunci];
    if (transaksi == null) {
      throw KendaraanTidakDitemukan(nomorPolisi: nomorPolisi);
    }
    if (waktu.isBefore(transaksi.waktuMasuk)) {
      throw ArgumentError('Waktu keluar tidak boleh sebelum waktu masuk.');
    }

    final kendaraan = transaksi.kendaraan;
    final durasi = waktu.difference(transaksi.waktuMasuk);
    final jam = TransaksiParkir.jamTagih(durasi); // langkah 1
    var tarif = kendaraan.tarifDenganBatas(jam); // langkah 2
    final kartu = kendaraan.kartu;
    if (kartu != null) {
      tarif = kartu.terapkanPotongan(tarif, waktu); // langkah 3
    }

    transaksi.selesaikan(waktuKeluar: waktu, tarif: tarif);
    transaksi.slot.kosongkan();
    _aktif.remove(kunci);
    _selesai.add(transaksi);
    kendaraan.catat('Keluar dari slot ${transaksi.slot.kode}, tarif $tarif');
    return transaksi;
  }

  /// Mencari kendaraan yang sedang parkir lewat [nomorPolisi].
  ///
  /// Cepat karena memakai Map. Hasilnya `null` jika tidak ditemukan.
  TransaksiParkir? cariKendaraan(String nomorPolisi) {
    return _aktif[kunciNomorPolisi(nomorPolisi)];
  }

  /// Membuat laporan dari keadaan sistem saat ini.
  LaporanParkir buatLaporan() {
    return LaporanParkir(_slot.semua, List<TransaksiParkir>.from(_selesai));
  }

  /// Membaca sensor semua slot sekaligus (bersamaan).
  ///
  /// Sensor yang rusak atau terlalu lambat dicatat sebagai gagal, dan
  /// pembacaan slot lain tetap berjalan.
  Future<List<HasilBacaSensor>> bacaSemuaSensor() {
    final urut = _slot.semua;
    urut.sort();
    final semuaPembacaan = <Future<HasilBacaSensor>>[];
    for (final slot in urut) {
      semuaPembacaan.add(_bacaSatuSensor(slot));
    }
    return Future.wait(semuaPembacaan);
  }

  /// Memantau sensor semua slot sebanyak [putaran] putaran.
  ///
  /// Hasil dikirim satu per satu lewat Stream; di antara putaran ada jeda
  /// [jeda].
  Stream<HasilBacaSensor> pantauKeterisi({
    int putaran = 1,
    Duration jeda = const Duration(milliseconds: 100),
  }) async* {
    final urut = _slot.semua;
    urut.sort();
    for (var i = 0; i < putaran; i++) {
      for (final slot in urut) {
        yield await _bacaSatuSensor(slot);
      }
      if (i < putaran - 1) {
        await Future<void>.delayed(jeda);
      }
    }
  }

  // Membaca satu sensor dengan batas waktu. Error ditangkap di sini supaya
  // satu sensor yang bermasalah tidak menghentikan sensor lainnya.
  Future<HasilBacaSensor> _bacaSatuSensor(SlotParkir slot) async {
    try {
      final terisi = await _sensor.bacaTerisi(slot).timeout(batasWaktuSensor);
      return HasilBacaSensor(kodeSlot: slot.kode, terisi: terisi);
    } on TimeoutException {
      final ms = batasWaktuSensor.inMilliseconds;
      return HasilBacaSensor(
        kodeSlot: slot.kode,
        kegagalan: SensorGagal(
          kodeSlot: slot.kode,
          penyebab: 'tidak menjawab dalam $ms ms',
        ),
      );
    } on KegagalanParkir catch (kegagalan) {
      return HasilBacaSensor(kodeSlot: slot.kode, kegagalan: kegagalan);
    }
  }

  // Mengambil slot berdasarkan kode; gagal jika kode tidak terdaftar.
  SlotParkir _ambilSlot(String kodeSlot) {
    final slot = _slot.cari(kodeSlot);
    if (slot == null) {
      throw SlotTidakSesuai(kodeSlot: kodeSlot, alasan: 'kode tidak terdaftar');
    }
    return slot;
  }

  // Memilih slot kosong pertama (urut kode) yang cocok untuk [kendaraan].
  SlotParkir _pilihSlotOtomatis(Kendaraan kendaraan) {
    final urut = _slot.semua;
    urut.sort(); // memakai compareTo milik SlotParkir
    for (final slot in urut) {
      if (slot.terisi) {
        continue; // sudah ada isinya
      }
      if (!slot.bisaMenampung(kendaraan)) {
        continue; // jenisnya tidak cocok
      }
      // Slot charger dihemat untuk yang memang butuh isi daya.
      final slotCharger = slot is MenyediakanCharger;
      if (slotCharger && !butuhIsiDaya(kendaraan)) {
        continue;
      }
      return slot;
    }
    throw SlotPenuh(nomorPolisi: kendaraan.nomorPolisi);
  }
}
