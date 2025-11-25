import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/extensions/extensions.dart';
import 'package:campaign_flutter_frontend/core/models/users/get_users_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/assets_paths.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/screens/profile/blocs/user_profile_bloc/userprofile_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import '../../widgets/common_appbar.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/sidebar.dart';

@RoutePage()
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _isEditing = ValueNotifier(false);

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;

  @override
  void initState() {
    firstNameController = TextEditingController();
    lastNameController = TextEditingController();
    context.read<UserprofileBloc>().add(const UserProfileGetEvent());

    super.initState();
  }

  String getInitials(final String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0][0].toUpperCase(); // Single name
    } else {
      final String first = parts[0][0];
      final String last = parts[parts.length - 1][0];
      return (first + last).toUpperCase();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: context.screenWidth < 650
          ? const CommonAppBar(
              title: AppStrrings.profile,
              showBackButton: true,
            )
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (final context, final constraints) {
            return BlocConsumer<UserprofileBloc, UserProfileState>(
              listener: (final context, final state) {
                if (state is UserProfileGetState) {
                  firstNameController.text = state.user?.firstName ?? "";
                  lastNameController.text = state.user?.lastName ?? "";
                }

                if (state is UserProfileUpdateSuccessState) {
                  _isEditing.value = false;
                  context
                      .read<UserprofileBloc>()
                      .add(const UserProfileGetEvent(isLoading: false));
                }
              },
              buildWhen: (final previous, final current) {
                if (current != previous) {
                  return true;
                }
                return false;
              },
              builder: (final context, final state) {
                return Row(
                  children: [
                    if (constraints.maxWidth > 650) ...[
                      const Sidebar(),
                      // Vertical Divider
                      const CustomVerticalDivider(),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (context.screenWidth > 600) ...[
                            const CommonWebAppbar(),
                          ],
                          (state is UserProfileLoadingState)
                              ? Container(
                                  margin: EdgeInsets.only(
                                    top: MediaQuery.of(context).size.height / 3,
                                  ),
                                  alignment: Alignment.center,
                                  child: const AdaptivePlatformLoader(),
                                )
                              : Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        AppStrrings.profile,
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 44,
                                            backgroundColor: Colors.grey,
                                            child: CircleAvatar(
                                              radius: 40,
                                              backgroundColor: Colors.white70,
                                              child: Text(
                                                getInitials(
                                                  "${state.user?.firstName} ${state.user?.lastName}",
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 35,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 24),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      "${state.user?.firstName} ${state.user?.lastName}",
                                                      style: const TextStyle(
                                                        fontSize: 25,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                    InkWell(
                                                      onTap: () {
                                                        _isEditing.value = true;
                                                      },
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        5,
                                                      ),
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5),
                                                        color:
                                                            Colors.transparent,
                                                        child: SvgPicture.asset(
                                                          AssetsPaths
                                                              .editPenWithoutUnderLineSvg,
                                                          height: 20,
                                                          width: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                  state.user?.email ??
                                                      "john@example.com",
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Profile Details

                                      const SizedBox(
                                        height: 25,
                                      ),

                                      ValueListenableBuilder(
                                        valueListenable: _isEditing,
                                        builder: (final context, final isEditingValue,final  _) {
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Form(
                                                key: _formKey,
                                                child: buildResponsiveWidgets2(
                                                  context.screenWidth < 650,
                                                  widgets: [
                                                    _buildTextField(
                                                      label:
                                                          AppStrrings.firstName,
                                                      controller:
                                                          firstNameController,
                                                      validator: FormValidator
                                                          .firstNameValidator,
                                                      enabled: isEditingValue,
                                                    ),
                                                    _buildTextField(
                                                      label:
                                                          AppStrrings.lastName,
                                                      controller:
                                                          lastNameController,
                                                      validator: FormValidator
                                                          .lastNameValidator,
                                                      enabled: isEditingValue,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 15,
                                              ),
                                              isEditingValue
                                                  ? Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        BuildButton(
                                                          width: 100,
                                                          text: AppStrrings
                                                              .cancel,
                                                          textColor:
                                                              Colors.black,
                                                          bgColor: Colors.white,
                                                          onPressed: () {
                                                            _formKey
                                                                .currentState!
                                                                .reset();

                                                            _isEditing.value =
                                                                false;
                                                          },
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        BuildButton(
                                                          width: 100,
                                                          text: (state
                                                                  is UserProfileUpdateLoadingState)
                                                              ? AppStrrings
                                                                  .saving3dot
                                                              : AppStrrings
                                                                  .save,
                                                          textColor:
                                                              Colors.white,
                                                          bgColor: Colors.black,
                                                          onPressed: () {
                                                            if (_formKey
                                                                .currentState!
                                                                .validate()) {
                                                              context
                                                                  .read<
                                                                      UserprofileBloc>()
                                                                  .add(
                                                                    UserProfileUpdateEvent(
                                                                      user:
                                                                          User(
                                                                        firstName: firstNameController
                                                                            .text
                                                                            .trim(),
                                                                        lastName: lastNameController
                                                                            .text
                                                                            .trim(),
                                                                      ),
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        ),
                                                      ],
                                                    )
                                                  : const SizedBox.shrink(),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required final String label,
    required final TextEditingController controller,
    required final String? Function(String?) validator,
    required final bool enabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        TextFormField(
          enabled: enabled,
          controller: controller,
          decoration: styleTextField(label),
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  InputDecoration styleTextField(final hintText) {
    return InputDecoration(
      hintText: "${AppStrrings.enter} $hintText",
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(
          color: Color.fromRGBO(223, 223, 223, 1),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      fillColor: const Color.fromRGBO(245, 245, 245, 1),
      filled: true,
      contentPadding: const EdgeInsets.all(16),
    );
  }
}
