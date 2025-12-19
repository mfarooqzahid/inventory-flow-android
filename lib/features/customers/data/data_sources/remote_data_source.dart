import 'package:inventory_flow/core/logger/logger.dart';
import 'package:inventory_flow/features/customers/data/model/customer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class CustomersRemoteDataSource {
  Future<List<Customer>> getCustomers({required String vendorsId});
  Future<void> updateCustomerStatus(String customerId, String newStatus);
  Future<String> addNewCustomer({
    required String customerEmail,
    required String vendorId,
  });
  Future<int> getCustomerCount({required String vendorId});
  Future<int> getPendingCustomerCount({required String vendorId});

  Future<void> inviteCustomer(
      {required String email, required String vendorId});
}

class CustomersRemoteDataSourceImpl implements CustomersRemoteDataSource {
  final SupabaseClient supabaseClient;

  const CustomersRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<Customer>> getCustomers({required String vendorsId}) async {
    try {
      final result = await supabaseClient.from('customers').select('''id, users(
            id,
            name,
            email,
            phone,
            address
          ), 
          is_active''').eq('vendor_id', vendorsId);

      Logger.log('Customer data structure: $result');

      return result.map((customer) => Customer.fromMap(customer)).toList();
    } catch (e) {
      Logger.log(
          '[CustomersRemoteDataSource -> getCustomer()] Error: ${e.toString()}');
      if (e is PostgrestException) {
        throw Exception(e.message);
      }
      throw Exception(
          "We're having issue getting the customers at the moment, please try again later");
    }
  }

  @override
  Future<void> updateCustomerStatus(String customerId, String newStatus) async {
    try {
      await supabaseClient.from('customers').update(
        {
          'is_active': newStatus,
          'updated_at': DateTime.now(),
        },
      ).eq('id', customerId);
    } catch (e) {
      Logger.log(
          '[CustomersRemoteDataSource -> updateCustomerStatus()] Error: ${e.toString()}');

      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "We're having issue updating the customer status at the moment, please try again later");
    }
  }

  @override
  Future<String> addNewCustomer({
    required String customerEmail,
    required String vendorId,
  }) async {
    try {
      // Step 1: Get user ID by email
      final userResult = await supabaseClient
          .from('users')
          .select('id')
          .eq('email', customerEmail)
          .single();

      final userId = userResult['id'] as String;

      // Step 2: Insert into customers table
      final insertResponse = await supabaseClient
          .from("customers")
          .insert({
            "vendor_id": vendorId,
            "user_id": userId,
          })
          .select('id')
          .single();

      return insertResponse["id"];
    } catch (e) {
      Logger.log(
          '[CustomersRemoteDataSource -> addNewCustomer()] Error: ${e.toString()}');

      if (e is PostgrestException) {
        if (e.code == '23505') {
          throw FormatException(
              "The user is already registered with another vendor");
        }
        if (e.code == 'PGRST116') {
          // this message will help later in sending invite to non existing users
          throw FormatException("user-not-exist");
        }
        throw FormatException(e.message);
      }
      throw FormatException(
          "An unexpected error occurred. Please try again later.");
    }
  }

  @override
  Future<int> getCustomerCount({required String vendorId}) async {
    try {
      final response = await supabaseClient
          .from("customers")
          .select()
          .eq('vendor_id', vendorId)
          .count(CountOption.exact);

      return response.count;
    } catch (e) {
      Logger.log(
        '[CustomersRemoteDataSource -> getCustomerCount()] Error: ${e.toString()}',
      );

      if (e is PostgrestException) {
        throw FormatException(e.message);
      }

      throw FormatException(
          "We're having an issue retrieving customer count at the moment, please try again later.");
    }
  }

  @override
  Future<int> getPendingCustomerCount({required String vendorId}) async {
    try {
      final response = await supabaseClient
          .from("customers_invites")
          .select()
          .eq('vendor_id', vendorId)
          .count(CountOption.exact);

      return response.count;
    } catch (e) {
      Logger.log(
        '[CustomersRemoteDataSource -> getPendingCustomerCount()] Error: ${e.toString()}',
      );

      if (e is PostgrestException) {
        throw FormatException(e.message);
      }

      throw FormatException(
          "We're having an issue retrieving pending customer count at the moment, please try again later.");
    }
  }

  @override
  Future<void> inviteCustomer(
      {required String email, required String vendorId}) async {
    try {
      final response = await supabaseClient.functions
          .invoke('invite-user', body: {"email": email});

      final userId = response.data['user_id'];

      final insertResponse = await supabaseClient
          .from("customers_invites")
          .insert({
            "vendor_id": vendorId,
            "user_id": userId,
          })
          .select('id')
          .single();

      return insertResponse["id"];
    } catch (e) {
      Logger.log(
        '[CustomersRemoteDataSource -> inviteUser()] Error: ${e.toString()}',
      );

      if (e is FunctionException) {
        throw FormatException(
            "Unable to invite user. They may already be invited or registered.");
      }

      throw FormatException(
          "We're having an issue inviting the user at the moment, please try again later.");
    }
  }
}
