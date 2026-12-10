import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/utils/app_text_styles.dart';
import '../../../../../core/utils/number_formatter.dart';
import '../../../../../core/utils/responsive_extension.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../models/monthly_data/monthly_pension_account_balance.dart';
import '../../../../../models/monthly_data/monthly_pension_balance.dart';
import '../../../../../providers/account/account_name_provider.dart';
import '../../../../../providers/account/account_provider.dart';
import '../../../../../providers/monthly_data/monthly_pension_account_balance_provider.dart';
import '../../../../../providers/monthly_data/monthly_pension_balance_provider.dart';
import '../../../../../providers/pension/pension_holding_product_provider.dart';
import '../../../../../providers/pension/pension_product_provider.dart';

class _DecimalCommaFormatter extends TextInputFormatter {
  final int? decimalRange;

  _DecimalCommaFormatter({this.decimalRange});

  String _formatIntegerPart(String intDigits) {
    if (intDigits.isEmpty) return '0';
    final normalized = intDigits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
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

    if (!RegExp(r'^[0-9]*\.?[0-9]*$').hasMatch(raw)) {
      return oldValue;
    }

    String intPart = raw;
    String? fracPart;
    final hasDot = raw.contains('.');

    if (hasDot) {
      final parts = raw.split('.');
      intPart = parts[0];
      fracPart = parts.length > 1 ? parts[1] : '';
      if (decimalRange != null && fracPart.length > decimalRange!) {
        fracPart = fracPart.substring(0, decimalRange!);
      }
    }

    if (intPart.isEmpty && hasDot) {
      intPart = '0';
    }

    final formattedInt = intPart.isEmpty ? '' : _formatIntegerPart(intPart);
    final formattedText =
        hasDot ? '$formattedInt.${fracPart ?? ''}' : formattedInt;

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

class MonthlyPensionBalanceDialog extends ConsumerStatefulWidget {
  final String yearMonth;
  final MonthlyPensionBalance? editItem;

  const MonthlyPensionBalanceDialog({
    super.key,
    required this.yearMonth,
    this.editItem,
  });

  @override
  ConsumerState<MonthlyPensionBalanceDialog> createState() =>
      _MonthlyPensionBalanceDialogState();
}

class _MonthlyPensionBalanceDialogState
    extends ConsumerState<MonthlyPensionBalanceDialog> {
  late String _selectedYearMonth;
  String? _selectedAccountId;
  String? _initializedContextKey;

  final Map<String, TextEditingController> _balanceControllers = {};
  final Map<String, TextEditingController> _quantityControllers = {};
  final Map<String, TextEditingController> _basePriceControllers = {};
  final Map<String, TextEditingController> _monthlyPrincipalControllers = {};
  final Map<String, TextEditingController> _monthlySaleControllers = {};
  final Map<String, bool> _terminateCheckedMap = {};

  final TextEditingController _accountCashBalanceController =
      TextEditingController();
  final TextEditingController _accountMonthlyPrincipalController =
      TextEditingController();
  final TextEditingController _accountMonthlyWithdrawalController =
      TextEditingController();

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
    _accountMonthlyPrincipalController.dispose();
    _accountMonthlyWithdrawalController.dispose();
    super.dispose();
  }

  void _disposeProductControllers() {
    for (var c in _balanceControllers.values) {
      c.dispose();
    }
    for (var c in _quantityControllers.values) {
      c.dispose();
    }
    for (var c in _basePriceControllers.values) {
      c.dispose();
    }
    for (var c in _monthlyPrincipalControllers.values) {
      c.dispose();
    }
    for (var c in _monthlySaleControllers.values) {
      c.dispose();
    }
    _balanceControllers.clear();
    _quantityControllers.clear();
    _basePriceControllers.clear();
    _monthlyPrincipalControllers.clear();
    _monthlySaleControllers.clear();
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

  String _formatNumberOrZero(double value, {int? decimalDigits}) {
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

  void _syncControllersForAccount({
    required String contextKey,
    required MonthlyPensionAccountBalance? currentAccData,
    required MonthlyPensionAccountBalance? prevAccData,
    required List<dynamic> matchedHoldings,
    required Map<String, MonthlyPensionBalance> currentBalanceMap,
    required Map<String, MonthlyPensionBalance> prevBalanceMap,
  }) {
    if (_initializedContextKey == contextKey) return;
    _initializedContextKey = contextKey;

    _disposeProductControllers();

    final initialCash =
        currentAccData?.cashBalance ?? prevAccData?.cashBalance ?? 0.0;
    final initialMonthlyPrincipal =
        _isEditing
            ? (widget.editItem?.monthlyPrincipal ?? 0.0)
            : (currentAccData?.monthlyPrincipal ?? 0.0);
    final initialMonthlyWithdrawal =
        _isEditing ? 0.0 : (currentAccData?.monthlyWithdrawal ?? 0.0);

    _accountCashBalanceController.text = _formatNumberOrZero(initialCash);
    _accountMonthlyPrincipalController.text =
        _formatNumberOrZero(initialMonthlyPrincipal);
    _accountMonthlyWithdrawalController.text =
        _formatNumberOrZero(initialMonthlyWithdrawal);

    for (final hp in matchedHoldings) {
      final prodId = hp.productId as String;
      final key = '${_selectedAccountId}_$prodId';
      final currentData = currentBalanceMap[key];
      final prevData = prevBalanceMap[key];
      final isTargetEdit = _isEditing && widget.editItem!.productId == prodId;

      final initialBalance =
          isTargetEdit
              ? widget.editItem!.balance
              : (currentData?.balance ?? prevData?.balance ?? 0.0);
      final initialMonthlyPrin =
          isTargetEdit
              ? widget.editItem!.monthlyPrincipal
              : (currentData?.monthlyPrincipal ?? 0.0);
      final initialMonthlySale =
          isTargetEdit
              ? widget.editItem!.monthlySale
              : (currentData?.monthlySale ?? 0.0);

      _balanceControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialBalance),
      );
      _quantityControllers[key] = TextEditingController(text: '0');
      _basePriceControllers[key] = TextEditingController(text: '0');
      _monthlyPrincipalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialMonthlyPrin),
      );
      _monthlySaleControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialMonthlySale),
      );
      _terminateCheckedMap[key] = false;
    }
  }

  Widget _buildCommaNumberField({
    required TextEditingController controller,
    required String labelText,
    String hintText = '0',
    String? suffixText,
    bool enabled = true,
    bool allowDecimal = true,
    int? decimalPlaces,
    Color? fillColor,
    ValueChanged<String>? onChanged,
  }) {
    final formatters = <TextInputFormatter>[
      if (!allowDecimal) ...[
        FilteringTextInputFormatter.digitsOnly,
        ThousandsSeparatorInputFormatter(),
      ] else
        _DecimalCommaFormatter(decimalRange: decimalPlaces),
    ];

    return TextFormField(
      controller: controller,
      enabled: enabled,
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
        border: const OutlineInputBorder(),
        isDense: true,
        filled: fillColor != null || !enabled,
        fillColor: fillColor ?? (!enabled ? Colors.grey.shade100 : null),
      ),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final holdingProductsAsync = ref.watch(pensionHoldingProductProvider);
    final pensionProductsAsync = ref.watch(pensionProductProvider);

    final existingCurrentBalancesAsync = ref.watch(
      monthlyPensionBalanceProvider(_selectedYearMonth),
    );
    final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth);
    final existingPrevBalancesAsync = ref.watch(
      monthlyPensionBalanceProvider(prevYearMonth),
    );

    final currentAccountBalancesAsync = ref.watch(
      monthlyPensionAccountBalanceProvider(_selectedYearMonth),
    );
    final prevAccountBalancesAsync = ref.watch(
      monthlyPensionAccountBalanceProvider(prevYearMonth),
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
                error: (err, _) => Text(
                  '계좌 로딩 실패: $err',
                  style: AppTextStyles.body(context, color: Colors.red.shade600),
                ),
                data: (accounts) {
                  final accountNames = accountNamesAsync.value ?? [];
                  final accountNameMap = {
                    for (var an in accountNames) an.id: an,
                  };

                  final pensionAccounts =
                      _isEditing
                          ? accounts
                              .where((a) => a.id == widget.editItem!.accountId)
                              .toList()
                          : accounts
                              .where(
                                (a) =>
                                    (a.accountType.trim().contains('연금') ||
                                        a.accountType.trim().contains('IRP') ||
                                        a.accountType.trim().contains('DC')) &&
                                    a.status == '활동',
                              )
                              .toList();

                  if (pensionAccounts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        '등록된 연금 계좌가 없습니다. 계좌 관리에서 연금 계좌를 먼저 추가해 주세요.',
                        style: AppTextStyles.body(
                          context,
                          color: Colors.red.shade600,
                        ),
                      ),
                    );
                  }

                  if (_selectedAccountId == null ||
                      !pensionAccounts.any((a) => a.id == _selectedAccountId)) {
                    _selectedAccountId = pensionAccounts.first.id;
                  }

                  final currentAccBalances =
                      currentAccountBalancesAsync.value ?? [];
                  final prevAccBalances = prevAccountBalancesAsync.value ?? [];

                  final currentAccData = currentAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );
                  final prevAccData = prevAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );

                  return holdingProductsAsync.when(
                    loading:
                        () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                    error: (err, _) => Text(
                      '보유 상품 로딩 실패: $err',
                      style: AppTextStyles.body(
                        context,
                        color: Colors.red.shade600,
                      ),
                    ),
                    data: (holdingProducts) {
                      final pensionProducts = pensionProductsAsync.value ?? [];
                      final productMap = {
                        for (var p in pensionProducts) p.id!: p.productName,
                      };

                      final currentBalances =
                          existingCurrentBalancesAsync.value ?? [];
                      final prevBalances =
                          existingPrevBalancesAsync.value ?? [];

                      final currentBalanceMap = {
                        for (var b in currentBalances)
                          '${b.accountId}_${b.productId}': b,
                      };
                      final prevBalanceMap = {
                        for (var b in prevBalances)
                          '${b.accountId}_${b.productId}': b,
                      };

                      final matchedHoldings =
                          holdingProducts.where((hp) {
                            final matchesAccount =
                                hp.accountId == _selectedAccountId &&
                                hp.isActive;
                            if (_isEditing) {
                              return matchesAccount &&
                                  hp.productId == widget.editItem!.productId;
                            }
                            return matchesAccount;
                          }).toList();

                      final contextKey =
                          '$_selectedYearMonth|$_selectedAccountId|${matchedHoldings.length}|${currentBalances.length}|${prevBalances.length}|${currentAccBalances.length}|${prevAccBalances.length}';

                      _syncControllersForAccount(
                        contextKey: contextKey,
                        currentAccData: currentAccData,
                        prevAccData: prevAccData,
                        matchedHoldings: matchedHoldings,
                        currentBalanceMap: currentBalanceMap,
                        prevBalanceMap: prevBalanceMap,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedAccountId,
                            decoration: const InputDecoration(
                              labelText: '연금 계좌 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            items:
                                pensionAccounts.map((acc) {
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
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: Colors.indigo.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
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
                                      Expanded(
                                        child: Text(
                                          '계좌 공통 현금성 자산 및 입금/인출 관리',
                                          style: AppTextStyles.body(
                                            context,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade900,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountCashBalanceController,
                                          labelText: '계좌 현금성 잔액 (예수금)',
                                          suffixText: '원',
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountMonthlyPrincipalController,
                                          labelText: '당월 계좌 입금액',
                                          suffixText: '원',
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountMonthlyWithdrawalController,
                                          labelText: '당월 계좌 인출액 (중도인출·연금지급)',
                                          suffixText: '원',
                                          allowDecimal: true,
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

                          Text(
                            '보유 상품별 상세 입력',
                            style: AppTextStyles.titleMedium(
                              context,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          if (matchedHoldings.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                '해당 연금 계좌에 등록된 보유 상품이 없습니다.',
                                style: AppTextStyles.body(context),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: matchedHoldings.length,
                              separatorBuilder:
                                  (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final hp = matchedHoldings[index];
                                final prodId = hp.productId;
                                final productName =
                                    productMap[prodId] ?? '알 수 없는 상품';

                                final key = '${_selectedAccountId}_$prodId';
                                final currentData = currentBalanceMap[key];
                                final prevData = prevBalanceMap[key];
                                final isTargetEdit =
                                    _isEditing &&
                                    widget.editItem!.productId == prodId;

                                final qtyCtrl = _quantityControllers[key]!;
                                final basePriceCtrl =
                                    _basePriceControllers[key]!;
                                final balCtrl = _balanceControllers[key]!;
                                final monthlyPrinCtrl =
                                    _monthlyPrincipalControllers[key]!;
                                final monthlySaleCtrl =
                                    _monthlySaleControllers[key]!;

                                final qty = _parseFormattedNumber(qtyCtrl.text);
                                final basePrice =
                                    _parseFormattedNumber(basePriceCtrl.text);
                                final calculatedSaleAmount =
                                    (qty > 0 && basePrice > 0)
                                        ? (qty * basePrice) / 1000.0
                                        : 0.0;
                                final hasRedemptionCalc =
                                    calculatedSaleAmount > 0;

                                final currentBalanceVal =
                                    _parseFormattedNumber(balCtrl.text);
                                final effectiveMonthlySale =
                                    hasRedemptionCalc
                                        ? calculatedSaleAmount
                                        : _parseFormattedNumber(
                                          monthlySaleCtrl.text,
                                        );

                                final hadPreviousPosition =
                                    (prevData?.balance ?? 0.0) > 0 ||
                                    (isTargetEdit &&
                                        widget.editItem!.balance > 0);
                                final isZeroWithoutSale =
                                    hadPreviousPosition &&
                                    currentBalanceVal == 0 &&
                                    effectiveMonthlySale == 0;

                                final cumulativePrincipal =
                                    isTargetEdit
                                        ? widget.editItem!.principal
                                        : (currentData?.principal ??
                                            prevData?.principal ??
                                            0.0);
                                final cumulativeSale =
                                    isTargetEdit
                                        ? widget.editItem!.totalSale
                                        : (currentData?.totalSale ??
                                            prevData?.totalSale ??
                                            0.0);

                                return Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '누적원금: ${cumulativePrincipal.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              '누적환매액: ${cumulativeSale.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Divider(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: qtyCtrl,
                                                labelText: '환매좌수',
                                                hintText: '0',
                                                allowDecimal: true,
                                                onChanged:
                                                    (_) => setState(() {}),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: basePriceCtrl,
                                                labelText: '환매기준가',
                                                hintText: '0',
                                                allowDecimal: true,
                                                onChanged:
                                                    (_) => setState(() {}),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (hasRedemptionCalc) ...[
                                          const SizedBox(height: 4),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              '환매 산출액: ${calculatedSaleAmount.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.indigo.shade700,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: balCtrl,
                                                labelText: '당월 평가액 (직접입력)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                                onChanged:
                                                    (_) => setState(() {}),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: monthlySaleCtrl,
                                                enabled: !hasRedemptionCalc,
                                                labelText: '당월 매도액 (환매액)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                                onChanged:
                                                    (_) => setState(() {}),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: monthlyPrinCtrl,
                                                labelText: '당월 입금액 (추가원금)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (isZeroWithoutSale) ...[
                                          const SizedBox(height: 6),
                                          CheckboxListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            controlAffinity:
                                                ListTileControlAffinity.leading,
                                            title: Text(
                                              '해지 처리 (다음 달부터 입력 목록에서 제외)',
                                              style: AppTextStyles.caption(
                                                context,
                                              ),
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

  Future<void> _saveBalances() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedAccountId == null) return;

    final pensionNotifier = ref.read(
      monthlyPensionBalanceProvider(_selectedYearMonth).notifier,
    );
    final accountBalanceNotifier = ref.read(
      monthlyPensionAccountBalanceProvider(_selectedYearMonth).notifier,
    );
    final holdingProductNotifier = ref.read(
      pensionHoldingProductProvider.notifier,
    );

    try {
      final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth);
      final prevAccountBalances =
          ref.read(monthlyPensionAccountBalanceProvider(prevYearMonth)).value ??
          [];

      final prevAccountBalance = prevAccountBalances.firstWhereOrNull(
        (b) => b.accountId == _selectedAccountId,
      );
      final prevAccountPrincipal = prevAccountBalance?.principal ?? 0.0;
      final prevTotalWithdrawal = prevAccountBalance?.totalWithdrawal ?? 0.0;

      final accountCashBalance = _parseFormattedNumber(
        _accountCashBalanceController.text,
      );
      final currentMonthlyPrincipal = _parseFormattedNumber(
        _accountMonthlyPrincipalController.text,
      );
      final currentMonthlyWithdrawal = _parseFormattedNumber(
        _accountMonthlyWithdrawalController.text,
      );

      final finalAccountPrincipal =
          prevAccountPrincipal + currentMonthlyPrincipal;
      final finalTotalWithdrawal =
          prevTotalWithdrawal + currentMonthlyWithdrawal;

      final accountBalanceItem = MonthlyPensionAccountBalance(
        yearMonth: _selectedYearMonth,
        accountId: _selectedAccountId!,
        cashBalance: accountCashBalance,
        principal: finalAccountPrincipal,
        monthlyPrincipal: currentMonthlyPrincipal,
        monthlyWithdrawal: currentMonthlyWithdrawal,
        totalWithdrawal: finalTotalWithdrawal,
      );
      await accountBalanceNotifier.saveBalance(accountBalanceItem);

      final holdingProducts =
          ref.read(pensionHoldingProductProvider).value ?? [];

      final prevBalances =
          ref.read(monthlyPensionBalanceProvider(prevYearMonth)).value ?? [];
      final prevBalanceMap = {
        for (var b in prevBalances) '${b.accountId}_${b.productId}': b,
      };

      final matchedHoldings =
          holdingProducts.where((hp) {
            final matchesAccount =
                hp.accountId == _selectedAccountId && hp.isActive;
            if (_isEditing) {
              return matchesAccount &&
                  hp.productId == widget.editItem!.productId;
            }
            return matchesAccount;
          }).toList();

      final List<MonthlyPensionBalance> itemsToSave = [];

      for (var hp in matchedHoldings) {
        final prodId = hp.productId;
        final key = '${_selectedAccountId}_$prodId';
        final prevData = prevBalanceMap[key];
        final isTargetEdit = _isEditing && widget.editItem!.productId == prodId;

        final qty = _parseFormattedNumber(_quantityControllers[key]?.text);
        final basePrice = _parseFormattedNumber(
          _basePriceControllers[key]?.text,
        );
        final calculatedSale =
            (qty > 0 && basePrice > 0) ? (qty * basePrice) / 1000.0 : 0.0;

        final finalBalance = _parseFormattedNumber(
          _balanceControllers[key]?.text,
        );

        final enteredSale = _parseFormattedNumber(
          _monthlySaleControllers[key]?.text,
        );
        final monthlySaleVal =
            calculatedSale > 0 ? calculatedSale : enteredSale;

        final monthlyPrinVal = _parseFormattedNumber(
          _monthlyPrincipalControllers[key]?.text,
        );

        final basePrincipal =
            isTargetEdit
                ? (widget.editItem!.principal -
                    widget.editItem!.monthlyPrincipal)
                : (prevData?.principal ?? 0.0);
        final baseTotalSale =
            isTargetEdit
                ? (widget.editItem!.totalSale - widget.editItem!.monthlySale)
                : (prevData?.totalSale ?? 0.0);

        final finalPrincipal = basePrincipal + monthlyPrinVal;
        final finalTotalSale = baseTotalSale + monthlySaleVal;

        final hadPreviousPosition =
            (prevData?.balance ?? 0.0) > 0 ||
            (isTargetEdit && widget.editItem!.balance > 0);
        final isTerminatedByFullSale =
            hadPreviousPosition && finalBalance == 0 && monthlySaleVal > 0;
        final isTerminatedByCheck =
            hadPreviousPosition &&
            finalBalance == 0 &&
            monthlySaleVal == 0 &&
            (_terminateCheckedMap[key] ?? false);

        if (finalBalance > 0 ||
            monthlySaleVal > 0 ||
            monthlyPrinVal > 0 ||
            finalPrincipal > 0 ||
            isTerminatedByCheck) {
          itemsToSave.add(
            MonthlyPensionBalance(
              id: isTargetEdit ? widget.editItem!.id : null,
              yearMonth: _selectedYearMonth,
              accountId: _selectedAccountId!,
              productId: prodId,
              balance: finalBalance,
              principal: finalPrincipal,
              monthlyPrincipal: monthlyPrinVal,
              totalSale: finalTotalSale,
              monthlySale: monthlySaleVal,
            ),
          );
        }

        if (isTerminatedByFullSale || isTerminatedByCheck) {
          await holdingProductNotifier.updatePensionHoldingProduct(
            hp.copyWith(isActive: false),
          );
        }
      }

      if (itemsToSave.isNotEmpty) {
        await pensionNotifier.saveBatchBalances(itemsToSave);
      }

      if (!mounted) return;
      Navigator.pop(context);
      AppSnackBar.showInfo(
        context,
        _isEditing ? '연금 월말 내역이 수정되었습니다.' : '연금 월말 평가액이 성공적으로 저장되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }
}