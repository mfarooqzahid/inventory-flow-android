import 'package:inventory_flow/core/logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

abstract class ProductRemoteDataSource {
  Future<int> getProductCount({required String vendorId});
  Future<List<ProductModel>> getVendorsProducts({required String vendorId});
  Future<void> addProduct({required ProductModel product});
  Future<void> updateProduct({required ProductModel product});
  Future<ProductModel> getProductDetail({required String productId});
}

class ProductRemoteDataSourceImpl extends ProductRemoteDataSource {
  final SupabaseClient supabaseClient;

  ProductRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<void> addProduct({required ProductModel product}) async {
    try {
      await supabaseClient.from('products').insert(product.toMap());
    } catch (e) {
      Logger.log("ProductRemoteRepository -> addProduct: ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unknown error occurred while adding the product.");
    }
  }

  @override
  Future<int> getProductCount({required String vendorId}) async {
    try {
      final count = await supabaseClient
          .from('products')
          .count(CountOption.exact)
          .eq('vendor_id', vendorId);

      return count;
    } catch (e) {
      Logger.log("ProductRemoteRepository -> getProductCount: ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unknown error occurred while getting the product count.");
    }
  }

  @override
  Future<List<ProductModel>> getVendorsProducts(
      {required String vendorId}) async {
    try {
      final response = await supabaseClient
          .from('products')
          .select()
          .eq('vendor_id', vendorId)
          .order('updated_at', ascending: false);

      return response.map((json) => ProductModel.fromMap(json)).toList();
    } catch (e) {
      Logger.log(
          "ProductRemoteRepository -> getVendorsProducts: ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unknown error occurred while fetching products.");
    }
  }

  @override
  Future<void> updateProduct({required ProductModel product}) async {
    try {
      await supabaseClient
          .from('products')
          .update(product.toMap())
          .eq('id', product.id);
    } catch (e) {
      Logger.log("ProductRemoteRepository -> updateProduct: ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unknown error occurred, please try again later.");
    }
  }

  @override
  Future<ProductModel> getProductDetail({required String productId}) async {
    try {
      final response = await supabaseClient
          .from("products")
          .select()
          .eq('id', productId)
          .single();

      return ProductModel.fromMap(response);
    } catch (e) {
      Logger.log("ProductRemoteRepository -> updateProduct: ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unknown error occurred, please try again later.");
    }
  }
}
