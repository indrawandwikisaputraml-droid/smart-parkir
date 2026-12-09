# Panduan Pengerjaan — Project Akhir PBO, Domain A (Parkir Pintar Kampus)

Panduan ini memetakan setiap langkah ke **Modul** sesuai tabel "Kebutuhan
Teknis Wajib" (Bagian 3) dan jadwal (Bagian 6) pada dokumen instruksi.
Kolom "Modul" di tabel itu: Kelas=2, Constructor=3, Enkapsulasi=4, Pewarisan=5,
Abstract/interface/mixin=6, Polimorfisme=7, Generic/koleksi=9, Exception=10,
SOLID/lint/uji=11, Asinkron=13, Dokumentasi=1–11.

> **Catatan jujur tentang isi modul.** Saya hanya memegang dokumen instruksi,
> bukan berkas Modul 1–13. Nomor modul di bawah diambil dari tabel instruksi.
> Hal yang bergantung pada isi modul (aturan lint Modul Praktikum 11, bentuk
> fungsi `periksa()`) sudah saya tandai dan perlu Anda cocokkan dengan modul.

## Status berkas yang sudah disiapkan

| Sudah jadi | Perlu Anda kerjakan sendiri |
|---|---|
| Seluruh `lib/` (17 kelas, hierarki exception, async), `uji/uji_project.dart`, `analysis_options.yaml`, `pubspec.yaml` | **Menjalankan** `dart pub get`, `dart format .`, `dart analyze`, kedua program (lihat Langkah 0 dan 14) |
| Draf `README.md` (7 bagian + Mermaid + Peta Konsep) | Menulis ulang kolom "Mengapa dipakai", mengisi nama anggota dan pembagian tugas |
| Templat `LOG-AI.md`, `refleksi/*`, `dokumen/CHECKPOINT-1-desain-awal.md` | Mengisi log secara jujur, **menulis refleksi sendiri tanpa AI**, mencatat 2 kejadian AI keliru yang nyata |
| — | Riwayat commit (≥ 6 per anggota) atas nama masing-masing |

**Penting:** kode ini dibuat dengan bantuan AI, dan Bagian 4 soal menyatakan
setiap anggota harus bisa menjelaskan **setiap baris**. 50% nilai ditentukan
tanya jawab dan modifikasi langsung tanpa AI. Karena itu Langkah 2–11 di bawah
memuat "Yang harus bisa Anda jelaskan"; baca kodenya sambil mengerjakan.

---

## Langkah 0 — Persiapan lingkungan (Modul 11: coding standard dan alat)

1. Pasang Dart SDK 3.5+ (`dart --version`).
2. Salin folder proyek, lalu:
   ```bash
   cd parkir_pintar
   dart pub get
   dart format .
   dart analyze
   dart run lib/main.dart
   dart run uji/uji_project.dart
   ```
3. **Jika `dart analyze` melaporkan sesuatu** (saya tidak dapat menjalankannya
   saat menyusun kode): baca pesannya, perbaiki, dan **catat di `LOG-AI.md`**
   jika Anda bertanya ke AI. Temuan seperti ini bisa jadi "kejadian AI keliru"
   yang nyata untuk Bagian B log.
4. Buka Modul Praktikum 11, bandingkan daftar lint-nya dengan
   `analysis_options.yaml`, dan gabungkan aturan yang belum ada.
5. Bandingkan fungsi `periksa()` di modul dengan yang ada di
   `uji/uji_project.dart`; samakan bentuknya bila berbeda.
6. `git init`, buat repositori bersama, dan tambahkan semua anggota.

**Commit awal (anggota 1):** `Menyiapkan kerangka proyek dan aturan lint`

## Langkah 1 — Checkpoint 1: desain awal (Sesi 1, bobot 10%)

Isi sesuai Bagian 6 soal: `dokumen/CHECKPOINT-1-desain-awal.md`.

1. Pilih domain dan tulis nama anggota.
2. Tentukan **tiga aturan karangan sendiri** (K1–K3 sudah ada draf; ubah bila
   kelompok lain di Domain A memilih yang sama) dan **fitur khas**
   (2 anggota = 1 fitur, 3 anggota = 2 fitur).
3. Gambar draf diagram kelas (Mermaid di README bisa jadi dasar).
4. Isi rencana Peta Konsep.
5. **Tulis sendiri** satu paragraf: mengapa kemampuan jadi interface, bukan
   bagian superclass (draf ada di berkas, jangan disalin mentah).
6. Rencana pembagian tugas.

Desain boleh berubah, **asal dicatat** di README bagian 8 beserta alasannya.

## Langkah 2 — Kelas dan objek (Modul 2) → kebutuhan #1

Minimal **8 kelas buatan sendiri** di luar exception. Sudah ada 17:
`AturanParkir`, `Kendaraan`, `Motor`, `Mobil`, `KendaraanListrik`,
`SlotParkir`, `SlotMotor`, `SlotMobil`, `SlotBerCharger`, `KartuLangganan`,
`TransaksiParkir`, `Repositori`, `SistemParkir`, `LaporanParkir`,
`HasilBacaSensor`, `SensorSimulasi`, `SensorPalsu`. Satu kelas utama per
berkas (hierarki exception sengaja satu berkas karena satu keluarga).

**Yang harus bisa Anda jelaskan:** mengapa `LaporanParkir` dipisah dari
`SistemParkir` (satu kelas satu tanggung jawab), dan apa beda kelas dengan objek.

**Commit:** `Menambahkan enum jenis dan kelas dasar kendaraan dan slot`

## Langkah 3 — Constructor (Modul 3) → kebutuhan #2

- **Dua named constructor** pada satu kelas: `KartuLangganan.mahasiswa` dan
  `KartuLangganan.dosen` (`lib/kartu_langganan.dart`).
- **Initializer list untuk nilai bawaan:** `: persenPotongan = 0.25` pada
  constructor tadi, mis. `: persenPotongan = AturanParkir.potonganMahasiswa` (juga `SistemParkir`).

**Yang harus bisa dijelaskan:** mengapa `persenPotongan` bisa `final` walau
diisi di initializer list, dan apa yang terjadi bila baris itu dihapus.

**Commit:** `Menambahkan kartu langganan dengan named constructor`

## Langkah 4 — Enkapsulasi (Modul 4) → kebutuhan #3

- **≥ 2 field privat** diubah hanya lewat method tervalidasi:
  `Kendaraan._nomorPolisi` (setter `nomorPolisi`), `SlotParkir._kendaraan`
  (`tempati`/`kosongkan`), `TransaksiParkir._waktuKeluar` (`selesaikan`).
- **Getter terhitung:** `SlotParkir.terisi`, `LaporanParkir.persenKeterisian`.
- **Setter tervalidasi:** `Kendaraan.nomorPolisi` (melempar `ArgumentError`).

**Yang harus bisa dijelaskan:** mengapa `_kendaraan` tidak dibuat publik, dan
apa yang bisa rusak kalau `Repositori._data` diakses langsung dari luar.

**Commit:** `Menambahkan validasi nomor polisi dan penempatan slot`

## Langkah 5 — Pewarisan (Modul 5) → kebutuhan #4

- Superclass abstract `Kendaraan` dengan 3 subclass konkret: `Motor`, `Mobil`,
  `KendaraanListrik`. Tarif berbeda: motor flat, mobil jam pertama lebih
  mahal, listrik + biaya isi daya.
- `super` dan `@override`: `Motor(...) : super(nomorPolisi, kartu: kartu)`;
  `KendaraanListrik.deskripsi()` memanggil `super.deskripsi()`.
- Hierarki kedua: `SlotParkir` → `SlotMotor`, `SlotMobil`, `SlotBerCharger`.

**Yang harus bisa dijelaskan:** apa itu LSP dan mengapa `SlotBerCharger`
tidak melanggarnya; apa beda `super.deskripsi()` dengan menulis ulang isinya.

**Commit:** `Menambahkan hierarki kendaraan dan slot beserta tarif`

## Langkah 6 — Abstract, interface, mixin (Modul 6) → kebutuhan #5

- **Method abstrak:** `Kendaraan.hitungTarif`, `SlotParkir.jenisDiterima`.
- **≥ 2 interface kecil, selektif:** `BisaMengisiDaya` (hanya
  `KendaraanListrik`) dan `MenyediakanCharger` (hanya `SlotBerCharger`).
  (`BerKunci` dan `SensorSlot` interface tambahan.)
- **Mixin dipakai ≥ 2 kelas:** `PencatatRiwayat` dipakai `Kendaraan` dan
  `SlotParkir`.

**Yang harus bisa dijelaskan:** mengapa isi daya bukan method di `Kendaraan`;
beda `extends`, `implements`, dan `with`; mengapa mixin cocok untuk dua kelas
yang tidak sehierarki.

**Commit:** `Menambahkan interface kemampuan dan mixin pencatat riwayat`

## Langkah 7 — Polimorfisme (Modul 7) → kebutuhan #6

- `estimasiTotalTarif(List<Kendaraan>, jam)` di `lib/estimasi_tarif.dart`
  memanggil `tarifDenganBatas` tanpa rantai `if (x is ...)`.
- Operator `is` hanya dipakai menyaring **kapabilitas**: `butuhIsiDaya` (`is
  BisaMengisiDaya`) dan `this is MenyediakanCharger` di `SlotParkir`.

**Yang harus bisa dijelaskan:** apa yang terjadi bila `KendaraanBaru` ditambah
(fungsi tidak berubah: prinsip OCP), dan mengapa `is BisaMengisiDaya` boleh
tetapi `is Motor` tidak.

**Commit:** `Menambahkan estimasi tarif polimorfis`

## Langkah 8 — Generic dan koleksi (Modul 9) → kebutuhan #7

- Kelas generic dengan batas: `Repositori<T extends BerKunci>`.
- **Map** untuk pencarian kunci: `Repositori._data`, `SistemParkir._aktif`.
- **≥ 3 operasi koleksi berbeda** di `LaporanParkir`: `where`, `map`,
  `whereType`, `fold`, `toSet`.
- **Comparable:** `SlotParkir.compareTo` (urut kode), `TransaksiParkir`.

**Yang harus bisa dijelaskan:** mengapa pencarian via Map O(1) padahal list O(n);
apa arti `T extends BerKunci`; bagaimana `list.sort()` memakai `compareTo`.

**Commit:** `Menambahkan repositori generik dan laporan berbasis koleksi`

## Langkah 9 — Exception (Modul 10) → kebutuhan #8

- Hierarki: induk `KegagalanParkir` + 5 turunan yang menyimpan data
  (`nomorPolisi`, `kodeSlot`, dan seterusnya) di `lib/kegagalan_parkir.dart`.
- **Error vs Exception:** domain yang bisa dipulihkan → `Exception`
  (slot penuh); salah pakai pemrogram → `Error` (`ArgumentError` untuk plat
  ngawur, `StateError` untuk mengosongkan slot kosong).
- **Proses tetap berlanjut walau sebagian gagal:** `bacaSemuaSensor`.

**Yang harus bisa dijelaskan:** mengapa `SlotPenuh` bukan `StateError`; apa
bedanya `on X catch (e)` dan `catch (e)`; mengapa data kegagalan disimpan.

**Commit:** `Menambahkan hierarki exception parkir`

## Langkah 10 — Aturan bisnis dan SOLID/DIP (Modul 11) → kebutuhan #9

- Aturan wajib W1–W3 dan karangan K1–K3 (README bagian 3).
- **DIP:** `SistemParkir({required SensorSlot sensor})` dengan dua
  implementasi: `SensorSimulasi` (demo) dan `SensorPalsu` (uji).

**Yang harus bisa dijelaskan:** apa jadinya jika `SistemParkir` membuat
`SensorSimulasi()` sendiri di dalamnya; mengapa sensor palsu mempermudah uji.

**Commit:** `Menyuntikkan sensor lewat constructor dan menambah sensor palsu`

## Langkah 11 — Asinkron (Modul 13) → kebutuhan #11

- Method `Future` dengan waktu tunggu: `SensorSimulasi.bacaTerisi`.
- `Future.wait`: `SistemParkir.bacaSemuaSensor`.
- `timeout`: `_bacaSatuSensor` (sensor lambat → `SensorGagal`).
- Error asinkron ditangani dengan `try`/`await`/`on`.
- `Stream` dengan `async*`: `pantauKeterisi`, diterima dengan `await for` di
  `lib/main.dart` dan berkas uji.

**Yang harus bisa dijelaskan:** mengapa `Future.wait` lebih cepat daripada
`await` berurutan; apa yang terjadi bila `try` di `_bacaSatuSensor` dihapus;
beda `async` dan `async*`.

**Commit:** `Menambahkan pembacaan sensor asinkron dengan timeout dan stream`

## Langkah 12 — Coding standard (Modul 11) → kebutuhan #10

- `analysis_options.yaml` memuat lint dari Modul Praktikum 11.
- `dart analyze` harus tanpa error **dan warning**; `dart format .` dijalankan.
- Penamaan sesuai Effective Dart: `UpperCamelCase` kelas, `lowerCamelCase`
  anggota, berkas `snake_case`.

**Commit:** `Merapikan kode dengan dart format dan memperbaiki temuan analyze`

## Langkah 13 — Pengujian (Modul 11) → kebutuhan #13

`uji/uji_project.dart`: ≥ 12 pemeriksaan (ada 42), ≥ 5 skenario kegagalan
(ada 13) dan **semuanya harus LULUS**. Jalankan, lalu pastikan keluarannya
`0 GAGAL`. Tambahkan pemeriksaan untuk aturan karangan sendiri bila Anda
mengubahnya.

**Commit:** `Menambahkan berkas uji dengan skenario kegagalan`

## Langkah 14 — Dokumentasi (Modul 1–11) → kebutuhan #12

1. Doc comment `///` pada **semua** anggota publik (lint
   `public_member_api_docs` akan menegur yang terlewat).
2. README: tulis ulang kolom "Mengapa dipakai" **dengan kata-kata sendiri**,
   isi penulis utama, pembagian tugas, dan perubahan desain.
3. Pastikan diagram Mermaid sesuai kode akhir (pratinjau di GitHub).

**Commit:** `Melengkapi README, peta konsep, dan doc comment`

## Langkah 15 — LOG-AI dan refleksi (Bagian 4 dan 5.4–5.5)

- `LOG-AI.md`: satu baris per pemakaian AI, **diisi sepanjang pengerjaan**,
  minimal **2 kejadian AI keliru yang nyata**, dan daftar bagian yang
  dikerjakan **tanpa AI**.
- `refleksi/`: setiap anggota menulis sendiri, ≤ 1 halaman, **tanpa AI**,
  merujuk kode nyata.

## Langkah 16 — Daftar periksa akhir (Lampiran A) dan latihan demonstrasi

Centang semuanya:

- [ ] `dart analyze` tanpa error dan warning
- [ ] `dart format .` sudah dijalankan
- [ ] `dart run lib/main.dart` berjalan sampai akhir
- [ ] `dart run uji/uji_project.dart`: semua LULUS
- [ ] 13 kebutuhan teknis ada di Peta Konsep dengan lokasi benar
- [ ] Diagram kelas sesuai kode akhir
- [ ] Setiap anggota ≥ 6 commit bermakna, tersebar sepanjang pengerjaan
- [ ] `LOG-AI.md` lengkap, ≥ 2 kejadian AI keliru
- [ ] Setiap anggota sudah menulis refleksi sendiri
- [ ] Setiap anggota bisa menjelaskan **seluruh** kode

**Latihan demonstrasi (85% nilai).** Sesi: demo 5 menit → tanya jawab ±3 menit
per anggota → modifikasi langsung 10 menit **tanpa AI** (hanya dart.dev dan
kode sendiri). Latih dengan saling bertanya, misalnya:

1. Ubah tarif motor menjadi Rp3.000 per jam. Berkas dan baris mana yang berubah, dan uji mana yang ikut gagal?
2. Tambahkan jenis `Sepeda` tanpa mengubah `estimasiTotalTarif`. Apa saja yang perlu ditambah?
3. Mengapa `SlotBerCharger` tidak menerima mobil biasa? Di method mana aturannya?
4. Apa yang terjadi bila `batasWaktuSensor` diperkecil menjadi 10 ms?
5. Ganti `Future.wait` dengan `await` berurutan: apa efeknya pada waktu total?
6. Mengapa `KegagalanParkir` implements `Exception`, sedangkan nomor polisi salah memakai `ArgumentError`?

## Cara mengubah kode (untuk pemula dan untuk modifikasi langsung)

| Ingin mengubah | Buka berkas | Yang diubah |
|---|---|---|
| Tarif motor/mobil/listrik, batas harian, besar potongan, jam minimum | `lib/aturan_parkir.dart` | Angka konstanta. Berkas lain tidak perlu disentuh. |
| Rumus tarif sebuah jenis kendaraan | `lib/motor.dart`, `lib/mobil.dart`, `lib/kendaraan_listrik.dart` | Isi method `hitungTarif`. |
| Menambah jenis kendaraan (mis. sepeda) | Berkas baru `lib/sepeda.dart` (`extends Kendaraan`) + tambah nilai di `lib/jenis_kendaraan.dart` | Isi `jenis`, `tarifMaksimumHarian`, `hitungTarif`. Lalu izinkan di slot lewat `jenisDiterima`. |
| Menambah jenis slot | Berkas baru `lib/slot_xxx.dart` (`extends SlotParkir`) | Isi `namaJenis` dan `jenisDiterima`. |
| Aturan "siapa boleh di slot mana" | `lib/slot_parkir.dart` | Method `alasanTidakCocok`. |
| Aturan masuk/keluar dan urutan hitung tarif | `lib/sistem_parkir.dart` | Method `masuk` dan `keluar`. |
| Isi laporan | `lib/laporan_parkir.dart` | Method `cetak` dan method laporan lainnya. |
| Menambah kegagalan baru | `lib/kegagalan_parkir.dart` | Tambah kelas `extends KegagalanParkir`. |
| Skenario demo | `lib/main.dart` | Urutan langkah 1 sampai 8. |

Setelah mengubah apa pun: jalankan `dart analyze` dan
`dart run uji/uji_project.dart`. Jika sebuah uji gagal karena angka tarif yang
sengaja Anda ubah, sesuaikan angka harapan di berkas uji.

## Rencana commit (≥ 6 per anggota, atas nama masing-masing)

Bagi pekerjaan Langkah 2–14 antar anggota sesuai tabel pembagian tugas di
README, lalu **setiap anggota** meng-commit bagiannya sendiri secara bertahap
(bukan satu commit besar di akhir). Pesan commit harus menjelaskan perubahan,
contoh: `Menambahkan validasi nomor polisi pada setter` (bukan `update`).
