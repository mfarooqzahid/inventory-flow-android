import 'package:dartz/dartz.dart';
import 'package:inventory_flow/core/errors/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class UserRoleRepository {
  Future<Either<Failure, String>> getVendorId({required String userId});
  Future<Either<Failure, Map<String, dynamic>?>> getCustomerData(
      {required String userId});
}

class UserRoleRepositoryImpl extends UserRoleRepository {
  final SupabaseClient supabaseClient;
  UserRoleRepositoryImpl({required this.supabaseClient});
  @override
  Future<Either<Failure, Map<String, dynamic>?>> getCustomerData(
      {required String userId}) async {
    try {
      // First, check the main customers table
      final customerData = await supabaseClient
          .from('customers')
          .select("id, vendor_id")
          .eq('user_id', userId)
          .maybeSingle();

      // If the user is already an active customer, return their data.
      if (customerData != null) {
        return right(customerData);
      }

      // If not found, check if they have a pending invite.
      final inviteData = await supabaseClient
          .from('customers_invites')
          .select("id, vendor_id")
          .eq('user_id', userId)
          .maybeSingle();

      // If an invite exists, we "promote" the user to a full customer.
      if (inviteData != null) {
        // 1. Insert the user into the 'customers' table using the vendor_id from the invite.
        final newCustomerData = await supabaseClient
            .from('customers')
            .insert({
              'user_id': userId,
              'vendor_id': inviteData['vendor_id'],
            })
            .select('id, vendor_id')
            .single();

        // 2. Clean up by deleting the processed invite.
        await supabaseClient
            .from('customers_invites')
            .delete()
            .eq('id', inviteData['id']);

        // 3. Return the newly created customer data.
        return right(newCustomerData);
      }

      // If no customer record or invite is found, return null.
      return right(null);
    } catch (e) {
      if (e is PostgrestException) {
        return left(Failure(message: e.message));
      }
      return left(Failure(
          message: "An error occurred while checking customer status."));
    }
  }

  @override
  Future<Either<Failure, String>> getVendorId({required String userId}) async {
    try {
      // Try to fetch the vendor row first
      final vendor = await supabaseClient
          .from('vendors')
          .select("id")
          .eq('user_id', userId)
          .maybeSingle();

      if (vendor != null) {
        return right(vendor["id"]);
      }

      // If not found, insert and return the new id
      final inserted = await supabaseClient
          .from('vendors')
          .insert({"user_id": userId})
          .select("id")
          .single();

      return right(inserted["id"]);
    } catch (e) {
      if (e is PostgrestException) {
        return left(Failure(message: e.message));
      }
      return left(Failure(message: e.toString()));
    }
  }
}
