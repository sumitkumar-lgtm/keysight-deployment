import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/admin_campaign_fields_bloc/admin_campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/widgets/edit_campaign_description.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

@RoutePage()
class CampaignFieldsScreen extends StatefulWidget {
  const CampaignFieldsScreen({super.key});

  @override
  State<CampaignFieldsScreen> createState() => _CampaignFieldsScreenState();
}

class _CampaignFieldsScreenState extends State<CampaignFieldsScreen> {
  List<String> campaignTopicsField = ["topic"];
  @override
  void initState() {
    super.initState();

    context.read<AdminCampaignFieldsBloc>().add(LoadFields());
  }

  @override
  void dispose() {
    _verticalScrollController.dispose();
    _horizontalScrollController1.dispose();
    _horizontalScrollController2.dispose();
    _horizontalScrollController3.dispose();
    _horizontalScrollController4.dispose();
    super.dispose();
  }

  final ScrollController _verticalScrollController = ScrollController();
  final ScrollController _horizontalScrollController1 = ScrollController();
  final ScrollController _horizontalScrollController2 = ScrollController();
  final ScrollController _horizontalScrollController3 = ScrollController();
  final ScrollController _horizontalScrollController4 = ScrollController();

  bool _isLoading = false;
  List<CampaignField> fieldsList = [];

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
    return ResponsiveScaffold(
        title: AppStrrings.campaignFields,
        child: Column(
          children: [
            BlocConsumer<AdminCampaignFieldsBloc, AdminCampaignFieldsState>(
              listener: (final context, final state) {
                if (state is CampaignUpdateFieldDescriptionSuccess) {
                  context.read<AdminCampaignFieldsBloc>().add(LoadFields());
                }
                if (state is FieldsUpdated) {
                  showToast(
                      msg: state.updateResponse?.message ?? "Fields Updated");
                  context.read<AdminCampaignFieldsBloc>().add(LoadFields());
                }
              },
              builder: (final context, final state) {
                if (state is FieldsLoaded &&
                    ModalRoute.of(context)?.isCurrent == true) {
                  fieldsList = state.adminCampaignFieldsResponse!.data!
                      .where((final e) => e.isAdminUsed == true)
                      .toList();
                  return Flexible(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: SingleChildScrollView(
                                  controller: _verticalScrollController,
                                  scrollDirection: Axis.vertical,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Step 1 - Parent Program Details",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      Flexible(
                                          child: _buildUserTable(
                                              context.screenWidth,
                                              fieldsList
                                                  .where((final e) =>
                                                      e.fieldColumn ==
                                                      "Step 1 - Parent Program details")
                                                  .toList(),
                                              _horizontalScrollController1)),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      const Text(
                                        "Step 2 - Tactics",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      Flexible(
                                          child: _buildUserTable(
                                              context.screenWidth,
                                              fieldsList
                                                  .where((final e) =>
                                                      e.fieldColumn ==
                                                      "Step 2 - Tactics")
                                                  .toList(),
                                              _horizontalScrollController2)),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      const Text(
                                        "Step 3 - Region and Country",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      Flexible(
                                          child: _buildUserTable(
                                              context.screenWidth,
                                              fieldsList
                                                  .where((final e) =>
                                                      e.fieldColumn ==
                                                      "Step 3 - Region & Country")
                                                  .toList(),
                                              _horizontalScrollController3)),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      const Text(
                                        "Step 4 - Additional Campaign Details",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(
                                        height: 16,
                                      ),
                                      Flexible(
                                          child: _buildUserTable(
                                              context.screenWidth,
                                              fieldsList
                                                  .where((final e) =>
                                                      e.fieldColumn ==
                                                      "Step 4 - Additional Campaign Details")
                                                  .toList(),
                                              _horizontalScrollController4)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                if (state is FieldsLoading && !_isLoading) {
                  return const Center(
                    child: AdaptivePlatformLoader(),
                  );
                }
                if (state is FieldsError) {
                  return Center(
                    child: Text(state.errorMessage),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ));
  }

  Widget _buildUserTable(
      final double deviceWidth,
      final List<CampaignField> campaignFields,
      final ScrollController controller) {
    return LayoutBuilder(builder: (final context, final constraints) {
      return DecoratedBox(
        decoration: BoxDecoration(
            border: const Border(
                top: BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
                left: BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
                right: BorderSide(color: Color.fromRGBO(223, 223, 223, 1))),
            borderRadius: BorderRadius.circular(8)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Scrollbar(
            controller: controller,
            thumbVisibility: true,
            radius: const Radius.circular(8),
            child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: controller,
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth > 750
                            ? constraints.maxWidth
                            : 750, // Ensures table spreads properly
                      ),
                      child: IntrinsicWidth(
                        child: Column(
                          children: [
                            Table(
                              border: const TableBorder(
                                verticalInside: BorderSide.none,
                              ),
                              defaultVerticalAlignment:
                                  TableCellVerticalAlignment.middle,
                              columnWidths: const {
                                0: FlexColumnWidth(1),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(2),
                                3: FixedColumnWidth(100),
                                4: FixedColumnWidth(130),
                                5: FixedColumnWidth(100),
                              },
                              children: [
                                _buildTableHeader(),
                              ],
                            ),
                            Table(
                              border: const TableBorder(
                                verticalInside: BorderSide.none,
                              ),
                              defaultVerticalAlignment:
                                  TableCellVerticalAlignment.middle,
                              columnWidths: const {
                                0: FlexColumnWidth(1),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(2),
                                3: FixedColumnWidth(100),
                                4: FixedColumnWidth(130),
                                5: FixedColumnWidth(100),
                              },
                              children: campaignFields.isEmpty
                                  ? [
                                      TableRow(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                        ),
                                        children: List.generate(
                                          6,
                                          (final i) => _buildTableCell(
                                            i == 2
                                                ? AppStrrings
                                                    .noFieldsPresentAtCurrentMoment
                                                : "",
                                          ),
                                        ),
                                      ),
                                    ]
                                  : [
                                      ...campaignFields.map(_buildTableRow),
                                    ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
          ),
        ),
      );
    });
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
          color: const Color.fromRGBO(245, 245, 245, 1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1))),
      children: [
        _buildTableCell("Field Name", isHeader: true),
        _buildTableCell("Field Type", isHeader: true),
        _buildTableCell("Description", isHeader: true),
        _buildTableCell("Included", isHeader: true),
        _buildTableCell("Mandatory Field", isHeader: true),
        _buildTableCell("Action", isHeader: true),
      ],
    );
  }

  TableRow _buildTableRow(final CampaignField fields) {
    return TableRow(
      decoration: BoxDecoration(
          border: Border(
        bottom: BorderSide(color: Colors.grey.shade300),
      )),
      children: [
        _buildTableCell(fields.field!),
        _buildTableCell(fields.fieldType!),
        _buildDescriptionCell(fields),
        _buildIncludedColumn(fields),
        _buildMandatoryColumn(fields),
        _buildActionColumn(fields),
      ],
    );
  }

  Widget _buildDescriptionCell(final CampaignField field) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              field.description ?? '-',
              style: const TextStyle(fontWeight: FontWeight.w500),
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: () async {
              await editCampaignFieldDescription(
                context,
                fieldName: field.field,
                campaigndescription: field.description,
              );
            },
            child: SvgPicture.asset(
              AssetsPaths.editPenWithoutUnderLineSvg,
              height: 18,
              colorFilter:
                  const ColorFilter.mode(Colors.black, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }

  Widget _buildTableCell(final String text, {final bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style:
            TextStyle(fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500),
        textAlign: TextAlign.start,
      ),
    );
  }

  Widget _buildMandatoryColumn(final CampaignField fields) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28.0),
      alignment: Alignment.centerLeft,
      child: Checkbox(
        value: fields.isRequired,
        onChanged: (fields.isFieldNameUpdatable == false)
            ? null
            : (final value) {
                setState(() {
                  fields.isRequired = !fields.isRequired!;
                });
              },
        activeColor: (fields.isFieldNameUpdatable == false)
            ? Colors.grey[600]
            : Colors.black,
        side: const BorderSide(color: Colors.black, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }

  Widget _buildActionColumn(final CampaignField fields) {
    return InkWell(
      onTap: ((!"${fields.fieldType}".toLowerCase().contains("dropdown")))
          ? null
          : () async {
              await AutoRouter.of(context).push(
                CampaignEditFieldsRoute(
                    fieldName: fields.field, dependency: fields.valuesDependOn),
              );
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        alignment: Alignment.centerLeft,
        child: SvgPicture.asset(
          height: 18,
          AssetsPaths.actionEyeIcon,
          colorFilter: ColorFilter.mode(
              ("${fields.fieldType}".toLowerCase().contains("dropdown"))
                  ? Colors.black
                  : Colors.grey.shade600,
              BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _buildIncludedColumn(final CampaignField fields) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      alignment: Alignment.centerLeft,
      child: Checkbox(
        value: fields.isInclude,
        onChanged: fields.isFieldNameUpdatable == false
            ? null
            : (final value) {
                setState(() {
                  fields.isInclude = !fields.isInclude!;
                });
              },
        activeColor: (fields.isFieldNameUpdatable == false)
            ? Colors.grey[600]
            : Colors.black,
        side: const BorderSide(color: Colors.black, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}
