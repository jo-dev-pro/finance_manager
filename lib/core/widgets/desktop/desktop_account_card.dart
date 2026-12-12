import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';
import '../../utils/number_formatter.dart';
import '../../utils/responsive_extension.dart';
import '../jtext.dart';

class DesktopAccountCard extends StatelessWidget {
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

  const DesktopAccountCard({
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
    final bool hasPrincipalOrProfit =
        totalPrincipal != null || totalProfitOrLoss != null;
    final bool hasBottomInfo = itemCount != null || diffFromLastMonth != null;
    final Color balanceColor = context.isMobile
        ? context.primaryColor
        : Colors.indigo.shade900;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: logoUrl != null && logoUrl!.isNotEmpty
                          ? Image.network(
                              logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.account_balance,
                                size: 18,
                                color: Colors.indigo.shade600,
                              ),
                            )
                          : Icon(
                              Icons.account_balance,
                              size: 18,
                              color: Colors.indigo.shade600,
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          accountName,
                          style: AppTextStyles.titleMedium(
                            context,
                            color: Colors.indigo.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (institution.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          JText(
                            institution,
                            role: JTextRole.caption,
                            style: AppTextStyles.caption(
                              context,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  JText(
                    totalBalance.toWon(),
                    role: JTextRole.number,
                    style: AppTextStyles.number(
                      context,
                      color: balanceColor,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                  ),
                ],
              ),
              if (hasPrincipalOrProfit) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, color: Colors.black12),
                const SizedBox(height: 10),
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
                  const SizedBox(height: 6),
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
                  const SizedBox(height: 6),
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
                              color: Colors.grey.shade600,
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