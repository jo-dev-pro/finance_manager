import 'package:flutter/material.dart';

import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/main_constrainedbox.dart';
import '../../../../core/widgets/mobile/mobile_edit_delete_button.dart';
import '../../../../core/widgets/mobile/mobile_appbar.dart';
import '../../../../models/pension/pension_product.dart';

class MobilePensionProductScreen extends StatelessWidget {
  final List<PensionProduct> products;
  final VoidCallback onAdd;
  final ValueChanged<PensionProduct> onEdit;
  final ValueChanged<PensionProduct> onDelete;

  const MobilePensionProductScreen({
    super.key,
    required this.products,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(
        titleText: '상품명 관리',
        actions: [
          IconButton(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            color: Colors.indigo.shade600,
          ),
        ],
      ),
      body: MainConstrainedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Expanded(
              child:
                  products.isEmpty
                      ? Center(
                        child: Text(
                          '등록된 연금상품이 없습니다.\n상단의 등록 버튼을 눌러 추가해 보세요.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.grey,
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final item = products[index];

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.productName,
                                      style: AppTextStyles.titleMedium(
                                        context,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  MobileEditDeleteButtons(
                                    onEdit: () => onEdit(item),
                                    onDelete: () => onDelete(item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
