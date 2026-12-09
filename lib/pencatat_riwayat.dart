/// Mixin: kemampuan mencatat riwayat kejadian.
///
/// Dipakai oleh `Kendaraan` dan `SlotParkir`. Dua kelas itu tidak satu
/// keluarga (tidak saling mewarisi), jadi kemampuan ini dibagi lewat mixin.
mixin PencatatRiwayat {
  final List<String> _riwayat = [];

  /// Daftar kejadian yang sudah dicatat (salinan, tidak bisa diubah dari luar).
  List<String> get riwayat => List<String>.unmodifiable(_riwayat);

  /// Menambahkan satu [kejadian] ke riwayat.
  void catat(String kejadian) {
    if (kejadian.trim().isEmpty) {
      throw ArgumentError('Kejadian tidak boleh kosong.');
    }
    _riwayat.add(kejadian);
  }
}
