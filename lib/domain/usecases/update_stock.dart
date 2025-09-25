import '../entities/product.dart';
import '../repositories/product_repository.dart';

class UpdateStock {
  final ProductRepository repository;

  UpdateStock(this.repository);

  Future<Product> call(String productId, int newStock) async {
    return await repository.updateStock(productId, newStock);
  }
}