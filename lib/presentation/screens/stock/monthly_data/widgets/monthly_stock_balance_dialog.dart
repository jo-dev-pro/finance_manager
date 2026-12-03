import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/utils/number_formatter.dart';
import '../../../../../core/utils/responsive_extension.dart';
import '../../../../../core/utils/toss_direct_api_service.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../models/account/account.dart';
import '../../../../../models/monthly_data/monthly_stock_account_balance.dart';
import '../../../../../models/monthly_data/monthly_stock_balance.dart';
import '../../../../../models/stock/stock_item.dart';
import '../../../../../providers/account/account_name_provider.dart';
import '../../../../../providers/account/account_provider.dart';
import '../../../../../providers/monthly_data/monthly_stock_account_balance_provider.dart';
import '../../../../../providers/monthly_data/monthly_stock_balance_provider.dart';
import '../../../../../providers/stock/stock_holding_item_provider.dart';
import '../../../../../providers/stock/stock_item_provider.dart';

class _GroupedStockItem {
  final String accountId;
  final String stockItemId;
  double principal;
  double totalPayout;
  double totalWithdrawal;
  String? purchaseDate;

  _GroupedStockItem({
    required this.accountId,
    required this.stockItemId,
    required this.principal,
    required this.totalPayout,
    required this.totalWithdrawal,
    this.purchaseDate,
  });
}

class _DecimalThousandsInputFormatter extends TextInputFormatter {
  final bool allowDecimal;
  final int? maxDecimalDigits;
  final bool useComma;

  _DecimalThousandsInputFormatter({
    required this.allowDecimal,
    this.maxDecimalDigits,
    this.useComma = true,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll(',', '');
    if (raw.isEmpty) return const TextEditingValue(text: '');

    if (!allowDecimal) {
      final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
      if (digitsOnly.isEmpty) return const TextEditingValue(text: '');
      final formatted =
          useComma
              ? NumberFormat('#,###').format(int.parse(digitsOnly))
              : digitsOnly;
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    final buffer = StringBuffer();
    bool hasDot = false;
    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (ch == '.') {
        if (!hasDot) {
          hasDot = true;
          buffer.write('.');
        }
      } else if (RegExp(r'[0-9]').hasMatch(ch)) {
        buffer.write(ch);
      }
    }

    String sanitized = buffer.toString();
    if (sanitized.startsWith('.')) {
      sanitized = '0$sanitized';
    }

    final parts = sanitized.split('.');
    final intPartRaw = parts[0];
    String fracPart = parts.length > 1 ? parts[1] : '';

    if (maxDecimalDigits != null && fracPart.length > maxDecimalDigits!) {
      fracPart = fracPart.substring(0, maxDecimalDigits!);
    }

    final intVal = int.tryParse(intPartRaw) ?? 0;
    final formattedInt =
        useComma ? NumberFormat('#,###').format(intVal) : intVal.toString();

    final formatted = hasDot ? '$formattedInt.$fracPart' : formattedInt;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class MonthlyStockBalanceDialog extends ConsumerStatefulWidget {
  final String yearMonth;
  final MonthlyStockBalance? editItem;

  const MonthlyStockBalanceDialog({
    super.key,
    required this.yearMonth,
    this.editItem,
  });

  @override
  ConsumerState<MonthlyStockBalanceDialog> createState() =>
      _MonthlyStockBalanceDialogState();
}

class _MonthlyStockBalanceDialogState
    extends ConsumerState<MonthlyStockBalanceDialog> {
  late String _selectedYearMonth;
  String? _selectedAccountId;
  String? _initializedContextKey;

  final Map<String, TextEditingController> _quantityControllers = {};
  final Map<String, TextEditingController> _priceControllers = {};
  final Map<String, TextEditingController> _monthlyPrincipalControllers = {};
  final Map<String, TextEditingController> _monthlyPayoutControllers = {};
  final Map<String, TextEditingController> _monthlyWithdrawalControllers = {};
  final Map<String, TextEditingController> _adjustmentFactorControllers = {};
  final Map<String, bool> _terminateCheckedMap = {};

  final TextEditingController _accountCashBalanceController =
      TextEditingController();
  final TextEditingController _accountMonthlyDepositController =
      TextEditingController();
  final TextEditingController _accountMonthlyWithdrawalController =
      TextEditingController();
  final TextEditingController _exchangeRateController = TextEditingController();

  final Map<String, bool> _isLoadingPriceMap = {};
  bool _isAllLoading = false;
  bool _isExchangeRateLoading = false;

  final _formKey = GlobalKey<FormState>();

  bool get _isEditing => widget.editItem != null;

  @override
  void initState() {
    super.initState();
    _selectedYearMonth = widget.editItem?.yearMonth ?? widget.yearMonth;
    _selectedAccountId = widget.editItem?.accountId;
  }

  @override
  void dispose() {
    _disposeProductControllers();
    _accountCashBalanceController.dispose();
    _accountMonthlyDepositController.dispose();
    _accountMonthlyWithdrawalController.dispose();
    _exchangeRateController.dispose();
    super.dispose();
  }

  void _disposeProductControllers() {
    for (var c in _quantityControllers.values) {
      c.dispose();
    }
    for (var c in _priceControllers.values) {
      c.dispose();
    }
    for (var c in _monthlyPrincipalControllers.values) {
      c.dispose();
    }
    for (var c in _monthlyPayoutControllers.values) {
      c.dispose();
    }
    for (var c in _monthlyWithdrawalControllers.values) {
      c.dispose();
    }
    for (var c in _adjustmentFactorControllers.values) {
      c.dispose();
    }
    _quantityControllers.clear();
    _priceControllers.clear();
    _monthlyPrincipalControllers.clear();
    _monthlyPayoutControllers.clear();
    _monthlyWithdrawalControllers.clear();
    _adjustmentFactorControllers.clear();
    _terminateCheckedMap.clear();
  }

  String _getPreviousYearMonth(String ym) {
    try {
      final parts = ym.split('-');
      int year = int.parse(parts[0]);
      int month = int.parse(parts[1]);
      DateTime lastMonthDate = DateTime(year, month - 1, 1);
      return DateFormat('yyyy-MM').format(lastMonthDate);
    } catch (_) {
      return ym;
    }
  }

  bool _isUpbitAccount(Account? acc, String? accountName) {
    if (acc == null) return false;
    final inst = acc.financialInstitution.toLowerCase();
    final name = (accountName ?? '').toLowerCase();
    return inst.contains('업비트') ||
        inst.contains('upbit') ||
        name.contains('업비트') ||
        name.contains('upbit');
  }

  String _formatNumberOrZero(double value, {int? decimalDigits = 0}) {
    if (value == 0) return '0';
    if (value % 1 != 0) {
      if (decimalDigits == null) {
        final rawStr = value.toString();
        final parts = rawStr.split('.');
        final intPart = int.tryParse(parts[0]) ?? 0;
        final formattedInt = NumberFormat('#,###').format(intPart);
        return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt;
      }
      if (decimalDigits > 0) {
        final formatter = NumberFormat('#,##0.${'#' * decimalDigits}');
        return formatter.format(value);
      }
    }
    return value.round().toCommaString();
  }

  String _formatFactor(double factor) {
    if (factor <= 0) return '1';
    if (factor % 1 == 0) return factor.toInt().toString();
    final str = factor.toString();
    return str.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  double _parseFormattedNumber(String? text) {
    if (text == null) return 0.0;
    final cleaned = text.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0.0;
    return double.tryParse(cleaned) ?? 0.0;
  }

  double _parseAdjustmentFactor(String? text) {
    final parsed = _parseFormattedNumber(text);
    return parsed > 0 ? parsed : 1.0;
  }

  double _applyFuturePriceAdjustments({
    required double rawPrice,
    required String stockItemId,
    required String targetYearMonth,
    required List<MonthlyStockBalance> allStockBalances,
  }) {
    final futureFactors = allStockBalances
        .where(
          (b) =>
              b.stockItemId == stockItemId &&
              b.yearMonth.compareTo(targetYearMonth) > 0 &&
              b.priceAdjustmentFactor > 0 &&
              b.priceAdjustmentFactor != 1.0,
        )
        .map((b) => b.priceAdjustmentFactor);

    double adjusted = rawPrice;
    for (final factor in futureFactors) {
      adjusted *= factor;
    }
    return adjusted;
  }

  void _syncControllersForAccount({
    required String contextKey,
    required bool isForeign,
    required bool isUpbit,
    required MonthlyStockAccountBalance? currentAccData,
    required MonthlyStockAccountBalance? prevAccData,
    required List<_GroupedStockItem> groupedItems,
    required Map<String, MonthlyStockBalance> currentBalanceMap,
    required Map<String, MonthlyStockBalance> prevBalanceMap,
  }) {
    if (_initializedContextKey == contextKey) return;
    _initializedContextKey = contextKey;

    _disposeProductControllers();

    final allowDecimalForAccount = isForeign || isUpbit;
    final int? qtyDecimalDigits = allowDecimalForAccount ? null : 0;
    final int? amountDecimalDigits = isForeign ? null : 0;

    final initialCash =
        currentAccData?.cashBalance ?? prevAccData?.cashBalance ?? 0.0;
    final initialRate =
        currentAccData?.exchangeRate ?? prevAccData?.exchangeRate ?? 1.0;
    final initialMonthlyDeposit =
        _isEditing
            ? 0.0
            : (currentAccData?.monthlyPrincipal ??
                prevAccData?.monthlyPrincipal ??
                0.0);
    final initialMonthlyWithdrawal =
        _isEditing
            ? 0.0
            : (currentAccData?.monthlyWithdrawal ??
                prevAccData?.monthlyWithdrawal ??
                0.0);

    _accountCashBalanceController.text = _formatNumberOrZero(
      initialCash,
      decimalDigits: amountDecimalDigits,
    );
    _accountMonthlyDepositController.text = _formatNumberOrZero(
      initialMonthlyDeposit,
      decimalDigits: amountDecimalDigits,
    );
    _exchangeRateController.text =
        initialRate > 1.0 ? initialRate.toStringAsFixed(2) : '0';
    _accountMonthlyWithdrawalController.text = _formatNumberOrZero(
      initialMonthlyWithdrawal,
      decimalDigits: amountDecimalDigits,
    );

    for (final groupItem in groupedItems) {
      final stockId = groupItem.stockItemId;
      final key = '${_selectedAccountId}_$stockId';
      final currentData = currentBalanceMap[key];
      final prevData = prevBalanceMap[key];
      final isTargetEdit = _isEditing && widget.editItem!.stockItemId == stockId;

      final currentQty =
          isTargetEdit
              ? widget.editItem!.quantity
              : (currentData?.quantity ?? prevData?.quantity ?? 0.0);
      final currentPriceVal =
          isTargetEdit
              ? widget.editItem!.currentPrice
              : (currentData?.currentPrice ?? prevData?.currentPrice ?? 0.0);
      final monthlyPrinVal =
          isTargetEdit
              ? widget.editItem!.monthlyPrincipal
              : (currentData?.monthlyPrincipal ?? 0.0);
      final monthlyPayoutVal =
          isTargetEdit
              ? widget.editItem!.monthlyPayout
              : (currentData?.monthlyPayout ?? 0.0);
      final monthlyWithVal =
          isTargetEdit
              ? widget.editItem!.monthlyWithdrawal
              : (currentData?.monthlyWithdrawal ?? 0.0);
      final factorVal =
          isTargetEdit
              ? widget.editItem!.priceAdjustmentFactor
              : (currentData?.priceAdjustmentFactor ?? 1.0);

      _quantityControllers[key] = TextEditingController(
        text: _formatNumberOrZero(currentQty, decimalDigits: qtyDecimalDigits),
      );
      _priceControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          currentPriceVal,
          decimalDigits: amountDecimalDigits,
        ),
      );
      _monthlyPrincipalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyPrinVal,
          decimalDigits: amountDecimalDigits,
        ),
      );
      _monthlyPayoutControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyPayoutVal,
          decimalDigits: amountDecimalDigits,
        ),
      );
      _monthlyWithdrawalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyWithVal,
          decimalDigits: amountDecimalDigits,
        ),
      );
      _adjustmentFactorControllers[key] = TextEditingController(
        text: _formatFactor(factorVal),
      );
      _terminateCheckedMap[key] = false;
    }
  }

  Widget _buildRightAlignedNumberField({
    required TextEditingController controller,
    required String labelText,
    String hintText = '0',
    String? suffixText,
    Widget? suffixIcon,
    bool allowDecimal = false,
    int? maxDecimalDigits,
    bool useCommaFormatter = true,
    Color? fillColor,
    ValueChanged<String>? onChanged,
  }) {
    final formatters = <TextInputFormatter>[
      _DecimalThousandsInputFormatter(
        allowDecimal: allowDecimal,
        maxDecimalDigits: maxDecimalDigits,
        useComma: useCommaFormatter,
      ),
    ];

    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      keyboardType:
          allowDecimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.number,
      inputFormatters: formatters,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixText: suffixText,
        suffixIcon: suffixIcon,
        border: const OutlineInputBorder(),
        isDense: true,
        filled: fillColor != null,
        fillColor: fillColor,
      ),
      onChanged: onChanged,
    );
  }

  Future<void> _fetchExchangeRate() async {
    setState(() => _isExchangeRateLoading = true);
    try {
      final rate = await TossDirectApiService.getMonthlyExchangeRate(
        _selectedYearMonth,
      );
      if (rate != null && mounted) {
        setState(() {
          _exchangeRateController.text = rate.toStringAsFixed(2);
        });
        AppSnackBar.showInfo(context, '월말 환율 조회가 완료되었습니다!');
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '환율 조회 실패: $e');
    } finally {
      if (mounted) setState(() => _isExchangeRateLoading = false);
    }
  }

  Future<void> _fetchPriceForStock(
    String key,
    String stockItemId,
    List<StockItem> stockItems, {
    required bool isForeign,
    required List<MonthlyStockBalance> allStockBalances,
  }) async {
    final selectedStock = stockItems.firstWhere(
      (s) => s.id == stockItemId,
      orElse: () => throw Exception('종목을 찾을 수 없습니다.'),
    );

    final symbol = selectedStock.stockCode.trim();
    setState(() => _isLoadingPriceMap[key] = true);

    try {
      final rawPrice = await TossDirectApiService.getMonthlyClosePrice(
        symbol,
        _selectedYearMonth,
      );
      if (rawPrice != null && _priceControllers.containsKey(key)) {
        final adjustedPrice = _applyFuturePriceAdjustments(
          rawPrice: rawPrice,
          stockItemId: stockItemId,
          targetYearMonth: _selectedYearMonth,
          allStockBalances: allStockBalances,
        );
        setState(() {
          _priceControllers[key]!.text = _formatNumberOrZero(
            adjustedPrice,
            decimalDigits: isForeign ? null : 0,
          );
        });
        if (mounted) {
          AppSnackBar.showInfo(
            context,
            '${selectedStock.itemName} 시세 조회가 완료되었습니다.',
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '시세 조회 실패: $e');
    } finally {
      if (mounted) setState(() => _isLoadingPriceMap[key] = false);
    }
  }

  Future<void> _fetchAllPrices(
    List<_GroupedStockItem> groupedItems,
    List<StockItem> stockItems, {
    required bool isForeign,
    required List<MonthlyStockBalance> allStockBalances,
  }) async {
    if (groupedItems.isEmpty) return;

    setState(() => _isAllLoading = true);

    try {
      await Future.wait([
        _fetchExchangeRate(),
        ...groupedItems.map((group) async {
          final key = '${group.accountId}_${group.stockItemId}';
          final stockId = group.stockItemId;

          try {
            final selectedStock = stockItems.firstWhere(
              (s) => s.id == stockId,
              orElse: () => throw Exception('종목을 찾을 수 없습니다.'),
            );

            final symbol = selectedStock.stockCode.trim();
            final rawPrice = await TossDirectApiService.getMonthlyClosePrice(
              symbol,
              _selectedYearMonth,
            );

            if (rawPrice != null && _priceControllers.containsKey(key)) {
              final adjustedPrice = _applyFuturePriceAdjustments(
                rawPrice: rawPrice,
                stockItemId: stockId,
                targetYearMonth: _selectedYearMonth,
                allStockBalances: allStockBalances,
              );
              setState(() {
                _priceControllers[key]!.text = _formatNumberOrZero(
                  adjustedPrice,
                  decimalDigits: isForeign ? null : 0,
                );
              });
            }
          } catch (_) {}
        }),
      ]);

      if (mounted) {
        setState(() => _isAllLoading = false);
        AppSnackBar.showInfo(context, '시세 및 환율 조회가 완료되었습니다!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAllLoading = false);
        AppSnackBar.showError(context, '시세 일괄 조회 실패: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final holdingItemsAsync = ref.watch(stockHoldingItemProvider);
    final stockItemsAsync = ref.watch(stockItemProvider);

    final existingCurrentBalancesAsync = ref.watch(
      monthlyStockBalanceProvider(_selectedYearMonth),
    );
    final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth);
    final existingPrevBalancesAsync = ref.watch(
      monthlyStockBalanceProvider(prevYearMonth),
    );

    final currentAccountBalancesAsync = ref.watch(
      monthlyStockAccountBalanceProvider(_selectedYearMonth),
    );
    final prevAccountBalancesAsync = ref.watch(
      monthlyStockAccountBalanceProvider(prevYearMonth),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 20, 20, context.bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? '월말내용 수정' : '월말내용 등록',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              TextFormField(
                initialValue: _selectedYearMonth,
                readOnly: _isEditing,
                decoration: const InputDecoration(
                  labelText: '기준월',
                  hintText: 'YYYY-MM',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                onChanged: (val) {
                  if (_isEditing) return;
                  setState(() {
                    _selectedYearMonth = val.trim();
                    _initializedContextKey = null;
                  });
                },
                validator:
                    (val) =>
                        val == null || val.trim().isEmpty
                            ? '기준월을 입력해주세요.'
                            : null,
              ),
              const SizedBox(height: 16),

              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) => Text('계좌 로딩 실패: $err'),
                data: (accounts) {
                  final accountNames = accountNamesAsync.value ?? [];
                  final accountNameMap = {
                    for (var an in accountNames) an.id: an,
                  };

                  final stockAccounts =
                      _isEditing
                          ? accounts
                              .where((a) => a.id == widget.editItem!.accountId)
                              .toList()
                          : accounts
                              .where(
                                (a) =>
                                    a.accountType.trim() == '증권' &&
                                    a.status == '활동',
                              )
                              .toList();

                  if (stockAccounts.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        '등록된 주식 계좌가 없습니다. 계좌 관리에서 주식 계좌를 먼저 추가해 주세요.',
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (_selectedAccountId == null ||
                      !stockAccounts.any((a) => a.id == _selectedAccountId)) {
                    _selectedAccountId = stockAccounts.first.id;
                  }

                  final selectedAccount = stockAccounts.firstWhereOrNull(
                    (a) => a.id == _selectedAccountId,
                  );
                  final selectedAccountName =
                      selectedAccount != null
                          ? accountNameMap[selectedAccount.accountNameId]
                              ?.accountName
                          : null;

                  final isForeign = selectedAccount?.isForeignCurrency ?? false;
                  final isUpbit = _isUpbitAccount(
                    selectedAccount,
                    selectedAccountName,
                  );

                  final allowQtyDecimal = isForeign || isUpbit;
                  final allowAmountDecimal = isForeign;

                  final currencySuffix = isForeign ? '\$' : '원';
                  String formatSummaryAmount(double value) =>
                      isForeign ? value.toUSD() : value.toWon();

                  final currentAccBalances =
                      currentAccountBalancesAsync.value ?? [];
                  final prevAccBalances = prevAccountBalancesAsync.value ?? [];

                  final currentAccData = currentAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );
                  final prevAccData = prevAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );

                  return holdingItemsAsync.when(
                    loading:
                        () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                    error: (err, _) => Text('보유 종목 로딩 실패: $err'),
                    data: (holdingItems) {
                      final stockItems = stockItemsAsync.value ?? [];
                      final stockMap = {
                        for (var s in stockItems)
                          s.id!: '${s.itemName} (${s.stockCode})',
                      };

                      final Map<String, _GroupedStockItem> groupedMap = {};
                      final currentBalances =
                          existingCurrentBalancesAsync.value ?? [];
                      final prevBalances =
                          existingPrevBalancesAsync.value ?? [];

                      final allStockBalances = <MonthlyStockBalance>[
                        ...currentBalances,
                        ...prevBalances,
                      ];

                      final prevBalanceMap = {
                        for (var b in prevBalances)
                          '${b.accountId}_${b.stockItemId}': b,
                      };

                      final matchedHoldings =
                          holdingItems.where((hi) {
                            final matchesAccount =
                                hi.accountId == _selectedAccountId &&
                                hi.isActive;
                            if (_isEditing) {
                              return matchesAccount &&
                                  hi.stockItemId ==
                                      widget.editItem!.stockItemId;
                            }
                            return matchesAccount;
                          }).toList();

                      for (var hi in matchedHoldings) {
                        final stockId = hi.stockItemId;
                        final prevData =
                            prevBalanceMap['${hi.accountId}_$stockId'];
                        groupedMap[stockId] = _GroupedStockItem(
                          accountId: hi.accountId,
                          stockItemId: stockId,
                          principal: prevData?.principal ?? 0.0,
                          totalPayout: prevData?.totalPayout ?? 0.0,
                          totalWithdrawal: prevData?.totalWithdrawal ?? 0.0,
                          purchaseDate: hi.initialPurchaseDate,
                        );
                      }

                      final groupedItems = groupedMap.values.toList();
                      final currentBalanceMap = {
                        for (var b in currentBalances)
                          '${b.accountId}_${b.stockItemId}': b,
                      };

                      final contextKey =
                          '$_selectedYearMonth|$_selectedAccountId|$isForeign|$isUpbit|${groupedItems.length}|${currentBalances.length}|${prevBalances.length}|${currentAccBalances.length}|${prevAccBalances.length}';

                      _syncControllersForAccount(
                        contextKey: contextKey,
                        isForeign: isForeign,
                        isUpbit: isUpbit,
                        currentAccData: currentAccData,
                        prevAccData: prevAccData,
                        groupedItems: groupedItems,
                        currentBalanceMap: currentBalanceMap,
                        prevBalanceMap: prevBalanceMap,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedAccountId,
                            decoration: const InputDecoration(
                              labelText: '계좌 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            items:
                                stockAccounts.map((acc) {
                                  final institution = acc.financialInstitution;
                                  final nameObj =
                                      accountNameMap[acc.accountNameId];
                                  final nameDisplay =
                                      nameObj?.accountName ?? '계좌';
                                  return DropdownMenuItem(
                                    value: acc.id,
                                    child: Text('$institution - $nameDisplay'),
                                  );
                                }).toList(),
                            onChanged:
                                _isEditing
                                    ? null
                                    : (val) {
                                      setState(() {
                                        _selectedAccountId = val;
                                        _initializedContextKey = null;
                                      });
                                    },
                          ),
                          const SizedBox(height: 16),

                          Card(
                            color: Colors.indigo.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.account_balance_wallet,
                                        size: 18,
                                        color: Colors.indigo.shade800,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '계좌 공통 현금, 환율 및 자금 관리',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.indigo.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountCashBalanceController,
                                          labelText: '계좌 현금성 잔액(예수금)',
                                          suffixText: currencySuffix,
                                          allowDecimal: allowAmountDecimal,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller: _exchangeRateController,
                                          labelText: '월말 환율',
                                          hintText: '1350.0',
                                          allowDecimal: true,
                                          useCommaFormatter: false,
                                          fillColor: Colors.white,
                                          suffixIcon: IconButton(
                                            icon:
                                                _isExchangeRateLoading
                                                    ? const SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                    : const Icon(
                                                      Icons.cloud_download,
                                                      size: 18,
                                                    ),
                                            onPressed:
                                                _isExchangeRateLoading
                                                    ? null
                                                    : _fetchExchangeRate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountMonthlyDepositController,
                                          labelText: '당월 입금',
                                          suffixText: currencySuffix,
                                          allowDecimal: allowAmountDecimal,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountMonthlyWithdrawalController,
                                          labelText: '당월 인출',
                                          suffixText: currencySuffix,
                                          allowDecimal: allowAmountDecimal,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (groupedItems.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Text('해당 계좌에 등록된 보유 종목이 없습니다.'),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!_isEditing) ...[
                                  ElevatedButton.icon(
                                    onPressed:
                                        _isAllLoading
                                            ? null
                                            : () => _fetchAllPrices(
                                              groupedItems,
                                              stockItems,
                                              isForeign: isForeign,
                                              allStockBalances: allStockBalances,
                                            ),
                                    icon:
                                        _isAllLoading
                                            ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                            : const Icon(
                                              Icons.flash_on,
                                              size: 16,
                                            ),
                                    label: Text(
                                      _isAllLoading
                                          ? '전체 조회 중...'
                                          : '전체 종목 시세 및 환율 일괄 조회',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo.shade600,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: groupedItems.length,
                                  separatorBuilder:
                                      (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final groupItem = groupedItems[index];
                                    final stockId = groupItem.stockItemId;
                                    final stockName =
                                        stockMap[stockId] ?? '알 수 없는 종목';

                                    final key = '${_selectedAccountId}_$stockId';
                                    final prevData = prevBalanceMap[key];
                                    final isTargetEdit =
                                        _isEditing &&
                                        widget.editItem!.stockItemId == stockId;
                                    final isLoading =
                                        _isLoadingPriceMap[key] ?? false;

                                    final qty = _parseFormattedNumber(
                                      _quantityControllers[key]?.text,
                                    );
                                    final price = _parseFormattedNumber(
                                      _priceControllers[key]?.text,
                                    );
                                    final calcBalance = qty * price;
                                    final monthlyWithVal = _parseFormattedNumber(
                                      _monthlyWithdrawalControllers[key]?.text,
                                    );

                                    final hadPreviousPosition =
                                        (prevData?.quantity ?? 0.0) > 0 ||
                                        (prevData?.balance ?? 0.0) > 0 ||
                                        (isTargetEdit &&
                                            ((widget.editItem!.quantity > 0) ||
                                                (widget.editItem!.balance >
                                                    0)));
                                    final isZeroWithoutSale =
                                        hadPreviousPosition &&
                                        calcBalance == 0 &&
                                        monthlyWithVal == 0;

                                    return Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    stockName,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed:
                                                      isLoading
                                                          ? null
                                                          : () =>
                                                              _fetchPriceForStock(
                                                                key,
                                                                stockId,
                                                                stockItems,
                                                                isForeign:
                                                                    isForeign,
                                                                allStockBalances:
                                                                    allStockBalances,
                                                              ),
                                                  icon:
                                                      isLoading
                                                          ? const SizedBox(
                                                            width: 12,
                                                            height: 12,
                                                            child:
                                                                CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2,
                                                                ),
                                                          )
                                                          : const Icon(
                                                            Icons
                                                                .cloud_download,
                                                            size: 14,
                                                          ),
                                                  label: const Text(
                                                    '시세조회',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                  style: OutlinedButton.styleFrom(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 2,
                                                        ),
                                                    minimumSize: Size.zero,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),

                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        '누적투자금: ${formatSummaryAmount(groupItem.principal)}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        '누적배당금: ${formatSummaryAmount(groupItem.totalPayout)}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '누적매도액: ${formatSummaryAmount(groupItem.totalWithdrawal)}',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Divider(height: 16),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _quantityControllers[key]!,
                                                        labelText: '수량',
                                                        suffixText: '주',
                                                        allowDecimal:
                                                            allowQtyDecimal,
                                                        onChanged:
                                                            (_) =>
                                                                setState(() {}),
                                                      ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  flex: 2,
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _priceControllers[key]!,
                                                        labelText: '주당 현재가',
                                                        suffixText:
                                                            currencySuffix,
                                                        allowDecimal:
                                                            allowAmountDecimal,
                                                        onChanged:
                                                            (_) =>
                                                                setState(() {}),
                                                      ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _monthlyPrincipalControllers[key]!,
                                                        labelText: '당월투자금',
                                                        suffixText:
                                                            currencySuffix,
                                                        allowDecimal:
                                                            allowAmountDecimal,
                                                      ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _monthlyPayoutControllers[key]!,
                                                        labelText: '당월배당금',
                                                        suffixText:
                                                            currencySuffix,
                                                        allowDecimal:
                                                            allowAmountDecimal,
                                                      ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _monthlyWithdrawalControllers[key]!,
                                                        labelText: '당월매도액',
                                                        suffixText:
                                                            currencySuffix,
                                                        allowDecimal:
                                                            allowAmountDecimal,
                                                        onChanged:
                                                            (_) =>
                                                                setState(() {}),
                                                      ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                        controller:
                                                            _adjustmentFactorControllers[key]!,
                                                        labelText: '시세 보정배수',
                                                        hintText: '1',
                                                        suffixText: '배',
                                                        allowDecimal: true,
                                                        useCommaFormatter:
                                                            false,
                                                      ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                '산출 평가액: ${formatSummaryAmount(calcBalance)}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.indigo.shade700,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            if (isZeroWithoutSale) ...[
                                              const SizedBox(height: 6),
                                              CheckboxListTile(
                                                dense: true,
                                                contentPadding: EdgeInsets.zero,
                                                controlAffinity:
                                                    ListTileControlAffinity
                                                        .leading,
                                                title: const Text(
                                                  '해지 처리 (다음 달부터 입력 목록에서 제외)',
                                                  style: TextStyle(fontSize: 12),
                                                ),
                                                value:
                                                    _terminateCheckedMap[key] ??
                                                    false,
                                                onChanged: (checked) {
                                                  setState(() {
                                                    _terminateCheckedMap[key] =
                                                        checked ?? false;
                                                  });
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveBalances,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isEditing ? '수정하기' : '저장하기',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveBalances() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedAccountId == null) return;

    final stockNotifier = ref.read(
      monthlyStockBalanceProvider(_selectedYearMonth).notifier,
    );
    final accountBalanceNotifier = ref.read(
      monthlyStockAccountBalanceProvider(_selectedYearMonth).notifier,
    );
    final holdingItemNotifier = ref.read(stockHoldingItemProvider.notifier);

    try {
      final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth);
      final prevAccountBalances =
          ref.read(monthlyStockAccountBalanceProvider(prevYearMonth)).value ??
          [];

      final prevAccountBalance = prevAccountBalances.firstWhereOrNull(
        (b) => b.accountId == _selectedAccountId,
      );
      final prevPrincipal = prevAccountBalance?.principal ?? 0.0;
      final prevTotalWithdrawal = prevAccountBalance?.totalWithdrawal ?? 0.0;

      final accountCashBalance = _parseFormattedNumber(
        _accountCashBalanceController.text,
      );
      final rawRate = _parseFormattedNumber(_exchangeRateController.text);
      final exchangeRateVal = rawRate > 0 ? rawRate : 1.0;
      final currentMonthlyDeposit = _parseFormattedNumber(
        _accountMonthlyDepositController.text,
      );
      final currentMonthlyWithdrawal = _parseFormattedNumber(
        _accountMonthlyWithdrawalController.text,
      );

      final finalPrincipal =
          prevPrincipal + currentMonthlyDeposit - currentMonthlyWithdrawal;
      final finalTotalWithdrawal =
          prevTotalWithdrawal + currentMonthlyWithdrawal;

      final accountBalanceItem = MonthlyStockAccountBalance(
        yearMonth: _selectedYearMonth,
        accountId: _selectedAccountId!,
        cashBalance: accountCashBalance,
        exchangeRate: exchangeRateVal,
        principal: finalPrincipal,
        monthlyPrincipal: currentMonthlyDeposit,
        monthlyWithdrawal: currentMonthlyWithdrawal,
        totalWithdrawal: finalTotalWithdrawal,
      );
      await accountBalanceNotifier.saveBalance(accountBalanceItem);

      final holdingItems = ref.read(stockHoldingItemProvider).value ?? [];
      final Map<String, _GroupedStockItem> groupedMap = {};

      final prevBalances =
          ref.read(monthlyStockBalanceProvider(prevYearMonth)).value ?? [];
      final prevBalanceMap = {
        for (var b in prevBalances) '${b.accountId}_${b.stockItemId}': b,
      };

      final matchedHoldings =
          holdingItems.where((hi) {
            final matchesAccount =
                hi.accountId == _selectedAccountId && hi.isActive;
            if (_isEditing) {
              return matchesAccount &&
                  hi.stockItemId == widget.editItem!.stockItemId;
            }
            return matchesAccount;
          }).toList();

      for (var hi in matchedHoldings) {
        final stockId = hi.stockItemId;
        final prevData = prevBalanceMap['${hi.accountId}_$stockId'];
        groupedMap[stockId] = _GroupedStockItem(
          accountId: hi.accountId,
          stockItemId: stockId,
          principal: prevData?.principal ?? 0.0,
          totalPayout: prevData?.totalPayout ?? 0.0,
          totalWithdrawal: prevData?.totalWithdrawal ?? 0.0,
          purchaseDate: hi.initialPurchaseDate,
        );
      }

      final holdingByStockId = {
        for (var hi in matchedHoldings) hi.stockItemId: hi,
      };

      final List<MonthlyStockBalance> itemsToSave = [];

      for (var entry in groupedMap.entries) {
        final stockId = entry.key;
        final groupItem = entry.value;
        final key = '${_selectedAccountId}_$stockId';
        final prevData = prevBalanceMap[key];
        final isTargetEdit =
            _isEditing && widget.editItem!.stockItemId == stockId;

        final qtyCtrl = _quantityControllers[key];
        final priceCtrl = _priceControllers[key];
        final monthlyPrinCtrl = _monthlyPrincipalControllers[key];
        final monthlyPayoutCtrl = _monthlyPayoutControllers[key];
        final monthlyWithCtrl = _monthlyWithdrawalControllers[key];
        final factorCtrl = _adjustmentFactorControllers[key];

        if (qtyCtrl != null && priceCtrl != null) {
          final qtyVal = _parseFormattedNumber(qtyCtrl.text);
          final priceVal = _parseFormattedNumber(priceCtrl.text);
          final balanceVal = qtyVal * priceVal;

          final monthlyPrinVal = _parseFormattedNumber(monthlyPrinCtrl?.text);
          final monthlyPayoutVal = _parseFormattedNumber(monthlyPayoutCtrl?.text);
          final monthlyWithVal = _parseFormattedNumber(monthlyWithCtrl?.text);
          final factorVal = _parseAdjustmentFactor(factorCtrl?.text);

          final basePrincipal =
              isTargetEdit
                  ? (widget.editItem!.principal -
                      widget.editItem!.monthlyPrincipal)
                  : groupItem.principal;
          final baseTotalPayout =
              isTargetEdit
                  ? (widget.editItem!.totalPayout -
                      widget.editItem!.monthlyPayout)
                  : groupItem.totalPayout;
          final baseTotalWithdrawal =
              isTargetEdit
                  ? (widget.editItem!.totalWithdrawal -
                      widget.editItem!.monthlyWithdrawal)
                  : groupItem.totalWithdrawal;

          final finalStockPrincipal = basePrincipal + monthlyPrinVal;
          final finalTotalPayout = baseTotalPayout + monthlyPayoutVal;
          final finalTotalWithdrawal = baseTotalWithdrawal + monthlyWithVal;

          final hadPreviousPosition =
              (prevData?.quantity ?? 0.0) > 0 ||
              (prevData?.balance ?? 0.0) > 0 ||
              (isTargetEdit &&
                  ((widget.editItem!.quantity > 0) ||
                      (widget.editItem!.balance > 0)));
          final isTerminatedByFullSale =
              hadPreviousPosition && balanceVal == 0 && monthlyWithVal > 0;
          final isTerminatedByCheck =
              hadPreviousPosition &&
              balanceVal == 0 &&
              monthlyWithVal == 0 &&
              (_terminateCheckedMap[key] ?? false);

          if (qtyVal > 0 ||
              priceVal > 0 ||
              monthlyPrinVal > 0 ||
              monthlyPayoutVal > 0 ||
              monthlyWithVal > 0 ||
              finalStockPrincipal > 0 ||
              factorVal != 1.0 ||
              isTerminatedByCheck) {
            itemsToSave.add(
              MonthlyStockBalance(
                id: isTargetEdit ? widget.editItem!.id : null,
                yearMonth: _selectedYearMonth,
                accountId: _selectedAccountId!,
                stockItemId: stockId,
                quantity: qtyVal,
                currentPrice: priceVal,
                balance: balanceVal,
                priceAdjustmentFactor: factorVal,
                principal: finalStockPrincipal,
                monthlyPrincipal: monthlyPrinVal,
                totalPayout: finalTotalPayout,
                monthlyPayout: monthlyPayoutVal,
                totalWithdrawal: finalTotalWithdrawal,
                monthlyWithdrawal: monthlyWithVal,
                purchaseDate:
                    isTargetEdit
                        ? (widget.editItem!.purchaseDate ??
                            groupItem.purchaseDate)
                        : groupItem.purchaseDate,
              ),
            );
          }

          final matchedHolding = holdingByStockId[stockId];
          if (matchedHolding != null &&
              (isTerminatedByFullSale || isTerminatedByCheck)) {
            await holdingItemNotifier.updateStockHoldingItem(
              matchedHolding.copyWith(isActive: false),
            );
          }
        }
      }

      if (itemsToSave.isNotEmpty) {
        await stockNotifier.saveBatchBalances(itemsToSave);
      }

      if (!mounted) return;
      Navigator.pop(context);
      AppSnackBar.showInfo(
        context,
        _isEditing ? '주식 월말 내역이 수정되었습니다.' : '주식 월말 평가액이 성공적으로 저장되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }
}