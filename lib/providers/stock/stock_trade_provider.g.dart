// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_trade_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StockTradeNotifier)
const stockTradeProvider = StockTradeNotifierProvider._();

final class StockTradeNotifierProvider
    extends $AsyncNotifierProvider<StockTradeNotifier, List<StockTrade>> {
  const StockTradeNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stockTradeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stockTradeNotifierHash();

  @$internal
  @override
  StockTradeNotifier create() => StockTradeNotifier();
}

String _$stockTradeNotifierHash() =>
    r'46e0dc5a4ed010f7b47b3a3bf9289c448611cf1a';

abstract class _$StockTradeNotifier extends $AsyncNotifier<List<StockTrade>> {
  FutureOr<List<StockTrade>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref as $Ref<AsyncValue<List<StockTrade>>, List<StockTrade>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<StockTrade>>, List<StockTrade>>,
              AsyncValue<List<StockTrade>>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
