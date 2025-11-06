class CurrencyHelper {
  static String formatKES(double amount) => 'KES ${amount.toStringAsFixed(2)}';

  static String formatUSD(double amount) => '\$${amount.toStringAsFixed(2)}';
}
