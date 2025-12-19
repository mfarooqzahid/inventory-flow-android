import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/core/config/assets/svgs.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/widget/place_holder_widget.dart';
import 'package:inventory_flow/di/get_it.dart';
import '../../../../profile/presentation/bloc/profile_bloc.dart';

import 'package:url_launcher/url_launcher.dart';

class UserProfileViewScreen extends StatelessWidget {
  final String userId;
  const UserProfileViewScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProfileBloc>()
        ..add(GetUserProfile(
          userId: userId,
        )),
      child: Scaffold(
        appBar: AppBar(),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return Center(
                child: LoadingIndicator(),
              );
            }
            if (state is ProfileError) {
              return PlaceHolderWidget(
                svgPath: Svgs.accessDenied,
                title: "Something went wrong",
                message: state.message,
              );
            }
            if (state is ProfileLoaded) {
              final user = state.user!;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: DefaultStyledContainer(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: ListTile.divideTiles(
                      context: context,
                      tiles: [
                        ListTile(
                          leading: Icon(Icons.person_rounded),
                          title: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ListTile(
                          leading: Icon(Icons.email_rounded),
                          title: Text(
                            user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Icon(Icons.arrow_outward_rounded),
                          onTap: () async {
                            final email = user.email.trim();
                            final subject =
                                Uri.encodeComponent("Regarding your account");
                            final body =
                                Uri.encodeComponent("Hi ${user.name},\n\n");
                            final url =
                                'mailto:$email?subject=$subject&body=$body';
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(Uri.parse(url));
                            } else {
                              if (!context.mounted) return;
                              showErrorToast(
                                  message: 'Could not launch email app');
                            }
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.phone_android_outlined),
                          title: Text(user.phone),
                          trailing: Icon(Icons.arrow_outward_rounded),
                          onTap: () async {
                            final phone = user.phone.trim();
                            final message =
                                Uri.encodeComponent("Hello ${user.name},");
                            final url = 'sms:$phone?body=$message';
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(Uri.parse(url));
                            } else {
                              if (!context.mounted) return;
                              showErrorToast(
                                  message: 'Could not launch SMS app');
                            }
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.factory),
                          title: Text(user.companyName),
                        ),
                        ListTile(
                          leading: Icon(Icons.location_city),
                          title: Text(user.address),
                          trailing: Icon(Icons.arrow_outward_rounded),
                          onTap: () async {
                            final address =
                                Uri.encodeComponent(user.address.trim());
                            final url =
                                'https://www.google.com/maps/search/?api=1&query=$address';

                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(Uri.parse(url),
                                  mode: LaunchMode.externalApplication);
                            } else {
                              if (!context.mounted) return;
                              showErrorToast(
                                  message: 'Could not open Google Maps');
                            }
                          },
                        ),
                      ],
                    ).toList(),
                  ),
                ),
              );
            }

            return SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
