import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/onpop_invoked_provider.dart';
import '../../../core/router/app_router_path.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../providers/bank/bank_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import 'responsive_screens/desktop_bank_screen.dart';
import 'responsive_screens/mobile_bank_screen.dart';

class BankScreen extends ConsumerWidget {
  const BankScreen({super.key});

  String _getLastYearMonth(String currentYearMonth) {
    try {
      final parts = currentYearMonth.split('-');
      final int year = int.parse(parts[0]);
      final int month = int.parse(parts[1]);

      final DateTime date = DateTime(year, month, 1);
      final DateTime lastMonthDate = DateTime(date.year, date.month - 1, 1);
      return DateFormat('yyyy-MM').format(lastMonthDate);
    } catch (_) {
      return currentYearMonth;
    }
  }

  void _openMonthlyBankBalance(BuildContext context, String? selectedMonth) {
    context.push(
      AppRoutePath.monthlyBankBalance,
      extra: selectedMonth,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableMonthsAsync = ref.watch(availableYearMonthsProvider);
    final selectedMonth = ref.watch(selectedYearMonthProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop(result);
          return;
        }

        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop(result);
          return;
        }

        await ref
            .read(jOnPopInvokedProvider.notifier)
            .handlePopInvoked(context);
      },
      child: availableMonthsAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error:
            (err, stack) => Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '기준월 정보를 불러오지 못했습니다:\n$err',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        context,
                        color: context.errorColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed:
                          () => ref.invalidate(availableYearMonthsProvider),
                      child: Text(
                        '다시 시도',
                        style: AppTextStyles.body(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        data: (months) {
          if (months.isEmpty) {
            return Scaffold(
              body: Center(
                child: Text(
                  '등록된 기준월 데이터가 없습니다.',
                  style: AppTextStyles.body(context, color: Colors.grey),
                ),
              ),
            );
          }

          final String defaultTarget = months.first;
          final String activeCurrentMonth =
              (selectedMonth != null && months.contains(selectedMonth))
                  ? selectedMonth
                  : defaultTarget;

          if (selectedMonth == null || !months.contains(selectedMonth)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref
                  .read(selectedYearMonthProvider.notifier)
                  .select(activeCurrentMonth);
            });
          }

          final lastYearMonth = _getLastYearMonth(activeCurrentMonth);

          final bankDataAsync = ref.watch(
            bankScreenDataProvider(
              currentYearMonth: activeCurrentMonth,
              lastYearMonth: lastYearMonth,
            ),
          );

          return bankDataAsync.when(
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Scaffold(
              body: Center(
                child: Text(
                  '오류: $err',
                  style: AppTextStyles.body(
                    context,
                    color: context.errorColor,
                  ),
                ),
              ),
            ),
            data: (rawItems) {
              if (context.isMobile) {
                return MobileBankScreen(
                  months: months,
                  currentMonth: activeCurrentMonth,
                  rawItems: rawItems,
                  onOpenMonthlyBank: () =>
                      _openMonthlyBankBalance(context, selectedMonth),
                );
              }

              return DesktopBankScreen(
                months: months,
                currentMonth: activeCurrentMonth,
                lastYearMonth: lastYearMonth,
                rawItems: rawItems,
                onOpenMonthlyBank: () =>
                    _openMonthlyBankBalance(context, selectedMonth),
              );
            },
          );
        },
      ),
    );
  }
}