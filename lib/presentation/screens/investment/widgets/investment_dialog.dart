import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/investment/investment.dart';
import '../../../../providers/investment/investment_provider.dart';

class InvestmentDialog extends ConsumerStatefulWidget {
  final Investment? initialData;

  const InvestmentDialog({super.key, this.initialData});

  @override
  ConsumerState<InvestmentDialog> createState() => _InvestmentDialogState();
}

class _InvestmentDialogState extends ConsumerState<InvestmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TextEditingController _dateController;

  late String _selectedDateStr;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.initialData?.description ?? '',
    );

    final formatter = NumberFormat('#,###', 'ko_KR');
    final initialAmountText = widget.initialData != null
        ? formatter.format(widget.initialData!.amount.toInt())
        : '';

    _amountController = TextEditingController(text: initialAmountText);

    if (widget.initialData?.createdAt != null &&
        widget.initialData!.createdAt!.isNotEmpty) {
      _selectedDateStr = widget.initialData!.createdAt!;
    } else {
      _selectedDateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }

    _dateController = TextEditingController(text: _selectedDateStr);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime initialDateTime =
        DateTime.tryParse(_selectedDateStr) ?? DateTime.now();

    final picked = await DateHelper.pickDate(
      context,
      initialDate: initialDateTime,
    );
    if (picked != null) {
      setState(() {
        _selectedDateStr = DateFormat('yyyy-MM-dd').format(picked);
        _dateController.text = _selectedDateStr;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final description = _descriptionController.text.trim();
      final cleanAmountText = _amountController.text.replaceAll(',', '').trim();
      final amount = double.tryParse(cleanAmountText) ?? 0.0;

      final investment = Investment(
        id: widget.initialData?.id,
        description: description,
        amount: amount,
        createdAt: _selectedDateStr,
      );

      final notifier = ref.read(investmentProvider.notifier);
      if (_isEditing) {
        await notifier.updateInvestment(investment);
      } else {
        await notifier.addInvestment(investment);
      }

      if (!mounted) return;
      Navigator.of(context).pop();

      AppSnackBar.showInfo(
        context,
        _isEditing ? '투자 내역이 수정되었습니다.' : '투자 내역이 등록되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;

      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldTextStyle = AppTextStyles.body(context);
    final labelStyle = AppTextStyles.caption(
      context,
      color: Colors.grey.shade700,
    );
    final floatingLabelStyle = AppTextStyles.caption(
      context,
      color: Colors.indigo.shade700,
      fontWeight: FontWeight.normal,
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? '투자금 수정' : '투자금 등록',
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
              const SizedBox(height: 8),

              // 1. 날짜 선택
              InkWell(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _dateController,
                    style: fieldTextStyle,
                    decoration: InputDecoration(
                      labelText: '날짜',
                      labelStyle: labelStyle,
                      floatingLabelStyle: floatingLabelStyle,
                      errorStyle: errorStyle,
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. 적요 입력
              TextFormField(
                controller: _descriptionController,
                maxLines: null,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  labelText: '적요',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return '적요를 입력해 주세요.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. 투자금액 입력
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
                style: AppTextStyles.number(
                  context,
                  fontWeight: FontWeight.normal,
                ),
                decoration: InputDecoration(
                  labelText: '투자금액',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  hintText: '0',
                  hintStyle: hintStyle,
                  errorStyle: errorStyle,
                  suffixText: '원',
                  suffixStyle: AppTextStyles.body(
                    context,
                    color: Colors.grey.shade700,
                  ),
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return '금액을 입력해 주세요.';
                  }
                  final cleanVal = val.replaceAll(',', '').trim();
                  if (double.tryParse(cleanVal) == null) {
                    return '올바른 숫자를 입력해 주세요.';
                  }
                  return null;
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
    );
  }
}