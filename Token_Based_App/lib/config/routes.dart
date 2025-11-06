// FILE: config/routes.dart
class AppRoutes {
  static const String home = '/';
  static const String main = '/main';
  static const String wallet = '/wallet';
  static const String assets = '/assets';
  static const String trading = '/trading';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      home: (context) => const HomeScreen(), // Initial screen
      main: (context) => const MainLayout(), // Main app with navigation
      wallet: (context) => const WalletPage(),
      assets: (context) => const AssetsPage(),
      trading: (context) => const TradingPage(),
      profile: (context) => const ProfilePage(),
    };
  }
}
