import 'package:inventory_flow/core/logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/inventory_model.dart';

abstract class InventoryRemoteDataSource {
  Future<List<InventoryItem>> getInventoryItems({required String customerId});
  Future<void> updateStockLevel(
      {required String stockId, required int stockLevel});
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDataSource {
  final SupabaseClient supabaseClient;

  const InventoryRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<InventoryItem>> getInventoryItems(
      {required String customerId}) async {
    try {
      final result = await supabaseClient
          .from('inventory')
          .select('''
            id,
            product_id,
            stock_level,
            updated_at,
            customer_id,
            products (
              *
            )
          ''')
          .eq('customer_id', customerId)
          .order('updated_at', ascending: false);

      return result.map((item) => InventoryItem.fromMap(item)).toList();
    } catch (e) {
      Logger.log(
          '[InventoryRemoteDataSource -> getInventoryItems()] Error: ${e.toString()}');
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "We're having issue getting the inventory items at the moment, please try again later");
    }
  }

  @override
  Future<void> updateStockLevel({
    required String stockId,
    required int stockLevel,
  }) async {
    try {
      await supabaseClient.from('inventory').update({
        'stock_level': stockLevel,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', stockId);
    } catch (e) {
      Logger.log(
          '[InventoryRemoteDataSource -> updateStockLevel()] Error: ${e.toString()}');
      if (e is PostgrestException) {
        throw Exception(e.message);
      }
      throw Exception(
          "We're having issue updating the stock level at the moment, please try again later");
    }
  }
}
