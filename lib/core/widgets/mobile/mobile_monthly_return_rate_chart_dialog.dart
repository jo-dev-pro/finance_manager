import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/dashboard/dashboard_provider.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/number_formatter.dart';
import '../../utils/responsive_extension.dart';

typedef MobileMonthlyReturnRateCalculator = double Function(
  WidgetRef ref,
  String yearMonth,
);

class MobileMonthlyReturnRateChartDialog extends ConsumerWidget {
  final String titleText;
  final String accountName;
  final String? logoUrl;
  final MobileMonthlyReturnRateCalculator rateCalculator;
  final String emptyMessage;
  final bool showAccountLogoInTitleRow;

  const MobileMonthlyReturnRateChartDialog({
    super.key,
    required this.titleText,
    required this.accountName,
    required this.logoUrl,
    required this.rateCalculator,
    this.emptyMessage = '표시할 월별 수익률 데이터가 없습니다.',
    this.showAccountLogoInTitleRow = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String titleText,
    required String accountName,
    required String? logoUrl,
    required MobileMonthlyReturnRateCalculator rateCalculator,
    String emptyMessage = '표시할 월별 수익률 데이터가 없습니다.',
    bool showAccountLogoInTitleRow = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => MobileMonthlyReturnRateChartDialog(
        titleText: titleText,
        accountName: accountName,
        logoUrl: logoUrl,
        rateCalculator: rateCalculator,
        emptyMessage: emptyMessage,
        showAccountLogoInTitleRow: showAccountLogoInTitleRow,
      ),
    );
  }

  String _formatShortYearMonth(String yearMonth) {
    final parts = yearMonth.split('-');
    if (parts.length >= 2 && parts[0].length >= 2) {
      final yy = parts[0].substring(parts[0].length - 2);
      final mm = parts[1].padLeft(2, '0');
      return '$yy.$mm';
    }
    return yearMonth;
  }

  Widget _buildAccountLogo({
    required String? logoUrl,
    required double size,
  }) {
    if (logoUrl != null && logoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          logoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.account_balance,
            size: size - 2,
            color: Colors.grey.shade600,
          ),
        ),
      );
    }
    return Icon(
      Icons.account_balance,
      size: size - 2,
      color: Colors.grey.shade600,
    );
  }

  Widget _buildAccountLogoAndName(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAccountLogo(logoUrl: logoUrl, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            accountName,
            style: AppTextStyles.caption(
              context,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    if (showAccountLogoInTitleRow) {
      return Row(
        children: [
          _buildAccountLogo(logoUrl: logoUrl, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titleText,
              style: AppTextStyles.titleMedium(
                context,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titleText,
          style: AppTextStyles.titleMedium(
            context,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        _buildAccountLogoAndName(context),
      ],
    );
  }

  Color _tooltipRateColor(double rate) {
    if (rate > 0) return const Color(0xFFFF8A80);
    if (rate < 0) return const Color(0xFF82B1FF);
    return Colors.white;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(availableYearMonthsProvider).value ?? [];
    final sortedMonths = months.reversed.toList();
    final monthlyReturnRates =
        sortedMonths.map((ym) => rateCalculator(ref, ym)).toList();

    final maxVal = monthlyReturnRates.isEmpty
        ? 10.0
        : monthlyReturnRates.reduce((a, b) => a > b ? a : b);
    final minVal = monthlyReturnRates.isEmpty
        ? 0.0
        : monthlyReturnRates.reduce((a, b) => a < b ? a : b);
    final span = (maxVal - minVal).abs();
    final margin = span > 0 ? span * 0.15 : 5.0;
    final paddedMax = maxVal + margin;
    final paddedMin = minVal - margin;

    final axisStyle = AppTextStyles.caption(
      context,
      color: context.unselectedColor,
    ).copyWith(fontSize: 10);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      contentPadding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: _buildTitle(context),
      content: SizedBox(
        width: double.maxFinite,
        height: 230,
        child: sortedMonths.isEmpty
            ? Center(
                child: Text(
                  emptyMessage,
                  style: AppTextStyles.body(context),
                ),
              )
            : LineChart(
                LineChartData(
                  minY: paddedMin,
                  maxY: paddedMax,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    ),
                    getDrawingVerticalLine: (value) => FlLine(
                      color: Colors.grey.shade100,
                      strokeWidth: 1,
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final idx = spot.x.toInt();
                          final ym = (idx >= 0 && idx < sortedMonths.length)
                              ? sortedMonths[idx]
                              : '';
                          final rateStr = spot.y.toSignedPercent();
                          return LineTooltipItem(
                            '$ym\n',
                            AppTextStyles.caption(
                              context,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: rateStr,
                                style: AppTextStyles.number(
                                  context,
                                  color: _tooltipRateColor(spot.y),
                                ),
                              ),
                            ],
                          );
                        }).toList();
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toStringAsFixed(0)}%',
                            style: axisStyle,
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
                        interval: sortedMonths.length > 6
                            ? (sortedMonths.length / 4).ceil().toDouble()
                            : 1.0,
                        getTitlesWidget: (val, meta) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < sortedMonths.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Text(
                                _formatShortYearMonth(sortedMonths[idx]),
                                style: axisStyle,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: monthlyReturnRates
                          .asMap()
                          .entries
                          .map(
                            (entry) => FlSpot(
                              entry.key.toDouble(),
                              entry.value,
                            ),
                          )
                          .toList(),
                      isCurved: true,
                      color: context.primaryColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: context.primaryColor.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            '닫기',
            style: AppTextStyles.body(context),
          ),
        ),
      ],
    );
  }
}