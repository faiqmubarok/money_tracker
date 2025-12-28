import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:money_tracker/utils/category_icon.dart';
import 'package:money_tracker/utils/format_currency.dart';
import 'package:money_tracker/utils/format_date.dart';
import 'package:money_tracker/widgets/glass_badge.dart';

class TransactionsList extends StatelessWidget {
  const TransactionsList({
    super.key,
    required this.recentTransactions,
    this.emptyPadding = 40,
  });

  final List<dynamic> recentTransactions;
  final double emptyPadding;

  @override
  Widget build(BuildContext context) {
    if (recentTransactions.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(emptyPadding),
        child: const Center(child: _EmptyTransactions()),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentTransactions.length,
      itemBuilder: (context, index) {
        final t = recentTransactions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TransactionTile(transaction: t),
        );
      },
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.receipt_long_rounded,
          size: 64,
          color: const Color(0xFF86868B).withValues(alpha: .5),
        ),
        const SizedBox(height: 16),
        const Text(
          'Belum ada transaksi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: Color(0xFF86868B),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final dynamic transaction; // idealnya TransactionModel

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final isIncome = t.type == 'income';

    final accent = isIncome ? const Color(0xFF34C759) : const Color(0xFFFF375F);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .7),
                Colors.white.withValues(alpha: .5),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: .6),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // ICON
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  CategoryIcon.from(t.category),
                  color: accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),

              // TITLE & META
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D1D1F),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          t.category,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF86868B),
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: const Color(0xFF86868B),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          FormatDate.format(t.dateTime),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF86868B),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GlassBadge(
                    label: isIncome ? 'Masuk' : 'Keluar',
                    variant: isIncome
                        ? BadgeVariant.success
                        : BadgeVariant.destructive,
                  ),

                  const SizedBox(height: 6),
                  Text(
                    '${isIncome ? '+' : '-'}${FormatCurrency.format(t.amount)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D1D1F),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
