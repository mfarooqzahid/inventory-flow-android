import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/widget/bottom_sheet_widget.dart';
import 'package:inventory_flow/features/orders/data/model/create_order.dart';
import 'package:inventory_flow/features/orders/presentation/bloc/order_bloc.dart';
import 'package:inventory_flow/features/shared/user_role/cubit/user_role_cubit.dart';
import '/core/config/validator/validator.dart';
import '../../../../core/widget/loading_indicator.dart';
import '/core/utils/snakbar_family.dart';
import '../../../products/data/models/product.dart';

class OrderStockPopup extends StatefulWidget {
  final ProductModel product;
  const OrderStockPopup({super.key, required this.product});

  @override
  State<OrderStockPopup> createState() => _OrderStockPopupState();
}

class _OrderStockPopupState extends State<OrderStockPopup> {
  final quantityController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I<OrderBloc>(),
      child: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderError) {
            showErrorToast(message: state.message);
          }

          if (state is OrderPlaced) {
            showSuccessToast(message: "Your order was placed.");
            context.pop();
          }
        },
        builder: (context, state) {
          return PopScope(
            // prevent poping while the state is loading
            canPop: (state is! OrderLoading),
            child: BottomSheetWidget(
              title: "Order Stock",
              canClose: state is! OrderLoading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ColoredBox(
                          color: Colors.grey.shade300,
                          child: CachedNetworkImage(
                            height: 60,
                            width: 60,
                            fit: BoxFit.contain,
                            imageUrl: widget.product.photoUrl,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product.productName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                children: [
                                  const TextSpan(
                                    text: "SKU - ",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text: widget.product.sku,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Form(
                    key: formKey,
                    child: TextFormField(
                      enabled: state is! OrderLoading,
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      validator: (value) => !stockRegExp.hasMatch(value!)
                          ? "Please enter correct stock quantity"
                          : value.isEmpty
                              ? "Please enter stock quantity to update"
                              : null,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        hintText: "Stock Quantity (10 e.g)",
                      ),
                    ),
                  ),
                  state is OrderLoading
                      ? const Center(child: LoadingIndicator())
                      : FilledButton(
                          onPressed: state is OrderLoading
                              ? null
                              : () {
                                  if (formKey.currentState!.validate()) {
                                    final order = CreateOrderModel(
                                        vendorId: context
                                                .read<UserRoleCubit>()
                                                .vendorId ??
                                            "",
                                        customerId: context
                                                .read<UserRoleCubit>()
                                                .roleId ??
                                            "",
                                        productId: widget.product.id,
                                        orderQuantity: int.parse(
                                          quantityController.text.trim(),
                                        ),
                                        status: "pending",
                                        updatedAt: DateTime.now());
                                    context.read<OrderBloc>().add(
                                          PlaceOrderEvent(order: order),
                                        );
                                  }
                                },
                          child: const Text("Order"),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
