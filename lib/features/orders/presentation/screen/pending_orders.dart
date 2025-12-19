import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/orders/presentation/bloc/order_bloc.dart';
import 'package:inventory_flow/features/orders/presentation/widgets/order_item_card.dart';

enum OrderFilter { all, pending, processing, shipped }

class PendingOrdersScreen extends StatefulWidget {
  final String? customerId;
  final String? vendorId;
  const PendingOrdersScreen({
    super.key,
    this.customerId,
    this.vendorId,
  }) : assert(
          (customerId != null) ^ (vendorId != null),
          'Either customerId or vendorId must be provided',
        );

  @override
  State<PendingOrdersScreen> createState() => _PendingOrdersScreenState();
}

class _PendingOrdersScreenState extends State<PendingOrdersScreen> {
  OrderFilter _selectedFilter = OrderFilter.all;

  String get _appBarTitle {
    switch (_selectedFilter) {
      case OrderFilter.all:
        return "All Orders";
      case OrderFilter.pending:
        return "Pending Orders";
      case OrderFilter.processing:
        return "Processing Orders";
      case OrderFilter.shipped:
        return "Shipped Orders";
    }
  }

  List<dynamic> _filterOrders(List<dynamic> orders) {
    switch (_selectedFilter) {
      case OrderFilter.all:
        return orders;
      case OrderFilter.pending:
        return orders
            .where((order) => order.status?.toLowerCase() == 'pending')
            .toList();
      case OrderFilter.processing:
        return orders
            .where((order) => order.status?.toLowerCase() == 'processing')
            .toList();
      case OrderFilter.shipped:
        return orders
            .where((order) => order.status?.toLowerCase() == 'shipped')
            .toList();
    }
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: NotificationListener(
        onNotification: (OverscrollIndicatorNotification notification) {
          notification.disallowIndicator();
          return true;
        },
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: OrderFilter.values.map((filter) {
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(_getFilterLabel(filter)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: Theme.of(context).primaryColor.withAlpha(20),
                  checkmarkColor: Theme.of(context).primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey[700],
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  String _getFilterLabel(OrderFilter filter) {
    switch (filter) {
      case OrderFilter.all:
        return "All";
      case OrderFilter.pending:
        return "Pending";
      case OrderFilter.processing:
        return "Processing";
      case OrderFilter.shipped:
        return "Shipped";
    }
  }

  String _getEmptyStateMessage() {
    switch (_selectedFilter) {
      case OrderFilter.all:
        return "You're all caught up! There are no orders at the moment.";
      case OrderFilter.pending:
        return "You're all caught up! There are no pending orders at the moment.";
      case OrderFilter.processing:
        return "There are no orders currently being processed.";
      case OrderFilter.shipped:
        return "There are no shipped orders to display.";
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderBloc>()
        ..add(
          widget.vendorId != null
              ? GetVendorPendingOrdersEvent(vendorId: widget.vendorId!)
              : GetCustomerPendingOrdersEvent(customerId: widget.customerId!),
        ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_appBarTitle),
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<OrderBloc>().add(
                      widget.vendorId != null
                          ? GetVendorPendingOrdersEvent(
                              vendorId: widget.vendorId!)
                          : GetCustomerPendingOrdersEvent(
                              customerId: widget.customerId!),
                    );
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildFilterChips()),
                  if (state is OrderLoading) ...[
                    const SliverFillRemaining(
                      child: Center(child: LoadingIndicator()),
                    )
                  ] else if (state is OrderError) ...[
                    SliverFillRemaining(
                      child: PlaceHolderWidget(
                        svgPath: Svgs.accessDenied,
                        title: "Something went wrong",
                        message: state.message,
                      ),
                    )
                  ] else if (state is OrdersListLoaded) ...[
                    if (_filterOrders(state.orders).isEmpty)
                      SliverFillRemaining(
                        child: PlaceHolderWidget(
                          svgPath: Svgs.noData,
                          title:
                              "No ${_getFilterLabel(_selectedFilter)} Orders",
                          message: _getEmptyStateMessage(),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final order = _filterOrders(state.orders)[index];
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
                          childCount: _filterOrders(state.orders).length,
                        ),
                      ),
                  ]
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
