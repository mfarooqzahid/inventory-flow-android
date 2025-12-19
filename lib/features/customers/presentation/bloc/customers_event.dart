part of 'customers_bloc.dart';

sealed class CustomersEvent extends Equatable {
  const CustomersEvent();

  @override
  List<Object> get props => [];
}

class FetchCustomers extends CustomersEvent {
  final String vendorId;

  const FetchCustomers({required this.vendorId});

  @override
  List<Object> get props => [vendorId];
}

class UpdateCustomers extends CustomersEvent {
  final UserModel user;

  const UpdateCustomers({required this.user});

  @override
  List<Object> get props => [user];
}

class UpdateCustomerStatus extends CustomersEvent {
  final String customerId;
  final String newStatus;

  const UpdateCustomerStatus({
    required this.customerId,
    required this.newStatus,
  });

  @override
  List<Object> get props => [customerId, newStatus];
}

class RefreshCustomers extends CustomersEvent {
  const RefreshCustomers();
}

class AddNewCustomer extends CustomersEvent {
  final String customerEmail;
  final String vendorId;

  const AddNewCustomer({
    required this.customerEmail,
    required this.vendorId,
  });

  @override
  List<Object> get props => [customerEmail, vendorId];
}

class GetCustomerCount extends CustomersEvent {
  final String vendorId;

  const GetCustomerCount({required this.vendorId});

  @override
  List<Object> get props => [vendorId];
}

class GetPendingCustomerCount extends CustomersEvent {
  final String vendorId;

  const GetPendingCustomerCount({required this.vendorId});

  @override
  List<Object> get props => [vendorId];
}

class InviteCustomer extends CustomersEvent {
  final String email;
  final String vendorId;

  const InviteCustomer({required this.email, required this.vendorId});

  @override
  List<Object> get props => [email];
}
