import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../utils/format_currency.dart';
import '../widgets/sections/page_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_badge.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  List<TransactionModel> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final transactions = await ApiService.getTransactions();
      if (mounted) {
        setState(() {
          _transactions = transactions;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void refreshData() {
    _loadData();
  }

  Map<String, dynamic> calculateStatistics(
    List<TransactionModel> transactions,
  ) {
    int totalIncome = 0;
    int totalExpense = 0;
    int monthlyIncome = 0;
    int monthlyExpense = 0;
    Map<String, int> expenseByCategory = {};

    DateTime now = DateTime.now();
    int currentMonth = now.month;
    int currentYear = now.year;

    for (var t in transactions) {
      // Total keseluruhan (all-time)
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }

      // Bulan ini
      if (t.dateTime.month == currentMonth && t.dateTime.year == currentYear) {
        if (t.type == 'income') {
          monthlyIncome += t.amount;
        } else {
          monthlyExpense += t.amount;
          expenseByCategory[t.category] =
              (expenseByCategory[t.category] ?? 0) + t.amount;
        }
      }
    }

    // Sort categories by amount
    var sortedExpenseCategories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'balance': totalIncome - totalExpense,
      'monthlyIncome': monthlyIncome,
      'monthlyExpense': monthlyExpense,
      'expenseByCategory': Map.fromEntries(sortedExpenseCategories),
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final stats = calculateStatistics(_transactions);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            height: 400,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF007AFF).withValues(alpha: .3),
                  const Color(0xFF5E5CE6).withValues(alpha: .2),
                  const Color(0xFFFF375F).withValues(alpha: .1),
                ],
              ),
            ),
          ),

          // Blur Layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.white.withValues(alpha: .1)),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Header
                  const PageHeader(
                    title: 'Ringkasan Keuangan',
                    subtitle: 'Lihat statistik keuanganmu',
                    icon: Icons.pie_chart_rounded,
                    iconColor: Color(0xFF5E5CE6),
                    iconBackgroundColor: Color(0xFF5E5CE6),
                  ),

                  const SizedBox(height: 32),

                  // Card Saldo Total
                  GlassCard(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    borderRadius: 28,
                    child: Column(
                      children: [
                        // Header - Saldo Total & Badge
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Saldo Total',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF86868B),
                                letterSpacing: -0.3,
                              ),
                            ),
                            GlassBadge(
                              label: stats['balance'] >= 0
                                  ? 'Surplus'
                                  : 'Defisit',
                              icon: stats['balance'] >= 0
                                  ? Icons.arrow_drop_up_rounded
                                  : Icons.arrow_drop_down_rounded,
                              variant: stats['balance'] >= 0
                                  ? BadgeVariant.success
                                  : BadgeVariant.destructive,
                              size: BadgeSize.md,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Amount di tengah
                        Text(
                          'Rp ${NumberFormat('#,###', 'id_ID').format(stats['balance'].abs())}',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1D1D1F),
                            letterSpacing: -1.5,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Total Pemasukan & Pengeluaran Cards
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF34C759,
                                  ).withValues(alpha: .15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.arrow_downward_rounded,
                                  color: Color(0xFF34C759),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Total Pemasukan',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF86868B),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                FormatCurrency.format(stats['totalIncome']),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF34C759),
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFFF375F,
                                  ).withValues(alpha: .15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.arrow_upward_rounded,
                                  color: Color(0xFFFF375F),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Total Pengeluaran',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF86868B),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                FormatCurrency.format(stats['totalExpense']),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFF375F),
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Card Perbandingan Bulan Ini
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    child: Column(
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Perbandingan Bulan Ini',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1D1D1F),
                                letterSpacing: -0.5,
                              ),
                            ),
                            GlassBadge(
                              label: DateFormat(
                                'MMM yyyy',
                                'id_ID',
                              ).format(now),
                              variant: BadgeVariant.neutral,
                              size: BadgeSize.sm,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Vertical Bar Chart
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Pemasukan Bar
                            _buildVerticalBar(
                              'Pemasukan',
                              stats['monthlyIncome'],
                              stats['monthlyIncome'] + stats['monthlyExpense'],
                              const Color(0xFF34C759),
                            ),
                            const SizedBox(width: 48),
                            // Pengeluaran Bar
                            _buildVerticalBar(
                              'Pengeluaran',
                              stats['monthlyExpense'],
                              stats['monthlyIncome'] + stats['monthlyExpense'],
                              const Color(0xFFFF375F),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Card Statistik Bulan Ini
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Statistik Bulan Ini',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1D1D1F),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Pemasukan & Pengeluaran - Kanan Kiri
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Pemasukan (Kiri)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF34C759,
                                      ).withValues(alpha: .15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_downward_rounded,
                                      color: Color(0xFF34C759),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Pemasukan',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF86868B),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Rp ${NumberFormat('#,###', 'id_ID').format(stats['monthlyIncome'])}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF34C759),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Pengeluaran (Kanan)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFFF375F,
                                      ).withValues(alpha: .15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Color(0xFFFF375F),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Pengeluaran',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF86868B),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Rp ${NumberFormat('#,###', 'id_ID').format(stats['monthlyExpense'])}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFFF375F),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // 5. Pengeluaran per Kategori
                  if (stats['expenseByCategory'].isNotEmpty) ...[
                    const Text(
                      'Pengeluaran per Kategori',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D1D1F),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...stats['expenseByCategory'].entries
                        .map(
                          (entry) => _buildCategoryCard(
                            entry.key,
                            entry.value,
                            stats['monthlyExpense'],
                          ),
                        )
                        .toList(),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalBar(String label, int amount, int total, Color color) {
    final maxHeight = 180.0;
    final barHeight = total > 0
        ? (amount / total * maxHeight).clamp(20.0, maxHeight)
        : 20.0;

    return Column(
      children: [
        // Bar
        Container(
          width: 60,
          height: barHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [color, color.withValues(alpha: .7)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 12),
        // Label
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String category, int amount, int totalMonthly) {
    final percentage = totalMonthly > 0
        ? (amount / totalMonthly * 100).toStringAsFixed(1)
        : '0.0';
    final barWidth = totalMonthly > 0
        ? (amount / totalMonthly).clamp(0.0, 1.0)
        : 0.0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      child: Column(
        children: [
          // Title & Amount/Percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1D1D1F),
                  letterSpacing: -0.3,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${NumberFormat('#,###', 'id_ID').format(amount)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF375F),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF86868B),
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress Bar
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF375F).withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: barWidth,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF375F), Color(0xFFFF453A)],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
