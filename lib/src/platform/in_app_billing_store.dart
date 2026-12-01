import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:lista_de_compras/src/premium/billing_store.dart';

/// Quanto esperar a loja listar as compras da conta: o plugin só avisa pelo fluxo de compras e, sem
/// nenhuma compra, não avisa nada.
const _restoreTimeout = Duration(seconds: 6);

/// [BillingStore] da loja do celular (Google Play Billing no Android; StoreKit no iPhone), direto, sem
/// serviço de terceiros (plano §4.3). A janela de pagamento abre sobre a tela que estiver na frente.
class InAppBillingStore implements BillingStore {
  InAppBillingStore([InAppPurchase? store])
    : _store = store ?? InAppPurchase.instance {
    _subscription = _store.purchaseStream.listen(
      _onPurchases,
      onError: (Object _) {},
    );
  }

  final InAppPurchase _store;
  late final StreamSubscription<List<PurchaseDetails>> _subscription;
  final StreamController<List<StorePurchase>> _updates =
      StreamController.broadcast();

  /// Compras do produto como a loja informou, para confirmar depois pelo `token`.
  final Map<String, PurchaseDetails> _details = {};

  /// A compra ou a consulta em andamento, completada quando a loja responde pelo fluxo.
  Completer<List<PurchaseDetails>>? _pending;

  ProductDetails? _product;

  @override
  Stream<List<StorePurchase>> get updates => _updates.stream;

  @override
  Future<String?> price() async => (await _productDetails())?.price;

  @override
  Future<StoreResponse> queryPurchases() async {
    if (!await _store.isAvailable()) return const StoreUnavailable();
    final waiting = _begin();
    try {
      await _store.restorePurchases();
    } on Object {
      _pending = null;
      return const StoreFailed();
    }
    final purchases = await waiting.future.timeout(
      _restoreTimeout,
      onTimeout: () => const [],
    );
    _pending = null;
    return StoreSuccess(_mapAll(purchases));
  }

  @override
  Future<StoreResponse> purchase() async {
    final product = await _productDetails();
    if (product == null) return const StoreUnavailable();
    final waiting = _begin();
    try {
      final started = await _store.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) {
        _pending = null;
        return const StoreFailed();
      }
    } on Object {
      _pending = null;
      return const StoreFailed();
    }
    final purchases = await waiting.future;
    _pending = null;
    return _responseOf(purchases);
  }

  @override
  Future<bool> acknowledge(String token) async {
    final details = _details[token];
    if (details == null) return false;
    try {
      await _store.completePurchase(details);
      return true;
    } on Object {
      return false;
    }
  }

  Completer<List<PurchaseDetails>> _begin() {
    final completer = Completer<List<PurchaseDetails>>();
    _pending = completer;
    return completer;
  }

  void _onPurchases(List<PurchaseDetails> purchases) {
    final ours = purchases
        .where((purchase) => purchase.productID == fullVersionProductId)
        .toList();
    for (final purchase in ours) {
      _details[_token(purchase)] = purchase;
    }
    final waiting = _pending;
    if (waiting != null && !waiting.isCompleted) {
      // Um fluxo vazio responde à consulta (nada comprado); numa compra, só os eventos do produto contam.
      if (ours.isNotEmpty || purchases.isEmpty) waiting.complete(ours);
    } else {
      final mapped = _mapAll(
        ours
            .where((purchase) => purchase.status != PurchaseStatus.error)
            .toList(),
      );
      if (mapped.isNotEmpty) _updates.add(mapped);
    }
  }

  StoreResponse _responseOf(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.canceled) {
        return const StoreCancelled();
      }
      final error = purchase.error;
      if (purchase.status == PurchaseStatus.error && error != null) {
        if (error.code.toLowerCase().contains('owned')) {
          return const StoreAlreadyOwned();
        }
        return const StoreFailed();
      }
    }
    return StoreSuccess(_mapAll(purchases));
  }

  List<StorePurchase> _mapAll(List<PurchaseDetails> purchases) => [
    for (final purchase in purchases) ?_map(purchase),
  ];

  StorePurchase? _map(PurchaseDetails purchase) => switch (purchase.status) {
    PurchaseStatus.purchased || PurchaseStatus.restored => StorePurchase(
      token: _token(purchase),
      state: StorePurchaseState.purchased,
      acknowledged: !purchase.pendingCompletePurchase,
    ),
    PurchaseStatus.pending => StorePurchase(
      token: _token(purchase),
      state: StorePurchaseState.pending,
      acknowledged: !purchase.pendingCompletePurchase,
    ),
    PurchaseStatus.error || PurchaseStatus.canceled => null,
  };

  String _token(PurchaseDetails purchase) =>
      purchase.purchaseID ?? purchase.verificationData.serverVerificationData;

  Future<ProductDetails?> _productDetails() async {
    final cached = _product;
    if (cached != null) return cached;
    if (!await _store.isAvailable()) return null;
    final response = await _store.queryProductDetails({fullVersionProductId});
    if (response.error != null || response.productDetails.isEmpty) return null;
    return _product = response.productDetails.first;
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _updates.close();
  }
}
