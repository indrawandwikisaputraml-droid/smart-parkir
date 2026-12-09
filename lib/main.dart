import 'parkir_pintar.dart';

/// Demonstrasi otomatis Parkir Pintar Kampus.
///
/// Jalankan dengan: `dart run lib/main.dart`
Future<void> main() async {
  print('==== DEMO PARKIR PINTAR KAMPUS ====\n');

  // 1. Siapkan sistem. Sensor simulasi: slot A-02 sengaja lambat (800 ms),
  //    padahal batas waktu sistem hanya 300 ms, jadi A-02 dianggap gagal.
  final sistem = SistemParkir(
    sensor: SensorSimulasi(
      tundaBawaan: const Duration(milliseconds: 50),
      tundaPerSlot: const {'A-02': Duration(milliseconds: 800)},
    ),
    batasWaktuSensor: const Duration(milliseconds: 300),
  );
  sistem.tambahSlot(SlotMotor('M-01'));
  sistem.tambahSlot(SlotMotor('M-02'));
  sistem.tambahSlot(SlotMobil('A-01'));
  sistem.tambahSlot(SlotMobil('A-02'));
  sistem.tambahSlot(SlotMobil('A-03'));
  sistem.tambahSlot(SlotBerCharger('C-01'));
  sistem.tambahSlot(SlotBerCharger('C-02', dayaKw: 22));

  // 2. Siapkan kartu dan kendaraan.
  final pagi = DateTime(2026, 11, 28, 8);
  final kartuMahasiswa = KartuLangganan.mahasiswa(
    nomorKartu: 'LGN-001',
    berlakuHingga: DateTime(2026, 12, 31),
  );
  final kartuKedaluwarsa = KartuLangganan.dosen(
    nomorKartu: 'LGN-002',
    berlakuHingga: DateTime(2026, 1, 31),
  );
  final motorBudi = Motor('B 1234 XYZ', kartu: kartuMahasiswa);
  final mobilSari = Mobil('D 5678 AB', kartu: kartuKedaluwarsa);
  final listrikAni = KendaraanListrik('F 9012 CD', menginginkanIsiDaya: true);
  final listrikDodi = KendaraanListrik('L 3456 EF');

  print('--- 1. Kendaraan masuk ---');
  final semuaKendaraan = <Kendaraan>[
    motorBudi,
    mobilSari,
    listrikAni,
    listrikDodi,
  ];
  for (final kendaraan in semuaKendaraan) {
    final transaksi = sistem.masuk(kendaraan, pada: pagi);
    print('  ${kendaraan.deskripsi()} -> slot ${transaksi.slot.kode}');
  }

  print('\n--- 2. Aturan bisnis ditegakkan ---');
  coba('Motor yang sama masuk lagi', () {
    sistem.masuk(motorBudi, pada: pagi);
  });
  coba('Listrik yang ingin isi daya dipaksa ke slot mobil', () {
    final pengisi = KendaraanListrik('H 7777 GH', menginginkanIsiDaya: true);
    sistem.masuk(pengisi, kodeSlot: 'A-03', pada: pagi);
  });
  coba('Keluar dengan nomor polisi yang tidak dikenal', () {
    sistem.keluar('Z 0001 ZZ', pada: pagi);
  });
  try {
    Motor('plat ngawur');
  } on ArgumentError catch (error) {
    print('  Nomor polisi salah format (Error pemrogram): ${error.message}');
  }

  print('\n--- 3. Mencari kendaraan lewat nomor polisi ---');
  final ditemukan = sistem.cariKendaraan('d5678ab');
  print('  Cari "d5678ab": ${ditemukan?.slot.kode ?? 'tidak ada'}');

  print('\n--- 4. Baca semua sensor sekaligus (Future.wait + timeout) ---');
  final hasilSensor = await sistem.bacaSemuaSensor();
  for (final hasil in hasilSensor) {
    if (hasil.berhasil) {
      final status = hasil.terisi == true ? 'terisi' : 'kosong';
      print('  ${hasil.kodeSlot}: $status');
    } else {
      print('  ${hasil.kodeSlot}: GAGAL (${hasil.kegagalan?.pesan})');
    }
  }

  print('\n--- 5. Pantau sensor terus-menerus (Stream) ---');
  var jumlahDibaca = 0;
  await for (final hasil in sistem.pantauKeterisi(putaran: 2)) {
    jumlahDibaca = jumlahDibaca + 1;
    if (!hasil.berhasil) {
      print('  [!] ${hasil.kegagalan?.kode} pada ${hasil.kodeSlot}');
    }
  }
  print('  Total pembacaan diterima: $jumlahDibaca');

  print('\n--- 6. Laporan sebelum kendaraan keluar ---');
  print(sistem.buatLaporan().cetak(pagi));

  print('--- 7. Kendaraan keluar beserta tarif ---');
  final waktuKeluar = <String, DateTime>{
    'B1234XYZ': pagi.add(const Duration(hours: 2, minutes: 30)),
    'D5678AB': pagi.add(const Duration(hours: 3)),
    'F9012CD': pagi.add(const Duration(hours: 2)),
    'L3456EF': pagi.add(const Duration(minutes: 20)),
  };
  for (final entri in waktuKeluar.entries) {
    final transaksi = sistem.keluar(entri.key, pada: entri.value);
    final jam = TransaksiParkir.jamTagih(entri.value.difference(pagi));
    final tarif = formatRupiah(transaksi.tarifBayar ?? 0);
    print('  ${entri.key}: $jam jam -> $tarif');
  }

  print('\n--- 8. Laporan akhir ---');
  final laporan = sistem.buatLaporan();
  print(laporan.cetak(pagi));
  print('Total daya charger: ${laporan.totalDayaCharger()} kW');
  final riwayat = laporan.riwayatKendaraan('B1234XYZ');
  final totalBiaya = formatRupiah(laporan.totalBiayaKendaraan('B1234XYZ'));
  print('Riwayat B1234XYZ: ${riwayat.length} kunjungan, total $totalBiaya');

  print('\n==== DEMO SELESAI ====');
}

/// Menjalankan [aksi]; jika ditolak aturan bisnis, cetak alasannya.
void coba(String judul, void Function() aksi) {
  try {
    aksi();
    print('  $judul: (tidak ada kegagalan)');
  } on KegagalanParkir catch (kegagalan) {
    print('  $judul -> ditolak [${kegagalan.kode}] ${kegagalan.pesan}');
  }
}
