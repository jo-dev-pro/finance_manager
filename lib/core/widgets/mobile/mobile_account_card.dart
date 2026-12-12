import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';
import '../../utils/number_formatter.dart';
import '../../utils/responsive_extension.dart';
import '../jtext.dart';

class MobileAccountCard extends StatelessWidget {
  final String? logoUrl;
  final String institution;
  final String accountName;
  final double totalBalance;

  final double? totalPrincipal;
  final double? totalProfitOrLoss;
  final double? returnRate;
  final double? totalWithdrawal;
  final double? diffFromLastMonth;
  final int? itemCount;
  final VoidCallback? onTap;

  const MobileAccountCard({
    super.key,
    this.logoUrl,
    required this.institution,
    required this.accountName,
    required this.totalBalance,
    this.totalPrincipal,
    this.totalProfitOrLoss,
    this.returnRate,
    this.totalWithdrawal,
    this.diffFromLastMonth,
    this.itemCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasBottomInfo = itemCount != null || diffFromLastMonth != null;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (logoUrl != null && logoUrl!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              logoUrl!,
                              width: 22,
                              height: 22,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.account_balance,
                                size: 18,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        else
                          Icon(
                            Icons.account_balance,
                            size: 18,
                            color: context.primaryColor,
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: JText(
                            accountName,
                            role: JTextRole.titleMedium,
                            style: AppTextStyles.titleMedium(
                              context,
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  JText(
                    totalBalance.toWon(),
                    role: JTextRole.number,
                    emphasized: true,
                    style: AppTextStyles.number(
                      context,
                      emphasized: true,
                      color: context.primaryColor,
                    ),
                    maxLines: 1,
                  ),
                ],
              ),
              if (totalPrincipal != null || totalProfitOrLoss != null) ...[
                const SizedBox(height: 8),
                if (totalPrincipal != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JText(
                        '투자원금',
                        role: JTextRole.caption,
                        color: Colors.grey.shade600,
                      ),
                      JText(
                        totalPrincipal!.toWon(),
                        role: JTextRole.number,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                if (totalPrincipal != null &&
                    totalProfitOrLoss != null &&
                    returnRate != null)
                  const SizedBox(height: 8),
                if (totalProfitOrLoss != null && returnRate != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JText(
                        '평가손익',
                        role: JTextRole.caption,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            JText(
                              totalProfitOrLoss!.toSignedWon(),
                              role: JTextRole.number,
                              signedValue: totalProfitOrLoss,
                            ),
                            const SizedBox(width: 4),
                            JText(
                              '(${returnRate!.toSignedPercent()})',
                              role: JTextRole.caption,
                              signedValue: returnRate,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JText(
                        '인출액',
                        role: JTextRole.caption,
                        color: Colors.grey.shade600,
                      ),
                      JText(
                        (totalWithdrawal ?? 0).toWon(),
                        role: JTextRole.number,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ],
              ],
              if (hasBottomInfo) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (itemCount != null)
                      Flexible(
                        child: JText(
                          '보유종목 $itemCount개',
                          role: JTextRole.caption,
                          color: Colors.grey.shade500,
                          maxLines: 1,
                          overflow: true,
                        ),
                      )
                    else if (diffFromLastMonth != null)
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            JText(
                              '전월 대비: ',
                              role: JTextRole.caption,
                              color: Colors.grey,
                            ),
                            Flexible(
                              child: JText(
                                diffFromLastMonth!.toSignedWon(),
                                role: JTextRole.number,
                                signedValue: diffFromLastMonth,
                                fitScaleDown: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}