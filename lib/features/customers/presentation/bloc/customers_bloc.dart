import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import 'package:inventory_flow/features/customers/data/model/customer.dart';
import 'package:inventory_flow/features/customers/data/repository/customers_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inventory_flow/core/errors/failure.dart';

part 'customers_event.dart';
part 'customers_state.dart';

class CustomersBloc extends Bloc<CustomersEvent, CustomersState> {
  final CustomersRepository customersRepository;

  CustomersBloc({
    required this.customersRepository,
  }) : super(CustomersInitial()) {
    on<FetchCustomers>(_onFetchCustomer);
    on<UpdateCustomerStatus>(_onUpdateCustomerStatus);
    on<AddNewCustomer>(_onAddNewCustomer);
    on<GetCustomerCount>(_onGetCustomerCount);
    on<GetPendingCustomerCount>(_onGetPendingCustomerCount);
    on<InviteCustomer>(_onInviteCustomer);
  }

  Future<void> _onFetchCustomer(
      FetchCustomers event, Emitter<CustomersState> emit) async {
    emit(CustomersLoading());

    final results = await Future.wait([
      customersRepository.getCustomers(vendorsId: event.vendorId),
      customersRepository.getPendingCustomerCount(vendorId: event.vendorId),
    ]);

    final customersResult = results[0] as Either<Failure, List<Customer>>;
    final pendingCountResult = results[1] as Either<Failure, int>;

    customersResult.fold(
      (failure) => emit(CustomersError(message: failure.message)),
      (customers) {
        pendingCountResult.fold(
          (failure) => emit(CustomersError(message: failure.message)),
          (pendingCount) {
            emit(CustomersLoaded(
              customers: customers,
              pendingCount: pendingCount,
            ));
          },
        );
      },
    );
  }

  Future<void> _onUpdateCustomerStatus(
      UpdateCustomerStatus event, Emitter<CustomersState> emit) async {
    final result = await customersRepository.updateCustomerStatus(
      event.customerId,
      event.newStatus,
    );

    result.fold(
      (failure) => emit(CustomersError(message: failure.message)),
      (_) => null,
    );
  }

  Future<void> _onAddNewCustomer(
      AddNewCustomer event, Emitter<CustomersState> emit) async {
    emit(CustomersActionInProgress());

    if (!emailRegex.hasMatch(event.customerEmail) ||
        event.customerEmail.isEmpty) {
      emit(CustomersError(message: "Please enter a valid email address"));
      return;
    }

    if (event.customerEmail ==
        getIt<SupabaseClient>().auth.currentUser!.email) {
      emit(CustomersError(message: "You cannot add yourself as a customer."));
      return;
    }

    final result = await customersRepository.addNewCustomer(
      customerEmail: event.customerEmail,
      vendorId: event.vendorId,
    );

    result.fold(
      (failure) {
        // checking the message if the user not exit then emit the **InviteUser State**
        if (failure.message == "user-not-exist") {
          emit(UserNotFound(email: event.customerEmail));
          return;
        }
        emit(CustomersError(message: failure.message));
      },
      (successMessage) =>
          emit(CustomerAddedSuccessfully(message: successMessage)),
    );
  }

  Future<void> _onGetCustomerCount(
      GetCustomerCount event, Emitter<CustomersState> emit) async {
    final result =
        await customersRepository.getCustomerCount(vendorId: event.vendorId);

    result.fold(
      (failure) => emit(CustomersError(message: failure.message)),
      (count) {
        final currentState = state;
        if (currentState is CustomerCountLoaded) {
          emit(currentState.copyWith(count: count));
        } else {
          emit(CustomerCountLoaded(count: count));
        }
      },
    );
  }

  FutureOr<void> _onGetPendingCustomerCount(
      GetPendingCustomerCount event, Emitter<CustomersState> emit) async {
    final result = await customersRepository.getPendingCustomerCount(
        vendorId: event.vendorId);
    result.fold((failure) => emit(CustomersError(message: failure.message)), (count) {
      final currentState = state;
      if (currentState is CustomerCountLoaded) {
        emit(currentState.copyWith(pendingCount: count));
      } else if (currentState is CustomersLoaded) {
        emit(currentState.copyWith(pendingCount: count));
      } else {
        emit(CustomerCountLoaded(pendingCount: count));
      }
    });
  }

  Future<void> _onInviteCustomer(
      InviteCustomer event, Emitter<CustomersState> emit) async {
    emit(CustomersActionInProgress());

    final result = await customersRepository.inviteCustomer(
        email: event.email, vendorId: event.vendorId);

    result.fold(
      (failure) => emit(CustomersError(message: failure.message)),
      (userId) => emit(
        CustomerInvited(),
      ),
    );
  }

  
}
