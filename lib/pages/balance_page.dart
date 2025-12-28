import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../utils/format_currency.dart';
import '../widgets/sections/recent_transaction.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_badge.dart';
import '../widgets/sections/page_header.dart';

class BalancePage extends StatefulWidget {
  const BalancePage({super.key});

  @override
  State<BalancePage> createState() => _BalancePageState();
}

class _BalancePageState extends State<BalancePage> {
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

  Map<String, dynamic> calculateTotalBalance(
    List<TransactionModel> transactions,
  ) {
    int totalIncome = 0;
    int totalExpense = 0;

    for (var t in transactions) {
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    int balance = totalIncome - totalExpense;
    String status = balance >= 0 ? 'Surplus' : 'Defisit';

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': balance,
      'status': status,
    };
  }

  @override
  Widget build(BuildContext context) {
    final balanceData = calculateTotalBalance(_transactions);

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
            child: RefreshIndicator(
              onRefresh: () async {
                await _loadData();
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),

                    const PageHeader(
                      title: 'Saldo Keuangan',
                      subtitle: 'Total keseluruhan',
                      icon: Icons.account_balance_wallet_rounded,
                      iconColor: Color(0xFF007AFF),
                      iconBackgroundColor: Color(0xFF007AFF),
                    ),

                    const SizedBox(height: 32),

                    // Balance Card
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
                                label: balanceData['status'],
                                variant: balanceData['balance'] >= 0
                                    ? BadgeVariant.success
                                    : BadgeVariant.destructive,
                                size: BadgeSize.md,
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          // Amount di tengah
                          Text(
                            'Rp ${NumberFormat('#,###', 'id_ID').format(balanceData['balance'].abs())}',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D1D1F),
                              letterSpacing: -1.5,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Income & Expense
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Pemasukan - Icon di kiri
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFF34C759,
                                            ).withValues(alpha: .15),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_downward_rounded,
                                            color: Color(0xFF34C759),
                                            size: 16,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Pemasukan',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF86868B),
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      FormatCurrency.format(
                                        balanceData['income'],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF34C759),
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Garis vertikal pemisah
                              Container(
                                width: 1,
                                height: 50,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                color: Colors.grey.withValues(alpha: .2),
                              ),
                              // Pengeluaran - Icon di kanan
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        const Text(
                                          'Pengeluaran',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF86868B),
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFFFF375F,
                                            ).withValues(alpha: .15),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_upward_rounded,
                                            color: Color(0xFFFF375F),
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      FormatCurrency.format(
                                        balanceData['expense'],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 20,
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

                    RecentTransaction(
                      transactions: _transactions,
                      title: 'Riwayat Saldo',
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
