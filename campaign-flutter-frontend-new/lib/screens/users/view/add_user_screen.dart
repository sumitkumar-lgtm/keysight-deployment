import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/users/widgets/custom_tactics_container.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/dropdown_header_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/providers/user_provider.dart';
import '../../widgets/common_widgets.dart';
import '../bloc/user_bloc.dart';

@RoutePage()
class AddUserScreen extends StatefulWidget {
  AddUserScreen({
    super.key,
    @PathParam("mode") required final String mode,
    @QueryParam("userId") this.userId,
    @PathParam("resendInvite") this.resendInvite,
  }) : mode = _parseMode(mode);
  final PageMode mode;
  final String? userId;
  final bool? resendInvite;

  static PageMode _parseMode(final String value) {
    return PageMode.values.firstWhere(
      (final e) => e.name == value,
      orElse: () => PageMode.add,
    );
  }

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  String? region;
  List<String> tatcis = [];
  List<String> regionList = [];

  List<String>? copiedTactics;

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  final ValueNotifier<bool> _ssoEnabled = ValueNotifier(false);
  final TextEditingController _tempPasswordController = TextEditingController();
  final List<ValueNotifier<bool>> expansionStates = [ValueNotifier(true)];

  String? _selectedRole;
  final ValueNotifier<bool> _enableExport = ValueNotifier(false);
  final ValueNotifier<bool> _tempPassword = ValueNotifier(false);

  final currentUser = getIt.get<UserProvider>().user;
  bool _isLoading = false;
  String selectedTactic = "";
  ValueNotifier<List<RegionalTacticsDetails>> regionTacticListNotifier =
      ValueNotifier([RegionalTacticsDetails(tactic: [], region: "")]);

  void addRegionTactic() {
    setState(() {
      regionTacticListNotifier.value
          .add(RegionalTacticsDetails(tactic: [], region: ""));
    });
    expansionStates.add(ValueNotifier(true));
  }

  void removeRegionTactic(final int index) {
    if (regionTacticListNotifier.value.length == 1) return;
    setState(() {
      regionTacticListNotifier.value.removeAt(index);
    });
    expansionStates.removeAt(index);
  }

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    context.read<CampaignBloc>().add(LoadCampaignFields());
    if (widget.mode == PageMode.edit && widget.userId != null) {
      final request = FetchUserByIdRequest(userId: widget.userId!);
      context
          .read<UserBloc>()
          .add(FetchUserById(fetchUserByIdRequest: request));
    }
  }

  static const WidgetStateProperty<Icon> thumbIcon =
      WidgetStateProperty<Icon>.fromMap(
    <WidgetStatesConstraint, Icon>{
      WidgetState.selected: Icon(
        Icons.check,
        color: Colors.green,
      ),
      WidgetState.any: Icon(
        Icons.close,
        color: Colors.red,
      ),
    },
  );

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _ssoEnabled.dispose();
    _tempPasswordController.dispose();
    for (final element in expansionStates) {
      element.dispose();
    }
    super.dispose();
  }

  bool _isRegionDisabled(final int currentIndex, final String candidateRegion) {
    if (candidateRegion.isEmpty) return false;
    for (int i = 0; i < regionTacticListNotifier.value.length; i++) {
      if (i == currentIndex) continue;
      if (regionTacticListNotifier.value[i].region == candidateRegion) {
        return true;
      }
    }
    return false;
  }

  void closeLoader() {
    if (_isLoading && mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final bool isMobile = context.screenWidth < 650;
    return ResponsiveScaffold(
      title: widget.mode == PageMode.edit
          ? AppStrrings.editUser
          : AppStrrings.addUser,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocConsumer<CampaignBloc, CampaignState>(
                listener: (final context, final state) {
                  regionList = state.campaignFields?.region?.values ?? [];
                  state.campaignFields?.campaignTactics?.values?.entries
                      .forEach((final element) {
                    element.value?.entries.forEach((final ele) {
                      if (ele.key.isNotEmpty) {
                        tatcis.add(ele.key);
                      }
                    });
                  });
                  tatcis.toSet().toList();
                },
                builder: (final context, final state) {
                  return BlocConsumer<UserBloc, UserState>(
                    listener: (final context, final state) {
                      if (_isLoading && mounted) {
                        closeLoader();
                      }
                      if (state is UserInvited) {
                        showSuccessEventModal(context);
                      }

                      if (state is UserLoaded) {
                        WidgetsBinding.instance.addPostFrameCallback((final _) async {
                          await AutoRouter.of(context)
                              .replace(const UserRoute())
                              .then((final _) {
                            if (context.mounted) {
                              context.read<UserBloc>().add(const LoadUsers());
                            }
                          });
                        });
                      }
                      if (state is UserFetchedById) {
                        final user = state.fetchUserByIdResponse.data!.user!;
                        _firstNameController =
                            TextEditingController(text: user.firstName);
                        _lastNameController =
                            TextEditingController(text: user.lastName);
                        _emailController =
                            TextEditingController(text: user.email);
                        _selectedRole = user.role;
                        _enableExport.value = user.isExportEnabled ?? false;
                        _ssoEnabled.value = user.ssoEnabled ?? false;

                        regionTacticListNotifier.value =
                            user.regionalTacticsDetails != null &&
                                    user.regionalTacticsDetails!.isNotEmpty
                                ? user.regionalTacticsDetails!
                                : [
                                    RegionalTacticsDetails(
                                      tactic: [],
                                      region: "",
                                    ),
                                  ];
                        if (user.regionalTacticsDetails != null &&
                            user.regionalTacticsDetails!.isNotEmpty) {
                          expansionStates.clear();
                          for (int i = 0;
                              i < user.regionalTacticsDetails!.length;
                              i++) {
                            expansionStates.add(ValueNotifier(true));
                          }
                        }
                      }
                      if (state is UserUpdated) {
                        WidgetsBinding.instance.addPostFrameCallback((final _) async {
                          await AutoRouter.of(context)
                              .replace(const UserRoute())
                              .then((final _) {
                            if (context.mounted) {
                              context.read<UserBloc>().add(const LoadUsers());
                            }
                          });
                        });
                      }
                    },
                    builder: (final context, final state) {
                      if (state is UserLoading) {
                        return const Center(child: AdaptivePlatformLoader());
                      }
                      return FocusTraversalGroup(
                        policy: OrderedTraversalPolicy(),
                        child: Column(
                          children: [
                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildResponsiveWidgets(
                                    isMobile,
                                    PrimaryTextField(
                                      isCustomStyle: true,
                                      hintText: "${AppStrrings.firstName} *",
                                      controller: _firstNameController,
                                      inputFormatters: [
                                        TrailingSpaceFormatter(
                                          RegExp(
                                            r"^(?!\s)[a-zA-Z()'\- ]{1,50}$",
                                          ),
                                        ),
                                      ],
                                      validator: (final value) =>
                                          FormValidator.validateTemplateName(
                                        value,
                                        AppStrrings.firstName,
                                      ),
                                    ),
                                    PrimaryTextField(
                                      isCustomStyle: true,
                                      hintText: "${AppStrrings.lastName} *",
                                      controller: _lastNameController,
                                      inputFormatters: [
                                        TrailingSpaceFormatter(
                                          RegExp(
                                            r"^(?!\s)[a-zA-Z()'\- ]{1,50}$",
                                          ),
                                        ),
                                      ],
                                      validator: (final value) =>
                                          FormValidator.validateTemplateName(
                                        value,
                                        AppStrrings.lastName,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Email
                                  IntrinsicHeight(
                                    child: buildResponsiveWidgets(
                                      isMobile,
                                      PrimaryTextField(
                                        maxLines: 1,
                                        hintText: "${AppStrrings.emailId} *",
                                        controller: _emailController,
                                        validator: emailValidator,
                                        isCustomStyle: true,
                                        disabled: widget.mode == PageMode.add
                                            ? false
                                            : true,
                                        description: widget.mode == PageMode.add
                                            ? null
                                            : AppStrrings.emailNotEditable,
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Text(
                                                "${AppStrrings.role} *",
                                                style: TextStyle(fontSize: 16),
                                              ),
                                              const SizedBox(
                                                width: 5,
                                              ),
                                              Tooltip(
                                                message: _emailController.text
                                                                .trim() ==
                                                            (currentUser
                                                                    ?.email ??
                                                                "") &&
                                                        (widget.mode ==
                                                            PageMode.edit)
                                                    ? AppStrrings
                                                        .canTEditYourOwnRole
                                                    : AppStrrings
                                                        .thisIsAnAnnotationTooltipForRole,
                                                child: const Icon(
                                                  Icons.info_outline,
                                                  color: Colors.black,
                                                  size: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          DropdownButtonFormField2<String>(
                                            value: _selectedRole,
                                            isExpanded: true,
                                            hint: const Text(
                                              AppStrrings.selectRole,
                                            ),
                                            items: UserRole.values.where((final r) {
                                              if (currentUser!.role ==
                                                  UserRole.manager.role) {
                                                return r.role ==
                                                    UserRole.employee.role;
                                              } else {
                                                return true;
                                              }
                                            }).map((final r) {
                                              return DropdownMenuItem<String>(
                                                value: r.role,
                                                child: Text(r.title),
                                              );
                                            }).toList(),
                                            buttonStyleData:
                                                const ButtonStyleData(
                                              padding: EdgeInsets.only(
                                                right: 16,
                                              ),
                                            ),
                                            onChanged: _emailController.text
                                                            .trim() ==
                                                        (currentUser?.email ??
                                                            "") &&
                                                    (widget.mode ==
                                                        PageMode.edit)
                                                ? null
                                                : (final newValue) {
                                                    setState(() {
                                                      _selectedRole = newValue!;
                                                    });
                                                  },
                                            validator: (final value) {
                                              if (value == null) {
                                                return AppStrrings
                                                    .roleIsRequired;
                                              }
                                              return null;
                                            },
                                            autovalidateMode: AutovalidateMode
                                                .onUserInteraction,
                                            decoration: buildInputDecoration(),
                                            dropdownStyleData:
                                                DropdownStyleData(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  8,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (_selectedRole == UserRole.manager.role)
                                    ValueListenableBuilder<
                                        List<RegionalTacticsDetails>>(
                                      valueListenable: regionTacticListNotifier,
                                      builder: (final context, final regionTacticList, final _) {
                                        return Column(
                                          children: [
                                            const SizedBox(
                                              height: 12,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(
                                                  AppStrrings.tacticsRegion,
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Row(
                                                  children: [
                                                    TextButton.icon(
                                                      iconAlignment:
                                                          IconAlignment.end,
                                                      icon: const Icon(
                                                        Icons
                                                            .add_circle_outline,
                                                        color: Colors.black,
                                                      ),
                                                      label: const Text(
                                                        AppStrrings.addNew,
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      onPressed: addRegionTactic,
                                                    ),
                                                    const SizedBox(
                                                      width: 8,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            Column(
                                              children: List.generate(
                                                regionTacticListNotifier
                                                    .value.length,
                                                (final index) {
                                                  final ValueNotifier<bool>
                                                      isExpanded =
                                                      expansionStates[index];
                                                  final item =
                                                      regionTacticListNotifier
                                                          .value[index];

                                                  return ValueListenableBuilder<
                                                      bool>(
                                                    valueListenable: isExpanded,
                                                    builder: (
                                                      final context,
                                                      final isExpandeds,
                                                      final _,
                                                    ) {
                                                      return Column(
                                                        children: [
                                                          DropdownHeader2(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(
                                                              0,
                                                            ),
                                                            isExpanded:
                                                                isExpanded
                                                                    .value,
                                                            title: regionTacticListNotifier
                                                                            .value[
                                                                                index]
                                                                            .region !=
                                                                        null &&
                                                                    regionTacticListNotifier
                                                                        .value[
                                                                            index]
                                                                        .region!
                                                                        .isNotEmpty
                                                                ? regionTacticListNotifier
                                                                    .value[
                                                                        index]
                                                                    .region
                                                                : AppStrrings
                                                                    .selectRegion,
                                                            onTap: () {
                                                              isExpanded.value =
                                                                  !isExpanded
                                                                      .value;
                                                            },
                                                          ),
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          isExpanded.value
                                                              ? Column(
                                                                  children: [
                                                                    PrimaryDropdown(
                                                                      isFilled:
                                                                          true,
                                                                      isSearchable:
                                                                          false,
                                                                      label:
                                                                          "${AppStrrings.region} *",
                                                                      items:
                                                                          regionList,
                                                                      value: regionTacticListNotifier
                                                                          .value[
                                                                              index]
                                                                          .region,
                                                                      onChanged:
                                                                          (final value) {
                                                                        if (value ==
                                                                                null ||
                                                                            value.isEmpty) {
                                                                          return;
                                                                        }

                                                                        final newList =
                                                                            List<RegionalTacticsDetails>.from(regionTacticList);
                                                                        newList[index] =
                                                                            RegionalTacticsDetails(
                                                                          region:
                                                                              value,
                                                                          tactic:
                                                                              newList[index].tactic,
                                                                        );
                                                                        regionTacticListNotifier.value =
                                                                            newList;
                                                                      },
                                                                      itemDisabledPredicate:
                                                                          (final p0) {
                                                                        if (p0 ==
                                                                            null) {
                                                                          return false;
                                                                        }
                                                                        return _isRegionDisabled(
                                                                          index,
                                                                          p0,
                                                                        );
                                                                      },
                                                                      validator:
                                                                          (final value) =>
                                                                              FormValidator.validateRequired(
                                                                        value,
                                                                        AppStrrings
                                                                            .region,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                      height:
                                                                          10,
                                                                    ),
                                                                    buildResponsiveWidgets(
                                                                      isMobile,
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          Row(
                                                                            children: [
                                                                              const Text("${AppStrrings.tactics} *"),
                                                                              Row(
                                                                                mainAxisAlignment: MainAxisAlignment.end,
                                                                                children: [
                                                                                  Container(
                                                                                    padding: const EdgeInsets.all(5),
                                                                                    child: const Icon(
                                                                                      Icons.copy,
                                                                                      size: 22,
                                                                                      color: Colors.transparent,
                                                                                    ),
                                                                                  ),
                                                                                  const SizedBox(
                                                                                    width: 8,
                                                                                  ),
                                                                                  Container(
                                                                                    padding: const EdgeInsets.all(5),
                                                                                    child: const Icon(
                                                                                      Icons.paste,
                                                                                      size: 22,
                                                                                      color: Colors.transparent,
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          CustomTacticsContainer(
                                                                            selectedItems:
                                                                                regionTacticListNotifier.value[index].tactic ?? [],
                                                                            tactic:
                                                                                tatcis,
                                                                            onChanged:
                                                                                (final value) {
                                                                              final updated = value?.toList() ?? [];
                                                                              final newList = List<RegionalTacticsDetails>.from(regionTacticListNotifier.value);
                                                                              newList[index] = RegionalTacticsDetails(
                                                                                region: newList[index].region,
                                                                                tactic: updated,
                                                                              );
                                                                              regionTacticListNotifier.value = newList;
                                                                            },
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              const Text(AppStrrings.selectedTactics),
                                                                              Row(
                                                                                children: [
                                                                                  Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                                                    children: [
                                                                                      InkWell(
                                                                                        onTap: () {
                                                                                          copiedTactics = List.from(item.tactic ?? []);

                                                                                          copiedTactics?.toSet().toList();
                                                                                        },
                                                                                        child: Container(
                                                                                          padding: const EdgeInsets.all(5),
                                                                                          child: const Icon(
                                                                                            Icons.copy,
                                                                                            size: 22,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(
                                                                                        width: 8,
                                                                                      ),
                                                                                      InkWell(
                                                                                        onTap: () {
                                                                                          if (copiedTactics != null && copiedTactics!.isNotEmpty) {
                                                                                            final newList = List<RegionalTacticsDetails>.from(regionTacticListNotifier.value);
                                                                                            final currentTactics = newList[index].tactic ?? [];

                                                                                            // Merge copied tactics without duplicates
                                                                                            final mergedTactics = [
                                                                                              ...currentTactics,
                                                                                              ...copiedTactics!.where((final t) => !currentTactics.contains(t)),
                                                                                            ];

                                                                                            newList[index] = RegionalTacticsDetails(
                                                                                              region: newList[index].region,
                                                                                              tactic: mergedTactics,
                                                                                            );

                                                                                            regionTacticListNotifier.value = newList;
                                                                                          } else {
                                                                                            showToast(
                                                                                              msg: AppStrrings.pleaseCopyTheTacticsFirst,
                                                                                              webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
                                                                                            );
                                                                                          }
                                                                                        },
                                                                                        child: Container(
                                                                                          padding: const EdgeInsets.all(5),
                                                                                          child: const Icon(
                                                                                            Icons.paste,
                                                                                            size: 22,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          Container(
                                                                            padding:
                                                                                const EdgeInsets.all(8.0),
                                                                            constraints:
                                                                                const BoxConstraints(minHeight: 200, maxHeight: 200),
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: Colors.white,
                                                                              border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1)),
                                                                              borderRadius: BorderRadius.circular(8),
                                                                            ),
                                                                            child:
                                                                                ListView.builder(
                                                                              itemCount: regionTacticListNotifier.value[index].tactic?.length ?? 0,
                                                                              shrinkWrap: true,
                                                                              physics: const AlwaysScrollableScrollPhysics(),
                                                                              itemBuilder: (final context, final i) {
                                                                                return Text(regionTacticListNotifier.value[index].tactic?[i] ?? '', style: const TextStyle(fontSize: 14));
                                                                              },
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .end,
                                                                      children: [
                                                                        regionTacticListNotifier.value.length !=
                                                                                1
                                                                            ? Align(
                                                                                alignment: Alignment.centerRight,
                                                                                child: IconButton(
                                                                                  onPressed: () => removeRegionTactic(index),
                                                                                  icon: const Icon(
                                                                                    Icons.delete,
                                                                                    color: Colors.red,
                                                                                  ),
                                                                                ),
                                                                              )
                                                                            : const SizedBox(
                                                                                height: 30,
                                                                              ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                )
                                                              : const SizedBox(),
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),

                                  if (widget.mode == PageMode.add)
                                    ValueListenableBuilder(
                                      valueListenable: _tempPassword,
                                      builder: (final context, final tempPass, final _) {
                                        return Column(
                                          children: [
                                            Row(
                                              children: [
                                                const Text(
                                                  AppStrrings.enablePassword,
                                                ),
                                                const SizedBox(width: 50),
                                                Transform.scale(
                                                  scale: 0.75,
                                                  child: Switch(
                                                    value: tempPass,
                                                    onChanged: (final newValue) {
                                                      _tempPassword.value =
                                                          newValue;
                                                    },
                                                    thumbIcon: thumbIcon,
                                                    activeColor: Colors.white,
                                                    activeTrackColor:
                                                        Colors.green,
                                                    inactiveTrackColor:
                                                        Colors.red,
                                                    inactiveThumbColor:
                                                        Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Text(AppStrrings.enableExport),
                                      const SizedBox(
                                        width: 50,
                                      ),
                                      Transform.scale(
                                        scale: 0.75,
                                        child: ValueListenableBuilder(
                                          valueListenable: _enableExport,
                                          builder: (final context, final export, final _) {
                                            return Switch(
                                              value: export,
                                              onChanged: (final newValue) {
                                                _enableExport.value = newValue;
                                              },
                                              thumbIcon: thumbIcon,
                                              activeColor: Colors.white,
                                              activeTrackColor: Colors.green,
                                              inactiveTrackColor: Colors.red,
                                              inactiveThumbColor: Colors.white,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // SSO Toggle
                                  Row(
                                    children: [
                                      const Text(AppStrrings.enableSso),
                                      const SizedBox(width: 50),
                                      Transform.scale(
                                        scale: 0.75,
                                        child: ValueListenableBuilder<bool>(
                                          valueListenable: _ssoEnabled,
                                          builder: (final context, final value, final _) {
                                            return Switch(
                                              value: value,
                                              onChanged: (final newValue) {
                                                _ssoEnabled.value = newValue;
                                              },
                                              thumbIcon: thumbIcon,
                                              activeColor: Colors.white,
                                              activeTrackColor: Colors.green,
                                              inactiveTrackColor: Colors.red,
                                              inactiveThumbColor: Colors.white,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),
                                  // Buttons
                                  Row(
                                    children: [
                                      BuildButton(
                                        text: AppStrrings.back,
                                        width: 100,
                                        textColor: Colors.black,
                                        bgColor: Colors.white,
                                        onPressed: () async {
                                          if (AutoRouter.of(context).canPop()) {
                                            Navigator.pop(context);
                                          } else {
                                            await AutoRouter.of(context)
                                                .replace(const UserRoute());
                                          }
                                        },
                                      ),
                                      const Spacer(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          // Invitation send

                                          if (widget.resendInvite == true)
                                            BuildButton(
                                              text:
                                                  AppStrrings.resendInvitation,
                                              width: 150,
                                              onPressed: () {
                                                if (_formKey.currentState!
                                                    .validate()) {
                                                  if (widget.mode ==
                                                      PageMode.edit) {
                                                    if (_selectedRole ==
                                                        UserRole.manager.role) {
                                                      final hasTactics =
                                                          regionTacticListNotifier
                                                              .value
                                                              .every(
                                                        (final item) =>
                                                            (item.tactic ?? [])
                                                                .isNotEmpty,
                                                      );

                                                      if (!hasTactics) {
                                                        showToast(
                                                          msg: AppStrrings
                                                              .pleaseSelectAtLeastOneTacticForRegion,
                                                          webBgColor:
                                                              "linear-gradient(to right, #ff0000, #ff0000)",
                                                        );
                                                        return;
                                                      }
                                                    }
                                                    final request =
                                                        ResendInvitationUserRequest(
                                                      email:
                                                          _emailController.text,
                                                      firstName:
                                                          _firstNameController
                                                              .text
                                                              .trim(),
                                                      lastName:
                                                          _lastNameController
                                                              .text
                                                              .trim(),
                                                      role: _selectedRole,
                                                      ssoEnabled:
                                                          _ssoEnabled.value,
                                                      isPasswordEnabled:
                                                          _tempPassword.value,
                                                      isExportEnabled:
                                                          _enableExport.value,
                                                      regionalTacticsDetails:
                                                          _selectedRole ==
                                                                  UserRole
                                                                      .manager
                                                                      .role
                                                              ? regionTacticListNotifier
                                                                  .value
                                                              : [],
                                                    );
                                                    showResendInvitationConfirmationPopUp(
                                                      request,
                                                    );
                                                  } else {
                                                    if (_ssoEnabled.value ||
                                                        _tempPassword.value) {
                                                      if (_selectedRole ==
                                                          UserRole
                                                              .manager.role) {
                                                        final hasTactics =
                                                            regionTacticListNotifier
                                                                .value
                                                                .every(
                                                          (final item) =>
                                                              (item.tactic ??
                                                                      [])
                                                                  .isNotEmpty,
                                                        );

                                                        if (!hasTactics) {
                                                          showToast(
                                                            msg: AppStrrings
                                                                .pleaseSelectAtLeastOneTacticForRegion,
                                                            webBgColor:
                                                                "linear-gradient(to right, #ff0000, #ff0000)",
                                                          );
                                                          return;
                                                        }
                                                      }
                                                      final inviteUserRequest =
                                                          InviteUserRequest(
                                                        email: _emailController
                                                            .text
                                                            .trim(),
                                                        firstName:
                                                            _firstNameController
                                                                .text
                                                                .trim(),
                                                        lastName:
                                                            _lastNameController
                                                                .text
                                                                .trim(),
                                                        role: _selectedRole,
                                                        ssoEnabled:
                                                            _ssoEnabled.value,
                                                        isExportEnabled:
                                                            _enableExport.value,
                                                        isPasswordEnabled:
                                                            _tempPassword.value,
                                                        regionalTacticsDetails:
                                                            _selectedRole ==
                                                                    UserRole
                                                                        .manager
                                                                        .role
                                                                ? regionTacticListNotifier
                                                                    .value
                                                                : [],
                                                      );
                                                      setState(() {
                                                        _isLoading = true;
                                                      });
                                                      showLoaderDialog(
                                                        context,
                                                      );
                                                      context
                                                          .read<UserBloc>()
                                                          .add(
                                                            InviteUser(
                                                              inviteUserRequest:
                                                                  inviteUserRequest,
                                                            ),
                                                          );
                                                    } else {
                                                      showToast(
                                                        msg: AppStrrings
                                                            .enableSsoOrPasswordToCreateUser,
                                                        webBgColor:
                                                            "linear-gradient(to right, #ff0000, #ff0000)",
                                                      );
                                                    }
                                                  }
                                                }
                                              },
                                            ),

                                          // >>

                                          const SizedBox(
                                            width: 10,
                                          ),
                                          BuildButton(
                                            text: widget.mode == PageMode.edit
                                                ? AppStrrings.updateUser
                                                : AppStrrings.createUser,
                                            width: 130,
                                            onPressed: () {
                                              if (_formKey.currentState!
                                                  .validate()) {
                                                if (widget.mode ==
                                                    PageMode.edit) {
                                                  if (_selectedRole ==
                                                      UserRole.manager.role) {
                                                    final hasTactics =
                                                        regionTacticListNotifier
                                                            .value
                                                            .every(
                                                      (final item) =>
                                                          (item.tactic ?? [])
                                                              .isNotEmpty,
                                                    );

                                                    if (!hasTactics) {
                                                      showToast(
                                                        msg: AppStrrings
                                                            .pleaseSelectAtLeastOneTacticForRegion,
                                                        webBgColor:
                                                            "linear-gradient(to right, #ff0000, #ff0000)",
                                                      );
                                                      return;
                                                    }
                                                  }

                                                  final updateUserRequest =
                                                      UpdateUserRequest(
                                                    firstName:
                                                        _firstNameController
                                                            .text
                                                            .trim(),
                                                    lastName:
                                                        _lastNameController.text
                                                            .trim(),
                                                    role: _selectedRole,
                                                    ssoEnabled:
                                                        _ssoEnabled.value,
                                                    isExportEnabled:
                                                        _enableExport.value,
                                                    regionalTacticsDetails:
                                                        _selectedRole ==
                                                                UserRole.manager
                                                                    .role
                                                            ? regionTacticListNotifier
                                                                .value
                                                            : [],
                                                  );

                                                  showConfirmationPopUp(
                                                    widget.userId!,
                                                    updateUserRequest,
                                                  );
                                                } else {
                                                  // CREATE / INVITE USER FLOW
                                                  if (_ssoEnabled.value ||
                                                      _tempPassword.value) {
                                                    if (_selectedRole ==
                                                        UserRole.manager.role) {
                                                      final hasTactics =
                                                          regionTacticListNotifier
                                                              .value
                                                              .every(
                                                        (final item) =>
                                                            (item.tactic ?? [])
                                                                .isNotEmpty,
                                                      );

                                                      if (!hasTactics) {
                                                        showToast(
                                                          msg: AppStrrings
                                                              .pleaseSelectAtLeastOneTacticForRegion,
                                                          webBgColor:
                                                              "linear-gradient(to right, #ff0000, #ff0000)",
                                                        );
                                                        return;
                                                      }
                                                    }

                                                    final inviteUserRequest =
                                                        InviteUserRequest(
                                                      email: _emailController
                                                          .text
                                                          .trim(),
                                                      firstName:
                                                          _firstNameController
                                                              .text
                                                              .trim(),
                                                      lastName:
                                                          _lastNameController
                                                              .text
                                                              .trim(),
                                                      role: _selectedRole,
                                                      ssoEnabled:
                                                          _ssoEnabled.value,
                                                      isExportEnabled:
                                                          _enableExport.value,
                                                      isPasswordEnabled:
                                                          _tempPassword.value,
                                                      regionalTacticsDetails:
                                                          _selectedRole ==
                                                                  UserRole
                                                                      .manager
                                                                      .role
                                                              ? regionTacticListNotifier
                                                                  .value
                                                              : [],
                                                    );

                                                    setState(() {
                                                      _isLoading = true;
                                                    });
                                                    showLoaderDialog(
                                                      context,
                                                    );
                                                    context
                                                        .read<UserBloc>()
                                                        .add(
                                                          InviteUser(
                                                            inviteUserRequest:
                                                                inviteUserRequest,
                                                          ),
                                                        );
                                                  } else {
                                                    showToast(
                                                      msg: AppStrrings
                                                          .enableSsoOrPasswordToCreateUser,
                                                      webBgColor:
                                                          "linear-gradient(to right, #ff0000, #ff0000)",
                                                    );
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration buildInputDecoration() {
    return InputDecoration(
      fillColor: const Color.fromRGBO(255, 255, 255, 1),
      filled: true,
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
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
    );
  }

  void showConfirmationPopUp(final String id, final UpdateUserRequest updateUserRequest) async {
    await showDialog(
      context: context,
      builder: (final context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    AppStrrings.areYouSureYouWantToContinueNwithTheChanges,
                    style: TextStyle(fontSize: 22),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      BuildButton(
                        text: AppStrrings.cancel,
                        width: 100,
                        textColor: Colors.black,
                        bgColor: Colors.white,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const Spacer(),
                      BuildButton(
                        text: AppStrrings.yes,
                        width: 100,
                        onPressed: () {
                          context.read<UserBloc>().add(
                                UpdateUser(
                                  id: id,
                                  updateUserRequest: updateUserRequest,
                                ),
                              );
                          Navigator.pop(context);
                          setState(() {
                            _isLoading = true;
                          });
                          showLoaderDialog(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void showResendInvitationConfirmationPopUp(
      final ResendInvitationUserRequest resendInvitationUserRequest,
  ) async {
    await showDialog(
      context: context,
      builder: (final context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    AppStrrings.areYouSureYouWantToResendNthisInvitation,
                    style: TextStyle(fontSize: 22),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      BuildButton(
                        text: AppStrrings.cancel,
                        width: 100,
                        textColor: Colors.black,
                        bgColor: Colors.white,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const Spacer(),
                      BuildButton(
                        text: AppStrrings.yes,
                        width: 100,
                        onPressed: () {
                          context.read<UserBloc>().add(
                                ResendInvitationUserEvent(
                                  resendInvitationUserRequest:
                                      resendInvitationUserRequest,
                                ),
                              );
                          Navigator.pop(context);
                          setState(() {
                            _isLoading = true;
                          });
                          showLoaderDialog(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void showSuccessEventModal(final BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (final BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 60,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    AppStrrings.userCreatedSuccessfully,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  BuildButton(
                    text: AppStrrings.continueText,
                    width: 100,
                    onPressed: () async {
                      Navigator.pop(context);
                      await AutoRouter.of(context)
                          .replace(const UserRoute())
                          .then((final _) {
                        if (context.mounted) {
                          context.read<UserBloc>().add(const LoadUsers());
                        }
                      });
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
}

class TrailingSpaceFormatter extends TextInputFormatter {
  TrailingSpaceFormatter(this.regex);
  final RegExp regex;
  @override
  TextEditingValue formatEditUpdate(
    final TextEditingValue oldValue,
    final TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (regex.hasMatch(text)) {
      return newValue; // valid input
    }
    if (oldValue.text.length == 1) {
      return newValue.copyWith(text: ''); // allow deletion to empty
    }
    return oldValue; // revert to last valid value
  }
}
