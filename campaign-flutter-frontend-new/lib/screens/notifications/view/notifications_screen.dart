import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';

import '../../../core/navigation/navigation.dart';

@RoutePage()
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool isMandatory = true;

  List<Map<String, dynamic>> notifications = [
    {
      "notificationsType": "Send SMS",
      "manager": "John",
      "tactics": "Automotive",
      "sendNotifications": true,
    },
    {
      "notificationsType": "Send Email",
      "manager": "William",
      "tactics": "Software Engineering",
      "sendNotifications": true,
    },
    {
      "notificationsType": "Sign Up Email",
      "manager": "Micheal",
      "tactics": "Advert-web",
      "sendNotifications": true,
    }
  ];

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      title: AppStrrings.notifications,
      showCreateButton: true,
      buttonTitle: AppStrrings.addNewNotification,
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: () {},
      child: Column(
        children: [
          Flexible(child: _buildNotificationsTable(context.screenWidth)),
        ],
      ),
    );
  }

  Widget _buildNotificationsTable(final double deviceWidth) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (final context, final constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    Positioned(
                      bottom: -7,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: const Divider(
                          thickness: 1,
                          color: Color.fromRGBO(191, 193, 202, 1),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (!isMandatory) {
                              setState(() {
                                isMandatory = !isMandatory;
                              });
                            }
                          },
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: isMandatory
                                    ? const BorderSide(
                                        color: Colors.black,
                                        width: 2,
                                      )
                                    : const BorderSide(
                                        color: Color.fromRGBO(118, 118, 118, 1),
                                        width: 2,
                                      ),
                              ),
                            ),
                            child: Text(
                              AppStrrings.mandatory,
                              style: isMandatory
                                  ? const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    )
                                  : const TextStyle(
                                      fontSize: 18,
                                      color: Color.fromRGBO(118, 118, 118, 1),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 50,
                        ),
                        Flexible(
                          child: GestureDetector(
                            onTap: () {
                              if (isMandatory) {
                                setState(() {
                                  isMandatory = !isMandatory;
                                });
                              }
                            },
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: !isMandatory
                                      ? const BorderSide(
                                          color: Colors.black,
                                          width: 2,
                                        )
                                      : const BorderSide(
                                          color: Color.fromRGBO(
                                            118,
                                            118,
                                            118,
                                            1,
                                          ),
                                          width: 2,
                                        ),
                                ),
                              ),
                              child: Text(
                                AppStrrings.nonMandatory,
                                style: isMandatory
                                    ? const TextStyle(
                                        overflow: TextOverflow.ellipsis,
                                        fontSize: 18,
                                        color: Color.fromRGBO(118, 118, 118, 1),
                                      )
                                    : const TextStyle(
                                        overflow: TextOverflow.ellipsis,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Scrollbar(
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
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth > 500
                                  ? constraints.maxWidth
                                  : 500,
                            ),
                            child: IntrinsicWidth(
                              child: Table(
                                border: const TableBorder(
                                  verticalInside: BorderSide.none,
                                ),
                                defaultVerticalAlignment:
                                    TableCellVerticalAlignment.middle,
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(1),
                                  2: FlexColumnWidth(1.2),
                                  3: FlexColumnWidth(1.2),
                                },
                                children: [
                                  _buildTableHeader(),
                                  ...notifications.map(_buildTableRow),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
        _buildTableCell(AppStrrings.notifications, isHeader: true),
        _buildTableCell(AppStrrings.manager, isHeader: true),
        _buildTableCell(AppStrrings.tactic, isHeader: true),
        Align(
          alignment: Alignment.center,
          child: _buildTableCell(AppStrrings.sendNotifications, isHeader: true),
        ),
      ],
    );
  }

  TableRow _buildTableRow(final Map<String, dynamic> notification) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      children: [
        _buildTableCell(notification["notificationsType"]),
        _buildTableCell(notification["manager"]),
        _buildTableCell(notification["tactics"]),
        _buildToggleSwitch(notification),
      ],
    );
  }

  Widget _buildTableCell(
    final String text, {
    final bool isHeader = false,
    final bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: isHeader || isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildToggleSwitch(final Map<String, dynamic> notification) {
    return Transform.scale(
      scale: 0.5,
      child: Switch(
        value: notification["sendNotifications"],
        onChanged: (final newValue) {
          setState(() {
            notification["sendNotifications"] =
                !notification["sendNotifications"];
          });
        },
        activeColor: Colors.white,
        activeTrackColor: Colors.black,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: Colors.black,
      ),
    );
  }
}
