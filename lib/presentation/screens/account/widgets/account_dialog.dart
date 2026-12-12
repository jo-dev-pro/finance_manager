import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/account/account.dart';
import '../../../../providers/account/account_name_provider.dart';
import '../../../../providers/account/account_provider.dart';

class AccountDialog extends ConsumerStatefulWidget {
  final Account? initialAccount;

  const AccountDialog({super.key, this.initialAccount});

  @override
  ConsumerState<AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends ConsumerState<AccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _institutionController;
  late final TextEditingController _numberController;
  late final TextEditingController _sortOrderController;

  String? _selectedAccountNameId;
  String? _selectedAccountName;
  late String _selectedType;
  late String _selectedCurrency;

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  final List<String> _accountTypes = ['은행', '연금', '증권', '기타'];
  final List<String> _currencies = ['KRW', 'USD'];

  bool get _isEditing => widget.initialAccount != null;

  @override
  void initState() {
    super.initState();
    _institutionController = TextEditingController(
      text: widget.initialAccount?.financialInstitution ?? '',
    );
    _numberController = TextEditingController(
      text: widget.initialAccount?.accountNumber ?? '',
    );
    _sortOrderController = TextEditingController(
      text: widget.initialAccount?.sortOrder.toString() ?? '0',
    );

    _selectedAccountNameId = widget.initialAccount?.accountNameId;
    _selectedAccountName = widget.initialAccount?.accountName;

    _selectedType = widget.initialAccount?.accountType ?? '은행';
    if (!_accountTypes.contains(_selectedType)) {
      _selectedType = '기타';
    }

    _selectedCurrency = widget.initialAccount?.currency ?? 'KRW';
    if (!_currencies.contains(_selectedCurrency)) {
      _selectedCurrency = 'KRW';
    }
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _numberController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImage = pickedFile;
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final institution = _institutionController.text.trim();
    final number = _numberController.text.trim();
    final sortOrder = int.tryParse(_sortOrderController.text.trim()) ?? 0;

    final existingAccounts = ref.read(accountProvider).value ?? [];

    final isDuplicate = existingAccounts.any(
      (acc) =>
          acc.sortOrder == sortOrder && acc.id != widget.initialAccount?.id,
    );

    if (isDuplicate) {
      if (!mounted) return;
      AppSnackBar.showError(context, '이미 사용 중인 출력 순서입니다. 다른 번호를 입력해 주세요.');
      return;
    }

    try {
      if (_isEditing) {
        final updatedAccount = widget.initialAccount!.copyWith(
          financialInstitution: institution,
          accountType: _selectedType,
          accountNameId: _selectedAccountNameId!,
          accountName: _selectedAccountName!,
          accountNumber: number.isEmpty ? null : number,
          sortOrder: sortOrder,
          currency: _selectedCurrency,
        );
        await ref
            .read(accountProvider.notifier)
            .updateAccount(updatedAccount, _selectedImage);
      } else {
        final newAccount = Account(
          financialInstitution: institution,
          accountType: _selectedType,
          accountNameId: _selectedAccountNameId!,
          accountName: _selectedAccountName!,
          accountNumber: number.isEmpty ? null : number,
          sortOrder: sortOrder,
          currency: _selectedCurrency,
        );
        await ref
            .read(accountProvider.notifier)
            .addAccount(newAccount, _selectedImage);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showInfo(
        context,
        _isEditing ? '계좌 정보가 수정되었습니다.' : '신규 계좌가 등록되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final existingLogoUrl = widget.initialAccount?.logoUrl;
    final accountNamesAsync = ref.watch(accountNameProvider);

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 상단 헤더 (타이틀 + 닫기)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? '계좌 수정' : '계좌 등록',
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

              // 로고 선택
              Center(
                child: InkWell(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.grey[200],
                    backgroundImage:
                        _imageBytes != null
                            ? MemoryImage(_imageBytes!)
                            : (existingLogoUrl != null &&
                                    existingLogoUrl.isNotEmpty
                                ? NetworkImage(existingLogoUrl) as ImageProvider
                                : null),
                    child:
                        (_imageBytes == null &&
                                (existingLogoUrl == null ||
                                    existingLogoUrl.isEmpty))
                            ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo,
                                  size: 20,
                                  color: Colors.grey[800],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '로고 선택',
                                  style: AppTextStyles.caption(
                                    context,
                                    color: Colors.grey[800],
                                  ),
                                ),
                              ],
                            )
                            : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 금융기관 입력
              TextFormField(
                controller: _institutionController,
                enableSuggestions: false,
                autocorrect: false,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  labelText: '금융기관 (예: 국민은행)',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? '금융기관을 입력하세요' : null,
              ),
              const SizedBox(height: 12),

              // 계좌구분 선택
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  labelText: '계좌구분',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
                icon: const Icon(Icons.arrow_drop_down),
                items:
                    _accountTypes
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t, style: fieldTextStyle),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 12),

              // 통화 선택 드롭다운
              DropdownButtonFormField<String>(
                initialValue: _selectedCurrency,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  labelText: '통화 구분',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
                icon: const Icon(Icons.arrow_drop_down),
                items:
                    _currencies
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c, style: fieldTextStyle),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCurrency = val);
                },
              ),
              const SizedBox(height: 12),

              // 계좌명 선택
              accountNamesAsync.when(
                data: (accountNames) {
                  final validAccountNameId =
                      accountNames.any((an) => an.id == _selectedAccountNameId)
                          ? _selectedAccountNameId
                          : null;

                  return DropdownButtonFormField<String>(
                    initialValue: validAccountNameId,
                    style: fieldTextStyle,
                    decoration: InputDecoration(
                      labelText: '계좌명 선택',
                      labelStyle: labelStyle,
                      floatingLabelStyle: floatingLabelStyle,
                      errorStyle: errorStyle,
                      border: const OutlineInputBorder(),
                    ),
                    hint: Text('계좌명을 선택하세요', style: hintStyle),
                    icon: const Icon(Icons.arrow_drop_down),
                    items:
                        accountNames
                            .map(
                              (accountName) => DropdownMenuItem<String>(
                                value: accountName.id,
                                child: Text(
                                  accountName.accountName,
                                  style: fieldTextStyle,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (val) {
                      final selected = accountNames.firstWhereOrNull(
                        (element) => element.id == val,
                      );
                      setState(() {
                        _selectedAccountNameId = val;
                        _selectedAccountName = selected?.accountName;
                      });
                    },
                    validator:
                        (v) => v == null || v.isEmpty ? '계좌명을 선택하세요' : null,
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error:
                    (err, _) => TextFormField(
                      enabled: false,
                      style: AppTextStyles.body(context, color: context.errorColor),
                      decoration: InputDecoration(
                        labelText: '계좌명 목록 로드 실패 ($err)',
                        labelStyle: errorStyle,
                        border: const OutlineInputBorder(),
                      ),
                    ),
              ),
              const SizedBox(height: 12),

              // 계좌번호 입력
              TextFormField(
                controller: _numberController,
                enableSuggestions: false,
                autocorrect: false,
                keyboardType: TextInputType.number,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  labelText: '계좌번호 (선택)',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  hintText: '예: 123-456-7890',
                  hintStyle: hintStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // 출력 순서 입력
              TextFormField(
                controller: _sortOrderController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTextStyles.number(context),
                decoration: InputDecoration(
                  labelText: '출력 순서 (숫자가 낮을수록 상단)',
                  labelStyle: labelStyle,
                  floatingLabelStyle: floatingLabelStyle,
                  hintText: '예: 1, 2, 3...',
                  hintStyle: hintStyle,
                  errorStyle: errorStyle,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? '순서를 입력하세요' : null,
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