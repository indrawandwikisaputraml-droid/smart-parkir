import 'kegagalan_parkir.dart';
import 'sensor_slot.dart';
import 'slot_parkir.dart';

/// Sensor palsu untuk pengujian: jawabannya kita tentukan sendiri.
class SensorPalsu implements SensorSlot {
  /// Membuat sensor palsu.
  ///
  /// [jawaban]: status terisi per kode slot (bawaan `false`).
  /// [rusak]: kode slot yang sensornya rusak.
  /// [tunda]: waktu jawab per kode slot (bawaan langsung menjawab).
  SensorPalsu({
    this.jawaban = const {},
    this.rusak = const {},
    this.tunda = const {},
  });

  /// Status terisi per kode slot.
  final Map<String, bool> jawaban;

  /// Kode slot yang sensornya rusak.
  final Set<String> rusak;

  /// Waktu jawab per kode slot.
  final Map<String, Duration> tunda;

  @override
  Future<bool> bacaTerisi(SlotParkir slot) async {
    final jeda = tunda[slot.kode];
    if (jeda != null) {
      await Future<void>.delayed(jeda);
    }
    if (rusak.contains(slot.kode)) {
      throw SensorGagal(kodeSlot: slot.kode, penyebab: 'sensor rusak');
    }
    return jawaban[slot.kode] ?? false;
  }
}
