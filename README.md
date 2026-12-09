# Parkir Pintar Kampus (Domain A) — Project Akhir PBO

> **Anggota kelompok:** [Nama Anggota 1] · [Nama Anggota 2] · [Nama Anggota 3]
> **Mata kuliah:** Pemrograman Berorientasi Objek (Dart)

## 1. Deskripsi singkat

Aplikasi konsol Dart untuk pengelola parkir kampus. Sistem mencatat kendaraan
(motor, mobil, kendaraan listrik) masuk dan keluar, memilih slot yang sesuai
(slot motor, slot mobil, slot ber-charger), menghitung tarif (dengan potongan
kartu langganan), mencari kendaraan lewat nomor polisi, membaca sensor slot
secara asinkron, dan menampilkan laporan keterisian serta pendapatan harian.

## 2. Cara menjalankan

Syarat: Dart SDK 3.5 atau lebih baru.

```bash
dart pub get                       # mengunduh paket lints
dart run lib/main.dart             # demonstrasi otomatis awal sampai akhir
dart run uji/uji_project.dart      # berkas uji (semua pemeriksaan harus LULUS)
dart analyze                       # harus bersih: tanpa error/warning
dart format .                      # merapikan kode
```

## 3. Aturan bisnis

### Aturan wajib (dari soal)

| # | Aturan | Diimplementasikan di |
|---|---|---|
| W1 | Kendaraan listrik yang ingin mengisi daya hanya boleh di slot ber-charger | `SlotParkir.alasanTidakCocok` (dipanggil `SlotParkir.tempati` dan `SlotParkir.bisaMenampung`); pemilihan otomatis di `SistemParkir._pilihSlotOtomatis` |
| W2 | Durasi parkir dibulatkan ke atas per jam | `TransaksiParkir.jamTagih`, dipakai `SistemParkir.keluar` |
| W3 | Kendaraan yang sama tidak boleh masuk dua kali sebelum keluar | `SistemParkir.masuk` (memeriksa Map `_aktif`) → melempar `KendaraanSudahParkir` |

### Tiga aturan karangan sendiri

| # | Aturan | Diimplementasikan di |
|---|---|---|
| K1 | Tarif minimum: parkir berapa menit pun ditagih minimal 1 jam | `TransaksiParkir.jamTagih` |
| K2 | Tarif dibatasi maksimum per 24 jam (motor Rp10.000, mobil Rp30.000, listrik Rp40.000) | `Kendaraan.tarifDenganBatas` dan getter `tarifMaksimumHarian` di tiap subclass; angkanya di `AturanParkir` |
| K3 | Kartu langganan yang sudah kedaluwarsa tidak memberi potongan | `KartuLangganan.masihBerlaku`, `KartuLangganan.terapkanPotongan` |

> **Untuk kelompok:** jika ada kelompok lain yang juga memilih Domain A, ubah
> aturan K1–K3 dan fitur khas agar berbeda (Bagian 2, ketentuan 3 soal).

## 4. Fitur khas kelompok

1. **Laporan jam masuk tersibuk** — `LaporanParkir.kunjunganPerJam` menghitung
   kunjungan per jam masuk, `LaporanParkir.jamTersibuk` memilih jam dengan
   kunjungan terbanyak (seri → jam lebih awal). Tampil di `LaporanParkir.cetak`.
2. **Riwayat dan total biaya per kendaraan** — `LaporanParkir.riwayatKendaraan`
   dan `LaporanParkir.totalBiayaKendaraan` menampilkan semua kunjungan selesai
   sebuah nomor polisi beserta total yang pernah dibayarkan.

> Kelompok 2 orang cukup satu fitur khas, kelompok 3 orang dua. Hapus yang
> berlebih hanya jika kelompok Anda tidak sanggup menjelaskannya.

## 5. Diagram kelas

```mermaid
classDiagram
    direction TB

    class PencatatRiwayat {
        <<mixin>>
        +riwayat List~String~
        +catat(kejadian) void
    }
    class BerKunci {
        <<interface>>
        +kunci String
    }
    class BisaMengisiDaya {
        <<interface>>
        +menginginkanIsiDaya bool
    }
    class MenyediakanCharger {
        <<interface>>
        +dayaKw int
    }
    class SensorSlot {
        <<interface>>
        +bacaTerisi(slot) Future~bool~
    }

    class Kendaraan {
        <<abstract>>
        -_nomorPolisi String
        +kartu KartuLangganan
        +nomorPolisi String
        +jenis JenisKendaraan
        +tarifMaksimumHarian int
        +hitungTarif(jamTagih) int
        +tarifDenganBatas(jamTagih) int
        +deskripsi() String
    }
    class Motor
    class Mobil
    class KendaraanListrik {
        +menginginkanIsiDaya bool
        +deskripsi() String
    }
    Kendaraan <|-- Motor
    Kendaraan <|-- Mobil
    Kendaraan <|-- KendaraanListrik
    BerKunci <|.. Kendaraan
    PencatatRiwayat <.. Kendaraan : with
    BisaMengisiDaya <|.. KendaraanListrik

    class SlotParkir {
        <<abstract>>
        +kode String
        -_kendaraan Kendaraan
        +terisi bool
        +namaJenis String
        +jenisDiterima List~JenisKendaraan~
        +alasanTidakCocok(kendaraan) String
        +tempati(kendaraan) void
        +kosongkan() Kendaraan
    }
    class SlotMotor
    class SlotMobil
    class SlotBerCharger {
        +dayaKw int
    }
    SlotParkir <|-- SlotMotor
    SlotParkir <|-- SlotMobil
    SlotParkir <|-- SlotBerCharger
    BerKunci <|.. SlotParkir
    PencatatRiwayat <.. SlotParkir : with
    MenyediakanCharger <|.. SlotBerCharger
    SlotParkir o-- Kendaraan : menampung 0..1

    class KartuLangganan {
        +mahasiswa() KartuLangganan
        +dosen() KartuLangganan
        +terapkanPotongan(tarif, pada) int
    }
    Kendaraan o-- KartuLangganan : 0..1

    class TransaksiParkir {
        +waktuMasuk DateTime
        -_waktuKeluar DateTime
        -_tarifBayar int
        +jamTagih(durasi)$ int
        +selesaikan(waktuKeluar, tarif) void
    }
    TransaksiParkir --> Kendaraan
    TransaksiParkir --> SlotParkir

    class Repositori~T~ {
        -_data Map~String, T~
        +tambah(item) void
        +cari(kunci) T
    }
    Repositori ..> BerKunci : T extends

    class SistemParkir {
        -_sensor SensorSlot
        +masuk(kendaraan) TransaksiParkir
        +keluar(nomorPolisi) TransaksiParkir
        +cariKendaraan(nomorPolisi) TransaksiParkir
        +bacaSemuaSensor() Future
        +pantauKeterisi() Stream
    }
    SistemParkir --> Repositori : slot
    SistemParkir --> TransaksiParkir : aktif dan selesai
    SistemParkir o-- SensorSlot : disuntikkan lewat constructor

    class SensorSimulasi
    class SensorPalsu
    SensorSlot <|.. SensorSimulasi
    SensorSlot <|.. SensorPalsu

    class LaporanParkir {
        +persenKeterisian(namaJenis) double
        +pendapatanHarian(tanggal) int
        +jamTersibuk() int
        +riwayatKendaraan(nomorPolisi) List
    }
    class HasilBacaSensor
    class AturanParkir {
        +tarifMotorPerJam$ int
        +batasHarianMotor$ int
        +potonganMahasiswa$ double
        +jamMinimum$ int
    }
    Kendaraan ..> AturanParkir : membaca angka tarif
    KartuLangganan ..> AturanParkir
    SistemParkir ..> LaporanParkir : membuat
    SistemParkir ..> HasilBacaSensor

    class KegagalanParkir {
        <<abstract>>
        +pesan String
        +kode String
    }
    KegagalanParkir <|-- KendaraanSudahParkir
    KegagalanParkir <|-- KendaraanTidakDitemukan
    KegagalanParkir <|-- SlotTidakSesuai
    KegagalanParkir <|-- SlotPenuh
    KegagalanParkir <|-- SensorGagal
    SistemParkir ..> KegagalanParkir : melempar
```

## 6. Peta Konsep ke Kode

> **WAJIB:** tulis ulang kolom "Mengapa dipakai di sini" dengan kata-kata Anda
> sendiri dan isi kolom "Penulis utama". Teks di bawah hanyalah draf awal.

| No | Konsep | Lokasi (berkas → kelas/method) | Mengapa dipakai di sini | Penulis utama |
|---|---|---|---|---|
| 1 | Kelas dan objek (Modul 2) | `lib/*.dart` → 17 kelas buatan sendiri, mis. `Kendaraan`, `SlotParkir`, `TransaksiParkir`, `SistemParkir`, `LaporanParkir`, `AturanParkir` | Tiap benda di lahan parkir dan tiap tugas dibuat kelas sendiri supaya satu kelas satu tanggung jawab. | [isi] |
| 2 | Constructor (Modul 3) | `lib/kartu_langganan.dart` → `KartuLangganan.mahasiswa`, `.dosen` (initializer list `persenPotongan = AturanParkir.potonganMahasiswa`); `SistemParkir` juga memakai initializer list (`_sensor = sensor`) | Dua jenis kartu punya potongan bawaan berbeda; named constructor membuat pembuatannya jelas tanpa menebak angka. | [isi] |
| 3 | Enkapsulasi (Modul 4) | `Kendaraan._nomorPolisi` + setter `nomorPolisi`; `SlotParkir._kendaraan` lewat `tempati`/`kosongkan`; `TransaksiParkir._waktuKeluar` lewat `selesaikan`; getter terhitung `SlotParkir.terisi`, `LaporanParkir.persenKeterisian` | Nomor polisi, isi slot, dan waktu keluar tidak boleh diubah sembarangan dari luar, jadi hanya bisa lewat method yang memeriksa aturan. | [isi] |
| 4 | Pewarisan (Modul 5) | `Kendaraan` (abstract) → `Motor`, `Mobil`, `KendaraanListrik`; `SlotParkir` (abstract) → `SlotMotor`, `SlotMobil`, `SlotBerCharger`; `super(...)` pada constructor, `super.deskripsi()`, dan `@override` | Semua kendaraan punya plat dan tarif, tetapi cara hitung tarifnya beda; semua slot punya kode dan status isi, tetapi jenis yang diterima beda. | [isi] |
| 5 | Abstract, interface, mixin (Modul 6) | Method abstrak `Kendaraan.hitungTarif`, `SlotParkir.jenisDiterima`; interface `BisaMengisiDaya` (hanya `KendaraanListrik`), `MenyediakanCharger` (hanya `SlotBerCharger`), `BerKunci`, `SensorSlot`; mixin `PencatatRiwayat` dipakai `Kendaraan` dan `SlotParkir` | Kemampuan isi daya tidak dimiliki motor/mobil biasa sehingga dibuat interface, bukan masuk superclass; pencatatan riwayat dipakai dua kelas yang tidak sehierarki sehingga dibuat mixin. | [isi] |
| 6 | Polimorfisme (Modul 7) | `lib/estimasi_tarif.dart` → `estimasiTotalTarif(List<Kendaraan>)`; `SistemParkir.keluar` memanggil `tarifDenganBatas`; operator `is` hanya untuk menyaring kemampuan: `butuhIsiDaya` (`lib/bisa_mengisi_daya.dart`), `SlotParkir.alasanTidakCocok`, `SistemParkir._pilihSlotOtomatis` | Kode penghitung tidak perlu tahu jenis kendaraannya; menambah jenis baru tidak mengubah fungsi ini. | [isi] |
| 7 | Generic dan koleksi (Modul 9) | `lib/repositori.dart` → `Repositori<T extends BerKunci>` (Map); Map `SistemParkir._aktif`; `where`, `map`, `whereType`, `fold`, `toSet` di `LaporanParkir`; `Comparable` pada `SlotParkir` dan `TransaksiParkir` | Pencarian lewat kunci harus cepat (Map); satu penyimpanan generik dipakai untuk semua jenis yang punya kunci. | [isi] |
| 8 | Exception (Modul 10) | `lib/kegagalan_parkir.dart` → `KegagalanParkir` + 5 turunan yang membawa data; `ArgumentError`/`StateError` sebagai Error; `SistemParkir.bacaSemuaSensor` tetap lanjut walau sebagian sensor gagal | Kegagalan bisnis (slot penuh) bisa dipulihkan sehingga jadi Exception; salah pakai oleh pemrogram (plat ngawur) jadi Error. | [isi] |
| 9 | SOLID / DIP (Modul 11) | `SistemParkir({required SensorSlot sensor})` dengan implementasi `SensorSimulasi` dan `SensorPalsu` (untuk uji) | Sistem tidak peduli sensor asli atau palsu, jadi bisa diuji tanpa menunggu sensor nyata. | [isi] |
| 10 | Coding standard (Modul 11) | `analysis_options.yaml`; kode lolos `dart analyze` dan sudah `dart format` | Menjaga gaya penulisan seragam antar anggota dan menangkap kesalahan sejak awal. | [isi] |
| 11 | Asinkron (Modul 13) | `SensorSimulasi.bacaTerisi` (`Future.delayed`); `SistemParkir.bacaSemuaSensor` (`Future.wait`); `_bacaSatuSensor` (`timeout`, `try`/`await`); `SistemParkir.pantauKeterisi` (`async*`) diterima dengan `await for` di `lib/main.dart` dan `uji/uji_project.dart` | Sensor butuh waktu menjawab; membaca semuanya bersamaan lebih cepat, dan sensor yang macet tidak boleh menghentikan yang lain. | [isi] |
| 12 | Dokumentasi (Modul 1–11) | Doc comment `///` di seluruh anggota publik; README ini; diagram Mermaid di atas | Orang lain (dan kami sendiri nanti) bisa memahami tujuan tiap kelas tanpa membaca isinya. | [isi] |
| 13 | Pengujian (Modul 11) | `uji/uji_project.dart` → fungsi `periksa()` dan `periksaMelempar()`; 42 pemeriksaan, 13 skenario kegagalan | Memastikan aturan bisnis benar-benar ditegakkan, termasuk saat dilanggar. | [isi] |

## 7. Pembagian tugas antaranggota

> **WAJIB diisi sesuai kenyataan dan sesuai riwayat commit.**

| Anggota | Tanggung jawab utama | Berkas |
|---|---|---|
| [Nama Anggota 1] | [mis. hierarki kendaraan, tarif, kartu langganan] | [isi] |
| [Nama Anggota 2] | [mis. slot, transaksi, aturan bisnis, exception] | [isi] |
| [Nama Anggota 3] | [mis. asinkron, laporan, pengujian, dokumentasi] | [isi] |

## 8. Perubahan dari desain awal (Checkpoint 1)

> Catat di sini setiap perubahan dari `dokumen/CHECKPOINT-1-desain-awal.md`
> beserta alasannya (Bagian 6 soal). Hapus baris contoh ini.

| Perubahan | Alasan |
|---|---|
| [mis. `Kendaraan` ditambah `tarifMaksimumHarian`] | [alasan sendiri] |
