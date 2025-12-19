import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';

import '../bloc/customers_bloc.dart';
import '../widget/customer_card.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';

class CustomersScreen extends StatefulWidget {
  final String vendorId;
  const CustomersScreen({super.key, required this.vendorId});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CustomersBloc>()
        ..add(FetchCustomers(vendorId: widget.vendorId)),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: const Text("Customers"),
        ),
        body: BlocBuilder<CustomersBloc, CustomersState>(
            builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<CustomersBloc>()
                  .add(FetchCustomers(vendorId: widget.vendorId));
            },
            child: Builder(builder: (context) {
              if (state is CustomersLoaded) {
                if (state.customers.isEmpty && state.pendingCount == 0) {
                  return LayoutBuilder(builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: const PlaceHolderWidget(
                          svgPath: Svgs.noData,
                          title: 'No customers found',
                          message: 'Add your first customer to get started.',
                        ),
                      ),
                    );
                  });
                }

                final hasBanner = state.pendingCount > 0;
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: state.customers.length + (hasBanner ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (hasBanner && index == 0) {
                      return Container(
                        color: Colors.amber.shade100,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12.0),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(Icons.hourglass_top_rounded,
                                color: Colors.amber.shade800),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                '${state.pendingCount} pending customer invite${state.pendingCount > 1 ? 's' : ''}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: -1).fadeIn();
                    }

                    final customerIndex = hasBanner ? index - 1 : index;
                    final customer = state.customers[customerIndex];

                    return GestureDetector(
                      onTap: () {
                        context.pushNamed(
                          "user-profile",
                          pathParameters: {"id": customer.userId},
                        );
                      },
                      child: CustomerCard(
                        customer: customer,
                      ).animate().fade(
                            delay: Duration(
                              milliseconds: 100 + (customerIndex * 50),
                            ),
                          ),
                    );
                  },
                );
              }

              if (state is CustomersLoading) {
                return const Center(child: LoadingIndicator());
              }

              if (state is CustomersError) {
                return PlaceHolderWidget(
                  svgPath: Svgs.accessDenied,
                  title: "Error Getting Customer",
                  message: state.message,
                );
              }

              return const SizedBox.shrink();
            }),
          );
        }),
      ),
    );
  }
}
