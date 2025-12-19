import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';

import '../../data/model/inventory_model.dart';
import '../bloc/inventory_bloc.dart';
import '../widgets/update_stock_popup.dart';
import '/core/config/assets/svgs.dart';
import '/core/extension/stock_level_widget.dart';

class InventoryScreen extends StatefulWidget {
  final String customerId;
  const InventoryScreen({super.key, required this.customerId});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  Widget build(BuildContext context) {
    final customerId = context.read<UserRoleCubit>().roleId;
    final currentUser = context.read<ProfileBloc>().currentUser;
    return BlocProvider(
      create: (_) => getIt<InventoryBloc>()
        ..add(LoadInventoryItems(customerId: customerId!)),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Hi, ${currentUser!.name.split(' ').first}"),
        ),
        body: () {
          return BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () => _onRefresh(context),
                child: () {
                  if (state is InventoryLoading) {
                    return const Center(child: LoadingIndicator());
                  } else if (state is InventoryError) {
                    return PlaceHolderWidget(
                      svgPath: Svgs.noData,
                      title: "Something went wrong!",
                      message: state.message,
                    );
                  } else if (state is InventoryLoaded) {
                    if (state.inventoryItems.isEmpty) {
                      return const PlaceHolderWidget(
                        svgPath: Svgs.noData,
                        title: "No Inventory Items",
                        message:
                            "It looks like there are no items in your inventory. Start by adding some products to keep track.",
                      );
                    }

                    return ListView.builder(
                      itemCount: state.inventoryItems.length,
                      itemBuilder: (context, index) {
                        final product = state.inventoryItems[index].product;
                        return GestureDetector(
                          onTap: () {
                            // TODO: handle the inventoy details
                            // naigate to inventory detail screen

                            // for now just product details
                            context.pushNamed(
                              'product-details',
                              pathParameters: {"id": product.id},
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: DefaultStyledContainer(
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: ColoredBox(
                                          color: Colors.grey.shade200,
                                          child: product.photoUrl.isNotEmpty
                                              ? CachedNetworkImage(
                                                  fit: BoxFit.cover,
                                                  imageUrl: product.photoUrl,
                                                  height: 60,
                                                  width: 60,
                                                )
                                              : const SizedBox.square(
                                                  dimension: 60,
                                                  child: Center(
                                                    child: Icon(
                                                      Icons
                                                          .image_not_supported_outlined,
                                                      size: 40,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.productName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              "\$${product.price.toString()}",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 15,
                                        ),
                                      )
                                    ],
                                  ),
                                  Divider(color: Colors.grey.shade200),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "${state.inventoryItems[index].stockLevel} Pcs",
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              state.inventoryItems[index]
                                                  .stockLevel
                                                  .getStockLevel(),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 45,
                                          width: 100,
                                          child: FittedBox(
                                            child: OutlinedButton(
                                              onPressed: () {
                                                _showUpdateStockPopup(
                                                  context,
                                                  inventoryItem: state
                                                      .inventoryItems[index],
                                                );
                                              },
                                              child: const Text("Update Stock"),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ).animate().fade(
                              delay: Duration(
                                milliseconds: 200 + (index * 50),
                              ),
                            );
                      },
                    );
                  } else {
                    return PlaceHolderWidget(
                      svgPath: Svgs.noData,
                      title: "Unknown error occured",
                      message: "Something went wrong, please try again later",
                    );
                  }
                }(),
              );
            },
          );
        }(),
      ),
    );
  }

  void _showUpdateStockPopup(BuildContext outerContext,
      {required InventoryItem inventoryItem}) {
    showModalBottomSheet(
      // clipBehavior: Clip.none,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black12,
      context: context,
      useSafeArea: true,
      builder: (context) {
        return UpdateStockPopup(
          item: inventoryItem,
          onStockUpdated: () {
            Navigator.of(context).pop(); // Dismiss the modal first
            if (mounted) {
              outerContext.read<InventoryBloc>().add(
                    LoadInventoryItems(customerId: widget.customerId),
                  );
            }
          },
        );
      },
    );
  }

  Future<void> _onRefresh(BuildContext context) async {
    context.read<InventoryBloc>().add(
          LoadInventoryItems(customerId: widget.customerId),
        );
  }
}
