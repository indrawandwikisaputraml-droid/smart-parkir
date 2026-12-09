# Checkpoint 1 — Dokumen Desain Awal

> Draf awal yang disusun dari rancangan kode. **Tulis ulang bagian 5 dengan
> kata-kata sendiri** dan sesuaikan semuanya dengan keputusan kelompok.

## 1. Domain dan anggota

- Domain: **A — Parkir Pintar Kampus**
- Anggota: [Nama Anggota 1], [Nama Anggota 2], [Nama Anggota 3]

## 2. Aturan bisnis karangan sendiri dan fitur khas

Aturan karangan sendiri:

1. K1 — Parkir berapa menit pun ditagih minimal 1 jam.
2. K2 — Tarif dibatasi maksimum per 24 jam (motor Rp10.000, mobil Rp30.000, listrik Rp40.000).
3. K3 — Kartu langganan kedaluwarsa tidak memberi potongan.

Rencana fitur khas:

1. Laporan jam masuk tersibuk.
2. Riwayat dan total biaya per nomor polisi.

## 3. Draf diagram kelas

Lihat diagram Mermaid pada `README.md` bagian 5. Ringkasnya:

- `Kendaraan` (abstract) → `Motor`, `Mobil`, `KendaraanListrik`
- `SlotParkir` (abstract) → `SlotMotor`, `SlotMobil`, `SlotBerCharger`
- Interface kecil: `BisaMengisiDaya` (hanya kendaraan listrik), `MenyediakanCharger` (hanya slot ber-charger), `BerKunci`, `SensorSlot`
- Mixin: `PencatatRiwayat` (dipakai `Kendaraan` dan `SlotParkir`)
- Pendukung: `KartuLangganan`, `TransaksiParkir`, `Repositori<T extends BerKunci>`, `AturanParkir` (kumpulan angka tarif), `SistemParkir`, `LaporanParkir`
- Hierarki exception: `KegagalanParkir` dengan turunan `KendaraanSudahParkir`, `KendaraanTidakDitemukan`, `SlotTidakSesuai`, `SlotPenuh`, `SensorGagal`

## 4. Rencana Peta Konsep

Lihat tabel Peta Konsep pada `README.md` bagian 6 (13 konsep → berkas dan kelas).

## 5. Alasan desain: interface atau superclass

> **[TULIS ULANG DENGAN KATA-KATA SENDIRI]** Draf sebagai bahan berpikir:
>
> Kemampuan mengisi daya dijadikan interface (`BisaMengisiDaya`) dan bukan
> bagian dari `Kendaraan` karena motor dan mobil biasa tidak punya kemampuan
> itu. Jika dimasukkan ke superclass, motor dan mobil terpaksa mewarisi sesuatu
> yang tidak mereka butuhkan atau harus menolaknya, dan itu melanggar janji
> superclass. Sebaliknya, hal yang dimiliki *semua* kendaraan (nomor polisi,
> cara hitung tarif) tepat berada di superclass karena memang sifat bersama.
> Hal serupa berlaku di sisi slot: `MenyediakanCharger` hanya dimiliki slot
> ber-charger.

## 6. Rencana pembagian tugas

| Anggota | Rencana tanggung jawab |
|---|---|
| [Nama Anggota 1] | [mis. hierarki kendaraan dan tarif] |
| [Nama Anggota 2] | [mis. slot, transaksi, aturan bisnis, exception] |
| [Nama Anggota 3] | [mis. asinkron, laporan, pengujian, dokumentasi] |
