import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/features/profile/presentation/widgets/profile_value_update_popup.dart';
import '../bloc/profile_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<ProfileBloc>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: DefaultStyledContainer(
          child: ListView(
            children: ListTile.divideTiles(context: context, tiles: [
              ListTile(
                onTap: () {
                  showProfileValueUpdatePopup(context,
                      columnName: 'name',
                      title: "Name",
                      currentValue: currentUser?.name ?? "NULL",
                      validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    if (!nameRegExp.hasMatch(value)) {
                      return 'Invalid name format';
                    }
                    return null;
                  });
                },
                leading: const Icon(Icons.person_rounded),
                title: Text(currentUser?.name ?? "NULL"),
                trailing: const Icon(CupertinoIcons.pencil),
              ),
              ListTile(
                leading: const Icon(Icons.email_rounded),
                title: Text(currentUser?.email ?? "NULL"),
              ),
              ListTile(
                onTap: () {
                  showProfileValueUpdatePopup(context,
                      columnName: 'phone',
                      title: "Phone",
                      currentValue: currentUser?.phone ?? "NULL",
                      validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    if (!phoneRegex.hasMatch(value)) {
                      return 'Invalid phone number format';
                    }
                    return null;
                  });
                },
                leading: const Icon(Icons.phone_android_outlined),
                title: Text(currentUser?.phone ?? "NULL"),
                trailing: const Icon(CupertinoIcons.pencil),
              ),
              ListTile(
                onTap: () {
                  showProfileValueUpdatePopup(context,
                      columnName: 'company_name',
                      title: "Company Name",
                      currentValue: currentUser?.companyName ?? "NULL",
                      validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Company name is required';
                    }
                    return null;
                  });
                },
                leading: const Icon(Icons.factory),
                title: Text(currentUser?.companyName ?? "NULL"),
                trailing: const Icon(CupertinoIcons.pencil),
              ),
              ListTile(
                onTap: () {
                  showProfileValueUpdatePopup(context,
                      columnName: 'address',
                      title: "Address",
                      currentValue: currentUser?.address ?? "NULL",
                      validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Address is required';
                    }
                    if (!addressRegExp.hasMatch(value)) {
                      return 'Invalid address format';
                    }
                    return null;
                  });
                },
                leading: const Icon(Icons.location_city),
                title: Text(currentUser?.address ?? "NULL"),
                trailing: const Icon(CupertinoIcons.pencil),
              ),
            ]).toList(),
          ),
        ),
      ),
    );
  }
}
