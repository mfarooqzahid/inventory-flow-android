import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/orders/presentation/bloc/order_bloc.dart';
import 'package:inventory_flow/features/orders/presentation/widgets/order_item_card.dart';

class CompletedOrdersScreen extends StatefulWidget {
  final String vendorId;
  const CompletedOrdersScreen({super.key, required this.vendorId});

  @override
  State<CompletedOrdersScreen> createState() => _CompletedOrdersScreenState();
}

class _CompletedOrdersScreenState extends State<CompletedOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrderBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Completed Orders"),
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          bloc: getIt<OrderBloc>()
            ..add(
              GetVendorCompletedOrdersEvent(vendorId: widget.vendorId),
            ),
          builder: (context, state) {
            if (state is OrderLoading) {
              return Center(
                child: LoadingIndicator(),
              );
            }

            if (state is OrderError) {
              return PlaceHolderWidget(
                svgPath: Svgs.accessDenied,
                title: "Something went wrong",
                message: state.message,
              );
            }
            if (state is OrdersListLoaded) {
              if (state.orders.isEmpty) {
                return PlaceHolderWidget(
                  svgPath: Svgs.noData,
                  title: "No Pending Orders",
                  message:
                      "You're all caught up! There are no pending orders at the moment.",
                );
              }
              return NotificationListener(
                onNotification: (OverscrollIndicatorNotification notification) {
                  notification.disallowIndicator();
                  return true;
                },
                child: ListView.builder(
                  itemCount: state.orders.length,
                  itemBuilder: (context, index) {
                    final order = state.orders[index];
                    return GestureDetector(
                      onTap: () {
                        context.pushNamed(
                          "order-details",
                          pathParameters: {'id': order.id},
                        );
                      },
                      child: OrderItemCard(order: order),
                    );
                  },
                ),
              );
            }
            return SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
