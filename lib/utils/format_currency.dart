class FormatCurrency {
  static String format(int amount) {
    if (amount >= 1000000) {
      final jt = amount / 1000000;
      return 'Rp ${jt.toStringAsFixed(jt % 1 == 0 ? 0 : 1)} Jt';
    } else if (amount >= 1000) {
      final rb = amount / 1000;
      return 'Rp ${rb.toStringAsFixed(rb % 1 == 0 ? 0 : 1)} Rb';
    }
    return 'Rp $amount';
  }
}
