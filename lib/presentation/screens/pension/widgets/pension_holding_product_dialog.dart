import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/pension/pension_holding_product.dart';
import '../../../../models/pension/pension_product.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';
import '../../../../providers/pension/pension_holding_product_provider.dart';
import '../../../../providers/pension/pension_product_provider.dart';

class PensionHoldingProductDialog extends ConsumerStatefulWidget {
  final PensionHoldingProduct? initialData;

  const PensionHoldingProductDialog({super.key, this.initialData});

  @override
  ConsumerState<PensionHoldingProductDialog> createState() =>
      _PensionHoldingProductDialogState();
}

class _PensionHoldingProductDialogState
    extends ConsumerState<PensionHoldingProductDialog> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedAccountId;
  String? _selectedProductId;
  late TextEditingController _dateController;
  bool _isActive = true;

  bool get _isEditing => widget.initialData != null;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.initialData?.accountId;
    _selectedProductId = widget.initialData?.productId;
    _isActive = widget.initialData?.isActive ?? true;

    if (widget.initialData?.initialPurchaseDate != null &&
        widget.initialData!.initialPurchaseDate!.isNotEmpty) {
      try {
        _selectedDate = DateFormat(
          'yyyy-MM-dd',
        ).parse(widget.initialData!.initialPurchaseDate!);
      } catch (_) {
        _selectedDate = DateTime.now();
      }
    }

    _dateController = TextEditingController(
      text: DateHelper.formatToDate(_selectedDate),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await DateHelper.pickDate(
      context,
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateHelper.formatToDate(picked);
      });
    }
  }

  bool _checkIsCashAsset(List<PensionProduct> products) {
    if (_selectedProductId == null) return false;
    final matchedProduct = products.firstWhere(
      (p) => p.id == _selectedProductId,
      orElse: () => PensionProduct(id: '', productName: ''),
    );
    final name = matchedProduct.productName.replaceAll(' ', '').toLowerCase();
    return name.contains('현금성자산') ||
        name.contains('현금') ||
        name.contains('예수금');
  }

  Future<void> _submit(List<PensionProduct> products) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null || _selectedProductId == null) {
      AppSnackBar.showError(context, '계좌와 상품을 모두 선택해 주세요.');
      return;
    }

    final isCash = _checkIsCashAsset(products);

    try {
      final dateText = _dateController.text.trim();
      final finalPurchaseDate =
          isCash ? null : (dateText.isNotEmpty ? dateText : null);

      final item = PensionHoldingProduct(
        id: widget.initialData?.id,
        accountId: _selectedAccountId!,
        productId: _selectedProductId!,
        isActive: _isActive,
        initialPurchaseDate: finalPurchaseDate,
      );

      final notifier = ref.read(pensionHoldingProductProvider.notifier);
      if (_isEditing) {
        await notifier.updatePensionHoldingProduct(item);
      } else {
        await notifier.addPensionHoldingProduct(item);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showInfo(
        context,
        _isEditing ? '계좌별 보유상품 내역이 수정되었습니다.' : '계좌별 연금 상품이 등록되었습니다.',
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
    final productsAsync = ref.watch(pensionProductProvider);

    final fieldTextStyle = AppTextStyles.body(context);
    final labelStyle = AppTextStyles.caption(
      context,
      color: Colors.grey.shade700,
    );
    final floatingLabelStyle = AppTextStyles.caption(
      context,
      color: Colors.indigo.shade700,
      fontWeight: FontWeight.w600,
    );
    final hintStyle = AppTextStyles.body(
      context,
      color: Colors.grey.shade500,
    );
    final errorStyle = AppTextStyles.caption(
      context,
      color: context.errorColor,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 20, 20, context.bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: productsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Text(
              '데이터 로딩 실패: $err',
              style: AppTextStyles.body(context, color: context.errorColor),
            ),
            data: (products) {
              if (_selectedProductId == null && products.isNotEmpty) {
                _selectedProductId = products.first.id;
              }

              final isCash = _checkIsCashAsset(products);

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isEditing ? '계좌별 보유상품 수정' : '계좌별 상품 등록',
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
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      '💡 안내: 이 화면에서는 계좌별 상품의 [활동 여부]와 [최초 매수일]을 설정합니다.\n'
                      '평가액 및 원금 변동은 [월말 연금 입력] 화면에서 관리하세요!',
                      style: AppTextStyles.caption(
                        context,
                        color: Colors.blue.shade800,
                      ).copyWith(height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 16),

                  accountsAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (err, _) => Text(
                      '계좌 로딩 실패: $err',
                      style: AppTextStyles.body(
                        context,
                        color: context.errorColor,
                      ),
                    ),
                    data: (accounts) {
                      final accountNames = accountNamesAsync.value ?? [];
                      final pensionAccounts = accounts
                          .where((a) => a.accountType.toUpperCase() == '연금')
                          .toList()
                        ..sort(
                          (a, b) => a.sortOrder.compareTo(b.sortOrder),
                        );

                      if (pensionAccounts.isEmpty) {
                        return Text(
                          '등록된 연금 계좌가 없습니다.',
                          style: AppTextStyles.body(context),
                        );
                      }

                      final accountNameMap = {
                        for (var an in accountNames) an.id: an,
                      };

                      if (_selectedAccountId == null &&
                          pensionAccounts.isNotEmpty) {
                        _selectedAccountId = pensionAccounts.first.id;
                      }

                      return DropdownButtonFormField<String>(
                        initialValue: _selectedAccountId,
                        style: fieldTextStyle,
                        decoration: InputDecoration(
                          labelText: '연금 계좌 선택',
                          labelStyle: labelStyle,
                          floatingLabelStyle: floatingLabelStyle,
                          errorStyle: errorStyle,
                          border: const OutlineInputBorder(),
                        ),
                        items: pensionAccounts.map((acc) {
                          final institution = acc.financialInstitution;
                          final nameObj = accountNameMap[acc.accountNameId];
                          return DropdownMenuItem(
                            value: acc.id,
                            child: Text(
                              '$institution - ${nameObj?.accountName ?? '계좌'}',
                              style: fieldTextStyle,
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

                  if (products.isEmpty)
                    Text(
                      '등록된 연금 보유상품이 없습니다.',
                      style: AppTextStyles.body(context),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _selectedProductId,
                      isExpanded: true,
                      style: fieldTextStyle,
                      decoration: InputDecoration(
                        labelText: '상품 선택',
                        labelStyle: labelStyle,
                        floatingLabelStyle: floatingLabelStyle,
                        errorStyle: errorStyle,
                        border: const OutlineInputBorder(),
                      ),
                      items: products.map((prod) {
                        return DropdownMenuItem(
                          value: prod.id,
                          child: Text(
                            prod.productName,
                            style: fieldTextStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedProductId = val;
                        });
                      },
                    ),
                  const SizedBox(height: 16),

                  if (!isCash) ...[
                    InkWell(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _dateController,
                          style: fieldTextStyle,
                          decoration: InputDecoration(
                            labelText: '최초 매수일',
                            labelStyle: labelStyle,
                            floatingLabelStyle: floatingLabelStyle,
                            hintText: 'YYYY-MM-DD',
                            hintStyle: hintStyle,
                            errorStyle: errorStyle,
                            suffixIcon:
                                const Icon(Icons.calendar_today_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (!isCash &&
                                (val == null || val.trim().isEmpty)) {
                              return '최초 매수일을 입력해 주세요.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  SwitchListTile(
                    title: Text(
                      '상품 활동 상태',
                      style: AppTextStyles.body(
                        context,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      '현재 운용 중인 상품인 경우 켜기',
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
                      onPressed: () => _submit(products),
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
              );
            },
          ),
        ),
      ),
    );
  }
}