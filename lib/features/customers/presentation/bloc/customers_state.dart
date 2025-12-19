// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'customers_bloc.dart';

abstract class CustomersState extends Equatable {
  const CustomersState();

  @override
  List<Object?> get props => [];
}

class CustomersInitial extends CustomersState {}

class CustomersLoading extends CustomersState {}

class CustomersLoaded extends CustomersState {
  final List<Customer> customers;
  final int pendingCount;

  const CustomersLoaded({required this.customers, this.pendingCount = 0});

  @override
  List<Object?> get props => [customers, pendingCount];

  CustomersLoaded copyWith({
    List<Customer>? customers,
    int? pendingCount,
  }) {
    return CustomersLoaded(
      customers: customers ?? this.customers,
      pendingCount: pendingCount ?? this.pendingCount,
    );
  }
}

class CustomersError extends CustomersState {
  final String message;

  const CustomersError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CustomersActionInProgress extends CustomersState {}

class CustomerAddedSuccessfully extends CustomersState {
  final String message;

  const CustomerAddedSuccessfully({required this.message});

  @override
  List<Object?> get props => [message];
}

class CustomerCountLoaded extends CustomersState {
  final int count;
  final int pendingCount;

  const CustomerCountLoaded({this.count = 0, this.pendingCount = 0});

  CustomerCountLoaded copyWith({
    int? count,
    int? pendingCount,
  }) {
    return CustomerCountLoaded(
      count: count ?? this.count,
      pendingCount: pendingCount ?? this.pendingCount,
    );
  }

  @override
  List<Object?> get props => [count, pendingCount];
}

class UserNotFound extends CustomersState {
  final String email;

  const UserNotFound({required this.email});

  @override
  List<Object?> get props => [email];
}

class CustomerInvited extends CustomersState {
  const CustomerInvited();

  @override
  List<Object?> get props => [];
}
