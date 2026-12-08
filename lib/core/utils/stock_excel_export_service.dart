import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/monthly_data/monthly_stock_account_balance.dart';
import '../../models/monthly_data/monthly_stock_balance.dart';

class StockExcelExportService {
  static Future<String> exportAllStockDataToExcel({
    FirebaseFirestore? firestore,
    String accountBalanceCollection = 'monthly_stock_account_balance',
    String stockBalanceCollection = 'monthly_stock_balance',
  }) async {
    final db = firestore ?? FirebaseFirestore.instance;

    // 1. Firestore 전체 데이터 조회
    final accountSnap = await db.collection(accountBalanceCollection).get();
    final stockSnap = await db.collection(stockBalanceCollection).get();

    final accountBalances = accountSnap.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] ??= doc.id;
      return MonthlyStockAccountBalance.fromJson(data);
    }).toList();

    final stockBalances = stockSnap.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] ??= doc.id;
      return MonthlyStockBalance.fromJson(data);
    }).toList();

    // 기준년월(최신순) -> 계좌명/종목명 순 정렬
    accountBalances.sort((a, b) {
      final cmp = b.yearMonth.compareTo(a.yearMonth);
      if (cmp != 0) return cmp;
      return (a.accountName ?? a.accountId)
          .compareTo(b.accountName ?? b.accountId);
    });

    stockBalances.sort((a, b) {
      final cmp = b.yearMonth.compareTo(a.yearMonth);
      if (cmp != 0) return cmp;
      final accCmp = (a.accountName ?? a.accountId)
          .compareTo(b.accountName ?? b.accountId);
      if (accCmp != 0) return accCmp;
      return (a.stockItemName ?? a.stockItemId)
          .compareTo(b.stockItemName ?? b.stockItemId);
    });

    // 2. Excel 워크북 생성
    final excel = Excel.createExcel();
    const accountSheetName = '계좌별_월말잔고';
    const stockSheetName = '종목별_월말잔고';

    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, accountSheetName);
    }

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#1E3A5F'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    // ---------------------------------------------------------
    // 시트 1: MonthlyStockAccountBalance (계좌별 월말 잔고)
    // ---------------------------------------------------------
    final accountSheet = excel[accountSheetName];
    final accountHeaders = [
      '문서ID',
      '기준년월 (year_month)',
      '계좌ID (account_id)',
      '계좌명 (account_name)',
      '예수금/현금잔액 (cash_balance)',
      '적용환율 (exchange_rate)',
      '원화환산 예수금',
      '누적원금 (principal)',
      '당월원금 (monthly_principal)',
      '누적인출액 (total_withdrawal)',
      '당월인출액 (monthly_withdrawal)',
    ];

    accountSheet.appendRow(accountHeaders.map((h) => TextCellValue(h)).toList());
    for (int col = 0; col < accountHeaders.length; col++) {
      accountSheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    for (final item in accountBalances) {
      final cashKrw = item.cashBalance * item.exchangeRate;
      accountSheet.appendRow([
        TextCellValue(item.id ?? ''),
        TextCellValue(item.yearMonth),
        TextCellValue(item.accountId),
        TextCellValue(item.accountName ?? ''),
        DoubleCellValue(item.cashBalance),
        DoubleCellValue(item.exchangeRate),
        DoubleCellValue(cashKrw),
        DoubleCellValue(item.principal),
        DoubleCellValue(item.monthlyPrincipal),
        DoubleCellValue(item.totalWithdrawal),
        DoubleCellValue(item.monthlyWithdrawal),
      ]);
    }

    // ---------------------------------------------------------
    // 시트 2: MonthlyStockBalance (종목별 월말 잔고)
    // ---------------------------------------------------------
    final stockSheet = excel[stockSheetName];
    final stockHeaders = [
      '문서ID',
      '기준년월 (year_month)',
      '계좌ID (account_id)',
      '계좌명 (account_name)',
      '종목ID (stock_item_id)',
      '종목명 (stock_item_name)',
      '최초매수일 (purchase_date)',
      '보유수량 (quantity)',
      '현재가 (current_price)',
      '평가액 (balance)',
      '평균단가 (averagePurchasePrice)',
      '누적원금 (principal)',
      '당월원금 (monthly_principal)',
      '누적배당금 (total_payout)',
      '당월배당금 (monthly_payout)',
      '누적매도/인출 (total_withdrawal)',
      '당월매도/인출 (monthly_withdrawal)',
      '총평가손익 (profitOrLoss)',
      '누적수익률% (returnRate)',
      '연환산수익률CAGR% (annualizedReturnRate)',
    ];

    stockSheet.appendRow(stockHeaders.map((h) => TextCellValue(h)).toList());
    for (int col = 0; col < stockHeaders.length; col++) {
      stockSheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    for (final item in stockBalances) {
      stockSheet.appendRow([
        TextCellValue(item.id ?? ''),
        TextCellValue(item.yearMonth),
        TextCellValue(item.accountId),
        TextCellValue(item.accountName ?? ''),
        TextCellValue(item.stockItemId),
        TextCellValue(item.stockItemName ?? ''),
        TextCellValue(item.purchaseDate ?? ''),
        DoubleCellValue(item.quantity),
        DoubleCellValue(item.currentPrice),
        DoubleCellValue(item.balance),
        DoubleCellValue(item.averagePurchasePrice),
        DoubleCellValue(item.principal),
        DoubleCellValue(item.monthlyPrincipal),
        DoubleCellValue(item.totalPayout),
        DoubleCellValue(item.monthlyPayout),
        DoubleCellValue(item.totalWithdrawal),
        DoubleCellValue(item.monthlyWithdrawal),
        DoubleCellValue(item.profitOrLoss),
        DoubleCellValue(item.returnRate),
        DoubleCellValue(item.annualizedReturnRate),
      ]);
    }

    // 3. 파일 인코딩 및 저장/다운로드
    final bytes = excel.encode();
    if (bytes == null) {
      throw Exception('엑셀 파일 인코딩에 실패했습니다.');
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'stock_monthly_backup_$timestamp.xlsx';

    if (kIsWeb) {
      // Web 환경: excel 패키지 내장 브라우저 다운로드 사용
      excel.save(fileName: fileName);
      return fileName;
    }

    // Windows / Android / iOS 환경
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}${Platform.pathSeparator}$fileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    // 모바일(Android/iOS)에서는 바로 공유 시트 띄우기
    if (Platform.isAndroid || Platform.isIOS) {
      await Share.shareXFiles([XFile(filePath)], text: '월말주식 DB 전체 백업');
    }

    return filePath;
  }
}