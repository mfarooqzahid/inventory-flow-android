import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/bottom_sheet_widget.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/features/inventory/inventory.dart';

class UpdateStockPopup extends StatefulWidget {
  final InventoryItem item;
  final VoidCallback onStockUpdated;
  const UpdateStockPopup(
      {super.key, required this.item, required this.onStockUpdated});

  @override
  State<UpdateStockPopup> createState() => _UpdateStockPopupState();
}

class _UpdateStockPopupState extends State<UpdateStockPopup> {
  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I<InventoryBloc>(),
      child: BlocConsumer<InventoryBloc, InventoryState>(
        listener: (context, state) {
          if (state is InventoryError) {
            showErrorToast(message: state.message);
          }

          if (state is StockLevelUpdated) {
            showSuccessToast(message: "Stock updated successfully");
            widget.onStockUpdated.call();
          }
        },
        builder: (context, state) {
          final product = widget.item.product;
          return PopScope(
            canPop: state is! InventoryLoading,
            child: BottomSheetWidget(
              title: "Update Stock",
              canClose: state is! InventoryLoading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ColoredBox(
                          color: Colors.grey.shade300,
                          child: CachedNetworkImage(
                            height: 60,
                            width: 60,
                            fit: BoxFit.contain,
                            imageUrl: product.photoUrl,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.productName,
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
                                    text: product.sku,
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
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        "Current Stock: ${widget.item.stockLevel} pcs",
                        style: TextStyle(
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                  ),
                  Form(
                    key: formKey,
                    child: TextFormField(
                      enabled: state is! InventoryLoading,
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter stock quantity to update";
                        }

                        if (!stockRegExp.hasMatch(value)) {
                          return "Please enter a valid stock quantity";
                        }

                        int? newQuantity = int.tryParse(value);
                        int? previousQuantity = widget.item.stockLevel;

                        if (newQuantity == null) {
                          return "Invalid input. Enter a numeric value.";
                        }

                        if (newQuantity > previousQuantity) {
                          return "New stock quantity should not be greater than the previous stock ($previousQuantity)";
                        }

                        return null; // Valid input.
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        hintText: "Stock Quantity (e.g., 10)",
                      ),
                    ),
                  ),
                  if (state is InventoryError)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          "Error: ${state.message}",
                          style: const TextStyle(color: Colors.deepPurple),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  state is InventoryLoading
                      ? const Center(child: LoadingIndicator())
                      : FilledButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              context.read<InventoryBloc>().add(
                                    UpdateStockLevel(
                                      stockId: widget.item.id,
                                      stockLevel: int.parse(
                                          quantityController.text.trim()),
                                    ),
                                  );
                            }
                          },
                          child: const Text("Update"),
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
