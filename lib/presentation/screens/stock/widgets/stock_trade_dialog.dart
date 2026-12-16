import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/account/account.dart';
import '../../../../models/stock/stock_trade.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';
import '../../../../providers/stock/stock_trade_provider.dart';

class _DecimalThousandsInputFormatter extends TextInputFormatter {
  final bool allowDecimal;
  final int? maxDecimalDigits;
  final bool useComma;

  _DecimalThousandsInputFormatter({
    required this.allowDecimal,
    this.maxDecimalDigits,
    this.useComma = true,
  });

  String _formatIntegerPart(String intDigits) {
    if (intDigits.isEmpty) return '0';
    final normalized = intDigits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (!useComma) return normalized;
    final parsed = double.tryParse(normalized);
    if (parsed == null) return normalized;
    return NumberFormat('#,###').format(parsed);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll(',', '');
    if (raw.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    if (!allowDecimal) {
      final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
      if (digitsOnly.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }
      final formatted = _formatIntegerPart(digitsOnly);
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

    final formattedInt = _formatIntegerPart(intPartRaw);
    final formatted = hasDot ? '$formattedInt.$fracPart' : formattedInt;
    final cursorOffset = math.min(formatted.length, formatted.length);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

class StockTradeDialog extends ConsumerStatefulWidget {
  final String? initialYearMonth;
  final String? initialAccountId;
  final String? initialStockItemId;
  final StockTrade? editTrade;

  const StockTradeDialog({
    super.key,
    this.initialYearMonth,
    this.initialAccountId,
    this.initialStockItemId,
    this.editTrade,
  });

  @override
  ConsumerState<StockTradeDialog> createState() => _StockTradeDialogState();
}

class _StockTradeDialogState extends ConsumerState<StockTradeDialog> {
  final _formKey = GlobalKey<FormState>();

  late StockTradeType _tradeType;
  late String _tradeDate;
  String? _selectedAccountId;
  String? _selectedStockItemId;
  bool _initialized = false;

  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _adjustedPriceController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isSaving = false;

  bool get _isEditing => widget.editTrade != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editTrade;
    _tradeType = editing?.type ?? StockTradeType.buy;

    if (editing != null) {
      _tradeDate = editing.tradeDate;
      _selectedAccountId = editing.accountId;
      _selectedStockItemId = editing.stockItemId;
    } else {
      final now = DateTime.now();
      final defaultMonth = widget.initialYearMonth ?? DateFormat('yyyy-MM').format(now);
      final isCurrentMonth = DateFormat('yyyy-MM').format(now) == defaultMonth;
      _tradeDate = isCurrentMonth
          ? DateFormat('yyyy-MM-dd').format(now)
          : '$defaultMonth-01';
      _selectedAccountId = widget.initialAccountId;
      _selectedStockItemId = widget.initialStockItemId;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _adjustedPriceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _syncInitialControllers({required bool isForeign}) {
    if (_initialized) return;
    _initialized = true;

    final editing = widget.editTrade;
    if (editing == null) {
      _quantityController.text = '0';
      _unitPriceController.text = '0';
      _adjustedPriceController.text = '';
      _noteController.text = '';
      return;
    }

    final int? digits = isForeign ? null : 0;
    _quantityController.text = _formatNumberOrZero(editing.quantity, decimalDigits: null);
    _unitPriceController.text = _formatNumberOrZero(editing.unitPrice, decimalDigits: digits);
    _adjustedPriceController.text = editing.adjustedUnitPrice != null
        ? _formatNumberOrZero(editing.adjustedUnitPrice!, decimalDigits: digits)
        : '';
    _noteController.text = editing.note ?? '';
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
        final intPart = double.tryParse(parts[0]) ?? 0;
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

  double _parseFormattedNumber(String? text) {
    if (text == null) return 0.0;
    final cleaned = text.replaceAll(',', '').trim();
    if (cleaned.isEmpty || cleaned == '.') return 0.0;
    return double.tryParse(cleaned) ?? 0.0;
  }

  Future<void> _pickTradeDate() async {
    DateTime initial = DateTime.tryParse(_tradeDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _tradeDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildRightAlignedNumberField({
    required TextEditingController controller,
    required String labelText,
    String hintText = '0',
    String? suffixText,
    bool allowDecimal = true,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      keyboardType: allowDecimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: [
        _DecimalThousandsInputFormatter(
          allowDecimal: allowDecimal,
          useComma: true,
        ),
      ],
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixText: suffixText,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final stockItemsAsync = ref.watch(stockItemProvider);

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
                    _isEditing ? '매수·매도 내역 수정' : '매수·매도 단가 등록',
                    style: AppTextStyles.titleMedium(
                      context,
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

              // 매수 / 매도 구분
              SegmentedButton<StockTradeType>(
                segments: const [
                  ButtonSegment(
                    value: StockTradeType.buy,
                    label: Text('매수'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                  ButtonSegment(
                    value: StockTradeType.sell,
                    label: Text('매도'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                ],
                selected: {_tradeType},
                onSelectionChanged: (selected) {
                  setState(() {
                    _tradeType = selected.first;
                  });
                },
              ),
              const SizedBox(height: 14),

              // 거래일 선택
              TextFormField(
                readOnly: true,
                controller: TextEditingController(text: _tradeDate),
                decoration: InputDecoration(
                  labelText: '거래일',
                  hintText: 'YYYY-MM-DD',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.edit_calendar),
                    onPressed: _pickTradeDate,
                  ),
                  isDense: true,
                ),
                onTap: _pickTradeDate,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? '거래일을 선택해 주세요.' : null,
              ),
              const SizedBox(height: 14),

              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) => Text(
                  '계좌 로딩 실패: $err',
                  style: AppTextStyles.body(context, color: Colors.red.shade600),
                ),
                data: (accounts) {
                  final accountNames = accountNamesAsync.value ?? [];
                  final accountNameMap = {
                    for (var an in accountNames) an.id: an,
                  };

                  final stockAccounts = _isEditing
                      ? accounts
                          .where((a) => a.id == widget.editTrade!.accountId)
                          .toList()
                      : accounts
                          .where(
                            (a) =>
                                a.accountType.trim() == '증권' &&
                                a.status == '활동',
                          )
                          .toList();

                  if (stockAccounts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        '등록된 주식 계좌가 없습니다.',
                        style: AppTextStyles.body(context, color: Colors.red),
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
                  final selectedAccountName = selectedAccount != null
                      ? accountNameMap[selectedAccount.accountNameId]
                          ?.accountName
                      : null;
                  final isForeign = selectedAccount?.isForeignCurrency ?? false;
                  final isUpbit = _isUpbitAccount(
                    selectedAccount,
                    selectedAccountName,
                  );
                  final currencySuffix = isForeign ? '\$' : '원';

                  _syncInitialControllers(isForeign: isForeign);

                  return stockItemsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, _) => Text(
                      '종목 로딩 실패: $err',
                      style: AppTextStyles.body(
                        context,
                        color: Colors.red.shade600,
                      ),
                    ),
                    data: (stockItems) {
                      if (stockItems.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            '등록된 종목이 없습니다.',
                            style: AppTextStyles.body(context),
                          ),
                        );
                      }

                      if (_selectedStockItemId == null ||
                          !stockItems
                              .any((s) => s.id == _selectedStockItemId)) {
                        _selectedStockItemId = stockItems.first.id;
                      }

                      final qty = _parseFormattedNumber(_quantityController.text);
                      final unitPrice =
                          _parseFormattedNumber(_unitPriceController.text);
                      final adjustedPrice =
                          _parseFormattedNumber(_adjustedPriceController.text);
                      final effectivePrice =
                          adjustedPrice > 0 ? adjustedPrice : unitPrice;
                      final amount = qty * effectivePrice;

                      String formatAmount(double val) =>
                          isForeign ? val.toUSD() : val.toWon();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedAccountId,
                            decoration: const InputDecoration(
                              labelText: '계좌 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: stockAccounts.map((acc) {
                              final nameDisplay =
                                  accountNameMap[acc.accountNameId]
                                          ?.accountName ??
                                      '계좌';
                              return DropdownMenuItem(
                                value: acc.id,
                                child: Text(
                                  '${acc.financialInstitution} - $nameDisplay',
                                  style: AppTextStyles.body(context),
                                ),
                              );
                            }).toList(),
                            onChanged: _isEditing
                                ? null
                                : (val) {
                                    setState(() {
                                      _selectedAccountId = val;
                                    });
                                  },
                          ),
                          const SizedBox(height: 14),

                          DropdownButtonFormField<String>(
                            initialValue: _selectedStockItemId,
                            decoration: const InputDecoration(
                              labelText: '종목 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: stockItems.map((item) {
                              return DropdownMenuItem(
                                value: item.id,
                                child: Text(
                                  '${item.itemName} (${item.stockCode})',
                                  style: AppTextStyles.body(context),
                                ),
                              );
                            }).toList(),
                            onChanged: _isEditing
                                ? null
                                : (val) {
                                    setState(() {
                                      _selectedStockItemId = val;
                                    });
                                  },
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: _buildRightAlignedNumberField(
                                  controller: _quantityController,
                                  labelText: '수량',
                                  suffixText: '주',
                                  allowDecimal: isForeign || isUpbit,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: _buildRightAlignedNumberField(
                                  controller: _unitPriceController,
                                  labelText: _tradeType == StockTradeType.buy
                                      ? '매수 단가'
                                      : '매도 단가',
                                  suffixText: currencySuffix,
                                  allowDecimal: true,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // 병합·감자 등 이벤트 발생 시 보정 단가 & 메모
                          Card(
                            color: Colors.indigo.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '병합·감자 단가 보정 및 메모 (선택)',
                                    style: AppTextStyles.caption(
                                      context,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo.shade900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildRightAlignedNumberField(
                                    controller: _adjustedPriceController,
                                    labelText: '보정 단가 (미입력 시 체결단가 적용)',
                                    suffixText: currencySuffix,
                                    allowDecimal: true,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _noteController,
                                    decoration: const InputDecoration(
                                      labelText: '메모 (예: 1:5 병합 반영, 무상감자 반영)',
                                      border: OutlineInputBorder(),
                                      filled: true,
                                      fillColor: Colors.white,
                                      isDense: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 산출 거래 금액 요약
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '산출 거래 금액',
                                  style: AppTextStyles.body(
                                    context,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  formatAmount(amount),
                                  style: AppTextStyles.number(
                                    context,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveTrade,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditing ? '수정하기' : '저장하기',
                          style: AppTextStyles.titleMedium(
                            context,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveTrade() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedAccountId == null || _selectedStockItemId == null) return;

    final qty = _parseFormattedNumber(_quantityController.text);
    final unitPrice = _parseFormattedNumber(_unitPriceController.text);
    final adjustedRaw = _parseFormattedNumber(_adjustedPriceController.text);
    final adjustedPrice = adjustedRaw > 0 ? adjustedRaw : null;

    if (qty <= 0 || unitPrice <= 0) {
      AppSnackBar.showError(context, '수량과 단가를 0보다 크게 입력해 주세요.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final accounts = ref.read(accountProvider).value ?? [];
      final accountNames = ref.read(accountNameProvider).value ?? [];
      final stockItems = ref.read(stockItemProvider).value ?? [];

      final accountNameMap = {for (var an in accountNames) an.id: an};
      final acc = accounts.firstWhereOrNull((a) => a.id == _selectedAccountId);
      final stock =
          stockItems.firstWhereOrNull((s) => s.id == _selectedStockItemId);

      final accountDisplay = acc != null
          ? '${acc.financialInstitution} - ${accountNameMap[acc.accountNameId]?.accountName ?? '계좌'}'
          : widget.editTrade?.accountName;
      final stockDisplay = stock != null
          ? '${stock.itemName} (${stock.stockCode})'
          : widget.editTrade?.stockItemName;

      final yearMonth = _tradeDate.length >= 7
          ? _tradeDate.substring(0, 7)
          : DateFormat('yyyy-MM').format(DateTime.now());

      final noteText = _noteController.text.trim();

      final trade = StockTrade(
        id: widget.editTrade?.id,
        yearMonth: yearMonth,
        tradeDate: _tradeDate,
        accountId: _selectedAccountId!,
        stockItemId: _selectedStockItemId!,
        accountName: accountDisplay,
        stockItemName: stockDisplay,
        type: _tradeType,
        quantity: qty,
        unitPrice: unitPrice,
        adjustedUnitPrice: adjustedPrice,
        note: noteText.isEmpty ? null : noteText,
      );

      final notifier = ref.read(stockTradeProvider.notifier);
      if (_isEditing) {
        await notifier.updateStockTrade(trade);
      } else {
        await notifier.addStockTrade(trade);
      }

      if (!mounted) return;
      Navigator.pop(context);
      AppSnackBar.showInfo(
        context,
        _isEditing ? '매수·매도 내역이 수정되었습니다.' : '매수·매도 단가가 저장되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
