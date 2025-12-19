import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/products/products.dart';

import 'package:inventory_flow/features/shared/user_role/user_role.dart';

import '../../../orders/presentation/widgets/order_stock_popup.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final userRole = context.read<UserRoleCubit>().state.role;
    return BlocBuilder<ProductBloc, ProductState>(
      bloc: getIt<ProductBloc>()
        ..add(
          GetProductDetails(productId: widget.productId),
        ),
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Product Details"),
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: () {
              if (state is ProductLoading) {
                return Center(
                  child: LoadingIndicator(),
                );
              }

              if (state is ProductError) {
                return Center(
                  child: PlaceHolderWidget(
                    svgPath: Svgs.accessDenied,
                    title: "An error has occured!",
                    message: state.message,
                  ),
                );
              }
              if (state is ProductDetailLoaded) {
                final product = state.product;
                return SafeArea(
                  child: NotificationListener(
                    onNotification:
                        (OverscrollIndicatorNotification notification) {
                      notification.disallowIndicator();
                      return true;
                    },
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          spacing: 5,
                          children: [
                            DefaultStyledContainer(
                              child: SizedBox(
                                height: 250,
                                child: InteractiveViewer(
                                  child: CachedNetworkImage(
                                    imageUrl: product.photoUrl,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            DefaultStyledContainer(
                              child: Column(
                                spacing: 5,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    spacing: 10,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          product.productName,
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "\$${product.price}",
                                        style: TextStyle(
                                          color: Colors.grey.shade900,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        color: (product.inStock
                                                ? Colors.deepPurple
                                                : Colors.red)
                                            .shade300
                                            .withAlpha(80),
                                      ),
                                      child: Text(
                                        product.inStock
                                            ? "In Stock"
                                            : "Out of Stock",
                                        style: const TextStyle(
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    "Description:",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    product.productDescription,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
              return SizedBox.shrink();
            }(),
          ),
          bottomNavigationBar: (state is ProductDetailLoaded)
              ? BottomAppBar(
                  color: Colors.white,
                  child: userRole == "vendor"
                      ? FilledButton.icon(
                          onPressed: () {
                            context.pushNamed('edit-product',
                                extra: state.product);
                          },
                          label: const Text("Edit Product"),
                          icon: Icon(Icons.edit),
                        )
                      : userRole == "customer"
                          ? FilledButton(
                              onPressed: () {
                                _showOrderStockPopup(state.product);
                              },
                              child: const Text("Order Stock"),
                            )
                          : const SizedBox.shrink(),
                )
              : null, // <== Don't show anything if not loaded
        );
      },
    );
  }

  void _showOrderStockPopup(ProductModel product) {
    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black12,
      context: context,
      useSafeArea: true,
      builder: (context) {
        return OrderStockPopup(product: product);
      },
    );
  }
}
