/// Menyimpan seluruh konstanta aturan tarif, potongan, dan batas parkir kampus.
class AturanParkir {
  /// Konstruktor privat agar kelas utilitas konstanta ini tidak diinstansiasi.
  AturanParkir._();

  /// Durasi tagihan minimal dalam jam (Aturan Karangan K1).
  static const int jamMinimum = 1;

  /// Tarif parkir sepeda motor per jam dalam rupiah.
  static const int tarifMotorPerJam = 2000;

  /// Batas maksimum tarif parkir motor per 24 jam dalam rupiah (Aturan Karangan K2).
  static const int batasHarianMotor = 10000;

  /// Tarif parkir mobil pada jam pertama dalam rupiah.
  static const int tarifMobilJamPertama = 5000;

  /// Tarif parkir mobil untuk setiap jam berikutnya dalam rupiah.
  static const int tarifMobilJamBerikutnya = 3000;

  /// Batas maksimum tarif parkir mobil per 24 jam dalam rupiah (Aturan Karangan K2).
  static const int batasHarianMobil = 25000;

  /// Tarif dasar parkir kendaraan listrik per jam dalam rupiah.
  static const int tarifListrikPerJam = 4000;

  /// Biaya tambahan pengisian daya listrik per jam dalam rupiah.
  static const int biayaIsiDayaPerJam = 2500;

  /// Batas maksimum tarif parkir kendaraan listrik per 24 jam dalam rupiah.
  static const int batasHarianListrik = 30000;

  /// Persentase potongan tarif untuk kartu langganan mahasiswa (25%).
  static const double potonganMahasiswa = 0.25;

  /// Persentase potongan tarif untuk kartu langganan dosen (30%).
  static const double potonganDosen = 0.30;

  /// Batas waktu tunggu pembacaan sensor slot dalam milidetik.
  static const int batasWaktuSensorMs = 300;
}
