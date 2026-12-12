import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/dashboard/dashboard_provider.dart';
import '../../utils/app_text_styles.dart';

class DesktopMonthSelectorHeader extends ConsumerWidget {
  final List<String> months;
  final String currentMonth;

  const DesktopMonthSelectorHeader({
    super.key,
    required this.months,
    required this.currentMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = months.indexOf(currentMonth);
    final canGoPrev = currentIndex >= 0 && currentIndex < months.length - 1;
    final canGoNext = currentIndex > 0;
    final dropdownValue =
        months.contains(currentMonth) ? currentMonth : months.first;

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _CompactArrowButton(
            icon: Icons.chevron_left,
            enabled: canGoPrev,
            activeColor: Colors.indigo.shade900,
            onTap:
                canGoPrev
                    ? () {
                      ref
                          .read(selectedYearMonthProvider.notifier)
                          .select(months[currentIndex + 1]);
                    }
                    : null,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: dropdownValue,
                isDense: true,
                icon: Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                  color: Colors.indigo.shade900,
                ),
                selectedItemBuilder:
                    (context) =>
                        months
                            .map(
                              (month) => Center(
                                child: Text(
                                  month,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                  style: AppTextStyles.body(
                                    context,
                                    color: Colors.indigo.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                items:
                    months.map((String month) {
                      return DropdownMenuItem<String>(
                        value: month,
                        child: Text(
                          month,
                          style: AppTextStyles.body(
                            context,
                            color: Colors.indigo.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                onChanged: (String? newMonth) {
                  if (newMonth != null) {
                    ref
                        .read(selectedYearMonthProvider.notifier)
                        .select(newMonth);
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          _CompactArrowButton(
            icon: Icons.chevron_right,
            enabled: canGoNext,
            activeColor: Colors.indigo.shade900,
            onTap:
                canGoNext
                    ? () {
                      ref
                          .read(selectedYearMonthProvider.notifier)
                          .select(months[currentIndex - 1]);
                    }
                    : null,
          ),
        ],
      ),
    );
  }
}

class _CompactArrowButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;
  final Color? activeColor;

  const _CompactArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 34,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: enabled ? onTap : null,
        child: Center(
          child: Icon(
            icon,
            size: 18,
            color: enabled ? (activeColor ?? Colors.black87) : Colors.black26,
          ),
        ),
      ),
    );
  }
}