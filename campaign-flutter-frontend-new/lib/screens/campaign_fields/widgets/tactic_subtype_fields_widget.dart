import 'package:campaign_flutter_frontend/core/models/campaign_field_response_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/flutter_log.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/delete_dialog_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/campaign_fields_bloc/campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/dropdown_header_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class TacticSubtypeFields extends StatefulWidget {
  const TacticSubtypeFields(
      {super.key,
      required this.fieldName,
      this.dropdownData,
      required this.onSelectDropdown,
      required this.dependency});
  final String fieldName;
  final String? dropdownData;
  final String? dependency;
  final Function(String) onSelectDropdown;

  @override
  State<TacticSubtypeFields> createState() => _TacticSubtypeFieldsState();
}

class _TacticSubtypeFieldsState extends State<TacticSubtypeFields> {
  ValueNotifier<String?> dropdownSelectData = ValueNotifier(null);

  ValueNotifier<Set<String>> oppenedTacticFieldIdsValueNotifier =
      ValueNotifier({});

  ValueNotifier<List<CampaignValue>> campaignValuesFromDropDownValueNotifier =
      ValueNotifier([]);

  final _formKey = GlobalKey<FormState>();

  void tacticCollapseAndUnCollapse(final String tacticKey) {
    final current = oppenedTacticFieldIdsValueNotifier.value;
    final newSet = Set<String>.from(current);

    if (newSet.contains(tacticKey)) {
      newSet.remove(tacticKey);
    } else {
      newSet.add(tacticKey);
    }

    oppenedTacticFieldIdsValueNotifier.value = newSet;
  }

  void addNewField() {
    final oldData =
        List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
    if (oldData.where((final field) => field.isNew == true).isEmpty) {
      oldData.insert(
          0,
          CampaignValue(
              displayCampaignValues: {},
              isNew: true,
              campaignKey: "",
              displayValue: "",
              name: "",
              canvases: [CanvasItem(count: 1, type: "", emailGroup: "")]));
    }

    campaignValuesFromDropDownValueNotifier.value = List.from(oldData);
  }

  void deleteNewField() {
    final oldData =
        List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
    oldData.removeAt(0);
    campaignValuesFromDropDownValueNotifier.value = [];
    campaignValuesFromDropDownValueNotifier.value = oldData;
  }

  List<CampaignValue> getCampaignValuesFromDropDown(
      {final CampaignFieldResponse? campaignFieldResponse, final String? dropdownKey,}) {
    final List<TacticField> data = (campaignFieldResponse?.tacticSubtypeData ?? [])
        .where((final tactic) => tactic.campaignValues.containsKey(dropdownKey))
        .toList();

    if (data.isNotEmpty) {
      final List<CampaignValue> tacticSubTypeDataList =
          data[0].campaignValues[dropdownKey]!.values.toList();

      final List<CampaignValue> tacticSubTypeAndDisplayNameUpdate = [];

      // << Update Display Name

      if (tacticSubTypeDataList.isNotEmpty &&
          tacticSubTypeDataList[0]
                  .displayCampaignValues
                  .containsKey(dropdownKey) ==
              true) {
        for (int tacticIndex = 0;
            tacticIndex < tacticSubTypeDataList.length;
            tacticIndex++) {
          final displayValueName = (data[0].displayCampaignValuesMap[dropdownKey]
              as Map)[tacticSubTypeDataList[tacticIndex].campaignKey]["name"];

          tacticSubTypeAndDisplayNameUpdate.add(
              tacticSubTypeDataList[tacticIndex]
                  .copyWith(displayValue: displayValueName));
        }
      }

      // >>

      return tacticSubTypeAndDisplayNameUpdate;
    } else {
      return [];
    }
  }

  void addNewCanvas(final String campaignKey, final int campaignFieldIndex) {
    try {
      final oldData = List<CampaignValue>.from(
          campaignValuesFromDropDownValueNotifier.value);
      final canvases = oldData[campaignFieldIndex].canvases;
      canvases.insert(
          0, CanvasItem(count: 0, type: "", emailGroup: "", isNew: true));

      oldData[0] = oldData[0].copyWith(canvases: canvases);
      campaignValuesFromDropDownValueNotifier.value = [];
      campaignValuesFromDropDownValueNotifier.value = oldData;
    } on Exception catch (e) {
      FlutterDev.log("addNewCanvas $e");
    }
  }

  void deleteNewCanvas({required final String campaignKey, required final int index}) {
    final oldData =
        List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
    final canvases = oldData[0].canvases;
    canvases.removeAt(index);
    oldData[0] = oldData[0].copyWith(canvases: canvases);
    campaignValuesFromDropDownValueNotifier.value = [];
    campaignValuesFromDropDownValueNotifier.value = oldData;
  }

  @override
  void initState() {
    context.read<CampaignFieldsBloc>().add(const GetEmailGroupsEvent());
    super.initState();
  }

  @override
  void didChangeDependencies() {
    dropdownSelectData.value = widget.dropdownData;
    super.didChangeDependencies();
  }

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;
    return BlocConsumer<CampaignFieldsBloc, CampaignFieldsState>(
      listener: (final context, final state) {
        if (state is CampaignAddFieldSuccess) {
          final current = oppenedTacticFieldIdsValueNotifier.value;
          final newSet = Set<String>.from(current);

          if (newSet.contains(state.dropDownId)) {
            newSet.remove(state.dropDownId);
          }

          oppenedTacticFieldIdsValueNotifier.value = newSet;
        }
      },
      builder: (final context, final state) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Flex(
                          direction: isMobile ? Axis.vertical : Axis.horizontal,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.fieldName,
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700),
                                      textAlign: TextAlign.start,
                                    ),
                                    if ((state.campaignFieldResponse
                                                ?.tacticSubtypeData ??
                                            [])
                                        .isNotEmpty)
                                      const SizedBox(
                                        width: 5,
                                      ),
                                    if ((state.campaignFieldResponse
                                                ?.tacticSubtypeData ??
                                            [])
                                        .isNotEmpty)
                                      const Tooltip(
                                        message: AppStrrings
                                            .selectFieldnameInDropdown,
                                        child: Icon(
                                          Icons.info_outline,
                                          color: Colors.black,
                                          size: 16,
                                        ),
                                      ),
                                  ],
                                ),
                                if (widget.dependency != null &&
                                    widget.dependency != "")
                                  Text(
                                    "${AppStrrings.dependency} : ${widget.dependency}",
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                    textAlign: TextAlign.start,
                                  ),
                              ],
                            ),
                            if (isMobile)
                              const SizedBox(
                                height: 10,
                              ),
                            Row(
                              children: [
                                if ((state.campaignFieldResponse
                                            ?.tacticSubtypeData ??
                                        [])
                                    .isNotEmpty)
                                  SizedBox(
                                    width: 300,
                                    height: 50,
                                    child: Column(
                                      children: [
                                        ValueListenableBuilder(
                                            valueListenable: dropdownSelectData,
                                            builder:
                                                (final context, final dropdownData, final _) {
                                              return PrimaryDropdown(
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          vertical: 15,
                                                          horizontal: 10),
                                                  hint: AppStrrings.select,
                                                  value: dropdownData,
                                                  items: (state.campaignFieldResponse
                                                                  ?.tacticSubtypeData ??
                                                              [])
                                                          .isNotEmpty
                                                      ? (state.campaignFieldResponse
                                                              ?.tacticSubtypeData
                                                              ?.expand((final field) =>
                                                                  field
                                                                      .campaignValues
                                                                      .keys)
                                                              .toList() ??
                                                          [])
                                                      : [],
                                                  onChanged: (final value) {
                                                    if (value != null) {
                                                      dropdownSelectData.value =
                                                          null;
                                                      dropdownSelectData.value =
                                                          value;

                                                      widget.onSelectDropdown(
                                                          value);
                                                    }
                                                  },
                                                  validator: (final value) {
                                                    return null;
                                                  });
                                            }),
                                      ],
                                    ),
                                  ),
                                const SizedBox(width: 10),
                                ValueListenableBuilder(
                                    valueListenable: dropdownSelectData,
                                    builder:
                                        (final context, final dropDownSelectedData, final child) {
                                      return InkWell(
                                        onTap: () async {
                                          if (dropDownSelectedData == null) {
                                            showToast(
                                              msg: AppStrrings
                                                  .pleaseSelectFieldnameInDropdown,
                                              webBgColor:
                                                  "linear-gradient(to right, #FF0000, #FF0000)",
                                              textColor: Colors.white,
                                            );

                                            // Add new Item

                                            return;
                                          }

                                          addNewField();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                              color: const Color(0xffDFDFDF),
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: Row(
                                            children: [
                                              Text(
                                                (state is CampaignAddFieldLoading)
                                                    ? AppStrrings.loading3Dot
                                                    : AppStrrings.addNew,
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w700),
                                                textAlign: TextAlign.start,
                                              ),
                                              const SizedBox(width: 5),
                                              const Icon(
                                                Icons.add_circle_outline,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                              ],
                            ),
                          ],
                        ),
                        // << Table

                        ValueListenableBuilder(
                            valueListenable: dropdownSelectData,
                            builder: (final context, final dropDownData, final child) {
                              final campaignValuesData =
                                  getCampaignValuesFromDropDown(
                                      campaignFieldResponse:
                                          state.campaignFieldResponse,
                                      dropdownKey: dropDownData);
                              campaignValuesFromDropDownValueNotifier.value =
                                  [];
                              campaignValuesFromDropDownValueNotifier.value =
                                  campaignValuesData;

                              return Column(
                                children: [
                                  const SizedBox(height: 15),
                                  (state is CampaignFieldsLoading)
                                      ? const Column(
                                          children: [
                                            SizedBox(height: 20),
                                            Center(
                                              child: AdaptivePlatformLoader(),
                                            ),
                                            SizedBox(height: 20),
                                          ],
                                        )
                                      : (state is CampaignFieldsError)
                                          ? DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color:
                                                      const Color(0xffDFDFDF),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Column(
                                                children: [
                                                  const SizedBox(height: 20),
                                                  Center(
                                                    child: Text(
                                                      state.message,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500),
                                                      textAlign:
                                                          TextAlign.start,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                ],
                                              ),
                                            )
                                          :

                                          // SubtacticData

                                          ValueListenableBuilder(
                                              valueListenable:
                                                  campaignValuesFromDropDownValueNotifier,
                                              builder: (final context, final campaignValues,
                                                  final child) {
                                                return

                                                    // Empty State
                                                    campaignValues.isEmpty
                                                        ? DecoratedBox(
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                              border:
                                                                  Border.all(
                                                                color: const Color(
                                                                    0xffDFDFDF),
                                                                width: 1,
                                                              ),
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                const SizedBox(
                                                                    height: 20),
                                                                Center(
                                                                  child: Text(
                                                                    dropDownData ==
                                                                            null
                                                                        ? "${AppStrrings.pleaseSelectA} ${widget.fieldName.toLowerCase()} ${AppStrrings.toContinue}"
                                                                        : AppStrrings
                                                                            .noFieldsFound,
                                                                    style: const TextStyle(
                                                                        fontWeight:
                                                                            FontWeight.w500),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .start,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    height: 20),
                                                              ],
                                                            ),
                                                          )
                                                        : ListView.builder(
                                                            itemCount:
                                                                campaignValues
                                                                    .length,
                                                            shrinkWrap: true,
                                                            physics:
                                                                const NeverScrollableScrollPhysics(),
                                                            itemBuilder:
                                                                (final context,
                                                                    final index) {
                                                              return ValueListenableBuilder(
                                                                  valueListenable:
                                                                      oppenedTacticFieldIdsValueNotifier,
                                                                  builder: (final context,
                                                                      final oppenedTacticFieldIds,
                                                                      final child) {
                                                                    return DropdownHeader2(
                                                                        isExpanded: campaignValues[index].isNew
                                                                            ? true
                                                                            : oppenedTacticFieldIds.contains(campaignValues[index]
                                                                                .campaignKey),
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            top:
                                                                                18),
                                                                        title: campaignValues[index].isNew
                                                                            ? AppStrrings
                                                                                .addNew
                                                                            : campaignValues[index]
                                                                                .campaignKey,
                                                                        onTap:
                                                                            () {
                                                                          tacticCollapseAndUnCollapse(
                                                                              campaignValues[index].campaignKey);
                                                                        },
                                                                        rightWidget:

                                                                            // On Submitted

                                                                            Row(
                                                                          children: [
                                                                            // edit
                                                                            if (!campaignValues[index].isNew &&
                                                                                campaignValues[index].isEdit == false)
                                                                              InkWell(
                                                                                onTap: () {
                                                                                  final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                  oldData[index] = oldData[index].copyWith(isEdit: true);
                                                                                  campaignValuesFromDropDownValueNotifier.value = [];
                                                                                  campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                  if (!(oppenedTacticFieldIdsValueNotifier.value.contains(campaignValues[index].campaignKey))) {
                                                                                    tacticCollapseAndUnCollapse(campaignValues[index].campaignKey);
                                                                                  }
                                                                                },
                                                                                child: Container(
                                                                                  padding: const EdgeInsets.all(5),
                                                                                  child: SvgPicture.asset(
                                                                                    AssetsPaths.editPenWithoutUnderLineSvg,
                                                                                    width: 18,
                                                                                    height: 18,
                                                                                  ),
                                                                                ),
                                                                              ),

                                                                            // edit true
                                                                            if (campaignValues[index].isEdit ==
                                                                                true)
                                                                              InkWell(
                                                                                onTap: () {
                                                                                  final campaignValuesData = getCampaignValuesFromDropDown(campaignFieldResponse: state.campaignFieldResponse, dropdownKey: dropDownData);
                                                                                  campaignValuesFromDropDownValueNotifier.value = [];
                                                                                  campaignValuesFromDropDownValueNotifier.value = campaignValuesData;
                                                                                },
                                                                                child: Container(
                                                                                  padding: const EdgeInsets.all(5),
                                                                                  child: SvgPicture.asset(
                                                                                    AssetsPaths.crossIcon,
                                                                                    width: 18,
                                                                                    height: 18,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            const SizedBox(width: 8),

                                                                            // Delete

                                                                            InkWell(
                                                                              onTap: () async {
                                                                                await showDialog(
                                                                                  context: context,
                                                                                  barrierDismissible: false,
                                                                                  builder: (final _) => DeleteConfirmationDialog(
                                                                                    onCancel: () => Navigator.of(context).pop(false),
                                                                                    onConfirm: () {
                                                                                      final currentData = campaignValuesFromDropDownValueNotifier.value[index];
                                                                                      if (currentData.isNew) {
                                                                                        deleteNewField();
                                                                                      } else {
                                                                                        context.read<CampaignFieldsBloc>().add(
                                                                                              DeleteCampaignFieldEvent(
                                                                                                fieldName: widget.fieldName,
                                                                                                value: currentData.campaignKey,
                                                                                                dependentField: dropDownData,
                                                                                              ),
                                                                                            );
                                                                                      }
                                                                                      Navigator.of(context).pop(true);
                                                                                    },
                                                                                  ),
                                                                                );
                                                                              },
                                                                              child: Container(
                                                                                padding: const EdgeInsets.all(5),
                                                                                child: SvgPicture.asset(
                                                                                  AssetsPaths.deleteIconSvg,
                                                                                  colorFilter: const ColorFilter.mode(
                                                                                    Color(0xffFF0000),
                                                                                    BlendMode.srcIn,
                                                                                  ),
                                                                                  width: 18,
                                                                                  height: 18,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            const SizedBox(width: 8),
                                                                          ],
                                                                        ),
                                                                        child:
                                                                            Container(
                                                                          padding: const EdgeInsets
                                                                              .all(
                                                                              5),
                                                                          child:
                                                                              Column(
                                                                            children: [
                                                                              const SizedBox(
                                                                                height: 5,
                                                                              ),

                                                                              // Display Value

                                                                              Row(
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: PrimaryTextField(
                                                                                      readOnly: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                      hintText: AppStrrings.displayName,
                                                                                      onChanged: (final v) {
                                                                                        final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                        oldData[index] = oldData[index].copyWith(displayValue: v);
                                                                                        campaignValuesFromDropDownValueNotifier.value = [];
                                                                                        campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                      },
                                                                                      initialValue: campaignValues[index].displayValue,
                                                                                      validator: (final value) => FormValidator.validateRequired(value, AppStrrings.displayName),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              const SizedBox(
                                                                                height: 15,
                                                                              ),

                                                                              // Value & Backend_Value
                                                                              Row(
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: PrimaryTextField(
                                                                                      readOnly: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                      onChanged: (final v) {
                                                                                        if (v == null) {
                                                                                          return;
                                                                                        }
                                                                                        final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                        oldData[index] = oldData[index].copyWith(campaignKey: v);
                                                                                        campaignValuesFromDropDownValueNotifier.value = [];
                                                                                        campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                        tacticCollapseAndUnCollapse(v);
                                                                                      },
                                                                                      hintText: AppStrrings.displayValue,
                                                                                      initialValue: campaignValues[index].campaignKey,
                                                                                      validator: (final value) => FormValidator.validateRequired(value, AppStrrings.displayValue),
                                                                                    ),
                                                                                  ),
                                                                                  const SizedBox(width: 15),
                                                                                  Expanded(
                                                                                    child: PrimaryTextField(
                                                                                      readOnly: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                      hintText: AppStrrings.abbreviationValue,
                                                                                      onChanged: (final v) {
                                                                                        final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                        oldData[index] = oldData[index].copyWith(name: v);
                                                                                        campaignValuesFromDropDownValueNotifier.value = [];
                                                                                        campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                      },
                                                                                      initialValue: campaignValues[index].name,
                                                                                      validator: (final value) => FormValidator.validateRequired(value, AppStrrings.abbreviationValue),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),

                                                                              const SizedBox(
                                                                                height: 15,
                                                                              ),

                                                                              if (dropDownData != "Eloqua Email")
                                                                                Container(
                                                                                  padding: const EdgeInsets.all(15),
                                                                                  decoration: BoxDecoration(
                                                                                    borderRadius: BorderRadius.circular(10),
                                                                                    border: Border.all(
                                                                                      color: const Color(0xffDFDFDF),
                                                                                      width: 1,
                                                                                    ),
                                                                                  ),
                                                                                  child: Column(
                                                                                    children: [
                                                                                      if (campaignValues[index].isEdit || campaignValues[index].isNew)
                                                                                        Row(
                                                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                                                          children: [
                                                                                            InkWell(
                                                                                              onTap: () {
                                                                                                addNewCanvas(campaignValues[index].campaignKey, index);
                                                                                              },
                                                                                              child: Container(
                                                                                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                                                                                decoration: BoxDecoration(color: const Color(0xffDFDFDF), borderRadius: BorderRadius.circular(10)),
                                                                                                child: const Row(
                                                                                                  children: [
                                                                                                    Text(
                                                                                                      AppStrrings.addNewCanvas,
                                                                                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                                                                                      textAlign: TextAlign.start,
                                                                                                    ),
                                                                                                    SizedBox(width: 5),
                                                                                                    Icon(
                                                                                                      Icons.add_circle_outline,
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),

                                                                                      // Canvas & Count items

                                                                                      for (int canvasIndex = 0; canvasIndex < campaignValues[index].canvases.length; canvasIndex++)
                                                                                        Column(
                                                                                          children: [
                                                                                            Row(
                                                                                              children: [
                                                                                                Expanded(
                                                                                                  child: PrimaryTextField(
                                                                                                    readOnly: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                                    hintText: AppStrrings.canvas,
                                                                                                    initialValue: campaignValues[index].canvases[canvasIndex].type,
                                                                                                    onChanged: (final v) {
                                                                                                      final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                                      final canvas = oldData[index].canvases;
                                                                                                      canvas[canvasIndex] = canvas[canvasIndex].copyWith(type: v);
                                                                                                      oldData[index] = oldData[index].copyWith(canvases: canvas);
                                                                                                      campaignValuesFromDropDownValueNotifier.value = [];
                                                                                                      campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                                    },
                                                                                                    validator: (final value) => FormValidator.validateRequired(value, "Canvas"),
                                                                                                  ),
                                                                                                ),
                                                                                                const SizedBox(width: 15),
                                                                                                Expanded(
                                                                                                  child: PrimaryTextField(
                                                                                                    readOnly: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                                    hintText: AppStrrings.count,
                                                                                                    initialValue: "${campaignValues[index].canvases[canvasIndex].count}",
                                                                                                    inputFormatters: [
                                                                                                      FilteringTextInputFormatter.digitsOnly,
                                                                                                    ],
                                                                                                    onChanged: (final v) {
                                                                                                      final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                                      final canvas = oldData[index].canvases;
                                                                                                      canvas[canvasIndex] = canvas[canvasIndex].copyWith(count: int.parse(v.toString()));
                                                                                                      oldData[index] = oldData[index].copyWith(canvases: canvas);
                                                                                                      campaignValuesFromDropDownValueNotifier.value = [];
                                                                                                      campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                                    },
                                                                                                    validator: (final value) => FormValidator.validateRequired(value, AppStrrings.count),
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),

                                                                                            const SizedBox(height: 15),

                                                                                            PrimaryDropdown(
                                                                                              disabled: (!campaignValues[index].isNew && !(campaignValues[index].isEdit)),
                                                                                              validator: (final val) => FormValidator.validateRequired(val, AppStrrings.emailGroup),
                                                                                              value: campaignValues[index].canvases[canvasIndex].emailGroup == "" ? null : campaignValues[index].canvases[canvasIndex].emailGroup,
                                                                                              label: AppStrrings.emailGroup,
                                                                                              items: state.emailGroups ?? [],
                                                                                              onChanged: (final v) {
                                                                                                if (v != null) {
                                                                                                  final oldData = List<CampaignValue>.from(campaignValuesFromDropDownValueNotifier.value);
                                                                                                  final canvas = oldData[index].canvases;
                                                                                                  canvas[canvasIndex] = canvas[canvasIndex].copyWith(emailGroup: v);
                                                                                                  oldData[index] = oldData[index].copyWith(canvases: canvas);
                                                                                                  campaignValuesFromDropDownValueNotifier.value = [];
                                                                                                  campaignValuesFromDropDownValueNotifier.value = oldData;
                                                                                                }
                                                                                              },
                                                                                            ),

                                                                                            // Delete

                                                                                            if (campaignValues[index].isEdit || campaignValues[index].isNew)
                                                                                              Row(
                                                                                                mainAxisAlignment: MainAxisAlignment.end,
                                                                                                children: [
                                                                                                  // Canvas Delete
                                                                                                  InkWell(
                                                                                                    onTap: () async {
                                                                                                      final currentData = campaignValuesFromDropDownValueNotifier.value[index];

                                                                                                      final currentCanvas = currentData.canvases.where((final element) => (element.isNew != true));

                                                                                                      await showDialog(
                                                                                                        context: context,
                                                                                                        barrierDismissible: false,
                                                                                                        builder: (final _) => DeleteConfirmationDialog(
                                                                                                          onCancel: () => Navigator.of(context).pop(false),
                                                                                                          onConfirm: () {
                                                                                                            final currentData = campaignValuesFromDropDownValueNotifier.value[index];
                                                                                                            if (currentData.isNew || currentData.canvases[canvasIndex].isNew == true) {
                                                                                                              if (currentData.canvases[canvasIndex].isNew == null) {
                                                                                                                showToast(
                                                                                                                  msg: AppStrrings.atLeastOneCanvasIsRequired,
                                                                                                                  webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
                                                                                                                  textColor: Colors.white,
                                                                                                                );
                                                                                                              } else {
                                                                                                                deleteNewCanvas(campaignKey: campaignValues[index].campaignKey, index: canvasIndex);
                                                                                                              }
                                                                                                            } else {
                                                                                                              if (currentCanvas.length == 1) {
                                                                                                                showToast(
                                                                                                                  msg: AppStrrings.atLeastOneCanvasIsRequired,
                                                                                                                  webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
                                                                                                                  textColor: Colors.white,
                                                                                                                );
                                                                                                              } else {
                                                                                                                context.read<CampaignFieldsBloc>().add(
                                                                                                                  DeleteCampaignFieldEvent(fieldName: widget.fieldName, value: currentData.campaignKey, dependentField: dropDownData, isCanvasDelete: true, canvasType: currentData.canvases[canvasIndex].type),
                                                                                                                );
                                                                                                              }
                                                                                                            }
                                                                                                            Navigator.of(context).pop(true);
                                                                                                          },
                                                                                                        ),
                                                                                                      );
                                                                                                    },
                                                                                                    child: Container(
                                                                                                      padding: const EdgeInsets.only(top: 10, left: 10, bottom: 5),
                                                                                                      child: SvgPicture.asset(
                                                                                                        AssetsPaths.deleteIconSvg,
                                                                                                        colorFilter: const ColorFilter.mode(
                                                                                                          Color(0xffFF0000),
                                                                                                          BlendMode.srcIn,
                                                                                                        ),
                                                                                                        width: 18,
                                                                                                        height: 18,
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            if (campaignValues[index].canvases.length - 1 != canvasIndex)
                                                                                              const Padding(
                                                                                                padding: EdgeInsets.symmetric(vertical: 20),
                                                                                                child: Divider(
                                                                                                  color: Colors.grey,
                                                                                                  thickness: 0.5,
                                                                                                ),
                                                                                              )
                                                                                          ],
                                                                                        )
                                                                                      // Canvas Item >>
                                                                                    ],
                                                                                  ),
                                                                                ),

                                                                              // Save

                                                                              if (campaignValuesFromDropDownValueNotifier.value[index].isNew || campaignValuesFromDropDownValueNotifier.value[index].isEdit)
                                                                                Row(
                                                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                                                  children: [
                                                                                    InkWell(
                                                                                      onTap: () {
                                                                                        if (_formKey.currentState?.validate() == false) {
                                                                                          return;
                                                                                        }
                                                                                        final currentData = campaignValuesFromDropDownValueNotifier.value[index];

                                                                                        if (currentData.isNew) {
                                                                                          if (currentData.canvases.isEmpty) {
                                                                                            showToast(
                                                                                              msg: AppStrrings.atLeastOneCanvasIsRequired,
                                                                                              webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
                                                                                              textColor: Colors.white,
                                                                                            );
                                                                                            return;
                                                                                          }
                                                                                          // Save Data
                                                                                          context.read<CampaignFieldsBloc>().add(
                                                                                                AddCampaignFieldEvent(
                                                                                                  displayValue: currentData.displayValue ?? "",
                                                                                                  fieldName: widget.fieldName,
                                                                                                  value: currentData.campaignKey,
                                                                                                  backendValue: currentData.name,
                                                                                                  dependentField: dropdownSelectData.value,
                                                                                                  canvasData: currentData.canvases,
                                                                                                ),
                                                                                              );
                                                                                        }

                                                                                        if (currentData.isEdit) {
                                                                                          // Edit Data
                                                                                          context.read<CampaignFieldsBloc>().add(
                                                                                                UpdateCampaignFieldEvent(fieldName: widget.fieldName, oldValue: campaignValuesData[index].campaignKey, value: currentData.campaignKey, displayValue: currentData.displayValue, dependentField: dropDownData, canvasData: currentData.canvases, backendValue: currentData.name),
                                                                                              );
                                                                                        }
                                                                                      },
                                                                                      child: Container(
                                                                                        margin: const EdgeInsets.symmetric(
                                                                                          vertical: 10,
                                                                                        ),
                                                                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                                                                                        decoration: BoxDecoration(color: const Color(0xffDFDFDF), borderRadius: BorderRadius.circular(10)),
                                                                                        child: Text(
                                                                                          (state is CampaignAddFieldLoading) ? AppStrrings.loading3Dot : AppStrrings.save,
                                                                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                                                                          textAlign: TextAlign.start,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                            ],
                                                                          ),
                                                                        ));
                                                                  });
                                                            });
                                              })
                                ],
                              );
                            })
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
