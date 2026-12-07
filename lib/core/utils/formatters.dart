String formatMoney(double v) {
  final s = v.toStringAsFixed(v % 1 == 0 ? 0 : 2);
  return '\$${s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
}