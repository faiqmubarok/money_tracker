class GreetingHelper {
  static String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  static String getGreetingEmoji() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) {
      return '☀️';
    } else if (hour >= 11 && hour < 15) {
      return '🌤️';
    } else if (hour >= 15 && hour < 18) {
      return '🌅';
    } else {
      return '🌙';
    }
  }
}
