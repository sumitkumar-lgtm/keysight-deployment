import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';

import '../../../core/navigation/navigation.dart';
import '../../widgets/common_widgets.dart';

@RoutePage()
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  List<Map<String, dynamic>> teams = [
    {"teamName": "Event Team", "campaignName": "xyz"},
    {"teamName": "Non Event Team", "campaignName": "pqr"},
    {"teamName": "ABC Team", "campaignName": "abc"},
  ];

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      title: AppStrrings.teams,
      showCreateButton: true,
      buttonTitle: AppStrrings.addNewTeam,
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: showAddTeamPopUp,
      child: Column(
        children: [
          Flexible(child: _buildUserTable(context.screenWidth)),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: BuildButton(
                width: 120,
                height: 50,
                text: AppStrrings.save,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration styleTextField(final hintText) {
    return InputDecoration(
      hintText: hintText,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  void showAddTeamPopUp() async {
    final TextEditingController teamNameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (final context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: StatefulBuilder(
            builder: (final context, final setState) {
              return SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrrings.addNewTeam,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color.fromRGBO(33, 33, 33, 1),
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: teamNameController,
                            decoration:
                                styleTextField(AppStrrings.enterTeamName),
                            maxLines: 2,
                          ),
                          const SizedBox(
                            height: 24,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: BuildButton(
                              text: AppStrrings.save,
                              width: 150,
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildUserTable(final double deviceWidth) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (final context, final constraints) {
          return Scrollbar(
            thumbVisibility: true,
            radius: const Radius.circular(8),
            child: SingleChildScrollView(
              primary: true,
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth > 500
                            ? constraints.maxWidth
                            : 500, // Ensures table spreads properly
                      ),
                      child: IntrinsicWidth(
                        child: Table(
                          border: const TableBorder(
                            verticalInside: BorderSide.none,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          columnWidths: const {
                            0: FlexColumnWidth(1.2),
                            1: FlexColumnWidth(2),
                            2: FlexColumnWidth(1),
                          },
                          children: [
                            _buildTableHeader(),
                            // ...users.map((user) => _buildTableRow(user))
                            ...teams.map(_buildTableRow),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
        _buildTableCell(AppStrrings.teamName, isHeader: true),
        _buildTableCell(AppStrrings.campaignName, isHeader: true),
        _buildTableCell(AppStrrings.action, isHeader: true),
      ],
    );
  }

  TableRow _buildTableRow(final Map<String, dynamic> teams) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      children: [
        _buildTableCell(teams["teamName"]),
        _buildTableCell(teams["campaignName"]),
        _buildActionColumn(),
      ],
    );
  }

  Widget _buildTableCell(final String text, {final bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style:
            TextStyle(fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500),
      ),
    );
  }

  Widget _buildActionColumn() {
    return Row(
      children: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.mode_edit_outline_outlined),
        ),
        IconButton(
          onPressed: () {},
          color: Colors.red,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}
