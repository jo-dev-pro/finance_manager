import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../models/stock/stock_item.dart';
import '../../../../providers/stock/stock_item_provider.dart';

class StockItemDialog extends ConsumerStatefulWidget {
  final StockItem? initialData;

  const StockItemDialog({super.key, this.initialData});

  @override
  ConsumerState<StockItemDialog> createState() => _StockItemDialogState();
}

class _StockItemDialogState extends ConsumerState<StockItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  late TextEditingController _otherNameController;

  String _selectedYahooName = 'KS';

  bool get _isEditing => widget.initialData != null;

  final List<Map<String, String>> _yahooMarkets = [
    {'label': '코스피 (KS)', 'value': 'KS'},
    {'label': '코스닥 (KQ)', 'value': 'KQ'},
    {'label': '미국 / 기타 (접미사 없음)', 'value': ''},
  ];

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: widget.initialData?.stockCode ?? '',
    );
    _nameController = TextEditingController(
      text: widget.initialData?.itemName ?? '',
    );
    _otherNameController = TextEditingController(
      text: widget.initialData?.otherName ?? '',
    );

    if (widget.initialData != null && widget.initialData!.yahooName != null) {
      final match = _yahooMarkets.any(
        (m) => m['value'] == widget.initialData!.yahooName,
      );
      if (match) {
        _selectedYahooName = widget.initialData!.yahooName!;
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _otherNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final stockItem = StockItem(
        id: widget.initialData?.id,
        stockCode: _codeController.text.trim(),
        itemName: _nameController.text.trim(),
        yahooName: _selectedYahooName,
        otherName:
            _otherNameController.text.trim().isEmpty
                ? ''
                : _otherNameController.text.trim(),
      );

      final notifier = ref.read(stockItemProvider.notifier);
      if (_isEditing) {
        await notifier.updateStockItem(stockItem);
      } else {
        await notifier.addStockItem(stockItem);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showInfo(
        context,
        _isEditing ? '종목 정보가 수정되었습니다.' : '신규 종목이 등록되었습니다.',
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
                    _isEditing ? '종목 수정' : '종목 등록',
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
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: '종목코드 (티커)',
                  hintText: '예: 005930, 285490, AAPL',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return '종목코드를 입력해 주세요.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '종목명',
                  hintText: '예: 삼성전자, 노바텍, 애플',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return '종목명을 입력해 주세요.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedYahooName,
                decoration: const InputDecoration(
                  labelText: '야후 시장 구분 (Yahoo Name)',
                  border: OutlineInputBorder(),
                  helperText: '야후 파이낸스 자동 시세 조회 시 티커 뒤에 붙는 구분자입니다.',
                  helperMaxLines: 2,
                ),
                items:
                    _yahooMarkets.map((market) {
                      return DropdownMenuItem(
                        value: market['value'],
                        child: Text(
                          market['label']!,
                          style: AppTextStyles.body(context),
                        ),
                      );
                    }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedYahooName = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _otherNameController,
                decoration: const InputDecoration(
                  labelText: '기타 이름 / 메모 (선택)',
                  hintText: '비고 사항 입력',
                  border: OutlineInputBorder(),
                ),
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