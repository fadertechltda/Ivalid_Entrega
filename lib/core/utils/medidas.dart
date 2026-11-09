/// `1,2 km` (uma casa decimal, vírgula como separador).
String formatarKm(double km) => '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

/// `09:05`.
String formatarHora(DateTime momento) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(momento.hour)}:${dois(momento.minute)}';
}

/// `4,9`.
String formatarNota(double nota) => nota.toStringAsFixed(1).replaceAll('.', ',');
