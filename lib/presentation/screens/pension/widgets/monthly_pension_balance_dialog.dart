import 'package:collection/collection.dart'; // firstWhereOrNull 확장 메서드 사용
import 'package:flutter/material.dart'; // Flutter UI 위젯 및 레이아웃
import 'package:flutter/services.dart'; // TextInputFormatter 및 키보드 입력 제한
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Riverpod 상태 관리 연동
import 'package:intl/intl.dart'; // 날짜/숫자 포맷팅

import '../../../../core/utils/app_text_styles.dart'; // 앱 공용 텍스트 스타일
import '../../../../core/utils/number_formatter.dart'; // 통화/콤마 포맷터 및 확장 메서드
import '../../../../core/utils/responsive_extension.dart'; // 반응형 헬퍼(bottomInset 등)
import '../../../../core/widgets/app_snackbar.dart'; // 스낵바 알림 위젯
import '../../../../models/pension/monthly_pension_account_balance.dart'; // 연금 계좌 월말 잔고 모델
import '../../../../models/pension/monthly_pension_balance.dart'; // 연금 상품 월말 잔고 모델
import '../../../../providers/account/account_name_provider.dart'; // 계좌명 프로바이더
import '../../../../providers/account/account_provider.dart'; // 계좌 목록 프로바이더
import '../../../../providers/pension/monthly_pension_account_balance_provider.dart'; // 계좌 월말 잔고 프로바이더
import '../../../../providers/pension/monthly_pension_balance_provider.dart'; // 상품 월말 잔고 프로바이더
import '../../../../providers/pension/pension_holding_product_provider.dart'; // 보유 연금 상품 프로바이더
import '../../../../providers/pension/pension_product_provider.dart'; // 연금 상품 마스터 프로바이더

// 소수점 입력을 허용하면서 정수부에 천 단위 콤마를 붙여주는 포맷터
class _DecimalCommaFormatter extends TextInputFormatter {
  final int? decimalRange; // 허용할 최대 소수점 자릿수(null이면 제한 없음)

  _DecimalCommaFormatter({this.decimalRange}); // 생성자

  // 정수부 문자열을 천 단위 콤마 포맷으로 변환
  String _formatIntegerPart(String intDigits) {
    if (intDigits.isEmpty) return '0'; // 빈 문자열이면 0 반환
    final normalized = intDigits.replaceFirst(RegExp(r'^0+(?=\d)'), ''); // 선행 0 제거
    final parsed = double.tryParse(normalized); // 숫자로 파싱 시도
    if (parsed == null) return normalized; // 파싱 실패 시 원본 반환
    return NumberFormat('#,###').format(parsed); // #,### 형태로 포맷
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue, // 이전 입력값
    TextEditingValue newValue, // 새 입력값
  ) {
    final raw = newValue.text.replaceAll(',', ''); // 기존 콤마 제거
    if (raw.isEmpty) {
      // 모두 지운 경우 빈 상태 반환
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    if (!RegExp(r'^[0-9]*\.?[0-9]*$').hasMatch(raw)) {
      // 숫자/소수점 외 문자 입력 시 이전 값 유지
      return oldValue;
    }

    String intPart = raw; // 정수부 기본값
    String? fracPart; // 소수부
    final hasDot = raw.contains('.'); // 소수점 포함 여부

    if (hasDot) {
      final parts = raw.split('.'); // 소수점 기준 분리
      intPart = parts[0]; // 정수부
      fracPart = parts.length > 1 ? parts[1] : ''; // 소수부
      if (decimalRange != null && fracPart.length > decimalRange!) {
        fracPart = fracPart.substring(0, decimalRange!); // 자릿수 제한 적용
      }
    }

    if (intPart.isEmpty && hasDot) {
      intPart = '0'; // ".5" 입력 시 "0.5"로 보정
    }

    final formattedInt = intPart.isEmpty ? '' : _formatIntegerPart(intPart); // 정수부 콤마 적용
    final formattedText =
        hasDot ? '$formattedInt.${fracPart ?? ''}' : formattedInt; // 최종 문자열 조합

    return TextEditingValue(
      text: formattedText, // 포맷된 텍스트
      selection: TextSelection.collapsed(offset: formattedText.length), // 커서를 끝으로 이동
    );
  }
}

// 연금 월말 잔고 등록/수정 다이얼로그 위젯
class MonthlyPensionBalanceDialog extends ConsumerStatefulWidget {
  final String yearMonth; // 기본 기준월(YYYY-MM)
  final MonthlyPensionBalance? editItem; // 수정 대상 항목(신규 등록 시 null)

  const MonthlyPensionBalanceDialog({
    super.key,
    required this.yearMonth,
    this.editItem,
  });

  @override
  ConsumerState<MonthlyPensionBalanceDialog> createState() =>
      _MonthlyPensionBalanceDialogState();
}

class _MonthlyPensionBalanceDialogState
    extends ConsumerState<MonthlyPensionBalanceDialog> {
  late String _selectedYearMonth; // 현재 선택된 기준월
  String? _selectedAccountId; // 현재 선택된 연금 계좌 ID
  String? _initializedContextKey; // 컨트롤러가 마지막으로 동기화된 컨텍스트 키

  final Map<String, TextEditingController> _balanceControllers = {}; // 상품별 당월 평가액 컨트롤러
  final Map<String, TextEditingController> _quantityControllers = {}; // 상품별 환매좌수 컨트롤러
  final Map<String, TextEditingController> _basePriceControllers = {}; // 상품별 환매기준가 컨트롤러
  final Map<String, TextEditingController> _monthlyPrincipalControllers = {}; // 상품별 당월 입금액 컨트롤러
  final Map<String, TextEditingController> _monthlySaleControllers = {}; // 상품별 당월 매도액 컨트롤러
  final Map<String, bool> _terminateCheckedMap = {}; // 상품별 해지 체크 상태

  final Map<String, bool> _isPrefilledPrinMap = {}; // 상품별 당월 입금액 전월 프리필 여부
  final Map<String, bool> _isPrefilledSaleMap = {}; // 상품별 당월 매도액 전월 프리필 여부
  bool _isPrefilledAccPrin = false; // 계좌 당월 입금액 전월 프리필 여부
  bool _isPrefilledAccWithdrawal = false; // 계좌 당월 인출액 전월 프리필 여부

  final TextEditingController _accountCashBalanceController =
      TextEditingController(); // 계좌 현금성 잔액 컨트롤러
  final TextEditingController _accountMonthlyPrincipalController =
      TextEditingController(); // 계좌 당월 입금액 컨트롤러
  final TextEditingController _accountMonthlyWithdrawalController =
      TextEditingController(); // 계좌 당월 인출액 컨트롤러

  final _formKey = GlobalKey<FormState>(); // 폼 유효성 검증 키

  bool get _isEditing => widget.editItem != null; // 수정 모드 여부

  @override
  void initState() {
    super.initState();
    _selectedYearMonth = widget.editItem?.yearMonth ?? widget.yearMonth; // 초기 기준월 설정
    _selectedAccountId = widget.editItem?.accountId; // 초기 계좌 ID 설정
  }

  @override
  void dispose() {
    _disposeProductControllers(); // 상품별 컨트롤러 해제
    _accountCashBalanceController.dispose(); // 계좌 현금 컨트롤러 해제
    _accountMonthlyPrincipalController.dispose(); // 계좌 입금 컨트롤러 해제
    _accountMonthlyWithdrawalController.dispose(); // 계좌 인출 컨트롤러 해제
    super.dispose();
  }

  // 상품별 컨트롤러 및 프리필 맵 정리
  void _disposeProductControllers() {
    for (var c in _balanceControllers.values) {
      c.dispose(); // 평가액 컨트롤러 dispose
    }
    for (var c in _quantityControllers.values) {
      c.dispose(); // 환매좌수 컨트롤러 dispose
    }
    for (var c in _basePriceControllers.values) {
      c.dispose(); // 환매기준가 컨트롤러 dispose
    }
    for (var c in _monthlyPrincipalControllers.values) {
      c.dispose(); // 당월 입금 컨트롤러 dispose
    }
    for (var c in _monthlySaleControllers.values) {
      c.dispose(); // 당월 매도 컨트롤러 dispose
    }
    _balanceControllers.clear(); // 맵 초기화
    _quantityControllers.clear(); // 맵 초기화
    _basePriceControllers.clear(); // 맵 초기화
    _monthlyPrincipalControllers.clear(); // 맵 초기화
    _monthlySaleControllers.clear(); // 맵 초기화
    _terminateCheckedMap.clear(); // 해지 체크 맵 초기화
    _isPrefilledPrinMap.clear(); // 입금 프리필 플래그 초기화
    _isPrefilledSaleMap.clear(); // 매도 프리필 플래그 초기화
  }

  // 기준월(YYYY-MM)의 직전 월 계산
  String _getPreviousYearMonth(String ym) {
    try {
      final parts = ym.split('-'); // 연/월 분리
      int year = int.parse(parts[0]); // 연도
      int month = int.parse(parts[1]); // 월
      DateTime lastMonthDate = DateTime(year, month - 1, 1); // 전월 1일 생성
      return DateFormat('yyyy-MM').format(lastMonthDate); // YYYY-MM 반환
    } catch (_) {
      return ym; // 파싱 실패 시 원본 반환
    }
  }

  // 숫자를 화면 표시용 콤마 문자열로 변환(0이면 '0')
  String _formatNumberOrZero(double value, {int? decimalDigits}) {
    if (value == 0) return '0'; // 0 처리
    if (value % 1 != 0) {
      // 소수점 값이 있는 경우
      if (decimalDigits == null) {
        final rawStr = value.toString(); // 원본 소수 문자열
        final parts = rawStr.split('.'); // 정수/소수 분리
        final intPart = double.tryParse(parts[0]) ?? 0; // 정수부 파싱
        final formattedInt = NumberFormat('#,###').format(intPart); // 정수부 콤마
        return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt; // 재조합
      }
      if (decimalDigits > 0) {
        final formatter = NumberFormat('#,##0.${'#' * decimalDigits}'); // 지정 소수 자릿수
        return formatter.format(value); // 포맷 반환
      }
    }
    return value.round().toCommaString(); // 정수 반올림 후 콤마
  }

  // 콤마가 포함된 문자열을 double로 파싱
  double _parseFormattedNumber(String? text) {
    if (text == null) return 0.0; // null 방어
    final cleaned = text.replaceAll(',', '').trim(); // 콤마/공백 제거
    if (cleaned.isEmpty || cleaned == '.') return 0.0; // 빈 값 방어
    return double.tryParse(cleaned) ?? 0.0; // 파싱 실패 시 0.0
  }

  // 수정 모드에서는 해지(isActive == false) 상품도 포함해 매칭
  List<dynamic> _resolveMatchedHoldings(List<dynamic> holdingProducts) {
    if (_isEditing) {
      return holdingProducts
          .where(
            (hp) =>
                hp.accountId == widget.editItem!.accountId &&
                hp.productId == widget.editItem!.productId,
          )
          .toList(); // 수정 대상 상품만 반환
    }
    return holdingProducts
        .where((hp) => hp.accountId == _selectedAccountId && hp.isActive)
        .toList(); // 등록 모드: 활성 보유 상품만 반환
  }

  // 선택된 계좌/기준월 기준으로 계좌 및 상품 컨트롤러를 동기화
  void _syncControllersForAccount({
    required String contextKey, // 변경 감지 키
    required MonthlyPensionAccountBalance? currentAccData, // 당월 계좌 잔고
    required MonthlyPensionAccountBalance? prevAccData, // 전월 계좌 잔고
    required List<dynamic> matchedHoldings, // 계좌의 보유 상품 목록
    required Map<String, MonthlyPensionBalance> currentBalanceMap, // 당월 상품 잔고 맵
    required Map<String, MonthlyPensionBalance> prevBalanceMap, // 전월 상품 잔고 맵
  }) {
    if (_initializedContextKey == contextKey) return; // 동일 컨텍스트면 재초기화 생략
    _initializedContextKey = contextKey; // 새 컨텍스트 기록

    _disposeProductControllers(); // 기존 상품 컨트롤러 정리

    final isNewMonthAccount = !_isEditing && currentAccData == null; // 신규 달 계좌 여부

    // 당월 값이 없으면 전월 현금성 잔액으로 폴백
    final initialCash =
        currentAccData?.cashBalance ?? prevAccData?.cashBalance ?? 0.0;

    // 수정 모드는 수정 항목 값, 신규/당월 없음이면 전월 입금액으로 폴백
    final initialMonthlyPrincipal = _isEditing
        ? (widget.editItem?.monthlyPrincipal ?? 0.0)
        : (currentAccData?.monthlyPrincipal ??
            prevAccData?.monthlyPrincipal ??
            0.0);

    // 수정 모드는 0, 신규/당월 없음이면 전월 인출액으로 폴백
    final initialMonthlyWithdrawal = _isEditing
        ? 0.0
        : (currentAccData?.monthlyWithdrawal ??
            prevAccData?.monthlyWithdrawal ??
            0.0);

    // 전월 입금액/인출액이 프리필되었는지 기록(미수정 저장 시 이중 누적 방지용)
    _isPrefilledAccPrin =
        isNewMonthAccount && (prevAccData?.monthlyPrincipal ?? 0.0) > 0;
    _isPrefilledAccWithdrawal =
        isNewMonthAccount && (prevAccData?.monthlyWithdrawal ?? 0.0) > 0;

    _accountCashBalanceController.text = _formatNumberOrZero(initialCash); // 현금 초기값
    _accountMonthlyPrincipalController.text =
        _formatNumberOrZero(initialMonthlyPrincipal); // 계좌 입금 초기값
    _accountMonthlyWithdrawalController.text =
        _formatNumberOrZero(initialMonthlyWithdrawal); // 계좌 인출 초기값

    for (final hp in matchedHoldings) {
      final prodId = hp.productId as String; // 상품 ID
      final key = '${_selectedAccountId}_$prodId'; // 계좌+상품 복합 키
      final currentData = currentBalanceMap[key]; // 당월 상품 데이터
      final prevData = prevBalanceMap[key]; // 전월 상품 데이터
      final isTargetEdit = _isEditing && widget.editItem!.productId == prodId; // 수정 대상 여부
      final isNewMonthProduct = !isTargetEdit && currentData == null; // 신규 달 상품 여부

      final initialBalance = isTargetEdit
          ? widget.editItem!.balance
          : (currentData?.balance ?? prevData?.balance ?? 0.0); // 당월/전월 평가액
      final initialMonthlyPrin = isTargetEdit
          ? widget.editItem!.monthlyPrincipal
          : (currentData?.monthlyPrincipal ?? prevData?.monthlyPrincipal ?? 0.0); // 당월/전월 입금액
      final initialMonthlySale = isTargetEdit
          ? widget.editItem!.monthlySale
          : (currentData?.monthlySale ?? prevData?.monthlySale ?? 0.0); // 당월/전월 매도액

      _isPrefilledPrinMap[key] =
          isNewMonthProduct && (prevData?.monthlyPrincipal ?? 0.0) > 0; // 상품 입금 프리필 여부
      _isPrefilledSaleMap[key] =
          isNewMonthProduct && (prevData?.monthlySale ?? 0.0) > 0; // 상품 매도 프리필 여부

      _balanceControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialBalance), // 평가액 컨트롤러 생성
      );
      _quantityControllers[key] = TextEditingController(text: '0'); // 환매좌수 기본 0
      _basePriceControllers[key] = TextEditingController(text: '0'); // 환매기준가 기본 0
      _monthlyPrincipalControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialMonthlyPrin), // 상품 입금 컨트롤러 생성
      );
      _monthlySaleControllers[key] = TextEditingController(
        text: _formatNumberOrZero(initialMonthlySale), // 상품 매도 컨트롤러 생성
      );
      _terminateCheckedMap[key] = false; // 해지 체크 기본값
    }
  }

  // 천 단위 콤마가 적용된 숫자 입력 필드 생성 헬퍼
  Widget _buildCommaNumberField({
    required TextEditingController controller,
    required String labelText,
    String hintText = '0',
    String? suffixText,
    bool enabled = true,
    bool allowDecimal = true,
    int? decimalPlaces,
    Color? fillColor,
    ValueChanged<String>? onChanged,
  }) {
    final formatters = <TextInputFormatter>[
      if (!allowDecimal) ...[
        FilteringTextInputFormatter.digitsOnly, // 정수만 허용
        ThousandsSeparatorInputFormatter(), // 정수 콤마 포맷터
      ] else
        _DecimalCommaFormatter(decimalRange: decimalPlaces), // 소수 허용 콤마 포맷터
    ];

    return TextFormField(
      controller: controller, // 연결 컨트롤러
      enabled: enabled, // 활성 여부
      textAlign: TextAlign.right, // 금액 우측 정렬
      keyboardType: allowDecimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number, // 숫자 키보드
      inputFormatters: formatters, // 입력 포맷터 적용
      decoration: InputDecoration(
        labelText: labelText, // 라벨
        hintText: hintText, // 힌트
        suffixText: suffixText, // 단위 접미사
        border: const OutlineInputBorder(), // 외곽선 테두리
        isDense: true, // 컴팩트 높이
        filled: fillColor != null || !enabled, // 배경 채움 여부
        fillColor: fillColor ?? (!enabled ? Colors.grey.shade100 : null), // 배경색
      ),
      onChanged: onChanged, // 변경 콜백
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountProvider); // 계좌 목록 구독
    final accountNamesAsync = ref.watch(accountNameProvider); // 계좌명 목록 구독
    final holdingProductsAsync = ref.watch(pensionHoldingProductProvider); // 보유 상품 구독
    final pensionProductsAsync = ref.watch(pensionProductProvider); // 상품 마스터 구독

    final existingCurrentBalancesAsync = ref.watch(
      monthlyPensionBalanceProvider(_selectedYearMonth), // 당월 상품 잔고 구독
    );
    final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth); // 직전 월 계산
    final existingPrevBalancesAsync = ref.watch(
      monthlyPensionBalanceProvider(prevYearMonth), // 전월 상품 잔고 구독
    );

    final currentAccountBalancesAsync = ref.watch(
      monthlyPensionAccountBalanceProvider(_selectedYearMonth), // 당월 계좌 잔고 구독
    );
    final prevAccountBalancesAsync = ref.watch(
      monthlyPensionAccountBalanceProvider(prevYearMonth), // 전월 계좌 잔고 구독
    );

    return Container(
      width: double.infinity, // 가로 전체 사용
      padding: EdgeInsets.fromLTRB(20, 20, 20, context.bottomInset + 20), // 키보드 인셋 반영 패딩
      child: SingleChildScrollView(
        child: Form(
          key: _formKey, // 폼 키
          child: Column(
            mainAxisSize: MainAxisSize.min, // 내용 높이만큼 축소
            crossAxisAlignment: CrossAxisAlignment.start, // 좌측 정렬
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // 양 끝 배치
                children: [
                  Text(
                    _isEditing ? '월말내용 수정' : '월말내용 등록', // 다이얼로그 제목
                    style: AppTextStyles.titleMedium(
                      context,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close), // 닫기 아이콘
                    onPressed: () => Navigator.pop(context), // 다이얼로그 닫기
                  ),
                ],
              ),
              const Divider(), // 제목 하단 구분선
              const SizedBox(height: 12),

              TextFormField(
                initialValue: _selectedYearMonth, // 기준월 초기값
                readOnly: _isEditing, // 수정 모드에서는 변경 불가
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
                  if (_isEditing) return; // 수정 모드 무시
                  setState(() {
                    _selectedYearMonth = val.trim(); // 기준월 갱신
                    _initializedContextKey = null; // 컨트롤러 재동기화 유도
                  });
                },
                validator: (val) =>
                    val == null || val.trim().isEmpty ? '기준월을 입력해주세요.' : null, // 필수 검증
              ),
              const SizedBox(height: 16),

              accountsAsync.when(
                loading: () => const LinearProgressIndicator(), // 계좌 로딩 표시
                error: (err, _) => Text(
                  '계좌 로딩 실패: $err', // 에러 메시지
                  style: AppTextStyles.body(context, color: Colors.red.shade600),
                ),
                data: (accounts) {
                  final accountNames = accountNamesAsync.value ?? []; // 계좌명 리스트
                  final accountNameMap = {
                    for (var an in accountNames) an.id: an, // ID -> 계좌명 맵
                  };

                  final pensionAccounts = _isEditing
                      ? accounts
                          .where((a) => a.id == widget.editItem!.accountId)
                          .toList() // 수정 모드: 해당 계좌만
                      : accounts
                          .where(
                            (a) =>
                                (a.accountType.trim().contains('연금') ||
                                    a.accountType.trim().contains('IRP') ||
                                    a.accountType.trim().contains('DC')) &&
                                a.status == '활동', // 등록 모드: 활성 연금 계좌
                          )
                          .toList();

                  if (pensionAccounts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        '등록된 연금 계좌가 없습니다. 계좌 관리에서 연금 계좌를 먼저 추가해 주세요.',
                        style: AppTextStyles.body(
                          context,
                          color: Colors.red.shade600,
                        ),
                      ),
                    );
                  }

                  if (_selectedAccountId == null ||
                      !pensionAccounts.any((a) => a.id == _selectedAccountId)) {
                    _selectedAccountId = pensionAccounts.first.id; // 기본 계좌 선택
                  }

                  final currentAccBalances =
                      currentAccountBalancesAsync.value ?? []; // 당월 계좌 잔고 목록
                  final prevAccBalances = prevAccountBalancesAsync.value ?? []; // 전월 계좌 잔고 목록

                  final currentAccData = currentAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId, // 당월 선택 계좌 잔고
                  );
                  final prevAccData = prevAccBalances.firstWhereOrNull(
                    (b) => b.accountId == _selectedAccountId, // 전월 선택 계좌 잔고
                  );

                  return holdingProductsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(), // 보유 상품 로딩 표시
                    ),
                    error: (err, _) => Text(
                      '보유 상품 로딩 실패: $err',
                      style: AppTextStyles.body(
                        context,
                        color: Colors.red.shade600,
                      ),
                    ),
                    data: (holdingProducts) {
                      final pensionProducts = pensionProductsAsync.value ?? []; // 상품 마스터
                      final productMap = {
                        for (var p in pensionProducts) p.id!: p.productName, // ID -> 상품명 맵
                      };

                      final currentBalances =
                          existingCurrentBalancesAsync.value ?? []; // 당월 상품 잔고
                      final prevBalances =
                          existingPrevBalancesAsync.value ?? []; // 전월 상품 잔고

                      final currentBalanceMap = {
                        for (var b in currentBalances)
                          '${b.accountId}_${b.productId}': b, // 당월 맵
                      };
                      final prevBalanceMap = {
                        for (var b in prevBalances)
                          '${b.accountId}_${b.productId}': b, // 전월 맵
                      };

                      final matchedHoldings =
                          _resolveMatchedHoldings(holdingProducts); // 수정 시 해지 상품 포함

                      final currentCashSum = currentAccBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.cashBalance,
                      ); // 당월 현금 합계
                      final prevCashSum = prevAccBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.cashBalance,
                      ); // 전월 현금 합계
                      final currentBalSum = currentBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.balance,
                      ); // 당월 평가액 합계
                      final prevBalSum = prevBalances.fold<double>(
                        0.0,
                        (sum, b) => sum + b.balance,
                      ); // 전월 평가액 합계

                      final editKey = _isEditing
                          ? '${widget.editItem!.id}_${widget.editItem!.balance}'
                          : 'new'; // 수정 대상 변경 감지 키
                      final contextKey =
                          '$_selectedYearMonth|$_selectedAccountId|$editKey|${matchedHoldings.length}|'
                          '$currentCashSum|$prevCashSum|$currentBalSum|$prevBalSum';

                      _syncControllersForAccount(
                        contextKey: contextKey,
                        currentAccData: currentAccData,
                        prevAccData: prevAccData,
                        matchedHoldings: matchedHoldings,
                        currentBalanceMap: currentBalanceMap,
                        prevBalanceMap: prevBalanceMap,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedAccountId, // 선택된 계좌
                            decoration: const InputDecoration(
                              labelText: '연금 계좌 선택',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            items: pensionAccounts.map((acc) {
                              final institution = acc.financialInstitution; // 금융기관명
                              final nameObj =
                                  accountNameMap[acc.accountNameId]; // 계좌명 객체
                              final nameDisplay =
                                  nameObj?.accountName ?? '계좌'; // 표시명
                              return DropdownMenuItem(
                                value: acc.id,
                                child: Text('$institution - $nameDisplay'),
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
                            color: Colors.indigo.shade50, // 계좌 공통 카드 배경
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: Colors.indigo.shade200),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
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
                                      Expanded(
                                        child: Text(
                                          '계좌 공통 현금성 자산 및 입금/인출 관리',
                                          style: AppTextStyles.body(
                                            context,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade900,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountCashBalanceController,
                                          labelText: '계좌 현금성 잔액 (예수금)',
                                          suffixText: '원',
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountMonthlyPrincipalController,
                                          labelText: '당월 계좌 입금액',
                                          suffixText: '원',
                                          allowDecimal: true,
                                          fillColor: Colors.white,
                                          onChanged: (_) =>
                                              _isPrefilledAccPrin = false, // 사용자 수정 시 프리필 해제
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCommaNumberField(
                                          controller:
                                              _accountMonthlyWithdrawalController,
                                          labelText: '당월 계좌 인출액 (중도인출·연금지급)',
                                          suffixText: '원',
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

                          Text(
                            '보유 상품별 상세 입력',
                            style: AppTextStyles.titleMedium(
                              context,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          if (matchedHoldings.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                '해당 연금 계좌에 등록된 보유 상품이 없습니다.',
                                style: AppTextStyles.body(context),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: matchedHoldings.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final hp = matchedHoldings[index]; // 보유 상품
                                final prodId = hp.productId as String; // 상품 ID
                                final productName =
                                    productMap[prodId] ?? '알 수 없는 상품'; // 상품명

                                final key = '${_selectedAccountId}_$prodId'; // 복합 키
                                final currentData = currentBalanceMap[key]; // 당월 잔고
                                final prevData = prevBalanceMap[key]; // 전월 잔고
                                final isTargetEdit = _isEditing &&
                                    widget.editItem!.productId == prodId; // 수정 대상 여부

                                final qtyCtrl = _quantityControllers[key]!; // 환매좌수 컨트롤러
                                final basePriceCtrl =
                                    _basePriceControllers[key]!; // 환매기준가 컨트롤러
                                final balCtrl = _balanceControllers[key]!; // 평가액 컨트롤러
                                final monthlyPrinCtrl =
                                    _monthlyPrincipalControllers[key]!; // 입금액 컨트롤러
                                final monthlySaleCtrl =
                                    _monthlySaleControllers[key]!; // 매도액 컨트롤러

                                final qty = _parseFormattedNumber(qtyCtrl.text); // 좌수
                                final basePrice =
                                    _parseFormattedNumber(basePriceCtrl.text); // 기준가
                                final calculatedSaleAmount =
                                    (qty > 0 && basePrice > 0)
                                        ? ((qty * basePrice) / 1000.0)
                                            .truncateToDouble()
                                        : 0.0; // 환매 산출액(소수점 절사)
                                final hasRedemptionCalc =
                                    calculatedSaleAmount > 0; // 좌수/기준가 입력 여부

                                final currentBalanceVal =
                                    _parseFormattedNumber(balCtrl.text); // 현재 입력 평가액
                                final effectiveMonthlySale = hasRedemptionCalc
                                    ? calculatedSaleAmount
                                    : _parseFormattedNumber(
                                        monthlySaleCtrl.text,
                                      ).truncateToDouble(); // 실효 당월 매도액(절사)

                                final hadPreviousPosition =
                                    (prevData?.balance ?? 0.0) > 0 ||
                                    (isTargetEdit &&
                                        widget.editItem!.balance > 0); // 전월 보유 이력
                                final isZeroWithoutSale = hadPreviousPosition &&
                                    currentBalanceVal == 0 &&
                                    effectiveMonthlySale == 0; // 해지 확인 대상

                                final cumulativePrincipal = isTargetEdit
                                    ? widget.editItem!.principal
                                    : (currentData?.principal ??
                                        prevData?.principal ??
                                        0.0); // 누적원금 표시
                                final cumulativeSale = isTargetEdit
                                    ? widget.editItem!.totalSale
                                    : (currentData?.totalSale ??
                                        prevData?.totalSale ??
                                        0.0); // 누적환매액 표시

                                return Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          style: AppTextStyles.titleMedium(
                                            context,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '누적원금: ${cumulativePrincipal.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              '누적환매액: ${cumulativeSale.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.grey.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Divider(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: qtyCtrl,
                                                labelText: '환매좌수',
                                                hintText: '0',
                                                allowDecimal: true,
                                                onChanged: (_) =>
                                                    setState(() {}),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: basePriceCtrl,
                                                labelText: '환매기준가',
                                                hintText: '0',
                                                allowDecimal: true,
                                                onChanged: (_) =>
                                                    setState(() {}),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (hasRedemptionCalc) ...[
                                          const SizedBox(height: 4),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              '환매 산출액: ${calculatedSaleAmount.toWon()}',
                                              style: AppTextStyles.caption(
                                                context,
                                                color: Colors.indigo.shade700,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: balCtrl,
                                                labelText: '당월 평가액 (직접입력)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                                onChanged: (_) =>
                                                    setState(() {}),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: monthlySaleCtrl,
                                                enabled: !hasRedemptionCalc,
                                                labelText: '당월 매도액 (환매액)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                                onChanged: (_) {
                                                  _isPrefilledSaleMap[key] =
                                                      false; // 사용자 수정 시 프리필 해제
                                                  setState(() {});
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildCommaNumberField(
                                                controller: monthlyPrinCtrl,
                                                labelText: '당월 입금액 (추가원금)',
                                                hintText: '0',
                                                suffixText: '원',
                                                allowDecimal: true,
                                                onChanged: (_) =>
                                                    _isPrefilledPrinMap[key] =
                                                        false, // 사용자 수정 시 프리필 해제
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (isZeroWithoutSale) ...[
                                          const SizedBox(height: 6),
                                          CheckboxListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            controlAffinity:
                                                ListTileControlAffinity.leading,
                                            title: Text(
                                              '해지 처리 (다음 달부터 입력 목록에서 제외)',
                                              style: AppTextStyles.caption(
                                                context,
                                              ),
                                            ),
                                            value:
                                                _terminateCheckedMap[key] ??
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
                  onPressed: _saveBalances, // 저장 실행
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

  // 계좌 및 상품별 월말 잔고를 저장
  Future<void> _saveBalances() async {
    if (!(_formKey.currentState?.validate() ?? false)) return; // 폼 검증 실패 시 중단
    if (_selectedAccountId == null) return; // 계좌 미선택 시 중단

    final pensionNotifier = ref.read(
      monthlyPensionBalanceProvider(_selectedYearMonth).notifier, // 상품 저장 노티파이어
    );
    final accountBalanceNotifier = ref.read(
      monthlyPensionAccountBalanceProvider(_selectedYearMonth).notifier, // 계좌 저장 노티파이어
    );
    final holdingProductNotifier = ref.read(
      pensionHoldingProductProvider.notifier, // 보유 상품 갱신 노티파이어
    );

    try {
      final prevYearMonth = _getPreviousYearMonth(_selectedYearMonth); // 직전 월
      final prevAccountBalances = ref.read(
            monthlyPensionAccountBalanceProvider(prevYearMonth),
          ).value ??
          []; // 전월 계좌 잔고 목록

      final prevAccountBalance = prevAccountBalances.firstWhereOrNull(
        (b) => b.accountId == _selectedAccountId, // 전월 계좌 잔고
      );
      final prevAccountPrincipal = prevAccountBalance?.principal ?? 0.0; // 전월 누적 원금
      final prevTotalWithdrawal = prevAccountBalance?.totalWithdrawal ?? 0.0; // 전월 누적 인출

      final accountCashBalance = _parseFormattedNumber(
        _accountCashBalanceController.text, // 현금 잔액
      );
      final rawMonthlyPrincipal = _parseFormattedNumber(
        _accountMonthlyPrincipalController.text, // 입력된 당월 계좌 입금
      );
      final rawMonthlyWithdrawal = _parseFormattedNumber(
        _accountMonthlyWithdrawalController.text, // 입력된 당월 계좌 인출
      );

      // 전월 값이 프리필된 상태에서 수정 없이 저장할 경우 누적 이중 합산 방지
      final currentMonthlyPrincipal = (_isPrefilledAccPrin &&
              rawMonthlyPrincipal ==
                  (prevAccountBalance?.monthlyPrincipal ?? 0.0))
          ? 0.0
          : rawMonthlyPrincipal;
      final currentMonthlyWithdrawal = (_isPrefilledAccWithdrawal &&
              rawMonthlyWithdrawal ==
                  (prevAccountBalance?.monthlyWithdrawal ?? 0.0))
          ? 0.0
          : rawMonthlyWithdrawal;

      final finalAccountPrincipal =
          prevAccountPrincipal + currentMonthlyPrincipal; // 당월 계좌 누적 원금
      final finalTotalWithdrawal =
          prevTotalWithdrawal + currentMonthlyWithdrawal; // 당월 계좌 누적 인출

      final accountBalanceItem = MonthlyPensionAccountBalance(
        yearMonth: _selectedYearMonth,
        accountId: _selectedAccountId!,
        cashBalance: accountCashBalance,
        principal: finalAccountPrincipal,
        monthlyPrincipal: currentMonthlyPrincipal,
        monthlyWithdrawal: currentMonthlyWithdrawal,
        totalWithdrawal: finalTotalWithdrawal,
      );
      await accountBalanceNotifier.saveBalance(accountBalanceItem); // 계좌 잔고 저장

      final holdingProducts =
          ref.read(pensionHoldingProductProvider).value ?? []; // 보유 상품 목록

      final prevBalances =
          ref.read(monthlyPensionBalanceProvider(prevYearMonth)).value ?? []; // 전월 상품 잔고
      final prevBalanceMap = {
        for (var b in prevBalances) '${b.accountId}_${b.productId}': b, // 전월 맵
      };

      final matchedHoldings =
          _resolveMatchedHoldings(holdingProducts); // 수정 시 해지 상품 포함

      final List<MonthlyPensionBalance> itemsToSave = []; // 배치 저장 리스트

      for (var hp in matchedHoldings) {
        final prodId = hp.productId as String; // 상품 ID
        final key = '${_selectedAccountId}_$prodId'; // 복합 키
        final prevData = prevBalanceMap[key]; // 전월 상품 잔고
        final isTargetEdit =
            _isEditing && widget.editItem!.productId == prodId; // 수정 대상 여부

        final qty = _parseFormattedNumber(_quantityControllers[key]?.text); // 환매좌수
        final basePrice = _parseFormattedNumber(
          _basePriceControllers[key]?.text, // 환매기준가
        );
        final calculatedSale = (qty > 0 && basePrice > 0)
            ? ((qty * basePrice) / 1000.0).truncateToDouble()
            : 0.0; // 환매 산출액(소수점 절사)

        final finalBalance = _parseFormattedNumber(
          _balanceControllers[key]?.text, // 당월 평가액
        );

        final enteredSale = _parseFormattedNumber(
          _monthlySaleControllers[key]?.text, // 입력된 당월 매도액
        ).truncateToDouble(); // 직접 입력 매도액 절사
        final rawMonthlySaleVal =
            calculatedSale > 0 ? calculatedSale : enteredSale; // 실효 매도액 후보

        final rawMonthlyPrinVal = _parseFormattedNumber(
          _monthlyPrincipalControllers[key]?.text, // 입력된 당월 입금액 후보
        );

        // 상품별 전월 프리필 미수정 저장 시 누적 이중 합산 방지 + DB 저장용 소수점 절사
        final monthlySaleVal = (calculatedSale == 0 &&
                (_isPrefilledSaleMap[key] ?? false) &&
                rawMonthlySaleVal == (prevData?.monthlySale ?? 0.0))
            ? 0.0
            : rawMonthlySaleVal.truncateToDouble();
        final monthlyPrinVal = ((_isPrefilledPrinMap[key] ?? false) &&
                rawMonthlyPrinVal == (prevData?.monthlyPrincipal ?? 0.0))
            ? 0.0
            : rawMonthlyPrinVal;

        final basePrincipal = isTargetEdit
            ? (widget.editItem!.principal - widget.editItem!.monthlyPrincipal)
            : (prevData?.principal ?? 0.0); // 기준 누적 원금
        final baseTotalSale = isTargetEdit
            ? (widget.editItem!.totalSale - widget.editItem!.monthlySale)
            : (prevData?.totalSale ?? 0.0); // 기준 누적 매도액

        final finalPrincipal = basePrincipal + monthlyPrinVal; // 최종 누적 원금
        final finalTotalSale = baseTotalSale + monthlySaleVal; // 최종 누적 매도액

        final hadPreviousPosition = (prevData?.balance ?? 0.0) > 0 ||
            (isTargetEdit && widget.editItem!.balance > 0); // 전월 보유 여부
        final isTerminatedByFullSale =
            hadPreviousPosition && finalBalance == 0 && monthlySaleVal > 0; // 전량 매도 해지
        final isTerminatedByCheck = hadPreviousPosition &&
            finalBalance == 0 &&
            monthlySaleVal == 0 &&
            (_terminateCheckedMap[key] ?? false); // 체크박스 해지

        if (finalBalance > 0 ||
            monthlySaleVal > 0 ||
            monthlyPrinVal > 0 ||
            finalPrincipal > 0 ||
            isTerminatedByCheck) {
          itemsToSave.add(
            MonthlyPensionBalance(
              id: isTargetEdit ? widget.editItem!.id : null,
              yearMonth: _selectedYearMonth,
              accountId: _selectedAccountId!,
              productId: prodId,
              balance: finalBalance,
              principal: finalPrincipal,
              monthlyPrincipal: monthlyPrinVal,
              totalSale: finalTotalSale,
              monthlySale: monthlySaleVal,
            ),
          );
        }

        if (isTerminatedByFullSale || isTerminatedByCheck) {
          if (hp.isActive) {
            await holdingProductNotifier.updatePensionHoldingProduct(
              hp.copyWith(isActive: false), // 보유 상품 비활성화
            );
          }
        } else if (_isEditing && finalBalance > 0 && !hp.isActive) {
          await holdingProductNotifier.updatePensionHoldingProduct(
            hp.copyWith(isActive: true), // 수정으로 잔액 복구 시 재활성화
          );
        }
      }

      if (itemsToSave.isNotEmpty) {
        await pensionNotifier.saveBatchBalances(itemsToSave); // 배치 저장
      }

      if (!mounted) return;
      Navigator.pop(context); // 다이얼로그 닫기
      AppSnackBar.showInfo(
        context,
        _isEditing ? '연금 월말 내역이 수정되었습니다.' : '연금 월말 평가액이 성공적으로 저장되었습니다.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '저장 실패: $e'); // 실패 스낵바
    }
  }
}
