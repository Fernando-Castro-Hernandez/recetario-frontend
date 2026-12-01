/// Formatea una fecha en español sin paquetes extra.
/// Ejemplo: 25 nov 2026, 3:04 p. m.
String formatDateEs(DateTime? date) {
  if (date == null) return 'Sin dato';

  const months = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  // Firebase guarda las fechas en UTC; las mostramos en la hora del teléfono
  final local = date.toLocal();
  // Reloj de 12 horas: las 0 y las 12 se muestran como 12
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minutes = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'a. m.' : 'p. m.';

  return '${local.day} ${months[local.month - 1]} ${local.year}, '
      '$hour:$minutes $period';
}
