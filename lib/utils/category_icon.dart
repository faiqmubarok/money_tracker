import 'package:flutter/material.dart';

class CategoryIcon {
  static IconData from(String category) {
    switch (category.toLowerCase()) {
      // === PEMASUKAN ===
      case 'gaji':
        return Icons.account_balance_wallet_rounded;
      case 'bisnis':
        return Icons.storefront_rounded;
      case 'investasi':
        return Icons.trending_up_rounded;
      case 'hadiah':
        return Icons.card_giftcard_rounded;
      case 'lainnya':
        return Icons.more_horiz_rounded;

      // === PENGELUARAN ===
      case 'makanan':
        return Icons.restaurant_rounded;
      case 'transportasi':
        return Icons.directions_car_rounded;
      case 'belanja':
        return Icons.shopping_bag_rounded;
      case 'tagihan':
        return Icons.receipt_long_rounded;
      case 'kesehatan':
        return Icons.health_and_safety_rounded;
      case 'hiburan':
        return Icons.movie_rounded;
      case 'pendidikan':
        return Icons.school_rounded;

      default:
        return Icons.attach_money_rounded;
    }
  }
}
