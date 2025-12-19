import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/di/get_it.dart';
import '../bloc/order_bloc.dart';

class OrderStepper extends StatefulWidget {
  final String status; // "pending", "processed", "shipped"
  final String orderId;
  final VoidCallback onStatusChanged;

  const OrderStepper({
    super.key,
    required this.status,
    required this.orderId,
    required this.onStatusChanged,
  });

  @override
  State<OrderStepper> createState() => _OrderStepperState();
}

class _OrderStepperState extends State<OrderStepper> {
  int _currentStep = 0;

  final Map<String, int> statusToIndex = {
    "pending": 0,
    "processing": 1,
    "shipped": 2,
    "completed": 3,
  };

  @override
  void initState() {
    super.initState();
    _currentStep = statusToIndex[widget.status] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<OrderBloc>(),
      child: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderError) {
            showErrorToast(message: state.message);
          }
          if (state is OrderStatusUpdated) {
            widget.onStatusChanged();
          }
        },
        builder: (context, state) {
          return DefaultStyledContainer(
            child: Stepper(
              physics: NeverScrollableScrollPhysics(),
              currentStep: _currentStep,
              onStepTapped: (_) {}, // Disable manual taps
              controlsBuilder: (context, details) => const SizedBox.shrink(),
              steps: [
                Step(
                  title: const Text("Pending"),
                  content: FilledButton(
                    onPressed: state is OrderLoading
                        ? null
                        : () {
                            context.read<OrderBloc>().add(
                                  UpdateOrderStatusEvent(
                                      orderId: widget.orderId,
                                      newStatus: "processing"),
                                );
                          },
                    child: const Text("Process Order"),
                  ),
                  isActive: _currentStep == 0,
                  state:
                      _currentStep > 0 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text("Processed"),
                  content: FilledButton(
                    onPressed: state is OrderLoading
                        ? null
                        : () {
                            context.read<OrderBloc>().add(
                                  UpdateOrderStatusEvent(
                                      orderId: widget.orderId,
                                      newStatus: "shipped"),
                                );
                          },
                    child: const Text("Mark as Shipped"),
                  ),
                  isActive: _currentStep == 1,
                  state:
                      _currentStep > 1 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text("Shipped"),
                  content: FilledButton(
                    onPressed:
                        // disable the button when the status is completed
                        state is OrderLoading || widget.status == "completed"
                            ? null
                            : () {
                                context.read<OrderBloc>().add(
                                      UpdateOrderStatusEvent(
                                          orderId: widget.orderId,
                                          newStatus: "completed"),
                                    );
                              },
                    child: const Text("Mark as Complete"),
                  ),
                  isActive: _currentStep == 2,
                  state:
                      _currentStep > 2 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text("Completed"),
                  content: SizedBox.shrink(),
                  isActive: _currentStep == 3,
                  state:
                      _currentStep > 2 ? StepState.complete : StepState.indexed,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
