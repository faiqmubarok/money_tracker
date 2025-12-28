import 'package:flutter/material.dart';
import '../../widgets/transaction_list.dart';
import '../../models/transaction_model.dart';
import '../../pages/transaction_history_page.dart';
import '../gradient_button.dart';

class RecentTransaction extends StatelessWidget {
  const RecentTransaction({
    super.key,
    required this.transactions,
    this.title = 'Transaksi Terbaru',
    this.limit = 5,
    this.onRefresh,
  });

  final List<TransactionModel> transactions;
  final String title;
  final int limit;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final recentTransactions = transactions.take(limit).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HEADER
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1D1D1F),
                letterSpacing: -0.5,
              ),
            ),
            GradientButton(
              label: 'Lihat Semua',
              variant: ButtonVariant.primary,
              size: ButtonSize.sm,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TransactionHistoryPage(transactions: transactions),
                  ),
                );

                if (result == true && onRefresh != null) {
                  onRefresh!();
                }
              },
            ),
          ],
        ),

        const SizedBox(height: 20),

        // LIST
        TransactionsList(recentTransactions: recentTransactions),
      ],
    );
  }
}
