import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/bottom_sheet_widget.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void showProfileValueUpdatePopup(
  BuildContext context, {
  required String columnName,
  required String title,
  required String currentValue,
  String? Function(String?)? validator,
}) {
  showModalBottomSheet(
    backgroundColor: Colors.transparent,
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return ProfileValueUpdatePopup(
        title: title,
        columnName: columnName,
        currentValue: currentValue,
        validator: validator,
      );
    },
  );
}

class ProfileValueUpdatePopup extends StatefulWidget {
  final String title;
  final String columnName;
  final String currentValue;
  final String? Function(String?)? validator;

  const ProfileValueUpdatePopup({
    super.key,
    required this.title,
    required this.columnName,
    required this.currentValue,
    this.validator,
  });

  @override
  State<ProfileValueUpdatePopup> createState() =>
      _ProfileValueUpdatePopupState();
}

class _ProfileValueUpdatePopupState extends State<ProfileValueUpdatePopup> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    _controller = TextEditingController(text: widget.currentValue);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSubmit(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? "";
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ProfileBloc>().add(
            UpdateUserProfile(
              data: {
                widget.columnName: _controller.text.trim(),
                "updated_at": DateTime.now().toIso8601String(),
              },
              userId: userId,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded) {
          context.pop();
        }

        if (state is ProfileError) {
          showErrorToast(message: state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is ProfileLoading;

        return BottomSheetWidget(
          title: widget.title,
          canClose: !isLoading,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _controller,
                  validator: widget.validator,
                  decoration: InputDecoration(
                    labelText: widget.title,
                  ),
                ),
                const SizedBox(height: 16),
                isLoading
                    ? const LoadingIndicator()
                    : FilledButton(
                        onPressed: () => _onSubmit(context),
                        child: const Text("Update"),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
