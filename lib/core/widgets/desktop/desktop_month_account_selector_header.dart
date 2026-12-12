import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';

class DesktopMonthAccountSelectorItem {
  final String? value;
  final String label;
  final String? logoUrl;
  final bool isBold;

  const DesktopMonthAccountSelectorItem({
    required this.value,
    required this.label,
    this.logoUrl,
    this.isBold = false,
  });
}

class DesktopMonthAccountSelectorHeader extends StatelessWidget {
  final List<String> months;
  final String currentMonth;
  final ValueChanged<String> onMonthChanged;

  final String? selectedAccountValue;
  final List<DesktopMonthAccountSelectorItem> accountItems;
  final ValueChanged<String?> onAccountChanged;
  final String allAccountsLabel;

  const DesktopMonthAccountSelectorHeader({
    super.key,
    required this.months,
    required this.currentMonth,
    required this.onMonthChanged,
    required this.selectedAccountValue,
    required this.accountItems,
    required this.onAccountChanged,
    this.allAccountsLabel = '전체 계좌',
  });

  Widget _buildAccountRow({
    required BuildContext context,
    required String label,
    String? logoUrl,
    bool isBold = false,
    bool isAllAccounts = false,
  }) {
    final hasLogo = logoUrl != null && logoUrl.isNotEmpty;

    return Row(
      children: [
        if (hasLogo)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              logoUrl,
              width: 22,
              height: 22,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => SizedBox(
                width: 22,
                height: 22,
                child: Icon(
                  Icons.account_balance,
                  size: 18,
                  color: Colors.indigo.shade600,
                ),
              ),
            ),
          )
        else if (isAllAccounts)
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              size: 15,
              color: Colors.indigo.shade900,
            ),
          )
        else
          SizedBox(
            width: 22,
            height: 22,
            child: Icon(
              Icons.account_balance,
              size: 18,
              color: Colors.indigo.shade600,
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body(
              context,
              color: Colors.indigo.shade900,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? safeMonthValue = months.isEmpty
        ? null
        : (months.contains(currentMonth) ? currentMonth : months.first);

    final normalizedSelectedAccount =
        (selectedAccountValue == null || selectedAccountValue!.isEmpty)
            ? null
            : selectedAccountValue;

    final validAccountItems = accountItems
        .where((item) => item.value != null && item.value!.isNotEmpty)
        .toList();

    final isValidAccount = normalizedSelectedAccount == null ||
        validAccountItems.any((item) => item.value == normalizedSelectedAccount);
    final safeAccountValue = isValidAccount ? normalizedSelectedAccount : null;

    return Row(
      children: [
        if (safeMonthValue != null) ...[
          SizedBox(
            width: 150,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.indigo.shade200),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: safeMonthValue,
                  isExpanded: true,
                  items: months
                      .map(
                        (ym) => DropdownMenuItem<String>(
                          value: ym,
                          child: Text(
                            ym,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body(
                              context,
                              color: Colors.indigo.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) onMonthChanged(val);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.indigo.shade200),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: safeAccountValue,
                isExpanded: true,
                hint: _buildAccountRow(
                  context: context,
                  label: allAccountsLabel,
                  isBold: true,
                  isAllAccounts: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: _buildAccountRow(
                      context: context,
                      label: allAccountsLabel,
                      isBold: true,
                      isAllAccounts: true,
                    ),
                  ),
                  ...validAccountItems.map(
                    (item) => DropdownMenuItem<String?>(
                      value: item.value,
                      child: _buildAccountRow(
                        context: context,
                        label: item.label,
                        logoUrl: item.logoUrl,
                        isBold: item.isBold,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) {
                  onAccountChanged(
                    (val == null || val.isEmpty) ? null : val,
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}