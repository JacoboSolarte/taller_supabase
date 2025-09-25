import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAllProducts();
  Future<ProductModel?> getProductById(String id);
  Future<ProductModel> createProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<void> deleteProduct(String id);
  Future<ProductModel> updateStock(String id, int newStock);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.productsTable)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener productos: $e');
    }
  }

  @override
  Future<ProductModel?> getProductById(String id) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.productsTable)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al obtener producto: $e');
    }
  }

  @override
  Future<ProductModel> createProduct(ProductModel product) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.productsTable)
          .insert(product.toJsonForInsert())
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear producto: $e');
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.productsTable)
          .update(product.toJsonForUpdate())
          .eq('id', product.id)
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al actualizar producto: $e');
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _supabase
          .from(SupabaseConfig.productsTable)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar producto: $e');
    }
  }

  @override
  Future<ProductModel> updateStock(String id, int newStock) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.productsTable)
          .update({
            'stock': newStock,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al actualizar stock: $e');
    }
  }
}