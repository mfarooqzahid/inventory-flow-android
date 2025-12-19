import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';
import 'package:inventory_flow/features/products/presentation/widget/product_card.dart';
import '../bloc/product_bloc.dart';
import '/core/config/assets/svgs.dart';
import '../../../../core/widget/loading_indicator.dart';
import '../../../../core/widget/place_holder_widget.dart';

class ProductsScreen extends StatefulWidget {
  final String vendorId;
  const ProductsScreen({super.key, required this.vendorId});

  @override
  State<ProductsScreen> createState() => ProductsScreenState();
}

class ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userRole = context.watch<UserRoleCubit>().state.role;
    return BlocProvider(
      create: (context) => getIt<ProductBloc>()
        ..add(
          LoadVendorProducts(vendorId: widget.vendorId),
        ),
      child: Scaffold(
        appBar: userRole == "vendor"
            ? AppBar(
                titleSpacing: 0,
                title: const Text("Stock Analytics"),
              )
            : AppBar(
                title: const Text("Products"),
              ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            return RefreshIndicator(
                backgroundColor: Colors.white,
                elevation: 0,
                onRefresh: () async {
                  context.read<ProductBloc>().add(
                        LoadVendorProducts(vendorId: widget.vendorId),
                      );
                },
                child: () {
                  if (state is ProductLoading) {
                    return const Center(child: LoadingIndicator());
                  }

                  if (state is ProductError) {
                    return PlaceHolderWidget(
                      svgPath: Svgs.accessDenied,
                      title: "Something Went Wrong",
                      message: state.message,
                    );
                  }

                  if (state is ProductLoaded) {
                    // Show Empty Widget
                    if (state.products.isEmpty) {
                      return const PlaceHolderWidget(
                        svgPath: Svgs.noData,
                        title: "No Products Available",
                        message:
                            "You haven't added any products yet. Start by adding a new product to get started.",
                      );
                    }
                    return NotificationListener(
                      onNotification:
                          (OverscrollIndicatorNotification notification) {
                        notification.disallowIndicator();
                        return true;
                      },
                      child: ListView.builder(
                        itemCount: state.products.length,
                        itemBuilder: (context, index) {
                          final product = state.products[index];
                          return Padding(
                            padding: const EdgeInsets.all(4),
                            child: GestureDetector(
                              onTap: () {
                                context.pushNamed("product-details",
                                    pathParameters: {"id": product.id});
                              },
                              child:
                                  ProductCard(product: product).animate().fade(
                                        delay: Duration(
                                          milliseconds: 100 + (index * 50),
                                        ),
                                      ),
                            ),
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                }());
          },
        ),
      ),
    );
  }
}
