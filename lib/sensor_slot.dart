import 'slot_parkir.dart';

/// Kontrak sensor keterisian slot.
///
/// `SistemParkir` hanya mengenal kontrak ini, bukan sensor tertentu. Jadi
/// sensor asli, simulasi, atau palsu (untuk uji) bisa saling menggantikan.
abstract class SensorSlot {
  /// Membaca apakah [slot] terisi. Butuh waktu, dan bisa gagal.
  Future<bool> bacaTerisi(SlotParkir slot);
}
