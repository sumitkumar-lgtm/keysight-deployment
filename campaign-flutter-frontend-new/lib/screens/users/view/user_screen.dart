import 'dart:async';

import 'package:campaign_flutter_frontend/core/models/models.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/date_parser.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/users/bloc/user_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/pagination_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:campaign_flutter_frontend/screens/widgets/search_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/navigation/navigation.dart';
import '../../widgets/common_widgets.dart';
import '../widgets/delete_user_dialog.dart';

@RoutePage()
class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(const LoadUsers());
  }

  bool _isLoading = false;
  List<User> userList = [];
  final currentUser = getIt.get<UserProvider>().user;
  int currentPage = 1;
  Timer? _debounce;
  String? userFilterQuery;
  final TextEditingController _searchController = TextEditingController();

  void closeLoader() {
    if (_isLoading && mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      title: AppStrrings.users,
      showCreateButton: true,
      buttonTitle: AppStrrings.addNewUser,
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: () async {
        await AutoRouter.of(context).push(AddUserRoute(mode: PageMode.add.name));
      },
      secondaryButtonWidget:
          context.screenWidth >= 1080 ? _searchUser(context) : null,
      actions: [
        const SizedBox(
          width: 12,
        ),
        BuildIconButton(
          text: AppStrrings.exportUsers,
          icon: Icons.file_upload_outlined,
          bgColor: Colors.black,
          textColor: Colors.white,
          onPressed: () {
            context.read<UserBloc>().add(ExportUser());
          },
        ),
      ],
      child: Column(
        children: [
          if (context.screenWidth <= 879)
            const SizedBox(
              height: 12,
            ),
          if (context.screenWidth < 1080) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _searchUser(context),
                if (context.screenWidth < 880) ...[
                  const SizedBox(
                    width: 12,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: BuildIconButton(
                      text: AppStrrings.exportBy,
                      icon: Icons.file_upload_outlined,
                      bgColor: Colors.black,
                      textColor: Colors.white,
                      onPressed: () {
                        context.read<UserBloc>().add(ExportUser());
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                ],
              ],
            ),
            const SizedBox(
              height: 12,
            ),
          ],
          BlocConsumer<UserBloc, UserState>(
            listener: (final context, final state) async {
              if (state is UserLoaded) {
                userList = state.userResponse.data ?? [];
                closeLoader();
              }
              if (state is UserDeleted) {
                if (userFilterQuery != null && userFilterQuery != "") {
                  context.read<UserBloc>().add(
                        SearchUser(UsersFilterRequest(search: userFilterQuery)),
                      );
                } else {
                  context.read<UserBloc>().add(const LoadUsers());
                }
              }
              if (state is UserAlreadyExists ||
                  state is UserLoaded ||
                  state is UserDeleteFailed) {
                closeLoader();
              }
              if (state is UserNotFound) {
                closeLoader();
                getIt.get<UserProvider>().clearUser();
                WidgetsBinding.instance.addPostFrameCallback((final _) async {
                  await AutoRouter.of(context).replaceAll([const SignInRoute()]);
                });
              }
              if (state is UserFetchedById &&
                  ModalRoute.of(context)?.isCurrent == true) {
                await showDialog(
                  context: context,
                  builder: (final context) => DeleteUserDialog(
                    id: state.fetchUserByIdResponse.data?.user?.id,
                    message: (state.fetchUserByIdResponse.data
                                        ?.associatedCampaignCount ??
                                    0) >
                                0 &&
                            (state.fetchUserByIdResponse.data?.user
                                    ?.isAccepted ??
                                false)
                        ? "${AppStrrings.thisUserHas} ${state.fetchUserByIdResponse.data?.associatedCampaignCount ?? 0} ${AppStrrings.userDeleteWithCampaignConfirm}"
                        : AppStrrings.areYouSureYouWantToDeleteThisUser,
                    onDelete: (final deleteUserRequest) {
                      setState(() {
                        _isLoading = true;
                      });
                      context.read<UserBloc>().add(
                            DeleteUser(
                              deleteUserRequest: DeleteUserRequest(
                                id: state.fetchUserByIdResponse.data?.user?.id,
                              ),
                            ),
                          );
                    },
                  ),
                );
              }
            },
            builder: (final context, final state) {
              if (state is UserLoading && !_isLoading) {
                return const Center(child: AdaptivePlatformLoader());
              }
              if (state is UserError) {
                return Center(
                  child: Text(state.errorMessage),
                );
              }
              return Expanded(
                child: Column(
                  children: [
                    Flexible(
                      child: _buildUserTable(context.screenWidth, userList),
                    ),
                    PaginationWidget(
                      initialPage: currentPage,
                      totalPages: state is UserLoaded
                          ? state.userResponse.totalPages ?? 1
                          : 1,
                      onPageChanged: (final page) {
                        setState(() {
                          currentPage = page;
                          _isLoading = true;
                        });
                        context.read<UserBloc>().add(
                              LoadUsers(
                                filterRequest:
                                    UsersFilterRequest(page: currentPage),
                              ),
                            );
                        showLoaderDialog(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _searchUser(final BuildContext context) {
    return Flexible(
      child: TextFormField(
        controller: _searchController,
        inputFormatters: [SearchInputFormatter()],
        onChanged: (final query) {
          userFilterQuery = query;
          if (_debounce?.isActive ?? false) _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 500), () {
            context
                .read<UserBloc>()
                .add(SearchUser(UsersFilterRequest(search: query)));
          });
        },
        decoration: InputDecoration(
          hintText: AppStrrings.search,
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (final context, final value, final _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                color: Colors.black,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  context.read<UserBloc>().add(
                        LoadUsers(filterRequest: UsersFilterRequest(page: 1)),
                      );
                },
              );
            },
          ),
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderSide:
                const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
            borderRadius: BorderRadius.circular(8),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide:
                const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: Color.fromRGBO(223, 223, 223, 1),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildUserTable(final double deviceWidth, final List<User> userList) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (final context, final constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                AppStrrings.activeUsers,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Flexible(
                fit: FlexFit.loose,
                child: Scrollbar(
                  thumbVisibility: true,
                  radius: const Radius.circular(8),
                  child: SingleChildScrollView(
                    primary: true,
                    scrollDirection: Axis.horizontal,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth > 700
                            ? constraints.maxWidth
                            : 700,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Table(
                            border: const TableBorder(
                              verticalInside: BorderSide.none,
                            ),
                            defaultVerticalAlignment:
                                TableCellVerticalAlignment.middle,
                            columnWidths: const {
                              0: FlexColumnWidth(1),
                              1: FlexColumnWidth(1.5),
                              2: FlexColumnWidth(1),
                              3: FlexColumnWidth(1),
                              4: FixedColumnWidth(100),
                            },
                            children: [
                              _buildTableHeader(),
                            ],
                          ),
                          Flexible(
                            fit: FlexFit.loose,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Table(
                                border: const TableBorder(
                                  verticalInside: BorderSide.none,
                                ),
                                defaultVerticalAlignment:
                                    TableCellVerticalAlignment.middle,
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(1.5),
                                  2: FlexColumnWidth(1),
                                  3: FlexColumnWidth(1),
                                  4: FixedColumnWidth(100),
                                },
                                children: [
                                  ...userList
                                      .map(_buildTableRow),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              userList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(AppStrrings.noUsers),
                      ),
                    )
                  : const SizedBox.shrink(),
            ],
          );
        },
      ),
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      children: [
        _buildTableCell(AppStrrings.name, isHeader: true),
        _buildTableCell(AppStrrings.email, isHeader: true),
        _buildTableCell(AppStrrings.role, isHeader: true),
        _buildTableCell(AppStrrings.lastLogin, isHeader: true),
        _buildTableCell(AppStrrings.action, isHeader: true),
      ],
    );
  }

  TableRow _buildTableRow(final User user) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      children: [
        _buildTableCell(
          "${user.firstName} ${user.lastName}",
          isAccepted: user.isAccepted!,
          showIsInvited: true,
        ),
        _buildTableCell(user.email!, showIsInvited: false),
        _buildTableCell(
          UserRole.values
              .firstWhere(
                (final e) => e.role.toLowerCase() == user.role?.toLowerCase(),
              )
              .title,
          showIsInvited: false,
        ),
        _buildTableCell((extractDate(user.lastloginTime ?? ""))),
        _buildActionColumn(
          user,
          isAccepted: user.isAccepted!,
          showIsInvited: true,
        ),
      ],
    );
  }

  Widget _buildTableCell(
    final String text, {
    final bool isHeader = false,
    final bool isAccepted = false,
    final bool showIsInvited = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: (!isAccepted && showIsInvited)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const Text(
                  AppStrrings.invitationSent,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color.fromRGBO(118, 118, 118, 1),
                  ),
                ),
              ],
            )
          : Text(
              text,
              style: TextStyle(
                fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
    );
  }

  Widget _buildActionColumn(
    final User user, {
    final bool isAccepted = false,
    final bool showIsInvited = false,
  }) {
    return Row(
      children: [
        IconButton(
          onPressed: () async {
            await AutoRouter.of(context).push(
              AddUserRoute(
                mode: PageMode.edit.name,
                userId: user.id,
                resendInvite: (!isAccepted && showIsInvited),
              ),
            );
          },
          icon: const Icon(Icons.mode_edit_outline_outlined),
        ),
        IconButton(
          onPressed: () {
            context.read<UserBloc>().add(
                  FetchUserById(
                    fetchUserByIdRequest:
                        FetchUserByIdRequest(userId: user.id!),
                  ),
                );
          },
          color: Colors.red,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}
