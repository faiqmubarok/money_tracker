import 'dart:ui';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'balance_page.dart';
import 'summary_page.dart';
import 'export_data_page.dart';
import 'add_transaction_page.dart';
import '../widgets/gradient_button.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final GlobalKey<State<HomePage>> _homePageKey = GlobalKey<State<HomePage>>();
  final GlobalKey<State<BalancePage>> _balancePageKey =
      GlobalKey<State<BalancePage>>();
  final GlobalKey<State<SummaryPage>> _summaryPageKey =
      GlobalKey<State<SummaryPage>>();
  final GlobalKey<State<ExportDataPage>> _exportPageKey =
      GlobalKey<State<ExportDataPage>>();

  List<Widget> get _pages => [
    HomePage(key: _homePageKey),
    BalancePage(key: _balancePageKey),
    SummaryPage(key: _summaryPageKey),
    ExportDataPage(key: _exportPageKey),
  ];

  void _showAddTransactionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .95),
                  Colors.white.withValues(alpha: .9),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: .8),
                  width: 1.5,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .15),
                  blurRadius: 40,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF86868B).withValues(alpha: .3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 24),

                // Icon container
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF007AFF).withValues(alpha: .2),
                        const Color(0xFF5E5CE6).withValues(alpha: .15),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF007AFF).withValues(alpha: .3),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Color(0xFF007AFF),
                    size: 32,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Tambah Transaksi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D1D1F),
                    letterSpacing: -0.8,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Pilih jenis transaksi yang ingin ditambahkan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF86868B).withValues(alpha: .8),
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  children: [
                    Expanded(
                      child: GradientButton(
                        label: 'Pemasukan',
                        icon: Icons.arrow_downward_rounded,
                        variant: ButtonVariant.income,
                        size: ButtonSize.lg,
                        onTap: () async {
                          Navigator.pop(context);
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AddTransactionPage(type: 'income'),
                            ),
                          );
                          if (result == true && mounted) {
                            (_homePageKey.currentState as dynamic)
                                ?.refreshData();
                            (_balancePageKey.currentState as dynamic)
                                ?.refreshData();
                            (_summaryPageKey.currentState as dynamic)
                                ?.refreshData();
                            (_exportPageKey.currentState as dynamic)
                                ?.refreshData();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GradientButton(
                        label: 'Pengeluaran',
                        icon: Icons.arrow_upward_rounded,
                        variant: ButtonVariant.expense,
                        size: ButtonSize.lg,
                        onTap: () async {
                          Navigator.pop(context);
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AddTransactionPage(type: 'expense'),
                            ),
                          );
                          if (result == true && mounted) {
                            (_homePageKey.currentState as dynamic)
                                ?.refreshData();
                            (_balancePageKey.currentState as dynamic)
                                ?.refreshData();
                            (_summaryPageKey.currentState as dynamic)
                                ?.refreshData();
                            (_exportPageKey.currentState as dynamic)
                                ?.refreshData();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      floatingActionButton: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF007AFF).withValues(alpha: 0.9),
              const Color(0xFF5E5CE6).withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF007AFF).withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showAddTransactionDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: const Center(
              child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF86868B).withValues(alpha: .15),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 40,
              offset: const Offset(0, -10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .04),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(icon: Icons.home_rounded, index: 0),
                _buildNavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  index: 1,
                ),
                const SizedBox(width: 64), // Space for FAB
                _buildNavItem(icon: Icons.pie_chart_rounded, index: 2),
                _buildNavItem(icon: Icons.file_download_rounded, index: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required int index,
    bool isDisabled = false,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: isDisabled
          ? null
          : () {
              setState(() {
                _currentIndex = index;
              });
            },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF007AFF).withValues(alpha: .15),
                    const Color(0xFF5E5CE6).withValues(alpha: .1),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(
                  color: const Color(0xFF007AFF).withValues(alpha: .2),
                  width: 1.5,
                )
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF007AFF).withValues(alpha: .15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 26,
          color: isDisabled
              ? const Color(0xFF86868B).withValues(alpha: 0.3)
              : isSelected
              ? const Color(0xFF007AFF)
              : const Color(0xFF86868B),
        ),
      ),
    );
  }
}
