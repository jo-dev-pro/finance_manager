import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/monthly_data/monthly_stock_balance.dart';



/// DB 전체의 `monthly_stock_balance` 문서를 조회하여
/// `quantity * currentPrice`와 기존 `balance`가 다른 항목만 골라 업데이트합니다.
/// 이미 일치하는 항목은 제외하고, 틀린 항목만 Firestore에 저장합니다.
Future<int> syncAllMismatchedStockBalances({
  FirebaseFirestore? firestore,
  String collectionName = 'monthly_stock_balance',
  double epsilon = 0.0001,
}) async {
  final db = firestore ?? FirebaseFirestore.instance;
  final collectionRef = db.collection(collectionName);

  final snapshot = await collectionRef.get();
  if (snapshot.docs.isEmpty) return 0;

  final mismatchedUpdates = <({
    String docId,
    double expectedBalance,
    MonthlyStockBalance updatedItem,
  })>[];

  for (final doc in snapshot.docs) {
    final data = Map<String, dynamic>.from(doc.data());
    data['id'] ??= doc.id;

    final item = MonthlyStockBalance.fromJson(data);
    final expectedBalance = item.quantity * item.currentPrice;

    // 이미 맞는 항목은 건너뜀
    if ((item.balance - expectedBalance).abs() <= epsilon) {
      continue;
    }

    mismatchedUpdates.add((
      docId: doc.id,
      expectedBalance: expectedBalance,
      updatedItem: item.copyWith(balance: expectedBalance),
    ));
  }

  if (mismatchedUpdates.isEmpty) return 0;

  // Firestore WriteBatch는 최대 500건 제한이 있으므로 청크 단위로 커밋
  const batchLimit = 450;
  for (var i = 0; i < mismatchedUpdates.length; i += batchLimit) {
    final end = (i + batchLimit < mismatchedUpdates.length)
        ? i + batchLimit
        : mismatchedUpdates.length;
    final chunk = mismatchedUpdates.sublist(i, end);

    final batch = db.batch();
    for (final entry in chunk) {
      batch.update(collectionRef.doc(entry.docId), {
        'balance': entry.expectedBalance,
      });
    }
    await batch.commit();
  }

  return mismatchedUpdates.length;
}