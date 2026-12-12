import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/account/account_name.dart';
import '../../../../providers/account/account_name_provider.dart';

class AccountNameDialog extends ConsumerStatefulWidget {
  final AccountName? accountName;

  const AccountNameDialog({super.key, this.accountName});

  @override
  ConsumerState<AccountNameDialog> createState() => _AccountNameDialogState();
}

class _AccountNameDialogState extends ConsumerState<AccountNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  bool get _isEditing => widget.accountName != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.accountName?.accountName ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant AccountNameDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountName != widget.accountName) {
      _nameController.text = widget.accountName?.accountName ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final accountName = _nameController.text.trim();
    final newAccountName = AccountName(
      id: widget.accountName?.id,
      accountName: accountName,
    );

    try {
      await ref
          .read(accountNameProvider.notifier)
          .saveAccountName(newAccountName);

      if (!mounted) return;
      Navigator.pop(context);
      AppSnackBar.showInfo(
        context,
        _isEditing ? '계좌명이 수정되었습니다.' : '계좌명이 등록되었습니다.',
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
              // 상단 타이틀 및 닫기
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? '계좌명 수정' : '계좌명 등록',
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
                controller: _nameController,
                autofocus: true,
                style: AppTextStyles.body(context),
                decoration: InputDecoration(
                  labelText: '계좌명',
                  labelStyle: AppTextStyles.caption(
                    context,
                    color: Colors.grey.shade700,
                  ),
                  floatingLabelStyle: AppTextStyles.caption(
                    context,
                    color: Colors.indigo.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                  hintText: '예: 정기예금, 자유적금',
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
                    return '계좌명을 입력해주세요.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 하단 버튼 (좌우 꽉 찬 버튼)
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