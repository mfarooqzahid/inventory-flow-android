import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/orders/orders.dart';
import 'package:inventory_flow/features/orders/presentation/widgets/order_stepper.dart';
import 'package:inventory_flow/features/shared/user_role/cubit/user_role_cubit.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrderBloc>()
        ..add(
          GetOrderDetailEvent(orderId: widget.orderId),
        ),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Order Summary"),
          actions: [
            BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                return state is OrderDetailsLoaded
                    ? IconButton(
                        icon: Icon(Icons.print),
                        onPressed: () => _printOrder(state.order),
                      )
                    : SizedBox.shrink();
              },
            )
          ],
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderLoading) {
              return Center(
                child: LoadingIndicator(),
              );
            }

            if (state is OrderError) {
              return PlaceHolderWidget(
                svgPath: Svgs.accessDenied,
                title: "Failed to get order details",
                message: state.message,
              );
            }
            if (state is OrderDetailsLoaded) {
              final order = state.order;
              return NotificationListener(
                onNotification: (OverscrollIndicatorNotification notification) {
                  notification.disallowIndicator();
                  return true;
                },
                child: ListView(
                  padding: const EdgeInsets.all(8.0),
                  children: [
                    DefaultStyledContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "Order Details",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Divider(color: Colors.grey.shade300),
                          Text("STATUS"),
                          Text(
                            order.status,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("ORDER ID"),
                          Text(
                            order.id,
                            style: TextStyle(
                              // fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("PLACED"),
                          Text(
                            DateFormat.yMMMMd().format(order.createdAt),
                            style: TextStyle(
                              // fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    () {
                      if (context.read<UserRoleCubit>().role == "customer") {
                        return SizedBox.shrink();
                      } else {
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: OrderStepper(
                            status: order.status,
                            orderId: order.id,
                            onStatusChanged: () {
                              context.read<OrderBloc>().add(
                                    GetOrderDetailEvent(
                                        orderId: widget.orderId),
                                  );
                            },
                          ),
                        );
                      }
                    }(),
                    SizedBox(height: 10),
                    DefaultStyledContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "Product Detail",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Divider(color: Colors.grey.shade300),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: ColoredBox(
                                  color: Colors.grey.shade200,
                                  child: CachedNetworkImage(
                                    fit: BoxFit.cover,
                                    imageUrl: order.product.photoUrl,
                                    height: 70,
                                    width: 70,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    spacing: 5,
                                    children: [
                                      Text(
                                        order.product.productName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        "(${order.product.inStock ? "In Stock" : "Out of Stock"})",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "\$${order.product.price.toString()}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  Text(
                                    order.product.sku,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Divider(color: Colors.grey.shade300),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("QTY"),
                                  Text(
                                    order.orderQuantity.toString(),
                                    style: TextStyle(
                                      // fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("TOTAL"),
                                  Text(
                                    "\$${order.product.price * order.orderQuantity}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    DefaultStyledContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              "Customer Detail",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Divider(color: Colors.grey.shade300),
                          Text("Name"),
                          Text(
                            order.customer.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("ADDRESS"),
                          Text(
                            order.customer.address,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("PHONE NO."),
                          Text(
                            order.customer.phone,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("EMAIL"),
                          Text(
                            order.customer.email,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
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

void _printOrder(OrderDetailModel order) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Order Summary",
                style:
                    pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            pw.Text("Order ID: ${order.id}"),
            pw.Text("Placed: ${DateFormat.yMMMMd().format(order.createdAt)}"),
            pw.Text("Status: ${order.status}"),
            pw.Text("Quantity: ${order.orderQuantity}"),
            pw.SizedBox(height: 12),
            pw.Text("Product: ${order.product.productName}"),
            pw.Text("SKU: ${order.product.sku}"),
            pw.Text("Price: \$${order.product.price}"),
            pw.SizedBox(height: 12),
            pw.Text("Customer: ${order.customer.name}"),
            pw.Text("Email: ${order.customer.email}"),
            pw.Text("Phone: ${order.customer.phone}"),
            pw.Text("Address: ${order.customer.address}"),
            pw.Divider(),
            pw.Text("Total: \$${order.product.price * order.orderQuantity}",
                style:
                    pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save());
}
