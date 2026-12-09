/// Kontrak (interface) kecil: slot yang menyediakan charger.
///
/// Hanya dipakai oleh slot ber-charger, bukan oleh semua slot.
abstract class MenyediakanCharger {
  /// Daya charger dalam kilowatt.
  int get dayaKw;
}
