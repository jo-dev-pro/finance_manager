import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/pension/pension_product.dart';
import '../../../../providers/pension/pension_product_provider.dart';

class PensionProductDialog extends ConsumerStatefulWidget {
  final PensionProduct? initialData;

  const PensionProductDialog({super.key, this.initialData});

  @override
  ConsumerState<PensionProductDialog> createState() =>
      _PensionProductDialogState();
}

class _PensionProductDialogState extends ConsumerState<PensionProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productNameController;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    _productNameController = TextEditingController(
      text: widget.initialData?.productName ?? '',
    );
  }

  @override
  void dispose() {
    _productNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final product = PensionProduct(
        id: widget.initialData?.id,
        productName: _productNameController.text.trim(),
      );

      final notifier = ref.read(pensionProductProvider.notifier);
      if (_isEditing) {
        await notifier.updatePensionProduct(product);
      } else {
        await notifier.addPensionProduct(product);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showInfo(
        context,
        _isEditing ? '연금상품 정보가 수정되었습니다.' : '신규 연금상품이 등록되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    _isEditing ? '연금상품 수정' : '연금상품 등록',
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

              TextFormField(
                controller: _productNameController,
                style: AppTextStyles.body(context),
                decoration: InputDecoration(
                  labelText: '상품명',
                  labelStyle: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade700,
                  ),
                  floatingLabelStyle: AppTextStyles.caption(
                    context,
                    color: Colors.indigo.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                  hintText: '예: TIGER 미국S&P500, 현금성 자산',
                  hintStyle: AppTextStyles.body(
                    context,
                    color: Colors.grey.shade500,
                  ),
                  errorStyle: AppTextStyles.caption(
                    context,
                    color: context.errorColor,
                  ),
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return '상품명을 입력해 주세요.';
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