import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_detail.dart';

class ProductDetailProvider extends ChangeNotifier {
  ProductDetailProvider(this._getProductDetail);
  final GetProductDetail _getProductDetail;

  Product? product;
  String? error;
  bool loading = false, noInternet = false;
  bool _disposed = false;

  Future<void> load(int id) async {
    loading = true;
    error = null;
    noInternet = false;
    notifyListeners();
    try {
      product = await _getProductDetail(id);
    } catch (e) {
      error = failureMessage(e);
      noInternet = isNoInternet(e);
    }
    loading = false;
    notifyListeners();
  }

  // The screen can be popped while a request is still running.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
