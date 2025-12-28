import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../widgets/sections/page_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';

class ExportDataPage extends StatefulWidget {
  const ExportDataPage({super.key});

  @override
  State<ExportDataPage> createState() => _ExportDataPageState();
}

class _ExportDataPageState extends State<ExportDataPage> {
  late Future<List<TransactionModel>> futureTransactions;
  int _totalTransactions = 0;
  int _monthlyTransactions = 0;
  int _yearlyTransactions = 0;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    futureTransactions = ApiService.getTransactions();
    _calculateStats();
  }

  void refreshData() {
    setState(() {
      futureTransactions = ApiService.getTransactions();
    });
    _calculateStats(); // Recalculate stats after refresh
  }

  Future<void> _calculateStats() async {
    try {
      final transactions = await ApiService.getTransactions();
      final now = DateTime.now();

      if (mounted) {
        setState(() {
          _totalTransactions = transactions.length;
          _monthlyTransactions = transactions
              .where(
                (t) =>
                    t.dateTime.month == now.month &&
                    t.dateTime.year == now.year,
              )
              .length;
          _yearlyTransactions = transactions
              .where((t) => t.dateTime.year == now.year)
              .length;
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _exportData(String period) async {
    setState(() => _isExporting = true);

    try {
      final transactions = await ApiService.getTransactions();
      final now = DateTime.now();

      // Filter transactions based on period
      List<TransactionModel> filteredTransactions;
      String fileName;

      switch (period) {
        case 'bulan ini':
          filteredTransactions = transactions
              .where(
                (t) =>
                    t.dateTime.month == now.month &&
                    t.dateTime.year == now.year,
              )
              .toList();
          fileName =
              'Transaksi_${DateFormat('MMMM_yyyy', 'id_ID').format(now)}.xlsx';
          break;
        case 'tahun ini':
          filteredTransactions = transactions
              .where((t) => t.dateTime.year == now.year)
              .toList();
          fileName = 'Transaksi_${now.year}.xlsx';
          break;
        default: // semua data
          filteredTransactions = transactions;
          fileName = 'Transaksi_Semua_Data.xlsx';
      }

      if (filteredTransactions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada data untuk periode ini'),
              backgroundColor: Color(0xFFFF375F),
            ),
          );
        }
        return;
      }

      // Create Excel file
      final excel = Excel.createExcel();
      final sheet = excel['Transaksi'];

      // Set column widths
      sheet.setColumnWidth(0, 20); // No
      sheet.setColumnWidth(1, 30); // Tanggal
      sheet.setColumnWidth(2, 25); // Judul
      sheet.setColumnWidth(3, 18); // Tipe
      sheet.setColumnWidth(4, 20); // Kategori
      sheet.setColumnWidth(5, 25); // Jumlah
      sheet.setColumnWidth(6, 35); // Catatan

      // Header style
      final headerStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#007AFF'),
        fontColorHex: ExcelColor.white,
        bold: true,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      // Add headers
      final headers = [
        'No',
        'Tanggal',
        'Judul',
        'Tipe',
        'Kategori',
        'Jumlah',
        'Catatan',
      ];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Add data
      int totalIncome = 0;
      int totalExpense = 0;

      for (var i = 0; i < filteredTransactions.length; i++) {
        final t = filteredTransactions[i];
        final rowIndex = i + 1;

        // No
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          i + 1,
        );

        // Tanggal
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          DateFormat('dd MMMM yyyy HH:mm', 'id_ID').format(t.dateTime),
        );

        // Judul
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          t.title,
        );

        // Tipe
        final typeCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex),
        );
        typeCell.value = TextCellValue(
          t.type == 'income' ? 'Pemasukan' : 'Pengeluaran',
        );
        typeCell.cellStyle = CellStyle(
          fontColorHex: t.type == 'income'
              ? ExcelColor.fromHexString('#34C759')
              : ExcelColor.fromHexString('#FF375F'),
          bold: true,
        );

        // Kategori
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          t.category,
        );

        // Jumlah
        final amountCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex),
        );
        amountCell.value = TextCellValue(
          'Rp ${NumberFormat('#,###', 'id_ID').format(t.amount)}',
        );
        amountCell.cellStyle = CellStyle(
          fontColorHex: t.type == 'income'
              ? ExcelColor.fromHexString('#34C759')
              : ExcelColor.fromHexString('#FF375F'),
          bold: true,
          horizontalAlign: HorizontalAlign.Right,
        );

        // Catatan
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          t.note,
        );

        // Calculate totals
        if (t.type == 'income') {
          totalIncome += t.amount;
        } else {
          totalExpense += t.amount;
        }
      }

      // Add summary
      final summaryRow = filteredTransactions.length + 2;

      // Summary header
      final summaryHeaderCell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: summaryRow),
      );
      summaryHeaderCell.value = TextCellValue('RINGKASAN');
      summaryHeaderCell.cellStyle = CellStyle(bold: true, fontSize: 12);

      // Total Pemasukan
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: 0,
              rowIndex: summaryRow + 1,
            ),
          )
          .value = TextCellValue(
        'Total Pemasukan:',
      );
      final incomeCell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: summaryRow + 1),
      );
      incomeCell.value = TextCellValue(
        'Rp ${NumberFormat('#,###', 'id_ID').format(totalIncome)}',
      );
      incomeCell.cellStyle = CellStyle(
        fontColorHex: ExcelColor.fromHexString('#34C759'),
        bold: true,
      );

      // Total Pengeluaran
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: 0,
              rowIndex: summaryRow + 2,
            ),
          )
          .value = TextCellValue(
        'Total Pengeluaran:',
      );
      final expenseCell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: summaryRow + 2),
      );
      expenseCell.value = TextCellValue(
        'Rp ${NumberFormat('#,###', 'id_ID').format(totalExpense)}',
      );
      expenseCell.cellStyle = CellStyle(
        fontColorHex: ExcelColor.fromHexString('#FF375F'),
        bold: true,
      );

      // Saldo
      final balance = totalIncome - totalExpense;
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: 0,
              rowIndex: summaryRow + 3,
            ),
          )
          .value = TextCellValue(
        'Saldo:',
      );
      final balanceCell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: summaryRow + 3),
      );
      balanceCell.value = TextCellValue(
        'Rp ${NumberFormat('#,###', 'id_ID').format(balance.abs())}',
      );
      balanceCell.cellStyle = CellStyle(
        fontColorHex: balance >= 0
            ? ExcelColor.fromHexString('#34C759')
            : ExcelColor.fromHexString('#FF375F'),
        bold: true,
        fontSize: 12,
      );

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File berhasil disimpan: $fileName'),
            backgroundColor: const Color(0xFF34C759),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export data: $e'),
            backgroundColor: const Color(0xFFFF375F),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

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
                  const Color(0xFF007AFF).withValues(alpha: 0.3),
                  const Color(0xFF5E5CE6).withValues(alpha: 0.2),
                  const Color(0xFF34C759).withValues(alpha: 0.1),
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

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Header
                  const PageHeader(
                    title: 'Export Data',
                    subtitle: 'Ekspor data transaksimu',
                    icon: Icons.file_download_rounded,
                    iconColor: Color(0xFF007AFF),
                    iconBackgroundColor: Color(0xFF007AFF),
                  ),

                  const SizedBox(height: 32),

                  // Info Card
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF007AFF,
                                ).withValues(alpha: .15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFF007AFF),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Informasi Export',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1D1D1F),
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Data akan diekspor dalam format Excel (.xlsx) yang dapat disimpan dan dibagikan. File mencakup ringkasan total pemasukan dan pengeluaran lengkap dengan detail setiap transaksi.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF86868B),
                            letterSpacing: -0.3,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF007AFF,
                            ).withValues(alpha: .1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_rounded,
                                color: Color(0xFF007AFF),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Total $_totalTransactions transaksi tersimpan',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF007AFF),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section Title
                  const Text(
                    'Pilih Periode Export',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D1D1F),
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Monthly & Yearly Cards
                  Row(
                    children: [
                      // Monthly Card
                      Expanded(
                        child: _buildPeriodCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'Data Bulan Ini',
                          subtitle: DateFormat(
                            'MMMM yyyy',
                            'id_ID',
                          ).format(now),
                          transactionCount: _monthlyTransactions,
                          color: const Color(0xFF007AFF),
                          onTap: () => _exportData('bulan ini'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Yearly Card
                      Expanded(
                        child: _buildPeriodCard(
                          icon: Icons.calendar_today_rounded,
                          title: 'Data Tahun Ini',
                          subtitle: '${now.year}',
                          transactionCount: _yearlyTransactions,
                          color: const Color(0xFF5E5CE6),
                          onTap: () => _exportData('tahun ini'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // All Data Card
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    width: double.infinity,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF34C759,
                            ).withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.cloud_download_rounded,
                            color: Color(0xFF34C759),
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Semua Data',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1D1D1F),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_totalTransactions transaksi',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF86868B),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GradientButton(
                          label: 'Download',
                          icon: Icons.download_rounded,
                          variant: ButtonVariant.primary,
                          size: ButtonSize.sm,
                          isFullWidth: false,
                          onTap: () => _exportData('semua data'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (_isExporting)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: .5),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: .9),
                              Colors.white.withValues(alpha: .7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .6),
                            width: 1.5,
                          ),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Color(0xFF007AFF)),
                            SizedBox(height: 16),
                            Text(
                              'Membuat file Excel...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D1D1F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPeriodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required int transactionCount,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D1D1F),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF86868B),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$transactionCount transaksi',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF86868B),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: 'Download',
            icon: Icons.download_rounded,
            variant: ButtonVariant.primary,
            size: ButtonSize.sm,
            isFullWidth: true,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
