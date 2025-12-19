import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/features/shared/settings/presentation/widget/signout_tile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:inventory_flow/core/config/firebase_messaging_service.dart';
import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/di/get_it.dart';

import '../../data/model/user.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/complete_profile_page_section.dart';
import '/core/utils/snakbar_family.dart';

class CompleteProfileScreen extends StatefulWidget {
  final bool? isEditingProfile;
  const CompleteProfileScreen({super.key, this.isEditingProfile = false});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  TextEditingController emailController = TextEditingController(
      text: getIt<SupabaseClient>().auth.currentUser?.email);
  TextEditingController nameController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    nameController.addListener(_onTextChanged);
    phoneController.addListener(_onTextChanged);
    companyNameController.addListener(_onTextChanged);
    addressController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileError) {
          showErrorToast(message: state.message);
        }
        if (state is ProfileCreated) {
          context.goNamed('select-role');
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: const Text("Complete Profile"),
            actions: [SignoutWidget.icon()],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        /// Page 1 - Intro + Email (non-editable) and name
                        CompleteProfilePageSection(
                          title: "Welcome to Your Profile",
                          subtitle: "Start by confirming your registered email",
                          children: [
                            TextFormField(
                              controller: emailController,
                              decoration:
                                  const InputDecoration(labelText: "Email"),
                              enabled: false,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: nameController,
                              decoration:
                                  const InputDecoration(labelText: "Name"),
                              validator: (value) =>
                                  value!.isEmpty ? "Name is required" : null,
                            ),
                          ],
                        ),

                        /// Page 2 - Personal Info
                        CompleteProfilePageSection(
                          title: "Your Contact Information",
                          subtitle:
                              "Provide your contact info so customers can reach you",
                          children: [
                            TextFormField(
                              controller: phoneController,
                              decoration:
                                  const InputDecoration(labelText: "Phone"),
                              validator: (value) =>
                                  value!.isEmpty ? "Phone is required" : null,
                            ),
                          ],
                        ),

                        /// Page 3 - Company Info
                        CompleteProfilePageSection(
                          title: "Company Information",
                          subtitle: "Where do you work?",
                          children: [
                            TextFormField(
                              controller: companyNameController,
                              decoration: const InputDecoration(
                                  labelText: "Company Name"),
                              validator: (value) => value!.isEmpty
                                  ? "Company Name is required"
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: addressController,
                              decoration:
                                  const InputDecoration(labelText: "Address"),
                              validator: (value) =>
                                  value!.isEmpty ? "Address is required" : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_currentPage < 2)
                    FilledButton(
                      onPressed: _canProceedToNext() ? _nextPage : null,
                      child: const Text("Next"),
                    )
                  else
                    BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, state) {
                        if (state is ProfileLoading) {
                          return const LoadingIndicator();
                        }
                        return FilledButton.icon(
                          onPressed: _canSubmit() ? _submitForm : null,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text("Submit"),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool _canProceedToNext() {
    if (_currentPage == 0) {
      // Page 1 validation (Name)
      final name = nameController.text.trim();
      return name.isNotEmpty && nameRegExp.hasMatch(name);
    } else if (_currentPage == 1) {
      // Page 2 validation (Phone Number)
      final phone = phoneController.text.trim();
      return phone.isNotEmpty &&
          phoneRegex.hasMatch(phone) &&
          phone.length >= 10;
    }
    return false;
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
    }
  }

  bool _canSubmit() {
    // Page 3 validation (Company Info)
    final companyName = companyNameController.text.trim();
    final address = addressController.text.trim();
    return companyName.isNotEmpty &&
        nameRegExp.hasMatch(companyName) &&
        address.isNotEmpty &&
        addressRegExp.hasMatch(address);
  }

  void _submitForm() async {
    final fcmTocken = await FirebaseMessagingService().getToken() ?? "";
    UserModel userModel = UserModel(
      email: emailController.text.trim(),
      address: addressController.text.trim(),
      phone: phoneController.text.trim(),
      name: nameController.text.trim(),
      companyName: companyNameController.text.trim(),
      deviceToken: fcmTocken,
    );
    if (!mounted) return;
    context.read<ProfileBloc>().add(SubmitProfile(userModel: userModel));
  }

  @override
  void dispose() {
    // Remove listeners to prevent memory leaks
    nameController.removeListener(_onTextChanged);
    phoneController.removeListener(_onTextChanged);
    companyNameController.removeListener(_onTextChanged);
    addressController.removeListener(_onTextChanged);

    // Dispose controllers
    nameController.dispose();
    phoneController.dispose();
    companyNameController.dispose();
    addressController.dispose();

    super.dispose();
  }
}
