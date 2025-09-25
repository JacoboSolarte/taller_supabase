import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_all_products.dart';
import '../../domain/usecases/create_product.dart';
import '../../domain/usecases/update_stock.dart';
import '../../domain/usecases/delete_product.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/datasources/product_remote_datasource.dart';

class ProductController extends GetxController {
  // Observables
  final RxList<Product> products = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Use cases
  late final GetAllProducts _getAllProducts;
  late final CreateProduct _createProduct;
  late final UpdateStock _updateStock;
  late final DeleteProduct _deleteProduct;

  @override
  void onInit() {
    super.onInit();
    _initializeUseCases();
    loadProducts();
  }

  void _initializeUseCases() {
    final remoteDataSource = ProductRemoteDataSourceImpl();
    final repository = ProductRepositoryImpl(remoteDataSource: remoteDataSource);
    
    _getAllProducts = GetAllProducts(repository);
    _createProduct = CreateProduct(repository);
    _updateStock = UpdateStock(repository);
    _deleteProduct = DeleteProduct(repository);
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final productList = await _getAllProducts();
      products.assignAll(productList);
    } catch (e) {
      errorMessage.value = 'Error al cargar productos: $e';
      Get.snackbar(
        'Error',
        'No se pudieron cargar los productos',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addProduct(String name, int stock, double price) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final newProduct = Product(
        id: const Uuid().v4(),
        name: name,
        stock: stock,
        price: price,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createdProduct = await _createProduct(newProduct);
      products.insert(0, createdProduct);
      
      Get.snackbar(
        'Éxito',
        'Producto agregado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error al agregar producto: $e';
      Get.snackbar(
        'Error',
        'No se pudo agregar el producto',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> increaseStock(String productId) async {
    try {
      final product = products.firstWhere((p) => p.id == productId);
      final newStock = product.stock + 1;
      
      final updatedProduct = await _updateStock(productId, newStock);
      final index = products.indexWhere((p) => p.id == productId);
      products[index] = updatedProduct;
      
      Get.snackbar(
        'Stock actualizado',
        'Stock incrementado a ${updatedProduct.stock}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error al incrementar stock: $e';
      Get.snackbar(
        'Error',
        'No se pudo incrementar el stock',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> decreaseStock(String productId) async {
    try {
      final product = products.firstWhere((p) => p.id == productId);
      if (product.stock <= 0) {
        Get.snackbar(
          'Advertencia',
          'No se puede reducir el stock por debajo de 0',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      
      final newStock = product.stock - 1;
      final updatedProduct = await _updateStock(productId, newStock);
      final index = products.indexWhere((p) => p.id == productId);
      products[index] = updatedProduct;
      
      Get.snackbar(
        'Stock actualizado',
        'Stock reducido a ${updatedProduct.stock}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error al reducir stock: $e';
      Get.snackbar(
        'Error',
        'No se pudo reducir el stock',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> removeProduct(String productId) async {
    try {
      await _deleteProduct(productId);
      products.removeWhere((p) => p.id == productId);
      
      Get.snackbar(
        'Éxito',
        'Producto eliminado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error al eliminar producto: $e';
      Get.snackbar(
        'Error',
        'No se pudo eliminar el producto',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Getters útiles
  int get totalProducts => products.length;
  int get totalStock => products.fold(0, (sum, product) => sum + product.stock);
  double get totalValue => products.fold(0.0, (sum, product) => sum + (product.price * product.stock));
}