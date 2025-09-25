import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Product>> getAllProducts() async {
    final productModels = await remoteDataSource.getAllProducts();
    return productModels.cast<Product>();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final productModel = await remoteDataSource.getProductById(id);
    return productModel;
  }

  @override
  Future<Product> createProduct(Product product) async {
    final productModel = ProductModel.fromEntity(product);
    final createdProduct = await remoteDataSource.createProduct(productModel);
    return createdProduct;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final productModel = ProductModel.fromEntity(product);
    final updatedProduct = await remoteDataSource.updateProduct(productModel);
    return updatedProduct;
  }

  @override
  Future<void> deleteProduct(String id) async {
    await remoteDataSource.deleteProduct(id);
  }

  @override
  Future<Product> updateStock(String id, int newStock) async {
    final updatedProduct = await remoteDataSource.updateStock(id, newStock);
    return updatedProduct;
  }
}