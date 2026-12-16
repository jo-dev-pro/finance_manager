import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/providers/firestore_provider.dart';
import '../../core/utils/collection_name.dart';
import '../../models/stock/stock_trade.dart';

part 'stock_trade_provider.g.dart';

@Riverpod(keepAlive: true)
class StockTradeNotifier extends _$StockTradeNotifier {
  @override
  Future<List<StockTrade>> build() async {
    return await fetchStockTrades();
  }

  // 전체 거래 목록 조회 (최신 거래일 순)
  Future<List<StockTrade>> fetchStockTrades() async {
    final firestore = ref.read(firestoreProvider);
    final snapshot = await firestore
        .collection(stockTradeDBName)
        .orderBy('trade_date', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return StockTrade.fromJson(data);
    }).toList();
  }

  // 특정 월('YYYY-MM') 거래 목록 조회
  Future<List<StockTrade>> fetchTradesByYearMonth(String yearMonth) async {
    final firestore = ref.read(firestoreProvider);
    final snapshot = await firestore
        .collection(stockTradeDBName)
        .where('year_month', isEqualTo: yearMonth)
        .get();

    final list = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return StockTrade.fromJson(data);
    }).toList();

    list.sort((a, b) => b.tradeDate.compareTo(a.tradeDate));
    return list;
  }

  // 특정 종목 거래 목록 조회 (병합·감자 보정 및 이력 확인용)
  Future<List<StockTrade>> fetchTradesByStockItem(String stockItemId) async {
    final firestore = ref.read(firestoreProvider);
    final snapshot = await firestore
        .collection(stockTradeDBName)
        .where('stock_item_id', isEqualTo: stockItemId)
        .get();

    final list = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return StockTrade.fromJson(data);
    }).toList();

    list.sort((a, b) => a.tradeDate.compareTo(b.tradeDate));
    return list;
  }

  // 거래 추가
  Future<void> addStockTrade(StockTrade trade) async {
    final firestore = ref.read(firestoreProvider);
    final data = trade.toJson()..remove('id');

    if (data['note'] is String) {
      data['note'] = (data['note'] as String).trim();
    }

    await firestore.collection(stockTradeDBName).add(data);
    ref.invalidateSelf();
  }

  // 거래 수정
  Future<void> updateStockTrade(StockTrade trade) async {
    if (trade.id == null) return;
    final firestore = ref.read(firestoreProvider);
    final data = trade.toJson()..remove('id');

    if (data['note'] is String) {
      data['note'] = (data['note'] as String).trim();
    }

    await firestore.collection(stockTradeDBName).doc(trade.id).update(data);
    ref.invalidateSelf();
  }

  // 거래 삭제
  Future<void> deleteStockTrade(String id) async {
    final firestore = ref.read(firestoreProvider);
    await firestore.collection(stockTradeDBName).doc(id).delete();
    ref.invalidateSelf();
  }

  // 병합·감자·분할 시 특정 종목의 거래 단가 일괄 보정
  Future<void> adjustStockTradePrices({
    required String stockItemId,
    required double priceMultiplier,
    required String note,
    String? beforeOrOnDate,
  }) async {
    final firestore = ref.read(firestoreProvider);

    try {
      final snapshot = await firestore
          .collection(stockTradeDBName)
          .where('stock_item_id', isEqualTo: stockItemId)
          .get();

      if (snapshot.docs.isEmpty) return;

      WriteBatch batch = firestore.batch();
      int count = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final trade = StockTrade.fromJson({...data, 'id': doc.id});

        if (beforeOrOnDate != null &&
            trade.tradeDate.compareTo(beforeOrOnDate) > 0) {
          continue;
        }

        final newAdjustedPrice = trade.effectiveUnitPrice * priceMultiplier;
        final mergedNote = (trade.note == null || trade.note!.trim().isEmpty)
            ? note.trim()
            : '${trade.note!.trim()} / ${note.trim()}';

        batch.update(doc.reference, {
          'adjusted_unit_price': newAdjustedPrice,
          'note': mergedNote,
        });
        count++;

        if (count % 400 == 0) {
          await batch.commit();
          batch = firestore.batch();
        }
      }

      if (count % 400 != 0) {
        await batch.commit();
      }

      ref.invalidateSelf();
    } catch (e) {
      debugPrint('주식 거래 단가 일괄 보정 중 오류 발생: $e');
      rethrow;
    }
  }
}
