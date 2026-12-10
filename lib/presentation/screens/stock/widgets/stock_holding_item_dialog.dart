import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/stock/stock_holding_item.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/stock/stock_holding_item_provider.dart';
import '../../../../providers/stock/stock_item_provider.dart';

class StockHoldingItemDialog extends ConsumerStatefulWidget {
  final StockHoldingItem? initialData;

  const StockHoldingItemDialog({super.key, this.initialData});

  @override
  ConsumerState<StockHoldingItemDialog> createState() =>
      _StockHoldingItemDialogState();
}

class _StockHoldingItemDialogState
    extends ConsumerState<StockHoldingItemDialog> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedAccountId;
  String? _selectedStockItemId;
  late TextEditingController _dateController;
  bool _isActive = true;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.initialData?.accountId;
    _selectedStockItemId = widget.initialData?.stockItemId;

    _dateController = TextEditingController(
      text: widget.initialData?.initialPurchaseDate ?? '',
    );
    _isActive = widget.initialData?.isActive ?? true;
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null || _selectedStockItemId == null) {
      AppSnackBar.showError(context, '계좌와 종목을 모두 선택해 주세요.');
      return;
    }

    try {
      final dateText = _dateController.text.trim();

      final item = StockHoldingItem(
        id: widget.initialData?.id,
        accountId: _selectedAccountId!,
        stockItemId: _selectedStockItemId!,
        initialPurchaseDate: dateText.isNotEmpty ? dateText : null,
        isActive: _isActive,
      );

      final notifier = ref.read(stockHoldingItemProvider.notifier);
      if (_isEditing) {
        await notifier.updateStockHoldingItem(item);
      } else {
        await notifier.addStockHoldingItem(item);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showInfo(
        context,
        _isEditing ? '보유 종목 내역이 수정되었습니다.' : '계좌별 종목이 등록되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider);
    final accountNamesAsync = ref.watch(accountNameProvider);
    final stockItemsAsync = ref.watch(stockItemProvider);

    return SafeArea(
      child: Padding(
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
                      _isEditing ? '보유종목 수정' : '보유종목 등록',
                      style: AppTextStyles.titleMedium(
                        context,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.indigo.shade200),
                  ),
                  child: Text(
                    '💡 안내: 이 화면에서는 계좌별 종목의 [최초 매수일]과 [종료 여부]를 설정합니다.\n'
                    '매월 발생하는 평가액, 보유 수량 및 원금 변동은 [월말 주식 평가액 입력]에서 관리하세요!',
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.indigoAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                accountsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => Text(
                    '계좌 로딩 실패: $err',
                    style: AppTextStyles.body(
                      context,
                      color: Colors.red.shade600,
                    ),
                  ),
                  data: (accounts) {
                    final accountNames = accountNamesAsync.value ?? [];

                    final targetAccounts =
                        accounts
                            .where(
                              (a) =>
                                  a.accountType.toUpperCase().contains('증권') ||
                                  a.accountType.toUpperCase().contains('주식'),
                            )
                            .toList()
                          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

                    if (targetAccounts.isEmpty) {
                      return Text(
                        '등록된 증권/주식 계좌가 없습니다.',
                        style: AppTextStyles.body(context),
                      );
                    }

                    final accountNameMap = {
                      for (var an in accountNames) an.id: an,
                    };

                    if (_selectedAccountId == null &&
                        targetAccounts.isNotEmpty) {
                      _selectedAccountId = targetAccounts.first.id;
                    }

                    return DropdownButtonFormField<String>(
                      initialValue:
                          targetAccounts.any((a) => a.id == _selectedAccountId)
                              ? _selectedAccountId
                              : null,
                      decoration: const InputDecoration(
                        labelText: '증권 계좌 선택',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          targetAccounts.map((acc) {
                            final institution = acc.financialInstitution;
                            final nameObj = accountNameMap[acc.accountNameId];
                            return DropdownMenuItem(
                              value: acc.id,
                              child: Text(
                                '$institution - ${nameObj?.accountName ?? '계좌'}',
                                style: AppTextStyles.body(context),
                              ),
                            );
                          }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedAccountId = val;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                stockItemsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => Text(
                    '종목 로딩 실패: $err',
                    style: AppTextStyles.body(
                      context,
                      color: Colors.red.shade600,
                    ),
                  ),
                  data: (stockItems) {
                    if (stockItems.isEmpty) {
                      return Text(
                        '등록된 주식 종목이 없습니다.',
                        style: AppTextStyles.body(context),
                      );
                    }

                    if (_selectedStockItemId == null && stockItems.isNotEmpty) {
                      _selectedStockItemId = stockItems.first.id;
                    }

                    return DropdownButtonFormField<String>(
                      initialValue:
                          stockItems.any((s) => s.id == _selectedStockItemId)
                              ? _selectedStockItemId
                              : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: '종목 선택',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          stockItems.map((stock) {
                            return DropdownMenuItem(
                              value: stock.id,
                              child: Text(
                                '${stock.itemName} (${stock.stockCode})',
                                style: AppTextStyles.body(context),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedStockItemId = val;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: '최초 매수일',
                    hintText: 'YYYY-MM-DD',
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  onTap: () async {
                    DateTime initialDate = DateTime.now();
                    if (_dateController.text.trim().isNotEmpty) {
                      try {
                        initialDate = DateFormat(
                          'yyyy-MM-dd',
                        ).parse(_dateController.text.trim());
                      } catch (_) {
                        initialDate = DateTime.now();
                      }
                    }

                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initialDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        _dateController.text = DateFormat(
                          'yyyy-MM-dd',
                        ).format(picked);
                      });
                    }
                  },
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return '최초 매수일을 입력해 주세요.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text(
                    '보유 종목 매도 완료 (종료)',
                    style: AppTextStyles.body(context),
                  ),
                  subtitle: Text(
                    '전량 매도하여 더 이상 보유하지 않는 경우 체크',
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  value: _isActive,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) {
                    setState(() {
                      _isActive = val;
                    });
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isEditing ? '수정하기' : '등록하기',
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
      ),
    );
  }
}