// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_stock_balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MonthlyStockBalance _$MonthlyStockBalanceFromJson(Map<String, dynamic> json) =>
    _MonthlyStockBalance(
      id: json['id'] as String?,
      yearMonth: json['year_month'] as String,
      accountId: json['account_id'] as String,
      stockItemId: json['stock_item_id'] as String,
      accountName: json['account_name'] as String?,
      stockItemName: json['stock_item_name'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      currentPrice: (json['current_price'] as num?)?.toDouble() ?? 0.0,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      priceAdjustmentFactor:
          (json['price_adjustment_factor'] as num?)?.toDouble() ?? 1.0,
      principal: (json['principal'] as num?)?.toDouble() ?? 0.0,
      monthlyPrincipal: (json['monthly_principal'] as num?)?.toDouble() ?? 0.0,
      totalPayout: (json['total_payout'] as num?)?.toDouble() ?? 0.0,
      monthlyPayout: (json['monthly_payout'] as num?)?.toDouble() ?? 0.0,
      totalWithdrawal: (json['total_withdrawal'] as num?)?.toDouble() ?? 0.0,
      monthlyWithdrawal:
          (json['monthly_withdrawal'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: json['purchase_date'] as String?,
    );

Map<String, dynamic> _$MonthlyStockBalanceToJson(
  _MonthlyStockBalance instance,
) => <String, dynamic>{
  'id': instance.id,
  'year_month': instance.yearMonth,
  'account_id': instance.accountId,
  'stock_item_id': instance.stockItemId,
  'account_name': instance.accountName,
  'stock_item_name': instance.stockItemName,
  'quantity': instance.quantity,
  'current_price': instance.currentPrice,
  'balance': instance.balance,
  'price_adjustment_factor': instance.priceAdjustmentFactor,
  'principal': instance.principal,
  'monthly_principal': instance.monthlyPrincipal,
  'total_payout': instance.totalPayout,
  'monthly_payout': instance.monthlyPayout,
  'total_withdrawal': instance.totalWithdrawal,
  'monthly_withdrawal': instance.monthlyWithdrawal,
  'purchase_date': instance.purchaseDate,
};
