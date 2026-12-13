/// Centralized asset paths for translations, images, icons, and SVGs.
abstract final class AppAssets {
  static const String translationsPath = 'assets/translations';
  static const String imagesDir = 'assets/images';
  static const String iconsDir = 'assets/icons';
  static const String svgsDir = 'assets/svgs';

  static const String appLogo = '$imagesDir/app_logo.png';
  static const String homeHeroBg = '$imagesDir/home_hero_bg.png';

  static const String emptyMealsSvg = '$svgsDir/empty_meals.svg';
  static const String emptyWalletSvg = '$svgsDir/empty_wallet.svg';
  static const String emptyBillsSvg = '$svgsDir/empty_bills.svg';
  static const String emptyManagerSvg = '$svgsDir/empty_manager.svg';
}
