import 'sensor_slot.dart';
import 'slot_parkir.dart';

/// Sensor simulasi: menunggu sebentar, lalu menjawab keadaan slot sebenarnya.
class SensorSimulasi implements SensorSlot {
  /// Membuat sensor dengan waktu jawab [tundaBawaan].
  ///
  /// Slot tertentu boleh dibuat lebih lambat lewat [tundaPerSlot]
  /// (kunci: kode slot).
  SensorSimulasi({
    this.tundaBawaan = const Duration(milliseconds: 100),
    this.tundaPerSlot = const {},
  });

  /// Waktu jawab untuk slot yang tidak ada di [tundaPerSlot].
  final Duration tundaBawaan;

  /// Waktu jawab khusus per kode slot.
  final Map<String, Duration> tundaPerSlot;

  @override
  Future<bool> bacaTerisi(SlotParkir slot) async {
    final tunda = tundaPerSlot[slot.kode] ?? tundaBawaan;
    await Future<void>.delayed(tunda);
    return slot.terisi;
  }
}
