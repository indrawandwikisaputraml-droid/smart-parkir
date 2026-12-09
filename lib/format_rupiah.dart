/// Memformat [nilai] menjadi teks rupiah, mis. `15000` menjadi `Rp15.000`.
String formatRupiah(int nilai) {
  final angka = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < angka.length; i++) {
    if (i > 0 && (angka.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(angka[i]);
  }
  final tanda = nilai < 0 ? '-' : '';
  return '${tanda}Rp$buffer';
}
