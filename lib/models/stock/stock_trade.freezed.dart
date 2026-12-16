// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_trade.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StockTrade {

 String? get id;@JsonKey(name: 'year_month') String get yearMonth;// 예: '2026-12' (월별 집계/필터용)
@JsonKey(name: 'trade_date') String get tradeDate;// 거래일 (예: '2026-12-15')
@JsonKey(name: 'account_id') String get accountId;@JsonKey(name: 'stock_item_id') String get stockItemId;@JsonKey(name: 'account_name') String? get accountName;@JsonKey(name: 'stock_item_name') String? get stockItemName; StockTradeType get type;// buy(매수) / sell(매도)
 double get quantity;// 체결 수량 (소수점 지원)
@JsonKey(name: 'unit_price') double get unitPrice;// 체결 단가
// 병합·감자·분할 등 이벤트 시 보정 단가/메모 관리용
@JsonKey(name: 'adjusted_unit_price') double? get adjustedUnitPrice; String? get note;
/// Create a copy of StockTrade
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockTradeCopyWith<StockTrade> get copyWith => _$StockTradeCopyWithImpl<StockTrade>(this as StockTrade, _$identity);

  /// Serializes this StockTrade to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockTrade&&(identical(other.id, id) || other.id == id)&&(identical(other.yearMonth, yearMonth) || other.yearMonth == yearMonth)&&(identical(other.tradeDate, tradeDate) || other.tradeDate == tradeDate)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.stockItemName, stockItemName) || other.stockItemName == stockItemName)&&(identical(other.type, type) || other.type == type)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.adjustedUnitPrice, adjustedUnitPrice) || other.adjustedUnitPrice == adjustedUnitPrice)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,yearMonth,tradeDate,accountId,stockItemId,accountName,stockItemName,type,quantity,unitPrice,adjustedUnitPrice,note);

@override
String toString() {
  return 'StockTrade(id: $id, yearMonth: $yearMonth, tradeDate: $tradeDate, accountId: $accountId, stockItemId: $stockItemId, accountName: $accountName, stockItemName: $stockItemName, type: $type, quantity: $quantity, unitPrice: $unitPrice, adjustedUnitPrice: $adjustedUnitPrice, note: $note)';
}


}

/// @nodoc
abstract mixin class $StockTradeCopyWith<$Res>  {
  factory $StockTradeCopyWith(StockTrade value, $Res Function(StockTrade) _then) = _$StockTradeCopyWithImpl;
@useResult
$Res call({
 String? id,@JsonKey(name: 'year_month') String yearMonth,@JsonKey(name: 'trade_date') String tradeDate,@JsonKey(name: 'account_id') String accountId,@JsonKey(name: 'stock_item_id') String stockItemId,@JsonKey(name: 'account_name') String? accountName,@JsonKey(name: 'stock_item_name') String? stockItemName, StockTradeType type, double quantity,@JsonKey(name: 'unit_price') double unitPrice,@JsonKey(name: 'adjusted_unit_price') double? adjustedUnitPrice, String? note
});




}
/// @nodoc
class _$StockTradeCopyWithImpl<$Res>
    implements $StockTradeCopyWith<$Res> {
  _$StockTradeCopyWithImpl(this._self, this._then);

  final StockTrade _self;
  final $Res Function(StockTrade) _then;

/// Create a copy of StockTrade
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? yearMonth = null,Object? tradeDate = null,Object? accountId = null,Object? stockItemId = null,Object? accountName = freezed,Object? stockItemName = freezed,Object? type = null,Object? quantity = null,Object? unitPrice = null,Object? adjustedUnitPrice = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,yearMonth: null == yearMonth ? _self.yearMonth : yearMonth // ignore: cast_nullable_to_non_nullable
as String,tradeDate: null == tradeDate ? _self.tradeDate : tradeDate // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as String,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,stockItemName: freezed == stockItemName ? _self.stockItemName : stockItemName // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as StockTradeType,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,adjustedUnitPrice: freezed == adjustedUnitPrice ? _self.adjustedUnitPrice : adjustedUnitPrice // ignore: cast_nullable_to_non_nullable
as double?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StockTrade].
extension StockTradePatterns on StockTrade {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockTrade value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockTrade() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockTrade value)  $default,){
final _that = this;
switch (_that) {
case _StockTrade():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockTrade value)?  $default,){
final _that = this;
switch (_that) {
case _StockTrade() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'year_month')  String yearMonth, @JsonKey(name: 'trade_date')  String tradeDate, @JsonKey(name: 'account_id')  String accountId, @JsonKey(name: 'stock_item_id')  String stockItemId, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'stock_item_name')  String? stockItemName,  StockTradeType type,  double quantity, @JsonKey(name: 'unit_price')  double unitPrice, @JsonKey(name: 'adjusted_unit_price')  double? adjustedUnitPrice,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockTrade() when $default != null:
return $default(_that.id,_that.yearMonth,_that.tradeDate,_that.accountId,_that.stockItemId,_that.accountName,_that.stockItemName,_that.type,_that.quantity,_that.unitPrice,_that.adjustedUnitPrice,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'year_month')  String yearMonth, @JsonKey(name: 'trade_date')  String tradeDate, @JsonKey(name: 'account_id')  String accountId, @JsonKey(name: 'stock_item_id')  String stockItemId, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'stock_item_name')  String? stockItemName,  StockTradeType type,  double quantity, @JsonKey(name: 'unit_price')  double unitPrice, @JsonKey(name: 'adjusted_unit_price')  double? adjustedUnitPrice,  String? note)  $default,) {final _that = this;
switch (_that) {
case _StockTrade():
return $default(_that.id,_that.yearMonth,_that.tradeDate,_that.accountId,_that.stockItemId,_that.accountName,_that.stockItemName,_that.type,_that.quantity,_that.unitPrice,_that.adjustedUnitPrice,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id, @JsonKey(name: 'year_month')  String yearMonth, @JsonKey(name: 'trade_date')  String tradeDate, @JsonKey(name: 'account_id')  String accountId, @JsonKey(name: 'stock_item_id')  String stockItemId, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'stock_item_name')  String? stockItemName,  StockTradeType type,  double quantity, @JsonKey(name: 'unit_price')  double unitPrice, @JsonKey(name: 'adjusted_unit_price')  double? adjustedUnitPrice,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _StockTrade() when $default != null:
return $default(_that.id,_that.yearMonth,_that.tradeDate,_that.accountId,_that.stockItemId,_that.accountName,_that.stockItemName,_that.type,_that.quantity,_that.unitPrice,_that.adjustedUnitPrice,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StockTrade extends StockTrade {
  const _StockTrade({this.id, @JsonKey(name: 'year_month') required this.yearMonth, @JsonKey(name: 'trade_date') required this.tradeDate, @JsonKey(name: 'account_id') required this.accountId, @JsonKey(name: 'stock_item_id') required this.stockItemId, @JsonKey(name: 'account_name') this.accountName, @JsonKey(name: 'stock_item_name') this.stockItemName, required this.type, this.quantity = 0.0, @JsonKey(name: 'unit_price') this.unitPrice = 0.0, @JsonKey(name: 'adjusted_unit_price') this.adjustedUnitPrice, this.note}): super._();
  factory _StockTrade.fromJson(Map<String, dynamic> json) => _$StockTradeFromJson(json);

@override final  String? id;
@override@JsonKey(name: 'year_month') final  String yearMonth;
// 예: '2026-12' (월별 집계/필터용)
@override@JsonKey(name: 'trade_date') final  String tradeDate;
// 거래일 (예: '2026-12-15')
@override@JsonKey(name: 'account_id') final  String accountId;
@override@JsonKey(name: 'stock_item_id') final  String stockItemId;
@override@JsonKey(name: 'account_name') final  String? accountName;
@override@JsonKey(name: 'stock_item_name') final  String? stockItemName;
@override final  StockTradeType type;
// buy(매수) / sell(매도)
@override@JsonKey() final  double quantity;
// 체결 수량 (소수점 지원)
@override@JsonKey(name: 'unit_price') final  double unitPrice;
// 체결 단가
// 병합·감자·분할 등 이벤트 시 보정 단가/메모 관리용
@override@JsonKey(name: 'adjusted_unit_price') final  double? adjustedUnitPrice;
@override final  String? note;

/// Create a copy of StockTrade
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockTradeCopyWith<_StockTrade> get copyWith => __$StockTradeCopyWithImpl<_StockTrade>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StockTradeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockTrade&&(identical(other.id, id) || other.id == id)&&(identical(other.yearMonth, yearMonth) || other.yearMonth == yearMonth)&&(identical(other.tradeDate, tradeDate) || other.tradeDate == tradeDate)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.stockItemName, stockItemName) || other.stockItemName == stockItemName)&&(identical(other.type, type) || other.type == type)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.adjustedUnitPrice, adjustedUnitPrice) || other.adjustedUnitPrice == adjustedUnitPrice)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,yearMonth,tradeDate,accountId,stockItemId,accountName,stockItemName,type,quantity,unitPrice,adjustedUnitPrice,note);

@override
String toString() {
  return 'StockTrade(id: $id, yearMonth: $yearMonth, tradeDate: $tradeDate, accountId: $accountId, stockItemId: $stockItemId, accountName: $accountName, stockItemName: $stockItemName, type: $type, quantity: $quantity, unitPrice: $unitPrice, adjustedUnitPrice: $adjustedUnitPrice, note: $note)';
}


}

/// @nodoc
abstract mixin class _$StockTradeCopyWith<$Res> implements $StockTradeCopyWith<$Res> {
  factory _$StockTradeCopyWith(_StockTrade value, $Res Function(_StockTrade) _then) = __$StockTradeCopyWithImpl;
@override @useResult
$Res call({
 String? id,@JsonKey(name: 'year_month') String yearMonth,@JsonKey(name: 'trade_date') String tradeDate,@JsonKey(name: 'account_id') String accountId,@JsonKey(name: 'stock_item_id') String stockItemId,@JsonKey(name: 'account_name') String? accountName,@JsonKey(name: 'stock_item_name') String? stockItemName, StockTradeType type, double quantity,@JsonKey(name: 'unit_price') double unitPrice,@JsonKey(name: 'adjusted_unit_price') double? adjustedUnitPrice, String? note
});




}
/// @nodoc
class __$StockTradeCopyWithImpl<$Res>
    implements _$StockTradeCopyWith<$Res> {
  __$StockTradeCopyWithImpl(this._self, this._then);

  final _StockTrade _self;
  final $Res Function(_StockTrade) _then;

/// Create a copy of StockTrade
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? yearMonth = null,Object? tradeDate = null,Object? accountId = null,Object? stockItemId = null,Object? accountName = freezed,Object? stockItemName = freezed,Object? type = null,Object? quantity = null,Object? unitPrice = null,Object? adjustedUnitPrice = freezed,Object? note = freezed,}) {
  return _then(_StockTrade(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,yearMonth: null == yearMonth ? _self.yearMonth : yearMonth // ignore: cast_nullable_to_non_nullable
as String,tradeDate: null == tradeDate ? _self.tradeDate : tradeDate // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as String,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,stockItemName: freezed == stockItemName ? _self.stockItemName : stockItemName // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as StockTradeType,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,adjustedUnitPrice: freezed == adjustedUnitPrice ? _self.adjustedUnitPrice : adjustedUnitPrice // ignore: cast_nullable_to_non_nullable
as double?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
