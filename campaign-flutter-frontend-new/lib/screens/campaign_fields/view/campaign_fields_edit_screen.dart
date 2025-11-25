import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_field_response_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/delete_dialog_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/campaign_fields_bloc/campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/widgets/add_new_field_value_dialog.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/widgets/tactic_subtype_fields_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

@RoutePage()
class CampaignEditFieldsScreen extends StatefulWidget {
  const CampaignEditFieldsScreen({
    super.key,
    @QueryParam('fieldName') this.fieldName,
    @QueryParam('dependency') this.dependency,
  });

  final String? fieldName;
  final String? dependency;

  @override
  State<CampaignEditFieldsScreen> createState() =>
      _CampaignEditFieldsScreenState();
}

class _CampaignEditFieldsScreenState extends State<CampaignEditFieldsScreen> {
  String fieldName = "";
  ValueNotifier<String?> dropdownSelectData = ValueNotifier(null);
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  @override
  void initState() {
    fieldName = widget.fieldName ?? "";
    dropdownSelectData.value = getDropdownSelectDataFromUrl();
    context
        .read<CampaignFieldsBloc>()
        .add(GetCampaignFieldsEvent(fieldName: fieldName));
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _displayName({
    required final CampaignFieldResponse? displayNameList,
    required final String? dropdownSelectData,
    required final String? filterName,
  }) {
    try {
      if (displayNameList?.displayCampaignMetaDetails2 != null) {
        return displayNameList!
                .displayCampaignMetaDetails2?[dropdownSelectData]?[filterName]
                ?.name ??
            AppStrrings.dash;
      }

      if (displayNameList?.displayCampaignMetaDetails != null) {
        return displayNameList!.displayCampaignMetaDetails?[filterName]?.name ??
            AppStrrings.dash;
      }

      return AppStrrings.dash;
    } on Exception catch (_) {
      return AppStrrings.dash;
    }
  }

  String? getDropdownSelectDataFromUrl() {
    final url = html.window.location.href;
    final parts = url.split('#');
    if (parts.length < 2) return null;

    final hash = parts[1];
    final hashParts = hash.split('?');
    if (hashParts.length < 2) return null;

    final query = Uri.splitQueryString(hashParts[1]);
    return query['selectedDropdown'];
  }

  void updateDropdownSelectData(final String? dropdownData) {
    // Split current URL
    final url = html.window.location.href;
    final parts = url.split('#');
    final baseUrl = parts[0]; //
    final hash = parts.length > 1 ? parts[1] : '';

    // Split hash path and query
    final hashParts = hash.split('?');
    final path = hashParts[0];
    final Map<String, dynamic> query =
        hashParts.length > 1 ? Uri.splitQueryString(hashParts[1]) : {};

    if (dropdownData != null) {
      query['selectedDropdown'] = dropdownData;
    }

    // Build new URL
    final newHash = '$path?${Uri(queryParameters: query).query}';
    final newUrl = '$baseUrl#$newHash';

    // Update URL without reloading
    html.window.history.replaceState(null, 'App', newUrl);
  }

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;
    return ResponsiveScaffold(
        title: AppStrrings.campaignFields,
        showBackButton: true,
        onTapBack: () async {
          await AutoRouter.of(context).replace(const CampaignFieldsRoute());
        },
        child: BlocConsumer<CampaignFieldsBloc, CampaignFieldsState>(
          listener: (final context, final state) {
            if (state is CampaignAddFieldSuccess) {
              context.read<CampaignFieldsBloc>().add(
                    GetCampaignFieldsEvent(
                      fieldName: fieldName,
                      isLoaderRun: false,
                    ),
                  );
            }

            if (state is CampaignDeleteFieldSuccess) {
              context.read<CampaignFieldsBloc>().add(
                    GetCampaignFieldsEvent(
                      fieldName: fieldName,
                      isLoaderRun: false,
                    ),
                  );
            }
            if (state is CampaignUpdateFieldSuccess) {
              context.read<CampaignFieldsBloc>().add(
                    GetCampaignFieldsEvent(
                      fieldName: fieldName,
                      isLoaderRun: false,
                    ),
                  );
            }
          },
          builder: (final context, final state) {
            return

                // Tactic Subtype UI
                (state.campaignFieldResponse?.tacticSubtypeData ?? [])
                        .isNotEmpty
                    ? TacticSubtypeFields(
                        dependency: widget.dependency,
                        fieldName: fieldName,
                        dropdownData: dropdownSelectData.value,
                        onSelectDropdown: (final v) async {
                          dropdownSelectData.value = v;
                          updateDropdownSelectData(v);
                        },
                      )
                    : Column(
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
                                      direction: isMobile
                                          ? Axis.vertical
                                          : Axis.horizontal,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  fieldName,
                                                  style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.w700),
                                                  textAlign: TextAlign.start,
                                                ),
                                                if ((state.campaignFieldResponse
                                                                ?.nestedMap ??
                                                            {})
                                                        .isNotEmpty ||
                                                    (state.campaignFieldResponse
                                                                ?.listMap ??
                                                            {})
                                                        .isNotEmpty)
                                                  const SizedBox(
                                                    width: 5,
                                                  ),
                                                if ((state.campaignFieldResponse
                                                                ?.nestedMap ??
                                                            {})
                                                        .isNotEmpty ||
                                                    (state.campaignFieldResponse
                                                                ?.listMap ??
                                                            {})
                                                        .isNotEmpty)
                                                  Tooltip(
                                                    message:
                                                        '${AppStrrings.select} $fieldName ${AppStrrings.inDropdown}',
                                                    child: const Icon(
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
                                                "${AppStrrings.dependentOn} ${widget.dependency}",
                                                style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w500),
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
                                                            ?.nestedMap ??
                                                        {})
                                                    .isNotEmpty ||
                                                (state.campaignFieldResponse
                                                            ?.listMap ??
                                                        {})
                                                    .isNotEmpty ||
                                                (state.campaignFieldResponse
                                                            ?.tacticSubtypeData ??
                                                        [])
                                                    .isNotEmpty)
                                              SizedBox(
                                                width: 300,
                                                height: 50,
                                                child: Column(
                                                  children: [
                                                    ValueListenableBuilder(
                                                        valueListenable:
                                                            dropdownSelectData,
                                                        builder: (
                                                          final context,
                                                          final dropdownData,
                                                          final _,
                                                        ) {
                                                          return PrimaryDropdown(
                                                              contentPadding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          15,
                                                                      horizontal:
                                                                          10),
                                                              hint:
                                                                  AppStrrings
                                                                      .select,
                                                              value:
                                                                  dropdownData,
                                                              items: ((state.campaignFieldResponse?.nestedMap ??
                                                                              {})
                                                                          .isEmpty
                                                                      ? (state.campaignFieldResponse
                                                                              ?.listMap ??
                                                                          {})
                                                                      : (state.campaignFieldResponse
                                                                              ?.nestedMap ??
                                                                          {}))
                                                                  .keys
                                                                  .toList(),
                                                              onChanged:
                                                                  (final value) {
                                                                dropdownSelectData
                                                                        .value =
                                                                    null;
                                                                dropdownSelectData
                                                                        .value =
                                                                    value;

                                                                updateDropdownSelectData(
                                                                    value);
                                                              },
                                                              validator:
                                                                  (final value) {
                                                                return null;
                                                              });
                                                        }),
                                                  ],
                                                ),
                                              ),
                                            const SizedBox(width: 10),
                                            ValueListenableBuilder(
                                                valueListenable:
                                                    dropdownSelectData,
                                                builder: (
                                                  final context,
                                                  final dropDownSelectedData,
                                                  final child,
                                                ) {
                                                  return InkWell(
                                                    onTap: () async {
                                                      if (((state.campaignFieldResponse
                                                                          ?.nestedMap ??
                                                                      {})
                                                                  .isNotEmpty ||
                                                              (state.campaignFieldResponse
                                                                          ?.listMap ??
                                                                      {})
                                                                  .isNotEmpty) &&
                                                          dropDownSelectedData ==
                                                              null) {
                                                        showToast(
                                                          msg:
                                                              "${AppStrrings.pleaseSelect} $fieldName ${AppStrrings.inDropdown}",
                                                          webBgColor:
                                                              "linear-gradient(to right, #FF0000, #FF0000)",
                                                          textColor:
                                                              Colors.white,
                                                        );

                                                        return;
                                                      }

                                                      final bool isBackendValueContain = ((state
                                                                          .campaignFieldResponse
                                                                          ?.dataMap ??
                                                                      {})
                                                                  .isNotEmpty &&
                                                              (state.campaignFieldResponse?.dataList ??
                                                                      [])
                                                                  .isEmpty)
                                                          ? true
                                                          : ((state.campaignFieldResponse
                                                                              ?.dataMap ??
                                                                          {})
                                                                      .isEmpty &&
                                                                  (state.campaignFieldResponse
                                                                              ?.dataList ??
                                                                          [])
                                                                      .isEmpty &&
                                                                  (state.campaignFieldResponse
                                                                              ?.listMap ??
                                                                          {})
                                                                      .isNotEmpty)
                                                              ? false
                                                              : (state.campaignFieldResponse
                                                                              ?.dataList ??
                                                                          [])
                                                                      .isNotEmpty
                                                                  ? false
                                                                  : true;

                                                      final result =
                                                          await showAddValueOrUpdateDialog(
                                                              context,
                                                              fieldName:
                                                                  fieldName,
                                                              isContainBackendValue:
                                                                  isBackendValueContain);

                                                      if (result != null) {
                                                        // ignore: use_build_context_synchronously
                                                        context
                                                            .read<
                                                                CampaignFieldsBloc>()
                                                            .add(
                                                              AddCampaignFieldEvent(
                                                                fieldName:
                                                                    fieldName,
                                                                displayValue:
                                                                    result['displayValue'] ??
                                                                        '',
                                                                value: result[
                                                                        'value'] ??
                                                                    '',
                                                                backendValue:
                                                                    result['backendValue'] ??
                                                                        '',
                                                                dependentField:
                                                                    dropdownSelectData
                                                                        .value,
                                                              ),
                                                            );
                                                      }
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      decoration: BoxDecoration(
                                                          color: const Color(
                                                              0xffDFDFDF),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10)),
                                                      child: Row(
                                                        children: [
                                                          Text(
                                                            (state is CampaignAddFieldLoading)
                                                                ? AppStrrings
                                                                    .loading3Dot
                                                                : AppStrrings
                                                                    .addNew,
                                                            style: const TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700),
                                                            textAlign:
                                                                TextAlign.start,
                                                          ),
                                                          const SizedBox(
                                                              width: 5),
                                                          const Icon(
                                                            Icons
                                                                .add_circle_outline,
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
                                        builder: (final context,
                                            final dropDownData, final child) {
                                          return Column(
                                            children: [
                                              const SizedBox(height: 15),
                                              (state is CampaignFieldsLoading)
                                                  ? const Column(
                                                      children: [
                                                        SizedBox(height: 20),
                                                        Center(
                                                          child:
                                                              AdaptivePlatformLoader(),
                                                        ),
                                                        SizedBox(height: 20),
                                                      ],
                                                    )
                                                  : (state
                                                          is CampaignFieldsError)
                                                      ? Column(
                                                          children: [
                                                            const SizedBox(
                                                                height: 20),
                                                            Center(
                                                              child: Text(
                                                                state.message,
                                                                style: const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500),
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                height: 20),
                                                          ],
                                                        )
                                                      :

                                                      // Table
                                                      DecoratedBox(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            border: Border.all(
                                                              color: const Color(
                                                                  0xffDFDFDF),
                                                              width: 1,
                                                            ),
                                                          ),

                                                          // Table with String Map
                                                          child: ((state.campaignFieldResponse
                                                                              ?.dataMap ??
                                                                          {})
                                                                      .isNotEmpty &&
                                                                  (state.campaignFieldResponse
                                                                              ?.dataList ??
                                                                          [])
                                                                      .isEmpty)
                                                              ? Column(
                                                                  children: [
                                                                    const _TableHeadingWidget(
                                                                      headings: [
                                                                        AppStrrings
                                                                            .displayName,
                                                                        AppStrrings
                                                                            .displayValue,
                                                                        AppStrrings
                                                                            .abbreviationValue,
                                                                        AppStrrings
                                                                            .action
                                                                      ],
                                                                    ),
                                                                    for (final field
                                                                        in (state.campaignFieldResponse?.dataMap ??
                                                                                {})
                                                                            .entries)
                                                                      _TableBodyRow(
                                                                        isShowDivider:
                                                                            field.key !=
                                                                                (state.campaignFieldResponse?.dataMap ?? {}).entries.last.key,
                                                                        children: [
                                                                          Text(
                                                                            _displayName(
                                                                                displayNameList: state.campaignFieldResponse,
                                                                                filterName: field.key,
                                                                                dropdownSelectData: dropDownData),
                                                                            style:
                                                                                const TextStyle(fontWeight: FontWeight.w500),
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                          ),
                                                                          Text(
                                                                            field.key,
                                                                            style:
                                                                                const TextStyle(fontWeight: FontWeight.w500),
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                          ),
                                                                          Text(
                                                                            field.value,
                                                                            style:
                                                                                const TextStyle(fontWeight: FontWeight.w500),
                                                                            textAlign:
                                                                                TextAlign.start,
                                                                          ),
                                                                          Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.start,
                                                                            children: [
                                                                              InkWell(
                                                                                onTap: () async {
                                                                                  if (state is CampaignUpdateFieldLoading) {
                                                                                    return;
                                                                                  }
                                                                                  await showAddValueOrUpdateDialog(
                                                                                    context,
                                                                                    fieldName: fieldName,
                                                                                    isContainBackendValue: true,
                                                                                    initDisplayValue: _displayName(displayNameList: state.campaignFieldResponse, filterName: field.key, dropdownSelectData: dropDownData),
                                                                                    initBackendValue: field.value,
                                                                                    initValue: field.key,
                                                                                  ).then(
                                                                                    (final result) {
                                                                                      if (result != null) {
                                                                                        // ignore: use_build_context_synchronously
                                                                                        context.read<CampaignFieldsBloc>().add(
                                                                                              UpdateCampaignFieldEvent(fieldName: fieldName, oldValue: field.key, displayValue: result['displayValue'] ?? '', value: result['value'] ?? '', backendValue: result['backendValue'], dependentField: dropDownData),
                                                                                            );
                                                                                      }
                                                                                    },
                                                                                  );
                                                                                },
                                                                                child: Padding(
                                                                                  padding: const EdgeInsets.all(2),
                                                                                  child: (state is CampaignUpdateFieldLoading && state.value == field.key)
                                                                                      ? const Text(
                                                                                          AppStrrings.updating3Dot,
                                                                                          style: TextStyle(fontWeight: FontWeight.w500),
                                                                                          textAlign: TextAlign.start,
                                                                                        )
                                                                                      : SvgPicture.asset(
                                                                                          AssetsPaths.editPenWithoutUnderLineSvg,
                                                                                          width: 18,
                                                                                          height: 18,
                                                                                        ),
                                                                                ),
                                                                              ),
                                                                              const SizedBox(width: 10),
                                                                              InkWell(
                                                                                onTap: () async {
                                                                                  if (state is CampaignDeleteFieldLoading) {
                                                                                    return;
                                                                                  }
                                                                                  await showDialog(
                                                                                      context: context,
                                                                                      builder: (final context) {
                                                                                        return DeleteConfirmationDialog(
                                                                                          message: AppStrrings.areYouSureYouWantToDeleteThisField,
                                                                                          onCancel: () {
                                                                                            Navigator.pop(context);
                                                                                          },
                                                                                          onConfirm: () {
                                                                                            context.read<CampaignFieldsBloc>().add(
                                                                                                  DeleteCampaignFieldEvent(fieldName: fieldName, value: field.key, dependentField: dropDownData),
                                                                                                );
                                                                                            Navigator.pop(context);
                                                                                          },
                                                                                        );
                                                                                      });
                                                                                },
                                                                                child: (state is CampaignDeleteFieldLoading && state.value == field.key)
                                                                                    ? const Text(
                                                                                        AppStrrings.deleting3Dot,
                                                                                        style: TextStyle(fontWeight: FontWeight.w500),
                                                                                        textAlign: TextAlign.start,
                                                                                      )
                                                                                    : Padding(
                                                                                        padding: const EdgeInsets.all(2),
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
                                                                        ],
                                                                      )
                                                                  ],
                                                                )
                                                              : //  map list

                                                              // Table with String Map
                                                              ((state.campaignFieldResponse?.dataMap ?? {})
                                                                          .isEmpty &&
                                                                      (state.campaignFieldResponse?.dataList ??
                                                                              [])
                                                                          .isEmpty &&
                                                                      (state.campaignFieldResponse?.listMap ??
                                                                              {})
                                                                          .isNotEmpty &&
                                                                      dropDownData !=
                                                                          null)
                                                                  ? Column(
                                                                      children: [
                                                                        const _TableHeadingWidget(
                                                                          headings: [
                                                                            AppStrrings.displayName,
                                                                            AppStrrings.displayValue,
                                                                            AppStrrings.action
                                                                          ],
                                                                        ),
                                                                        for (final String field
                                                                            in ((state.campaignFieldResponse?.listMap ?? {})[dropDownData] ??
                                                                                []))
                                                                          _TableBodyRow(
                                                                            isShowDivider:
                                                                                field != ((state.campaignFieldResponse?.listMap ?? {})[dropDownData] ?? []).last,
                                                                            children: [
                                                                              Text(
                                                                                _displayName(displayNameList: state.campaignFieldResponse, filterName: field, dropdownSelectData: dropDownData),
                                                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                textAlign: TextAlign.start,
                                                                              ),
                                                                              Text(
                                                                                field,
                                                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                textAlign: TextAlign.start,
                                                                              ),
                                                                              Row(
                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                children: [
                                                                                  InkWell(
                                                                                    onTap: () async {
                                                                                      if (state is CampaignUpdateFieldLoading) {
                                                                                        return;
                                                                                      }
                                                                                      await showAddValueOrUpdateDialog(
                                                                                        context,
                                                                                        fieldName: fieldName,
                                                                                        isContainBackendValue: false,
                                                                                        initDisplayValue: _displayName(displayNameList: state.campaignFieldResponse, filterName: field, dropdownSelectData: dropDownData),
                                                                                        initValue: field,
                                                                                      ).then(
                                                                                        (final result) {
                                                                                          if (result != null) {
                                                                                            // ignore: use_build_context_synchronously
                                                                                            context.read<CampaignFieldsBloc>().add(
                                                                                                  UpdateCampaignFieldEvent(fieldName: fieldName, oldValue: field, displayValue: result['displayValue'] ?? '', value: result['value'] ?? '', dependentField: dropDownData),
                                                                                                );
                                                                                          }
                                                                                        },
                                                                                      );
                                                                                    },
                                                                                    child: Padding(
                                                                                      padding: const EdgeInsets.all(2),
                                                                                      child: (state is CampaignUpdateFieldLoading && state.value == field)
                                                                                          ? const Text(
                                                                                              AppStrrings.updating3Dot,
                                                                                              style: TextStyle(fontWeight: FontWeight.w500),
                                                                                              textAlign: TextAlign.start,
                                                                                            )
                                                                                          : SvgPicture.asset(
                                                                                              AssetsPaths.editPenWithoutUnderLineSvg,
                                                                                              width: 18,
                                                                                              height: 18,
                                                                                            ),
                                                                                    ),
                                                                                  ),
                                                                                  const SizedBox(width: 10),
                                                                                  InkWell(
                                                                                    onTap: () async {
                                                                                      if (state is CampaignDeleteFieldLoading) {
                                                                                        return;
                                                                                      }
                                                                                      await showDialog(
                                                                                          context: context,
                                                                                          builder: (final context) {
                                                                                            return DeleteConfirmationDialog(
                                                                                              message: AppStrrings.areYouSureYouWantToDeleteThisField,
                                                                                              onCancel: () {
                                                                                                Navigator.pop(context);
                                                                                              },
                                                                                              onConfirm: () {
                                                                                                context.read<CampaignFieldsBloc>().add(
                                                                                                      DeleteCampaignFieldEvent(fieldName: fieldName, value: field, dependentField: dropDownData),
                                                                                                    );
                                                                                                Navigator.pop(context);
                                                                                              },
                                                                                            );
                                                                                          });
                                                                                    },
                                                                                    child: (state is CampaignDeleteFieldLoading && state.value == field)
                                                                                        ? const Text(
                                                                                            AppStrrings.deleting3Dot,
                                                                                            style: TextStyle(fontWeight: FontWeight.w500),
                                                                                            textAlign: TextAlign.start,
                                                                                          )
                                                                                        : Padding(
                                                                                            padding: const EdgeInsets.all(2),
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
                                                                            ],
                                                                          )
                                                                      ],
                                                                    )
                                                                  : (state.campaignFieldResponse?.dataList ??
                                                                              [])
                                                                          .isNotEmpty
                                                                      ?

                                                                      // Table with String List

                                                                      Column(
                                                                          children: [
                                                                            const _TableHeadingWidget(
                                                                              headings: [
                                                                                AppStrrings.displayName,
                                                                                AppStrrings.displayValue,
                                                                                AppStrrings.action
                                                                              ],
                                                                            ),
                                                                            for (var i = 0;
                                                                                i < (state.campaignFieldResponse?.dataList ?? []).length;
                                                                                i++)
                                                                              _TableBodyRow(
                                                                                isShowDivider: i != ((state.campaignFieldResponse?.dataList ?? []).length - 1),
                                                                                children: [
                                                                                  Text(
                                                                                    _displayName(displayNameList: state.campaignFieldResponse, filterName: "${(state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse?.dataList![i] : ''}", dropdownSelectData: dropDownData),
                                                                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                    textAlign: TextAlign.start,
                                                                                  ),
                                                                                  Text(
                                                                                    (state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse!.dataList![i] : '',
                                                                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                    textAlign: TextAlign.start,
                                                                                  ),
                                                                                  Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                                    children: [
                                                                                      InkWell(
                                                                                        onTap: () async {
                                                                                          if (state is CampaignUpdateFieldLoading) {
                                                                                            return;
                                                                                          }

                                                                                          await showAddValueOrUpdateDialog(
                                                                                            context,
                                                                                            fieldName: fieldName,
                                                                                            isContainBackendValue: false,
                                                                                            initDisplayValue: _displayName(displayNameList: state.campaignFieldResponse, filterName: "${(state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse?.dataList![i] : ''}", dropdownSelectData: dropDownData),
                                                                                            initValue: state.campaignFieldResponse!.dataList![i],
                                                                                          ).then(
                                                                                            (final result) {
                                                                                              if (result != null) {
                                                                                                // ignore: use_build_context_synchronously
                                                                                                context.read<CampaignFieldsBloc>().add(
                                                                                                      UpdateCampaignFieldEvent(fieldName: fieldName, oldValue: (state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse!.dataList![i] : '', value: result['value'] ?? '', displayValue: result['displayValue'] ?? '', dependentField: dropDownData),
                                                                                                    );
                                                                                              }
                                                                                            },
                                                                                          );
                                                                                        },
                                                                                        child: Padding(
                                                                                          padding: const EdgeInsets.all(2),
                                                                                          child: (state is CampaignUpdateFieldLoading && state.value == ((state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse!.dataList![i] : ''))
                                                                                              ? const Text(
                                                                                                  AppStrrings.updating3Dot,
                                                                                                  style: TextStyle(fontWeight: FontWeight.w500),
                                                                                                  textAlign: TextAlign.start,
                                                                                                )
                                                                                              : SvgPicture.asset(
                                                                                                  AssetsPaths.editPenWithoutUnderLineSvg,
                                                                                                  width: 18,
                                                                                                  height: 18,
                                                                                                ),
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(width: 10),
                                                                                      InkWell(
                                                                                        onTap: () async {
                                                                                          if (state is CampaignDeleteFieldLoading) {
                                                                                            return;
                                                                                          }
                                                                                          await showDialog(
                                                                                              context: context,
                                                                                              builder: (final context) {
                                                                                                return DeleteConfirmationDialog(
                                                                                                  message: AppStrrings.areYouSureYouWantToDeleteThisField,
                                                                                                  onCancel: () {
                                                                                                    Navigator.pop(context);
                                                                                                  },
                                                                                                  onConfirm: () {
                                                                                                    context.read<CampaignFieldsBloc>().add(
                                                                                                          DeleteCampaignFieldEvent(fieldName: fieldName, value: (state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse!.dataList![i] : '', dependentField: dropDownData),
                                                                                                        );
                                                                                                    Navigator.pop(context);
                                                                                                  },
                                                                                                );
                                                                                              });
                                                                                        },
                                                                                        child: Padding(
                                                                                          padding: const EdgeInsets.all(2),
                                                                                          child: (state is CampaignDeleteFieldLoading && state.value == ((state.campaignFieldResponse?.dataList ?? []).isNotEmpty ? state.campaignFieldResponse?.dataList![i] : ''))
                                                                                              ? const Text(
                                                                                                  AppStrrings.deleting3Dot,
                                                                                                  style: TextStyle(fontWeight: FontWeight.w500),
                                                                                                  textAlign: TextAlign.start,
                                                                                                )
                                                                                              : SvgPicture.asset(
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
                                                                                ],
                                                                              )
                                                                          ],
                                                                        )
                                                                      :

                                                                      // Table with Nested Map
                                                                      ((state.campaignFieldResponse?.nestedMap ?? {}).isNotEmpty &&
                                                                              (state.campaignFieldResponse?.dataMap ?? {}).isEmpty &&
                                                                              (state.campaignFieldResponse?.dataList ?? []).isEmpty &&
                                                                              dropDownData != null)
                                                                          ? Column(
                                                                              children: [
                                                                                const _TableHeadingWidget(
                                                                                  headings: [
                                                                                    AppStrrings.displayName,
                                                                                    AppStrrings.displayValue,
                                                                                    AppStrrings.abbreviationValue,
                                                                                    AppStrrings.action
                                                                                  ],
                                                                                ),
                                                                                for (final field in ((state.campaignFieldResponse?.nestedMap ?? {})[dropDownData] ?? {}).entries)
                                                                                  _TableBodyRow(
                                                                                    isShowDivider: field.key != ((state.campaignFieldResponse?.nestedMap ?? {})[dropDownData] ?? {}).entries.last.key,
                                                                                    children: [
                                                                                      Text(
                                                                                        _displayName(displayNameList: state.campaignFieldResponse, filterName: field.key, dropdownSelectData: dropDownData),
                                                                                        style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                        textAlign: TextAlign.start,
                                                                                      ),
                                                                                      Text(
                                                                                        field.key,
                                                                                        style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                        textAlign: TextAlign.start,
                                                                                      ),
                                                                                      Text(
                                                                                        field.value,
                                                                                        style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                        textAlign: TextAlign.start,
                                                                                      ),
                                                                                      Row(
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        children: [
                                                                                          InkWell(
                                                                                            onTap: () async {
                                                                                              // Topic

                                                                                              if (state is CampaignUpdateFieldLoading) {
                                                                                                return;
                                                                                              }
                                                                                              await showAddValueOrUpdateDialog(
                                                                                                context,
                                                                                                fieldName: fieldName,
                                                                                                isContainBackendValue: true,
                                                                                                initDisplayValue: _displayName(displayNameList: state.campaignFieldResponse, filterName: field.key, dropdownSelectData: dropDownData),
                                                                                                initBackendValue: field.value,
                                                                                                initValue: field.key,
                                                                                              ).then(
                                                                                                (final result) {
                                                                                                  if (result != null) {
                                                                                                    // ignore: use_build_context_synchronously
                                                                                                    context.read<CampaignFieldsBloc>().add(
                                                                                                          UpdateCampaignFieldEvent(fieldName: fieldName, oldValue: field.key, value: result['value'] ?? '', displayValue: result['displayValue'] ?? '', backendValue: result['backendValue'], dependentField: dropDownData),
                                                                                                        );
                                                                                                  }
                                                                                                },
                                                                                              );
                                                                                            },
                                                                                            child: Padding(
                                                                                              padding: const EdgeInsets.all(2),
                                                                                              child: (state is CampaignUpdateFieldLoading && state.value == field.key)
                                                                                                  ? const Text(
                                                                                                      "Updating...",
                                                                                                      style: TextStyle(fontWeight: FontWeight.w500),
                                                                                                      textAlign: TextAlign.start,
                                                                                                    )
                                                                                                  : SvgPicture.asset(
                                                                                                      AssetsPaths.editPenWithoutUnderLineSvg,
                                                                                                      width: 18,
                                                                                                      height: 18,
                                                                                                    ),
                                                                                            ),
                                                                                          ),
                                                                                          const SizedBox(width: 10),
                                                                                          InkWell(
                                                                                            onTap: () async {
                                                                                              if (state is CampaignDeleteFieldLoading) {
                                                                                                return;
                                                                                              }
                                                                                              await showDialog(
                                                                                                  context: context,
                                                                                                  builder: (final context) {
                                                                                                    return DeleteConfirmationDialog(
                                                                                                      message: AppStrrings.areYouSureYouWantToDeleteThisField,
                                                                                                      onCancel: () {
                                                                                                        Navigator.pop(context);
                                                                                                      },
                                                                                                      onConfirm: () {
                                                                                                        context.read<CampaignFieldsBloc>().add(
                                                                                                              DeleteCampaignFieldEvent(fieldName: fieldName, value: field.key, dependentField: dropDownData),
                                                                                                            );
                                                                                                        Navigator.pop(context);
                                                                                                      },
                                                                                                    );
                                                                                                  });
                                                                                            },
                                                                                            child: (state is CampaignDeleteFieldLoading && state.value == field.key)
                                                                                                ? const Text(
                                                                                                    AppStrrings.deleting3Dot,
                                                                                                    style: TextStyle(fontWeight: FontWeight.w500),
                                                                                                    textAlign: TextAlign.start,
                                                                                                  )
                                                                                                : Padding(
                                                                                                    padding: const EdgeInsets.all(2),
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
                                                                                    ],
                                                                                  )
                                                                              ],
                                                                            )
                                                                          :

                                                                          // Empty State

                                                                          Column(
                                                                              children: [
                                                                                const SizedBox(height: 20),
                                                                                Center(
                                                                                  child: Text(
                                                                                    dropDownData == null ? "${AppStrrings.pleaseSelectA} ${widget.fieldName?.toLowerCase()} ${AppStrrings.toContinue}" : AppStrrings.noFieldsFound,
                                                                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                                                                    textAlign: TextAlign.start,
                                                                                  ),
                                                                                ),
                                                                                const SizedBox(height: 20),
                                                                              ],
                                                                            ),
                                                        ),
                                            ],
                                          );
                                        })

                                    // Table >>
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
          },
        ));
  }
}

class _TableHeadingWidget extends StatelessWidget {
  const _TableHeadingWidget({required this.headings});

  final List<String> headings;

  @override
  Widget build(final BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xffF5F5F5),
          border: Border.all(
            width: 1,
            color: const Color(0xffDFDFDF),
          )),
      child: Row(
        children: [
          for (int i = 0; i < headings.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15.0,
                  vertical: 10.0,
                ),
                child: Text(
                  headings[i],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.start,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TableBodyRow extends StatelessWidget {
  // ignore: unused_element_parameter
  const _TableBodyRow({required this.children, this.isShowDivider = true});
  final List<Widget> children;
  final bool isShowDivider;

  @override
  Widget build(final BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (int i = 0; i < children.length; i++)
              Expanded(
                child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15.0,
                      vertical: 12.0,
                    ),
                    child: children[i]),
              ),
          ],
        ),
        if (isShowDivider)
          const Divider(
            height: 1,
            color: Color(0xffDFDFDF),
          ),
      ],
    );
  }
}
