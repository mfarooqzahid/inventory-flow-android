import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/di/get_it.dart';

import '../../data/models/product.dart';
import '../bloc/product_bloc.dart';

class AddProducts extends StatefulWidget {
  final String vendorId;
  final ProductModel? productModel;
  const AddProducts({
    super.key,
    this.productModel,
    required this.vendorId,
  });

  @override
  State<AddProducts> createState() => AddProductsState();
}

class AddProductsState extends State<AddProducts> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController skuController;
  late TextEditingController priceController;
  late TextEditingController descriptionController;
  late ValueNotifier<bool> inStock;
  late ProductModel productModel;

  final imageFile = ValueNotifier<File?>(null);

  @override
  void initState() {
    nameController =
        TextEditingController(text: widget.productModel?.productName);
    skuController = TextEditingController(text: widget.productModel?.sku);
    inStock = ValueNotifier(widget.productModel?.inStock ?? false);
    priceController =
        TextEditingController(text: widget.productModel?.price.toString());
    descriptionController =
        TextEditingController(text: widget.productModel?.productDescription);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductBloc>(),
      child: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductError) {
            showErrorToast(message: state.message);
          }

          if (state is ProductAdded) {
            showSuccessToast(message: "Product was added");
            context.pop();
          }
          if (state is ProductUpdated) {
            showSuccessToast(message: "Product was updated");
            context.pop();
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: const Text("Add Product"),
            ),
            body: NotificationListener(
              onNotification: (OverscrollIndicatorNotification notification) {
                notification.disallowIndicator();
                return true;
              },
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  Form(
                    key: formKey,
                    child: Column(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () async {
                            // pick product Image
                            final pickedimage = await ImagePicker()
                                .pickImage(source: ImageSource.gallery);

                            if (pickedimage != null) {
                              imageFile.value = File(pickedimage.path);
                            }
                          },
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ValueListenableBuilder(
                              valueListenable: imageFile,
                              builder: (context, value, child) {
                                if (value != null) {
                                  return Image.file(imageFile.value!);
                                }
                                if (widget.productModel != null) {
                                  return CachedNetworkImage(
                                    imageUrl: widget.productModel!.photoUrl,
                                  );
                                }

                                return Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(CupertinoIcons.cloud_upload),
                                      Text("Upload product Image")
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            hintText: "Product Name*",
                          ),
                          validator: (value) => value!.isEmpty
                              ? "Product name is required"
                              : null,
                        ),
                        TextFormField(
                          controller: skuController,
                          decoration: const InputDecoration(
                            hintText: "SKU(Stock Keeping Unit)*",
                          ),
                          validator: (value) =>
                              value!.isEmpty ? "SKU is required" : null,
                        ),
                        ListTile(
                          title: Text("In Stock?"),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(12),
                              side: BorderSide(
                                width: 1,
                                color: Colors.grey.shade300,
                              )),
                          trailing: ValueListenableBuilder(
                              valueListenable: inStock,
                              builder: (context, value, child) {
                                return Switch.adaptive(
                                  value: value,
                                  onChanged: (value) {
                                    inStock.value = value;
                                  },
                                );
                              }),
                        ),
                        TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(
                            hintText: "Price",
                          ),
                          validator: (value) =>
                              value!.isNotEmpty && !priceRegExp.hasMatch(value)
                                  ? "Please enter a valid price"
                                  : null,
                        ),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText: "Product Description ",
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                  state is ProductLoading
                      ? const Center(child: LoadingIndicator())
                      : FilledButton.icon(
                          onPressed: () {
                            // update product
                            if (widget.productModel != null) {
                              _upadateProduct(context);
                              return;
                            }

                            // add/upload new product
                            _uploadProduct(context);
                          },
                          label: Text(
                            widget.productModel != null
                                ? "update Product"
                                : "Upload Product",
                          ),
                          icon: const Icon(Icons.cloud_upload_outlined),
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    skuController.dispose();
    inStock.dispose();
    priceController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _uploadProduct(BuildContext context) async {
    if (imageFile.value == null) {
      showErrorToast(message: "Image is required");
      return;
    }
    if (formKey.currentState!.validate()) {
      context.read<ProductBloc>().add(AddProductEvent(
            vendorId: widget.vendorId,
            imageFile: imageFile.value!,
            name: nameController.text.trim(),
            sku: skuController.text.trim(),
            inStock: inStock.value,
            price: double.parse(priceController.text.trim()),
            description: descriptionController.text.trim(),
          ));
    }
  }

  Future<void> _upadateProduct(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      context.read<ProductBloc>().add(UpdateProductEvent(
            id: widget.productModel!.id,
            imageUrl: widget.productModel!.photoUrl,
            vendorId: widget.vendorId,
            imageFile: imageFile.value,
            name: nameController.text.trim(),
            sku: skuController.text.trim(),
            inStock: inStock.value,
            price: double.parse(priceController.text.trim()),
            description: descriptionController.text.trim(),
          ));
    }
  }
}
