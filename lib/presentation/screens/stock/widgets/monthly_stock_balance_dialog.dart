import 'dart:math' as math; // math.min 등 수학 유틸리티 사용

import 'package:collection/collection.dart'; // firstWhereOrNull 확장 메서드 사용
import 'package:flutter/material.dart'; // Flutter 기본 UI 위젯
import 'package:flutter/services.dart'; // TextInputFormatter 및 키보드 입력 제어
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Riverpod 상태 관리 연동
import 'package:intl/intl.dart'; // 날짜/숫자 포맷팅

import '../../../../core/utils/app_text_styles.dart'; // 앱 공용 텍스트 스타일
import '../../../../core/utils/number_formatter.dart'; // 통화/콤마 확장 메서드
import '../../../../core/utils/responsive_extension.dart'; // 반응형 인셋 확장
import '../../../../core/utils/toss_direct_api_service.dart'; // 시세/환율 조회 API 서비스
import '../../../../core/widgets/app_snackbar.dart'; // 스낵바 알림 위젯
import '../../../../models/account/account.dart'; // 계좌 모델
import '../../../../models/stock/monthly_stock_account_balance.dart'; // 주식 계좌 월말 잔고 모델
import '../../../../models/stock/monthly_stock_balance.dart'; // 주식 종목 월말 잔고 모델
import '../../../../models/stock/stock_holding_item.dart'; // 보유 주식 항목 모델
import '../../../../models/stock/stock_item.dart'; // 주식 종목 마스터 모델
import '../../../../providers/account/account_name_provider.dart'; // 계좌명 프로바이더
import '../../../../providers/account/account_provider.dart'; // 계좌 목록 프로바이더
import '../../../../providers/stock/monthly_stock_account_balance_provider.dart'; // 주식 계좌 월말 잔고 프로바이더
import '../../../../providers/stock/monthly_stock_balance_provider.dart'; // 주식 종목 월말 잔고 프로바이더
import '../../../../providers/stock/stock_holding_item_provider.dart'; // 보유 주식 프로바이더
import '../../../../providers/stock/stock_item_provider.dart'; // 주식 종목 프로바이더

// 동일 계좌 내 종목별 전월 누적 기준값을 묶어 관리하는 내부 모델
class _GroupedStockItem {
  final String accountId; // 계좌 ID
  final String stockItemId; // 종목 ID
  double principal; // 전월 기준 누적 투자금
  double totalPayout; // 전월 기준 누적 배당금
  double totalWithdrawal; // 전월 기준 누적 매도액
  String? purchaseDate; // 최초 매수일

  _GroupedStockItem({
    required this.accountId,
    required this.stockItemId,
    required this.principal,
    required this.totalPayout,
    required this.totalWithdrawal,
    this.purchaseDate,
  });
}

// 소수점 및 천 단위 콤마 입력을 제어하는 포맷터
class _DecimalThousandsInputFormatter extends TextInputFormatter {
  final bool allowDecimal; // 소수점 허용 여부
  final int? maxDecimalDigits; // 최대 소수점 자릿수
  final bool useComma; // 천 단위 콤마 표시 여부

  _DecimalThousandsInputFormatter({
    required this.allowDecimal,
    this.maxDecimalDigits,
    this.useComma = true,
  });

  // 정수부 숫자 문자열에 천 단위 콤마를 적용
  String _formatIntegerPart(String intDigits) {
    if (intDigits.isEmpty) return '0'; // 빈 문자열 방어
    final normalized = intDigits.replaceFirst(RegExp(r'^0+(?=\d)'), ''); // 불필요한 선행 0 제거
    if (!useComma) return normalized; // 콤마 미사용 옵션(환율 등)이면 그대로 반환
    final parsed = double.tryParse(normalized); // 숫자 파싱
    if (parsed == null) return normalized; // 파싱 실패 시 원본 반환
    return NumberFormat('#,###').format(parsed); // #,### 포맷 적용
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue, // 변경 전 값
    TextEditingValue newValue, // 변경 후 값
  ) {
    final raw = newValue.text.replaceAll(',', ''); // 기존 콤마 제거
    if (raw.isEmpty) {
      // 입력이 모두 지워진 경우 빈 값 반환
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    if (!allowDecimal) {
      // 정수 전용 필드 처리
      final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), ''); // 숫자 외 제거
      if (digitsOnly.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }
      final formatted = _formatIntegerPart(digitsOnly); // 콤마 포맷 적용
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    // 소수 허용 필드: 첫 번째 소수점과 숫자만 추출
    final buffer = StringBuffer();
    bool hasDot = false;
    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (ch == '.') {
        if (!hasDot) {
          hasDot = true;
          buffer.write('.');
        }
      } else if (RegExp(r'[0-9]').hasMatch(ch)) {
        buffer.write(ch);
      }
    }

    String sanitized = buffer.toString(); // 정제된 숫자 문자열
    if (sanitized.startsWith('.')) {
      sanitized = '0$sanitized'; // ".5" -> "0.5" 보정
    }

    final parts = sanitized.split('.'); // 정수부와 소수부 분리
    final intPartRaw = parts[0]; // 정수부 원본
    String fracPart = parts.length > 1 ? parts[1] : ''; // 소수부 원본

    if (maxDecimalDigits != null && fracPart.length > maxDecimalDigits!) {
      fracPart = fracPart.substring(0, maxDecimalDigits!); // 소수 자릿수 제한
    }

    final formattedInt = _formatIntegerPart(intPartRaw); // 정수부 콤마 적용
    final formatted = hasDot ? '$formattedInt.$fracPart' : formattedInt; // 최종 문자열
    final cursorOffset = math.min(formatted.length, formatted.length); // 커서 끝 위치

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

// 주식 월말 잔고 등록 및 수정 다이얼로그
class MonthlyStockBalanceDialog extends ConsumerStatefulWidget {
  final String yearMonth; // 기본 기준월(YYYY-MM)
  final MonthlyStockBalance? editItem; // 수정 대상 항목(신규 등록이면 null)

  const MonthlyStockBalanceDialog({
    super.key,
    required this.yearMonth,
    this.editItem,
  });

  @override
  ConsumerState<MonthlyStockBalanceDialog> createState() =>
      _MonthlyStockBalanceDialogState();
}

class _MonthlyStockBalanceDialogState
    extends ConsumerState<MonthlyStockBalanceDialog> {
  late String _selectedYearMonth; // 현재 선택된 기준월
  String? _selectedAccountId; // 현재 선택된 계좌 ID
  String? _initializedContextKey; // 컨트롤러 마지막 동기화 키

  final Map<String, TextEditingController> _quantityControllers = {}; // 종목별 수량 컨트롤러
  final Map<String, TextEditingController> _priceControllers = {}; // 종목별 주당 현재가 컨트롤러
  final Map<String, TextEditingController> _monthlyPrincipalControllers = {}; // 종목별 당월투자금 컨트롤러
  final Map<String, TextEditingController> _monthlyPayoutControllers = {}; // 종목별 당월배당금 컨트롤러
  final Map<String, TextEditingController> _monthlyWithdrawalControllers = {}; // 종목별 당월매도액 컨트롤러
  final Map<String, bool> _terminateCheckedMap = {}; // 종목별 해지 체크 상태

  final Map<String, bool> _isPrefilledPrinMap = {}; // 종목별 당월투자금 전월 프리필 여부
  final Map<String, bool> _isPrefilledPayoutMap = {}; // 종목별 당월배당금 전월 프리필 여부
  final Map<String, bool> _isPrefilledWithMap = {}; // 종목별 당월매도액 전월 프리필 여부
  bool _isPrefilledAccDeposit = false; // 계좌 당월입금 전월 프리필 여부
  bool _isPrefilledAccWithdrawal = false; // 계좌 당월인출 전월 프리필 여부

  final TextEditingController _accountCashBalanceController =
      TextEditingController(); // 계좌 현금성 잔액 컨트롤러
  final TextEditingController _accountMonthlyDepositController =
      TextEditingController(); // 계좌 당월 입금 컨트롤러
  final TextEditingController _accountMonthlyWithdrawalController =
      TextEditingController(); // 계좌 당월 인출 컨트롤러
  final TextEditingController _exchangeRateController = TextEditingController(); // 월말 환율 컨트롤러

  final Map<String, bool> _isLoadingPriceMap = {}; // 종목별 시세 조회 로딩 상태
  bool _isAllLoading = false; // 전체 종목 일괄 조회 로딩 상태
  bool _isExchangeRateLoading = false; // 환율 조회 로딩 상태

  final _formKey = GlobalKey<FormState>(); // 폼 유효성 검증 키

  bool get _isEditing => widget.editItem != null; // 수정 모드 여부

  @override
  void initState() {
    super.initState();
    _selectedYearMonth = widget.editItem?.yearMonth ?? widget.yearMonth; // 초기 기준월
    _selectedAccountId = widget.editItem?.accountId; // 초기 계좌 ID
  }

  @override
  void dispose() {
    _disposeProductControllers(); // 종목별 컨트롤러 해제
    _accountCashBalanceController.dispose(); // 현금 컨트롤러 해제
    _accountMonthlyDepositController.dispose(); // 입금 컨트롤러 해제
    _accountMonthlyWithdrawalController.dispose(); // 인출 컨트롤러 해제
    _exchangeRateController.dispose(); // 환율 컨트롤러 해제
    super.dispose();
  }

  // 종목별 컨트롤러와 상태 맵 정리
  void _disposeProductControllers() {
    for (var c in _quantityControllers.values) {
      c.dispose(); // 수량 컨트롤러 dispose
    }
    for (var c in _priceControllers.values) {
      c.dispose(); // 현재가 컨트롤러 dispose
    }
    for (var c in _monthlyPrincipalControllers.values) {
      c.dispose(); // 당월투자금 컨트롤러 dispose
    }
    for (var c in _monthlyPayoutControllers.values) {
      c.dispose(); // 당월배당금 컨트롤러 dispose
    }
    for (var c in _monthlyWithdrawalControllers.values) {
      c.dispose(); // 당월매도액 컨트롤러 dispose
    }
    _quantityControllers.clear(); // 맵 초기화
    _priceControllers.clear(); // 맵 초기화
    _monthlyPrincipalControllers.clear(); // 맵 초기화
    _monthlyPayoutControllers.clear(); // 맵 초기화
    _monthlyWithdrawalControllers.clear(); // 맵 초기화
    _terminateCheckedMap.clear(); // 해지 체크 맵 초기화
    _isPrefilledPrinMap.clear(); // 투자금 프리필 맵 초기화
    _isPrefilledPayoutMap.clear(); // 배당금 프리필 맵 초기화
    _isPrefilledWithMap.clear(); // 매도액 프리필 맵 초기화
  }

  // 기준월(YYYY-MM)의 직전 월 반환
  String _getPreviousYearMonth(String ym) {
    try {
      final parts = ym.split('-'); // 연/월 분리
      int year = int.parse(parts[0]); // 연도
      int month = int.parse(parts[1]); // 월
      DateTime lastMonthDate = DateTime(year, month - 1, 1); // 전월 1일
      return DateFormat('yyyy-MM').format(lastMonthDate); // YYYY-MM 반환
    } catch (_) {
      return ym; // 파싱 실패 시 원본 반환
    }
  }

  // 업비트 계좌 여부 판별(소수점 수량 허용 여부 결정용)
  bool _isUpbitAccount(Account? acc, String? accountName) {
    if (acc == null) return false; // 계좌 없음
    final inst = acc.financialInstitution.toLowerCase(); // 금융기관명 소문자
    final name = (accountName ?? '').toLowerCase(); // 계좌명 소문자
    return inst.contains('업비트') ||
        inst.contains('upbit') ||
        name.contains('업비트') ||
        name.contains('upbit');
  }

  // 숫자를 콤마 포맷 문자열로 변환(0이면 '0')
  String _formatNumberOrZero(double value, {int? decimalDigits = 0}) {
    if (value == 0) return '0'; // 0 처리
    if (value % 1 != 0) {
      // 소수부가 존재하는 경우
      if (decimalDigits == null) {
        final rawStr = value.toString(); // 원본 문자열
        final parts = rawStr.split('.'); // 정수/소수 분리
        final intPart = double.tryParse(parts[0]) ?? 0; // 정수부 파싱
        final formattedInt = NumberFormat('#,###').format(intPart); // 정수부 콤마
        return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt; // 재조합
      }
      if (decimalDigits > 0) {
        final formatter = NumberFormat('#,##0.${'#' * decimalDigits}'); // 소수 자릿수 지정
        return formatter.format(value); // 포맷 반환
      }
    }
    return value.round().toCommaString(); // 정수 반올림 후 콤마
  }

  // 콤마가 포함된 입력 문자열을 double로 파싱
  double _parseFormattedNumber(String? text) {
    if (text == null) return 0.0; // null 방어
    final cleaned = text.replaceAll(',', '').trim(); // 콤마 및 공백 제거
    if (cleaned.isEmpty || cleaned == '.') return 0.0; // 빈 문자열 방어
    return double.tryParse(cleaned) ?? 0.0; // double 변환
  }

  // 수정 모드에서는 해지(isActive == false) 종목도 포함해 필터링
  List<StockHoldingItem> _resolveMatchedHoldings(
    List<StockHoldingItem> holdingItems,
  ) {
    if (_isEditing) {
      return holdingItems
          .where(
            (hi) =>
                hi.accountId == widget.editItem!.accountId &&
                hi.stockItemId == widget.editItem!.stockItemId,
          )
          .toList(); // 수정 대상 종목만 반환
    }
    return holdingItems
        .where((hi) => hi.accountId == _selectedAccountId && hi.isActive)
        .toList(); // 등록 모드: 활성 보유 종목만 반환
  }

  // 보유 종목별 전월 누적 금액 맵 구성
  Map<String, _GroupedStockItem> _buildGroupedStockMap(
    List<StockHoldingItem> matchedHoldings,
    Map<String, MonthlyStockBalance> prevBalanceMap,
  ) {
    final Map<String, _GroupedStockItem> groupedMap = {};
    for (final hi in matchedHoldings) {
      final stockId = hi.stockItemId; // 종목 ID
      final prevData = prevBalanceMap['${hi.accountId}_$stockId']; // 전월 스냅샷
      groupedMap[stockId] = _GroupedStockItem(
        accountId: hi.accountId,
        stockItemId: stockId,
        principal: prevData?.principal ?? 0.0,
        totalPayout: prevData?.totalPayout ?? 0.0,
        totalWithdrawal: prevData?.totalWithdrawal ?? 0.0,
        purchaseDate: hi.initialPurchaseDate,
      );
    }
    return groupedMap;
  }

  // 계좌 및 종목 컨트롤러에 당월 또는 전월 값을 동기화
  void _syncControllersForAccount({
    required String contextKey, // 변경 감지 키
    required bool isForeign, // 외화 계좌 여부
    required bool isUpbit, // 업비트 계좌 여부
    required MonthlyStockAccountBalance? currentAccData, // 당월 계좌 잔고
    required MonthlyStockAccountBalance? prevAccData, // 전월 계좌 잔고
    required List<_GroupedStockItem> groupedItems, // 대상 종목 리스트
    required Map<String, MonthlyStockBalance> currentBalanceMap, // 당월 종목 잔고 맵
    required Map<String, MonthlyStockBalance> prevBalanceMap, // 전월 종목 잔고 맵
  }) {
    if (_initializedContextKey == contextKey) return; // 동일 컨텍스트면 재실행 안 함
    _initializedContextKey = contextKey; // 새 컨텍스트 기록

    _disposeProductControllers(); // 기존 컨트롤러 정리

    final allowDecimalForAccount = isForeign || isUpbit; // 소수 수량 허용 여부
    final int? qtyDecimalDigits = allowDecimalForAccount ? null : 0; // 수량 소수 자릿수
    final int? amountDecimalDigits = isForeign ? null : 0; // 금액 소수 자릿수
    final isNewMonthAccount = !_isEditing && currentAccData == null; // 신규 달 계좌 여부

    final initialCash =
        currentAccData?.cashBalance ?? prevAccData?.cashBalance ?? 0.0; // 현금 폴백
    final initialRate =
        currentAccData?.exchangeRate ?? prevAccData?.exchangeRate ?? 1.0; // 환율 폴백
    final initialMonthlyDeposit = currentAccData?.monthlyPrincipal ??
        prevAccData?.monthlyPrincipal ??
        0.0; // 계좌 입금 폴백
    final initialMonthlyWithdrawal = currentAccData?.monthlyWithdrawal ??
        prevAccData?.monthlyWithdrawal ??
        0.0; // 계좌 인출 폴백

    // 신규 달에서 전월 계좌 입금/인출이 프리필되었는지 기록
    _isPrefilledAccDeposit =
        isNewMonthAccount && (prevAccData?.monthlyPrincipal ?? 0.0) > 0;
    _isPrefilledAccWithdrawal =
        isNewMonthAccount && (prevAccData?.monthlyWithdrawal ?? 0.0) > 0;

    _accountCashBalanceController.text = _formatNumberOrZero(
      initialCash,
      decimalDigits: amountDecimalDigits, // 계좌 현금 초기값
    );
    _accountMonthlyDepositController.text = _formatNumberOrZero(
      initialMonthlyDeposit,
      decimalDigits: amountDecimalDigits, // 계좌 당월 입금 초기값
    );
    _exchangeRateController.text =
        initialRate > 1.0 ? initialRate.toStringAsFixed(2) : '0'; // 월말 환율 초기값
    _accountMonthlyWithdrawalController.text = _formatNumberOrZero(
      initialMonthlyWithdrawal,
      decimalDigits: amountDecimalDigits, // 계좌 당월 인출 초기값
    );

    for (final groupItem in groupedItems) {
      final stockId = groupItem.stockItemId; // 종목 ID
      final key = '${_selectedAccountId}_$stockId'; // 복합 키
      final currentData = currentBalanceMap[key]; // 당월 종목 스냅샷
      final prevData = prevBalanceMap[key]; // 전월 종목 스냅샷
      final isTargetEdit =
          _isEditing && widget.editItem!.stockItemId == stockId; // 수정 대상 여부
      final isNewMonthStock = !isTargetEdit && currentData == null; // 신규 달 종목 여부

      final currentQty = isTargetEdit
          ? widget.editItem!.quantity
          : (currentData?.quantity ?? prevData?.quantity ?? 0.0); // 당월/전월 수량
      final currentPriceVal = isTargetEdit
          ? widget.editItem!.currentPrice
          : (currentData?.currentPrice ?? prevData?.currentPrice ?? 0.0); // 당월/전월 현재가
      final monthlyPrinVal = isTargetEdit
          ? widget.editItem!.monthlyPrincipal
          : (currentData?.monthlyPrincipal ??
              prevData?.monthlyPrincipal ??
              0.0); // 당월/전월 투자금
      final monthlyPayoutVal = isTargetEdit
          ? widget.editItem!.monthlyPayout
          : (currentData?.monthlyPayout ??
              prevData?.monthlyPayout ??
              0.0); // 당월/전월 배당금
      final monthlyWithVal = isTargetEdit
          ? widget.editItem!.monthlyWithdrawal
          : (currentData?.monthlyWithdrawal ??
              prevData?.monthlyWithdrawal ??
              0.0); // 당월/전월 매도액

      // 신규 달에서 전월 월별 변동값이 프리필되었는지 기록(미수정 저장 시 이중 누적 방지)
      _isPrefilledPrinMap[key] =
          isNewMonthStock && (prevData?.monthlyPrincipal ?? 0.0) > 0;
      _isPrefilledPayoutMap[key] =
          isNewMonthStock && (prevData?.monthlyPayout ?? 0.0) > 0;
      _isPrefilledWithMap[key] =
          isNewMonthStock && (prevData?.monthlyWithdrawal ?? 0.0) > 0;

      _quantityControllers[key] = TextEditingController(
        text: _formatNumberOrZero(currentQty, decimalDigits: qtyDecimalDigits), // 수량
      );
      _priceControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          currentPriceVal,
          decimalDigits: amountDecimalDigits, // 주당 현재가
        ),
      );
      _monthlyPrincipalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyPrinVal,
          decimalDigits: amountDecimalDigits, // 당월 투자금
        ),
      );
      _monthlyPayoutControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyPayoutVal,
          decimalDigits: amountDecimalDigits, // 당월 배당금
        ),
      );
      _monthlyWithdrawalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(
          monthlyWithVal,
          decimalDigits: amountDecimalDigits, // 당월 매도액
        ),
      );
      _terminateCheckedMap[key] = false; // 해지 체크 초기화
    }
  }

  // 우측 정렬된 숫자 입력 필드 생성 헬퍼
  Widget _buildRightAlignedNumberField({
    required TextEditingController controller,
    required String labelText,
    String hintText = '0',
    String? suffixText,
    Widget? suffixIcon,
    bool allowDecimal = true,
    int? maxDecimalDigits,
    bool useCommaFormatter = true,
    Color? fillColor,
    ValueChanged<String>? onChanged,
  }) {
    final formatters = <TextInputFormatter>[
      _DecimalThousandsInputFormatter(
        allowDecimal: allowDecimal,
        maxDecimalDigits: maxDecimalDigits,
        useComma: useCommaFormatter,
      ),
    ];

    return TextFormField(
      controller: controller, // 컨트롤러 연결
      textAlign: TextAlign.right, // 금액 우측 정렬
      keyboardType: allowDecimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number, // 숫자 키보드
      inputFormatters: formatters, // 포맷터 적용
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixText: suffixText,
        suffixIcon: suffixIcon,
        border: const OutlineInputBorder(),
        isDense: true,
        filled: fillColor != null,
        fillColor: fillColor,
      ),
      onChanged: onChanged, // 변경 콜백
    );
  }

  // 기준월 말 환율 API 조회
  Future<void> _fetchExchangeRate() async {
    setState(() => _isExchangeRateLoading = true); // 로딩 시작
    try {
      final rate = await TossDirectApiService.getMonthlyExchangeRate(
        _selectedYearMonth, // 기준월 환율 요청
      );
      if (rate != null && mounted) {
        setState(() {
          _exchangeRateController.text = rate.toStringAsFixed(2); // 소수 2자리 반영
        });
        AppSnackBar.showInfo(context, '월말 환율 조회가 완료되었습니다!');
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '환율 조회 실패: $e');
    } finally {
      if (mounted) setState(() => _isExchangeRateLoading = false); // 로딩 종료
    }
  }

  // 개별 종목 월말 종가 API 조회
  Future<void> _fetchPriceForStock(
    String key,
    String stockItemId,
    List<StockItem> stockItems, {
    required bool isForeign,
  }) async {
    final selectedStock = stockItems.firstWhere(
      (s) => s.id == stockItemId,
      orElse: () => throw Exception('종목을 찾을 수 없습니다.'),
    );

    final symbol = selectedStock.stockCode.trim(); // 종목 코드
    setState(() => _isLoadingPriceMap[key] = true); // 해당 종목 로딩 시작

    try {
      final price = await TossDirectApiService.getMonthlyClosePrice(
        symbol,
        _selectedYearMonth, // 월말 종가 요청
      );
      if (price != null && _priceControllers.containsKey(key)) {
        setState(() {
          _priceControllers[key]!.text = _formatNumberOrZero(
            price,
            decimalDigits: isForeign ? null : 0, // 외화 소수 유지, 원화 정수
          );
        });
        if (mounted) {
          AppSnackBar.showInfo(
            context,
            '${selectedStock.itemName} 시세 조회가 완료되었습니다.',
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '시세 조회 실패: $e');
    } finally {
      if (mounted) setState(() => _isLoadingPriceMap[key] = false); // 로딩 종료
    }
  }

  // 전체 보유 종목 시세 및 환율 병렬 일괄 조회
  Future<void> _fetchAllPrices(
    List<_GroupedStockItem> groupedItems,
    List<StockItem> stockItems, {
    required bool isForeign,
  }) async {
    if (groupedItems.isEmpty) return; // 조회 대상 없으면 종료

    setState(() => _isAllLoading = true); // 전체 로딩 시작

    try {
      await Future.wait([
        _fetchExchangeRate(), // 환율 조회
        ...groupedItems.map((group) async {
          final key = '${group.accountId}_${group.stockItemId}'; // 복합 키
          final stockId = group.stockItemId; // 종목 ID

          try {
            final selectedStock = stockItems.firstWhere(
              (s) => s.id == stockId,
              orElse: () => throw Exception('종목을 찾을 수 없습니다.'),
            );

            final symbol = selectedStock.stockCode.trim(); // 티커
            final price = await TossDirectApiService.getMonthlyClosePrice(
              symbol,
              _selectedYearMonth, // 월말 종가 조회
            );

            if (price != null && _priceControllers.containsKey(key)) {
              setState(() {
                _priceControllers[key]!.text = _formatNumberOrZero(
                  price,
                  decimalDigits: isForeign ? null : 0, // 시세 반영
                );
              });
            }
          } catch (_) {} // 개별 종목 실패는 무시하고 나머지 진행
        }),
      ]);

      if (mounted) {
        setState(() => _isAllLoading = false); // 전체 로딩 종료
        AppSnackBar.showInfo(context, '시세 및 환율 조회가 완료되었습니다!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAllLoading = false);
        AppSnackBar.showError(context, '시세 일괄 조회 실패: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider); // 계좌 목록 구독
    final accountNamesAsync = ref.watch(accountNameProvider); // 계좌명 목록 구독
    final holdingItemsAsync = ref.watch(stockHoldingItemProvider); // 보유 주식 구독
    final stockItemsAsync = ref.watch(stockItemProvider); // 주식 마스터 구독

    final existingCurrentBalancesAsync = ref.watch(
      monthlyStockBalanceProvider(_selectedYearMonth), // 당월 종목 잔고 구독
    );
    final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth); // 직전 월 계산
    final existingPrevBalancesAsync = ref.watch(
      monthlyStockBalanceProvider(prevYearMonth), // 전월 종목 잔고 구독
    );

    final currentAccountBalancesAsync = ref.watch(
      monthlyStockAccountBalanceProvider(_selectedYearMonth), // 당월 계좌 잔고 구독
    );
    final prevAccountBalancesAsync = ref.watch(
      monthlyStockAccountBalanceProvider(prevYearMonth), // 전월 계좌 잔고 구독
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? '월말내용 수정' : '월말내용 등록',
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
                initialValue: _selectedYearMonth,
                readOnly: _isEditing,
                decoration: const InputDecoration(
                  labelText: '기준월',
                  hintText: 'YYYY-MM',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                onChanged: (val) {
                  if (_isEditing) return; // 수정 모드에서는 변경 불가
                  setState(() {
                    _selectedYearMonth = val.trim(); // 기준월 업데이트
                    _initializedContextKey = null; // 재동기화 유도
                  });
                },
                validator: (val) => val == null || val.trim().isEmpty
                    ? '기준월을 입력해주세요.'
                    : null,
              ),
              const SizedBox(height: 16),
              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) => Text(
                  '계좌 로딩 실패: $err',
                  style: AppTextStyles.body(context, color: Colors.red.shade600),
                ),
                data: (accounts) {
                  final accountNames = accountNamesAsync.value ?? [];
                  final accountNameMap = {
                    for (var an in accountNames) an.id: an,
                  };

                  final stockAccounts = _isEditing
                      ? accounts
                          .where((a) => a.id == widget.editItem!.accountId)
                          .toList() // 수정 모드: 대상 계좌만
                      : accounts
                          .where(
                            (a) =>
                                a.accountType.trim() == '증권' &&
                                a.status == '활동', // 등록 모드: 활성 증권 계좌
                          )
                          .toList();

                  if (stockAccounts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        '등록된 주식 계좌가 없습니다. 계좌 관리에서 주식 계좌를 먼저 추가해 주세요.',
                        style: AppTextStyles.body(context, color: Colors.red),
                      ),
                    );
                  }

                  if (_selectedAccountId == null ||
                      !stockAccounts.any((a) => a.id == _selectedAccountId)) {
                    _selectedAccountId = stockAccounts.first.id; // 기본 계좌 선택
                  }

                  final selectedAccount = stockAccounts.firstWhereOrNull(
                    (a) => a.id == _selectedAccountId, // 현재 선택된 계좌 객체
                  );
                  final selectedAccountName = selectedAccount != null
                      ? accountNameMap[selectedAccount.accountNameId]
                          ?.accountName
                      : null;

                  final isForeign = selectedAccount?.isForeignCurrency ?? false; // 외화 여부
                  final isUpbit = _isUpbitAccount(
                    selectedAccount,
                    selectedAccountName, // 업비트 여부
                  );

                  final currencySuffix = isForeign ? '\$' : '원'; // 입력 단위 접미사
                  String formatSummaryAmount(double value) =>
                      isForeign ? value.toUSD() : value.toWon(); // 요약 포맷

                  final currentAccBalances =
                      currentAccountBalancesAsync.value ?? []; // 당월 계좌 잔고
                  final prevAccBalances = prevAccountBalancesAsync.value ?? []; // 전월 계좌 잔고

                  final currentAccData = currentAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );
                  final prevAccData = prevAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId,
                  );

                  return holdingItemsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, _) => Text(
                      '보유 종목 로딩 실패: $err',
                      style: AppTextStyles.body(
                        context,
                        color: Colors.red.shade600,
                      ),
                    ),
                    data: (holdingItems) {
                      final stockItems = stockItemsAsync.value ?? [];
                      final stockMap = {
                        for (var s in stockItems)
                          s.id!: '${s.itemName} (${s.stockCode})',
                      };

                      final currentBalances =
                          existingCurrentBalancesAsync.value ?? []; // 당월 종목 스냅샷
                      final prevBalances =
                          existingPrevBalancesAsync.value ?? []; // 전월 종목 스냅샷

                      final prevBalanceMap = {
                        for (var b in prevBalances)
                          '${b.accountId}_${b.stockItemId}': b,
                      };

                      final matchedHoldings =
                          _resolveMatchedHoldings(holdingItems); // 보유 종목 필터링
                      final groupedMap =
                          _buildGroupedStockMap(matchedHoldings, prevBalanceMap); // 누적 기준 맵
                      final groupedItems = groupedMap.values.toList();

                      final currentBalanceMap = {
                        for (var b in currentBalances)
                          '${b.accountId}_${b.stockItemId}': b,
                      };

                      // 개수뿐 아니라 금액 합계까지 포함해 데이터 변경 시 재동기화 보장
                      final currentCashSum = currentAccBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.cashBalance,
                      );
                      final prevCashSum = prevAccBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.cashBalance,
                      );
                      final currentValSum = currentBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + (b.quantity * b.currentPrice),
                      );
                      final prevValSum = prevBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + (b.quantity * b.currentPrice),
                      );

                      final editKey = _isEditing
                          ? '${widget.editItem!.id}_${widget.editItem!.quantity}_${widget.editItem!.currentPrice}'
                          : 'new'; // 수정 대상 변경 감지 키
                      final contextKey =
                          '$_selectedYearMonth|$_selectedAccountId|$editKey|$isForeign|$isUpbit|'
                          '${groupedItems.length}|$currentCashSum|$prevCashSum|$currentValSum|$prevValSum';

                      _syncControllersForAccount(
                        contextKey: contextKey,
                        isForeign: isForeign,
                        isUpbit: isUpbit,
                        currentAccData: currentAccData,
                        prevAccData: prevAccData,
                        groupedItems: groupedItems,
                        currentBalanceMap: currentBalanceMap,
                        prevBalanceMap: prevBalanceMap,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedAccountId,
                            decoration: const InputDecoration(
                              labelText: '계좌 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            items: stockAccounts.map((acc) {
                              final institution = acc.financialInstitution;
                              final nameObj = accountNameMap[acc.accountNameId];
                              final nameDisplay =
                                  nameObj?.accountName ?? '계좌';
                              return DropdownMenuItem(
                                value: acc.id,
                                child: Text(
                                  '$institution - $nameDisplay',
                                  style: AppTextStyles.body(context),
                                ),
                              );
                            }).toList(),
                            onChanged: _isEditing
                                ? null
                                : (val) {
                                    setState(() {
                                      _selectedAccountId = val; // 계좌 변경
                                      _initializedContextKey = null; // 재동기화
                                    });
                                  },
                          ),
                          const SizedBox(height: 16),
                          Card(
                            color: Colors.indigo.shade50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.account_balance_wallet,
                                        size: 18,
                                        color: Colors.indigo.shade800,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '계좌 공통 현금, 환율 및 자금 관리',
                                        style: AppTextStyles.body(
                                          context,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigo.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountCashBalanceController,
                                          labelText: '계좌 현금성 잔액(예수금)',
                                          suffixText: currencySuffix,
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller: _exchangeRateController,
                                          labelText: '월말 환율',
                                          hintText: '1350.0',
                                          allowDecimal: true,
                                          useCommaFormatter: false,
                                          fillColor: Colors.white,
                                          suffixIcon: IconButton(
                                            icon: _isExchangeRateLoading
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.cloud_download,
                                                    size: 18,
                                                  ),
                                            onPressed: _isExchangeRateLoading
                                                ? null
                                                : _fetchExchangeRate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountMonthlyDepositController,
                                          labelText: '당월 입금',
                                          suffixText: currencySuffix,
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                          onChanged: (_) =>
                                              _isPrefilledAccDeposit = false, // 사용자 수정 시 프리필 해제
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildRightAlignedNumberField(
                                          controller:
                                              _accountMonthlyWithdrawalController,
                                          labelText: '당월 인출',
                                          suffixText: currencySuffix,
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                          onChanged: (_) =>
                                              _isPrefilledAccWithdrawal = false, // 사용자 수정 시 프리필 해제
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (groupedItems.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                '해당 계좌에 등록된 보유 종목이 없습니다.',
                                style: AppTextStyles.body(context),
                              ),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!_isEditing) ...[
                                  ElevatedButton.icon(
                                    onPressed: _isAllLoading
                                        ? null
                                        : () => _fetchAllPrices(
                                              groupedItems,
                                              stockItems,
                                              isForeign: isForeign,
                                            ),
                                    icon: _isAllLoading
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.flash_on,
                                            size: 16,
                                          ),
                                    label: Text(
                                      _isAllLoading
                                          ? '전체 조회 중...'
                                          : '전체 종목 시세 및 환율 일괄 조회',
                                      style: AppTextStyles.body(
                                        context,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo.shade600,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: groupedItems.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final groupItem = groupedItems[index];
                                    final stockId = groupItem.stockItemId;
                                    final stockName =
                                        stockMap[stockId] ?? '알 수 없는 종목';

                                    final key = '${_selectedAccountId}_$stockId';
                                    final prevData = prevBalanceMap[key];
                                    final isTargetEdit = _isEditing &&
                                        widget.editItem!.stockItemId == stockId;
                                    final isLoading =
                                        _isLoadingPriceMap[key] ?? false;

                                    final qty = _parseFormattedNumber(
                                      _quantityControllers[key]?.text, // 입력 수량
                                    );
                                    final price = _parseFormattedNumber(
                                      _priceControllers[key]?.text, // 입력 현재가
                                    );
                                    final calcBalance = qty * price; // 산출 평가액
                                    final monthlyWithVal = _parseFormattedNumber(
                                      _monthlyWithdrawalControllers[key]?.text, // 입력 매도액
                                    );

                                    final hadPreviousPosition =
                                        (prevData?.quantity ?? 0.0) > 0 ||
                                            (prevData?.balance ?? 0.0) > 0 ||
                                            (isTargetEdit &&
                                                ((widget.editItem!.quantity >
                                                        0) ||
                                                    (widget.editItem!.balance >
                                                        0))); // 전월 보유 이력
                                    final isZeroWithoutSale =
                                        hadPreviousPosition &&
                                            calcBalance == 0 &&
                                            monthlyWithVal == 0; // 해지 확인 대상

                                    return Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    stockName,
                                                    style:
                                                        AppTextStyles.titleMedium(
                                                      context,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed: isLoading
                                                      ? null
                                                      : () =>
                                                          _fetchPriceForStock(
                                                            key,
                                                            stockId,
                                                            stockItems,
                                                            isForeign:
                                                                isForeign,
                                                          ),
                                                  icon: isLoading
                                                      ? const SizedBox(
                                                          width: 12,
                                                          height: 12,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                        )
                                                      : const Icon(
                                                          Icons.cloud_download,
                                                          size: 14,
                                                        ),
                                                  label: Text(
                                                    '시세조회',
                                                    style:
                                                        AppTextStyles.caption(
                                                      context,
                                                    ),
                                                  ),
                                                  style: OutlinedButton.styleFrom(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    minimumSize: Size.zero,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        '누적투자금: ${formatSummaryAmount(groupItem.principal)}',
                                                        style:
                                                            AppTextStyles.caption(
                                                          context,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        '누적배당금: ${formatSummaryAmount(groupItem.totalPayout)}',
                                                        style:
                                                            AppTextStyles.caption(
                                                          context,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '누적매도액: ${formatSummaryAmount(groupItem.totalWithdrawal)}',
                                                    style: AppTextStyles.caption(
                                                      context,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Divider(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                    controller:
                                                        _quantityControllers[
                                                            key]!,
                                                    labelText: '수량',
                                                    suffixText: '주',
                                                    allowDecimal: true,
                                                    onChanged: (_) =>
                                                        setState(() {}),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  flex: 2,
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                    controller:
                                                        _priceControllers[key]!,
                                                    labelText: '주당 현재가',
                                                    suffixText: currencySuffix,
                                                    allowDecimal: true,
                                                    onChanged: (_) =>
                                                        setState(() {}),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                    controller:
                                                        _monthlyPrincipalControllers[
                                                            key]!,
                                                    labelText: '당월투자금',
                                                    suffixText: currencySuffix,
                                                    allowDecimal: true,
                                                    onChanged: (_) =>
                                                        _isPrefilledPrinMap[
                                                            key] = false, // 사용자 수정 시 프리필 해제
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child:
                                                      _buildRightAlignedNumberField(
                                                    controller:
                                                        _monthlyPayoutControllers[
                                                            key]!,
                                                    labelText: '당월배당금',
                                                    suffixText: currencySuffix,
                                                    allowDecimal: true,
                                                    onChanged: (_) =>
                                                        _isPrefilledPayoutMap[
                                                            key] = false, // 사용자 수정 시 프리필 해제
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            _buildRightAlignedNumberField(
                                              controller:
                                                  _monthlyWithdrawalControllers[
                                                      key]!,
                                              labelText: '당월매도액',
                                              suffixText: currencySuffix,
                                              allowDecimal: true,
                                              onChanged: (_) {
                                                _isPrefilledWithMap[key] =
                                                    false; // 사용자 수정 시 프리필 해제
                                                setState(() {});
                                              },
                                            ),
                                            const SizedBox(height: 8),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                '산출 평가액: ${formatSummaryAmount(calcBalance)}',
                                                style: AppTextStyles.number(
                                                  context,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.indigo.shade700,
                                                ),
                                              ),
                                            ),
                                            if (isZeroWithoutSale) ...[
                                              const SizedBox(height: 6),
                                              CheckboxListTile(
                                                dense: true,
                                                contentPadding: EdgeInsets.zero,
                                                controlAffinity:
                                                    ListTileControlAffinity
                                                        .leading,
                                                title: Text(
                                                  '해지 처리 (다음 달부터 입력 목록에서 제외)',
                                                  style: AppTextStyles.caption(
                                                    context,
                                                  ),
                                                ),
                                                value: _terminateCheckedMap[key] ??
                                                    false,
                                                onChanged: (checked) {
                                                  setState(() {
                                                    _terminateCheckedMap[key] =
                                                        checked ?? false;
                                                  });
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveBalances,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isEditing ? '수정하기' : '저장하기',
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

  // 계좌 및 종목별 월말 잔고를 저장
  Future<void> _saveBalances() async {
    if (!(_formKey.currentState?.validate() ?? false)) return; // 폼 검증 실패 시 중단
    if (_selectedAccountId == null) return; // 계좌 미선택 시 중단

    final stockNotifier = ref.read(
      monthlyStockBalanceProvider(_selectedYearMonth).notifier, // 종목 저장 노티파이어
    );
    final accountBalanceNotifier = ref.read(
      monthlyStockAccountBalanceProvider(_selectedYearMonth).notifier, // 계좌 저장 노티파이어
    );
    final holdingItemNotifier = ref.read(stockHoldingItemProvider.notifier); // 보유 종목 노티파이어

    try {
      final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth); // 직전 월
      final currentAccountBalances =
          ref.read(monthlyStockAccountBalanceProvider(_selectedYearMonth)).value ??
              []; // 당월 계좌 잔고 목록
      final prevAccountBalances =
          ref.read(monthlyStockAccountBalanceProvider(prevYearMonth)).value ??
              []; // 전월 계좌 잔고 목록

      final currentAccountBalance = currentAccountBalances.firstWhereOrNull(
        (b) => b.accountId == _selectedAccountId, // 당월 선택 계좌
      );
      final prevAccountBalance = prevAccountBalances.firstWhereOrNull(
        (b) => b.accountId == _selectedAccountId, // 전월 선택 계좌
      );

      final prevPrincipal = prevAccountBalance?.principal ?? 0.0; // 전월 누적 원금
      final fallbackPrincipal = prevPrincipal > 0
          ? prevPrincipal
          : (currentAccountBalance?.principal ?? 0.0); // 기준 누적 원금
      final prevTotalWithdrawal = prevAccountBalance?.totalWithdrawal ?? 0.0; // 전월 누적 인출

      final accountCashBalance = _parseFormattedNumber(
        _accountCashBalanceController.text, // 현금 잔액
      );
      final rawRate = _parseFormattedNumber(_exchangeRateController.text); // 입력 환율
      final exchangeRateVal = rawRate > 0 ? rawRate : 1.0; // 유효 환율(기본 1.0)
      final rawMonthlyDeposit = _parseFormattedNumber(
        _accountMonthlyDepositController.text, // 입력 당월 입금
      );
      final rawMonthlyWithdrawal = _parseFormattedNumber(
        _accountMonthlyWithdrawalController.text, // 입력 당월 인출
      );

      // 전월 값이 프리필된 상태에서 수정 없이 저장할 경우 누적 이중 합산 방지
      final currentMonthlyDeposit = (_isPrefilledAccDeposit &&
              rawMonthlyDeposit ==
                  (prevAccountBalance?.monthlyPrincipal ?? 0.0))
          ? 0.0
          : rawMonthlyDeposit;
      final currentMonthlyWithdrawal = (_isPrefilledAccWithdrawal &&
              rawMonthlyWithdrawal ==
                  (prevAccountBalance?.monthlyWithdrawal ?? 0.0))
          ? 0.0
          : rawMonthlyWithdrawal;

      final finalPrincipal = currentMonthlyDeposit > 0
          ? (fallbackPrincipal + currentMonthlyDeposit)
          : fallbackPrincipal; // 최종 계좌 누적 원금
      final finalTotalWithdrawal =
          prevTotalWithdrawal + currentMonthlyWithdrawal; // 최종 계좌 누적 인출

      final accountBalanceItem = MonthlyStockAccountBalance(
        yearMonth: _selectedYearMonth,
        accountId: _selectedAccountId!,
        cashBalance: accountCashBalance,
        exchangeRate: exchangeRateVal,
        principal: finalPrincipal,
        monthlyPrincipal: currentMonthlyDeposit,
        monthlyWithdrawal: currentMonthlyWithdrawal,
        totalWithdrawal: finalTotalWithdrawal,
      );
      await accountBalanceNotifier.saveBalance(accountBalanceItem); // 계좌 잔고 저장

      final holdingItems = ref.read(stockHoldingItemProvider).value ?? []; // 보유 주식 목록
      final prevBalances =
          ref.read(monthlyStockBalanceProvider(prevYearMonth)).value ?? []; // 전월 종목 스냅샷
      final prevBalanceMap = {
        for (var b in prevBalances) '${b.accountId}_${b.stockItemId}': b, // 전월 맵
      };

      final matchedHoldings = _resolveMatchedHoldings(holdingItems); // 수정 시 해지 종목 포함
      final groupedMap = _buildGroupedStockMap(matchedHoldings, prevBalanceMap); // 누적 맵
      final holdingByStockId = {
        for (var hi in matchedHoldings) hi.stockItemId: hi, // 종목별 보유 객체 맵
      };

      final List<MonthlyStockBalance> itemsToSave = []; // 배치 저장 리스트

      for (var entry in groupedMap.entries) {
        final stockId = entry.key; // 종목 ID
        final groupItem = entry.value; // 누적 기준 데이터
        final key = '${_selectedAccountId}_$stockId'; // 복합 키
        final prevData = prevBalanceMap[key]; // 전월 종목 데이터
        final isTargetEdit =
            _isEditing && widget.editItem!.stockItemId == stockId; // 수정 대상 여부

        final qtyCtrl = _quantityControllers[key]; // 수량 컨트롤러
        final priceCtrl = _priceControllers[key]; // 현재가 컨트롤러
        final monthlyPrinCtrl = _monthlyPrincipalControllers[key]; // 투자금 컨트롤러
        final monthlyPayoutCtrl = _monthlyPayoutControllers[key]; // 배당금 컨트롤러
        final monthlyWithCtrl = _monthlyWithdrawalControllers[key]; // 매도액 컨트롤러

        if (qtyCtrl != null && priceCtrl != null) {
          final qtyVal = _parseFormattedNumber(qtyCtrl.text); // 수량
          final priceVal = _parseFormattedNumber(priceCtrl.text); // 현재가
          final balanceVal = qtyVal * priceVal; // 평가액

          final rawMonthlyPrinVal = _parseFormattedNumber(monthlyPrinCtrl?.text); // 입력 투자금
          final rawMonthlyPayoutVal =
              _parseFormattedNumber(monthlyPayoutCtrl?.text); // 입력 배당금
          final rawMonthlyWithVal = _parseFormattedNumber(monthlyWithCtrl?.text); // 입력 매도액

          // 전월 프리필 미수정 저장 시 누적 이중 합산 방지
          final monthlyPrinVal = ((_isPrefilledPrinMap[key] ?? false) &&
                  rawMonthlyPrinVal == (prevData?.monthlyPrincipal ?? 0.0))
              ? 0.0
              : rawMonthlyPrinVal;
          final monthlyPayoutVal = ((_isPrefilledPayoutMap[key] ?? false) &&
                  rawMonthlyPayoutVal == (prevData?.monthlyPayout ?? 0.0))
              ? 0.0
              : rawMonthlyPayoutVal;
          final monthlyWithVal = ((_isPrefilledWithMap[key] ?? false) &&
                  rawMonthlyWithVal == (prevData?.monthlyWithdrawal ?? 0.0))
              ? 0.0
              : rawMonthlyWithVal;

          final basePrincipal = isTargetEdit
              ? (widget.editItem!.principal - widget.editItem!.monthlyPrincipal)
              : groupItem.principal; // 기준 누적 투자금
          final baseTotalPayout = isTargetEdit
              ? (widget.editItem!.totalPayout - widget.editItem!.monthlyPayout)
              : groupItem.totalPayout; // 기준 누적 배당금
          final baseTotalWithdrawal = isTargetEdit
              ? (widget.editItem!.totalWithdrawal -
                  widget.editItem!.monthlyWithdrawal)
              : groupItem.totalWithdrawal; // 기준 누적 매도액

          final finalStockPrincipal = basePrincipal + monthlyPrinVal; // 최종 누적 투자금
          final finalTotalPayout = baseTotalPayout + monthlyPayoutVal; // 최종 누적 배당금
          final finalTotalWithdrawal = baseTotalWithdrawal + monthlyWithVal; // 최종 누적 매도액

          final hadPreviousPosition = (prevData?.quantity ?? 0.0) > 0 ||
              (prevData?.balance ?? 0.0) > 0 ||
              (isTargetEdit &&
                  ((widget.editItem!.quantity > 0) ||
                      (widget.editItem!.balance > 0))); // 전월 보유 여부
          final isTerminatedByFullSale =
              hadPreviousPosition && balanceVal == 0 && monthlyWithVal > 0; // 전량 매도 해지
          final isTerminatedByCheck = hadPreviousPosition &&
              balanceVal == 0 &&
              monthlyWithVal == 0 &&
              (_terminateCheckedMap[key] ?? false); // 체크박스 해지

          if (qtyVal > 0 ||
              priceVal > 0 ||
              monthlyPrinVal > 0 ||
              monthlyPayoutVal > 0 ||
              monthlyWithVal > 0 ||
              finalStockPrincipal > 0 ||
              isTerminatedByCheck) {
            itemsToSave.add(
              MonthlyStockBalance(
                id: isTargetEdit ? widget.editItem!.id : null,
                yearMonth: _selectedYearMonth,
                accountId: _selectedAccountId!,
                stockItemId: stockId,
                quantity: qtyVal,
                currentPrice: priceVal,
                balance: balanceVal,
                principal: finalStockPrincipal,
                monthlyPrincipal: monthlyPrinVal,
                totalPayout: finalTotalPayout,
                monthlyPayout: monthlyPayoutVal,
                totalWithdrawal: finalTotalWithdrawal,
                monthlyWithdrawal: monthlyWithVal,
                purchaseDate: isTargetEdit
                    ? (widget.editItem!.purchaseDate ?? groupItem.purchaseDate)
                    : groupItem.purchaseDate,
              ),
            );
          }

          final matchedHolding = holdingByStockId[stockId];
          if (matchedHolding != null) {
            if (isTerminatedByFullSale || isTerminatedByCheck) {
              if (matchedHolding.isActive) {
                await holdingItemNotifier.updateStockHoldingItem(
                  matchedHolding.copyWith(isActive: false), // 보유 종목 비활성화
                );
              }
            } else if (_isEditing &&
                (qtyVal > 0 || balanceVal > 0) &&
                !matchedHolding.isActive) {
              await holdingItemNotifier.updateStockHoldingItem(
                matchedHolding.copyWith(isActive: true), // 수정으로 잔액 복구 시 재활성화
              );
            }
          }
        }
      }

      if (itemsToSave.isNotEmpty) {
        await stockNotifier.saveBatchBalances(itemsToSave); // 배치 저장
      }

      if (!mounted) return;
      Navigator.pop(context); // 다이얼로그 닫기
      AppSnackBar.showInfo(
        context,
        _isEditing ? '주식 월말 내역이 수정되었습니다.' : '주식 월말 평가액이 성공적으로 저장되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e'); // 에러 알림
    }
  }
}
