import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:intl/intl.dart';
import '../utils/format_currency.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../widgets/sections/recent_transaction.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_badge.dart';
import '../utils/format_date.dart';
import '../utils/greeting_helper.dart';
import '../widgets/sections/page_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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

  void _refreshData() {
    _loadData();
  }

  // Public method untuk dipanggil dari luar
  void refreshData() {
    _refreshData();
  }

  Map<String, int> calculateSummary(List<TransactionModel> transactions) {
    int totalIncome = 0;
    int totalExpense = 0;
    int monthlyExpense = 0;
    int monthlyIncome = 0;
    int monthlyTransactionCount = 0;

    DateTime now = DateTime.now();
    int currentMonth = now.month;
    int currentYear = now.year;

    for (var t in transactions) {
      // Hitung total keseluruhan
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }

      // Hitung data bulan ini
      if (t.dateTime.month == currentMonth && t.dateTime.year == currentYear) {
        if (t.type == 'expense') {
          monthlyExpense += t.amount;
          monthlyTransactionCount++;
        } else {
          monthlyIncome += t.amount;
        }
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'monthlyExpense': monthlyExpense,
      'monthlyIncome': monthlyIncome,
      'monthlyTransactionCount': monthlyTransactionCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final summary = calculateSummary(_transactions);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          // Mesh Gradient Background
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
            child: RefreshIndicator(
              onRefresh: () async {
                await _loadData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),

                    PageHeader(
                      title: GreetingHelper.getGreeting(),
                      subtitle: 'Yuk catat transaksimu hari ini!',
                      icon: Icons.home_rounded,
                      iconColor: const Color(0xFF007AFF),
                      iconBackgroundColor: const Color(0xFF007AFF),
                    ),

                    const SizedBox(height: 32),

                    // Glass Balance Card
                    GlassCard(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      borderRadius: 28,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Pengeluaran Bulan Ini',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF86868B),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              GlassBadge(
                                label: FormatDate.monthYear(now),
                                variant: BadgeVariant.neutral,
                                size: BadgeSize.md,
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'Rp ${NumberFormat('#,###', 'id_ID').format(summary['monthlyExpense'])}',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D1D1F),
                              letterSpacing: -1.5,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Progress Bar
                          Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 8,
                                  child: LinearProgressIndicator(
                                    value: summary['monthlyIncome']! > 0
                                        ? (summary['monthlyExpense']! /
                                                  summary['monthlyIncome']!)
                                              .clamp(0.0, 1.0)
                                        : 0.0,
                                    backgroundColor: const Color(
                                      0xFF86868B,
                                    ).withValues(alpha: .15),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      summary['monthlyIncome']! > 0 &&
                                              (summary['monthlyExpense']! /
                                                      summary['monthlyIncome']!) >
                                                  0.8
                                          ? const Color(0xFFFF375F)
                                          : const Color(0xFF007AFF),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    summary['monthlyIncome']! > 0
                                        ? '${((summary['monthlyExpense']! / summary['monthlyIncome']!) * 100).toStringAsFixed(0)}% dari pemasukan'
                                        : 'Belum ada pemasukan',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF86868B),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  Text(
                                    'Rp ${NumberFormat('#,###', 'id_ID').format(summary['monthlyIncome'])}',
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
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Glass Summary Cards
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
                                  FormatCurrency.format(summary['income']!),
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
                                  FormatCurrency.format(summary['expense']!),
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

                    RecentTransaction(
                      transactions: _transactions,
                      title: 'Transaksi Terbaru',
                      onRefresh: _refreshData,
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
