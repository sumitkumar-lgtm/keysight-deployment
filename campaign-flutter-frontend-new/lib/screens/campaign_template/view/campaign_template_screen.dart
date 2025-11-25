import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/delete_dialog_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/campaign_fields_bloc/campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_event.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_state.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/widgets/add_update_template_value_dialog.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

@RoutePage()
class CampaignTemplateScreen extends StatefulWidget {
  const CampaignTemplateScreen({super.key});

  @override
  State<CampaignTemplateScreen> createState() => _CampaignTemplateScreenState();
}

class _CampaignTemplateScreenState extends State<CampaignTemplateScreen> {
  List<String> regionList = [];
  @override
  void initState() {
    super.initState();

    context.read<CampaignTemplateBloc>().add(LoadCampaignTemplate());
    // Future.delayed(const Duration(milliseconds: 600), () {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      context
          .read<CampaignFieldsBloc>()
          .add(const GetCampaignFieldsEvent(fieldName: "Region"));
    });
    // });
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
  List<CustomTemplate> customTemplateList = [];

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
      title: AppStrrings.campaignTemplate,
      actions: const [],
      child: BlocListener<CampaignFieldsBloc, CampaignFieldsState>(
        listener: (final context, final state) {
          if (state is CampaignFieldsLoaded) {
            regionList = state.campaignFieldResponse?.dataList ?? [];
          }
        },
        child: Column(
          children: [
            BlocConsumer<CampaignTemplateBloc, CampaignTemplateState>(
              listener: (final context, final state) {
                if (state is CampaignTemplateLoaded) {
                  setState(() {
                    customTemplateList =
                        state.campaignTemplateResponse!.customTemplate!;
                  });
                  closeLoader();
                }
                if (state is CampaignTemplateDeleted) {
                  showToast(
                    msg: state.deleteCampaignTemplateResponse.message ??
                        AppStrrings.campaignTemplateDeletedSuccessfully,
                  );
                  context
                      .read<CampaignTemplateBloc>()
                      .add(LoadCampaignTemplate());
                }
                if (state is UpdateCampaignTemplateState) {
                  showToast(
                    msg: state.updateCampaignTemplateResponse?.message ??
                        AppStrrings.campaignTemplateUpdatedSuccessfully,
                  );
                  context
                      .read<CampaignTemplateBloc>()
                      .add(LoadCampaignTemplate());
                }
                if (state is AddCampaignTemplateState) {
                  showToast(
                    msg: state.addCampaignTemplateResponse?.message ??
                        AppStrrings.campaignTemplateAddedSuccessfully,
                  );
                  context
                      .read<CampaignTemplateBloc>()
                      .add(LoadCampaignTemplate());
                }
                if (state is CampaiginTemplateError) {
                  showToast(
                    msg: state.errorMessage,
                    webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
                  );
                  context
                      .read<CampaignTemplateBloc>()
                      .add(LoadCampaignTemplate());
                }
              },
              builder: (final context, final state) {
                if (state is CampaignTemplateLoading && !_isLoading) {
                  return const Center(
                    child: AdaptivePlatformLoader(),
                  );
                }

                if (state is CampaiginTemplateFetchError) {
                  return Center(
                    child: Text(state.errorMessage),
                  );
                }

                return customTemplateList.isEmpty
                    ? const Center(
                        child: Text(AppStrrings.noFieldsPresentAtCurrentMoment),
                      )
                    : Flexible(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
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
                                          InkWell(
                                            onTap: () async {
                                              await showAddOrUpdateCampaignTemplateDialog(
                                                context,
                                                regionList: regionList,
                                              );
                                            },
                                            child: Row(
                                              children: [
                                                const Spacer(),
                                                Container(
                                                  width: 100,
                                                  padding: const EdgeInsets.all(
                                                    10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xffDFDFDF,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      10,
                                                    ),
                                                  ),
                                                  child: const Row(
                                                    children: [
                                                      Text(
                                                        AppStrrings.addNew,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                        textAlign:
                                                            TextAlign.start,
                                                      ),
                                                      SizedBox(width: 5),
                                                      Icon(
                                                        Icons
                                                            .add_circle_outline,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Flexible(
                                            child: _buildUserTable(
                                              context.screenWidth,
                                              customTemplateList,
                                              _horizontalScrollController1,
                                            ),
                                          ),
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
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTable(
    final double deviceWidth,
    final List<CustomTemplate> campaignTemplate,
    final ScrollController controller,
  ) {
    return LayoutBuilder(
      builder: (final context, final constraints) {
        return DecoratedBox(
          decoration: BoxDecoration(
            border: const Border(
              top: BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
              left: BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
              right: BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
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
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(3),
                            3: FlexColumnWidth(1),
                            4: FlexColumnWidth(1),
                          },
                          children: [
                            _buildTableHeader(),
                            ...campaignTemplate.map(
                              _buildTableRow,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(245, 245, 245, 1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1)),
      ),
      children: [
        _buildTableCell(AppStrrings.templateId, isHeader: true),
        _buildTableCell(AppStrrings.templateName, isHeader: true),
        _buildTableCell(AppStrrings.description, isHeader: true),
        _buildTableCell(AppStrrings.region, isHeader: true),
        _buildTableCell(AppStrrings.action, isHeader: true),
      ],
    );
  }

  TableRow _buildTableRow(final CustomTemplate customTemplate) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      children: [
        _buildTableCell(customTemplate.campaignId ?? ""),
        _buildTableCell(customTemplate.campaignTemplate ?? ""),
        _buildTableCell(customTemplate.description ?? ""),
        _buildTableCell(customTemplate.region ?? "--"),
        _buildActionColumn(customTemplate),
      ],
    );
  }

  Widget _buildTableCell(
    final String text, {
    final bool isHeader = false,
    final bool isCenter = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style:
            TextStyle(fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500),
        textAlign: isCenter ? TextAlign.center : TextAlign.start,
      ),
    );
  }

  Widget _buildActionColumn(final CustomTemplate customTemplate) {
    return Row(
      children: [
        InkWell(
          onTap: () async {
            await showAddOrUpdateCampaignTemplateDialog(
              context,
              campaignName: customTemplate.campaignTemplate,
              campaigndescription: customTemplate.description,
              capmpaignId: customTemplate.campaignId,
              region: customTemplate.region,
              regionList: regionList,
              touches: (customTemplate.touches ?? "").toString(),
              isEditMode: true,
              isEnable: customTemplate.isEnabled,
              campaignTemplateId: customTemplate.sId,
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              height: 18,
              AssetsPaths.editPenWithoutUnderLineSvg,
              colorFilter:
                  const ColorFilter.mode(Colors.black, BlendMode.srcIn),
            ),
          ),
        ),
        const SizedBox(
          width: 5,
        ),
        InkWell(
          onTap: () async {
            await showDialog(
              context: context,
              builder: (final context) {
                return DeleteConfirmationDialog(
                  message: AppStrrings.areYouSureYouWantToDeleteThisTemplate,
                  onCancel: () {
                    Navigator.pop(context);
                  },
                  onConfirm: () {
                    context
                        .read<CampaignTemplateBloc>()
                        .add(DeleteCampaignTemplate(customTemplate.sId!));

                    Navigator.pop(context);
                  },
                );
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              height: 18,
              AssetsPaths.deleteIconSvg,
              colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
            ),
          ),
        ),
      ],
    );
  }
}
