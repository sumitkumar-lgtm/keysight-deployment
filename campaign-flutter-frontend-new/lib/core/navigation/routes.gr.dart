// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i30;
import 'package:campaign_flutter_frontend/screens/auth/view/accept_invite_screen.dart'
    as _i1;
import 'package:campaign_flutter_frontend/screens/auth/view/create_password_screen.dart'
    as _i12;
import 'package:campaign_flutter_frontend/screens/auth/view/forget_password_screen.dart'
    as _i15;
import 'package:campaign_flutter_frontend/screens/auth/view/login_screen.dart'
    as _i16;
import 'package:campaign_flutter_frontend/screens/auth/view/microsoft_sign_in_screen.dart'
    as _i17;
import 'package:campaign_flutter_frontend/screens/auth/view/microsoft_sso_screen.dart'
    as _i18;
import 'package:campaign_flutter_frontend/screens/auth/view/reset_password_screen.dart'
    as _i21;
import 'package:campaign_flutter_frontend/screens/auth/view/server_down_screen.dart'
    as _i23;
import 'package:campaign_flutter_frontend/screens/auth/view/sign_in_screen.dart'
    as _i24;
import 'package:campaign_flutter_frontend/screens/auth/view/splash_screen.dart'
    as _i25;
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/campaign_details_screen.dart'
    as _i6;
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/additional_details_screen.dart'
    as _i3;
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/additional_form_review_screen.dart'
    as _i4;
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/create_campaign_screen.dart'
    as _i11;
import 'package:campaign_flutter_frontend/screens/campaign/duplicate_campaign/view/duplicate_campaigns_screen.dart'
    as _i14;
import 'package:campaign_flutter_frontend/screens/campaign/review_camapign/view/review_campaign_draft_screen.dart'
    as _i22;
import 'package:campaign_flutter_frontend/screens/campaign_fields/view/campaign_fields_edit_screen.dart'
    as _i7;
import 'package:campaign_flutter_frontend/screens/campaign_fields/view/campaign_fields_screen.dart'
    as _i8;
import 'package:campaign_flutter_frontend/screens/campaign_template/view/campaign_template_screen.dart'
    as _i10;
import 'package:campaign_flutter_frontend/screens/dashboard/view/campaign_detail_screen.dart'
    as _i5;
import 'package:campaign_flutter_frontend/screens/dashboard/view/campaign_name_screen.dart'
    as _i9;
import 'package:campaign_flutter_frontend/screens/dashboard/view/dashboard_screen.dart'
    as _i13;
import 'package:campaign_flutter_frontend/screens/dashboard/view/tactic_screen.dart'
    as _i26;
import 'package:campaign_flutter_frontend/screens/dashboard/view/unapproved_campaign_detail_screen.dart'
    as _i28;
import 'package:campaign_flutter_frontend/screens/notifications/view/notifications_screen.dart'
    as _i19;
import 'package:campaign_flutter_frontend/screens/profile/view/profile_screen.dart'
    as _i20;
import 'package:campaign_flutter_frontend/screens/teams/view/team_screen.dart'
    as _i27;
import 'package:campaign_flutter_frontend/screens/users/view/add_user_screen.dart'
    as _i2;
import 'package:campaign_flutter_frontend/screens/users/view/user_screen.dart'
    as _i29;
import 'package:flutter/foundation.dart' as _i32;
import 'package:flutter/material.dart' as _i31;

/// generated route for
/// [_i1.AcceptInviteScreen]
class AcceptInviteRoute extends _i30.PageRouteInfo<void> {
  const AcceptInviteRoute({List<_i30.PageRouteInfo>? children})
    : super(AcceptInviteRoute.name, initialChildren: children);

  static const String name = 'AcceptInviteRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i1.AcceptInviteScreen();
    },
  );
}

/// generated route for
/// [_i2.AddUserScreen]
class AddUserRoute extends _i30.PageRouteInfo<AddUserRouteArgs> {
  AddUserRoute({
    _i31.Key? key,
    required String mode,
    String? userId,
    bool? resendInvite,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         AddUserRoute.name,
         args: AddUserRouteArgs(
           key: key,
           mode: mode,
           userId: userId,
           resendInvite: resendInvite,
         ),
         rawPathParams: {'mode': mode, 'resendInvite': resendInvite},
         rawQueryParams: {'userId': userId},
         initialChildren: children,
       );

  static const String name = 'AddUserRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AddUserRouteArgs>(
        orElse: () => AddUserRouteArgs(
          mode: pathParams.getString('mode'),
          userId: queryParams.optString('userId'),
          resendInvite: pathParams.optBool('resendInvite'),
        ),
      );
      return _i2.AddUserScreen(
        key: args.key,
        mode: args.mode,
        userId: args.userId,
        resendInvite: args.resendInvite,
      );
    },
  );
}

class AddUserRouteArgs {
  const AddUserRouteArgs({
    this.key,
    required this.mode,
    this.userId,
    this.resendInvite,
  });

  final _i31.Key? key;

  final String mode;

  final String? userId;

  final bool? resendInvite;

  @override
  String toString() {
    return 'AddUserRouteArgs{key: $key, mode: $mode, userId: $userId, resendInvite: $resendInvite}';
  }
}

/// generated route for
/// [_i3.AdditionalDetailsScreen]
class AdditionalDetailsRoute
    extends _i30.PageRouteInfo<AdditionalDetailsRouteArgs> {
  AdditionalDetailsRoute({
    _i31.Key? key,
    required String draftId,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         AdditionalDetailsRoute.name,
         args: AdditionalDetailsRouteArgs(key: key, draftId: draftId),
         rawPathParams: {'draftId': draftId},
         initialChildren: children,
       );

  static const String name = 'AdditionalDetailsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdditionalDetailsRouteArgs>(
        orElse: () => AdditionalDetailsRouteArgs(
          draftId: pathParams.getString('draftId'),
        ),
      );
      return _i3.AdditionalDetailsScreen(key: args.key, draftId: args.draftId);
    },
  );
}

class AdditionalDetailsRouteArgs {
  const AdditionalDetailsRouteArgs({this.key, required this.draftId});

  final _i31.Key? key;

  final String draftId;

  @override
  String toString() {
    return 'AdditionalDetailsRouteArgs{key: $key, draftId: $draftId}';
  }
}

/// generated route for
/// [_i4.AdditionalFormReviewScreen]
class AdditionalFormReviewRoute
    extends _i30.PageRouteInfo<AdditionalFormReviewRouteArgs> {
  AdditionalFormReviewRoute({
    _i31.Key? key,
    required String? draftId,
    String? tacticSubType,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         AdditionalFormReviewRoute.name,
         args: AdditionalFormReviewRouteArgs(
           key: key,
           draftId: draftId,
           tacticSubType: tacticSubType,
         ),
         rawPathParams: {'draftId': draftId},
         rawQueryParams: {'tacticSubType': tacticSubType},
         initialChildren: children,
       );

  static const String name = 'AdditionalFormReviewRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AdditionalFormReviewRouteArgs>(
        orElse: () => AdditionalFormReviewRouteArgs(
          draftId: pathParams.optString('draftId'),
          tacticSubType: queryParams.optString('tacticSubType'),
        ),
      );
      return _i4.AdditionalFormReviewScreen(
        key: args.key,
        draftId: args.draftId,
        tacticSubType: args.tacticSubType,
      );
    },
  );
}

class AdditionalFormReviewRouteArgs {
  const AdditionalFormReviewRouteArgs({
    this.key,
    required this.draftId,
    this.tacticSubType,
  });

  final _i31.Key? key;

  final String? draftId;

  final String? tacticSubType;

  @override
  String toString() {
    return 'AdditionalFormReviewRouteArgs{key: $key, draftId: $draftId, tacticSubType: $tacticSubType}';
  }
}

/// generated route for
/// [_i5.CampaignDetailScreen]
class CampaignDetailRoute extends _i30.PageRouteInfo<CampaignDetailRouteArgs> {
  CampaignDetailRoute({
    _i31.Key? key,
    bool? isEditable,
    String? campaignId,
    bool? isTacticLevelEditable,
    String? draftId,
    String? tacticSubType,
    String? parentProgram,
    String? status,
    bool? isDuplicateCampaign,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         CampaignDetailRoute.name,
         args: CampaignDetailRouteArgs(
           key: key,
           isEditable: isEditable,
           campaignId: campaignId,
           isTacticLevelEditable: isTacticLevelEditable,
           draftId: draftId,
           tacticSubType: tacticSubType,
           parentProgram: parentProgram,
           status: status,
           isDuplicateCampaign: isDuplicateCampaign,
         ),
         rawQueryParams: {
           'isEditable': isEditable,
           'campaignId': campaignId,
           'isTacticLevelEditable': isTacticLevelEditable,
           'draftId': draftId,
           'tacticSubType': tacticSubType,
           'parentProgram': parentProgram,
           'status': status,
           'isDuplicateCampaign': isDuplicateCampaign,
         },
         initialChildren: children,
       );

  static const String name = 'CampaignDetailRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<CampaignDetailRouteArgs>(
        orElse: () => CampaignDetailRouteArgs(
          isEditable: queryParams.optBool('isEditable'),
          campaignId: queryParams.optString('campaignId'),
          isTacticLevelEditable: queryParams.optBool('isTacticLevelEditable'),
          draftId: queryParams.optString('draftId'),
          tacticSubType: queryParams.optString('tacticSubType'),
          parentProgram: queryParams.optString('parentProgram'),
          status: queryParams.optString('status'),
          isDuplicateCampaign: queryParams.optBool('isDuplicateCampaign'),
        ),
      );
      return _i5.CampaignDetailScreen(
        key: args.key,
        isEditable: args.isEditable,
        campaignId: args.campaignId,
        isTacticLevelEditable: args.isTacticLevelEditable,
        draftId: args.draftId,
        tacticSubType: args.tacticSubType,
        parentProgram: args.parentProgram,
        status: args.status,
        isDuplicateCampaign: args.isDuplicateCampaign,
      );
    },
  );
}

class CampaignDetailRouteArgs {
  const CampaignDetailRouteArgs({
    this.key,
    this.isEditable,
    this.campaignId,
    this.isTacticLevelEditable,
    this.draftId,
    this.tacticSubType,
    this.parentProgram,
    this.status,
    this.isDuplicateCampaign,
  });

  final _i31.Key? key;

  final bool? isEditable;

  final String? campaignId;

  final bool? isTacticLevelEditable;

  final String? draftId;

  final String? tacticSubType;

  final String? parentProgram;

  final String? status;

  final bool? isDuplicateCampaign;

  @override
  String toString() {
    return 'CampaignDetailRouteArgs{key: $key, isEditable: $isEditable, campaignId: $campaignId, isTacticLevelEditable: $isTacticLevelEditable, draftId: $draftId, tacticSubType: $tacticSubType, parentProgram: $parentProgram, status: $status, isDuplicateCampaign: $isDuplicateCampaign}';
  }
}

/// generated route for
/// [_i6.CampaignDetailsScreen]
class CampaignDetailsRoute
    extends _i30.PageRouteInfo<CampaignDetailsRouteArgs> {
  CampaignDetailsRoute({
    _i31.Key? key,
    required String? campaignId,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         CampaignDetailsRoute.name,
         args: CampaignDetailsRouteArgs(key: key, campaignId: campaignId),
         initialChildren: children,
       );

  static const String name = 'CampaignDetailsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CampaignDetailsRouteArgs>();
      return _i6.CampaignDetailsScreen(
        key: args.key,
        campaignId: args.campaignId,
      );
    },
  );
}

class CampaignDetailsRouteArgs {
  const CampaignDetailsRouteArgs({this.key, required this.campaignId});

  final _i31.Key? key;

  final String? campaignId;

  @override
  String toString() {
    return 'CampaignDetailsRouteArgs{key: $key, campaignId: $campaignId}';
  }
}

/// generated route for
/// [_i7.CampaignEditFieldsScreen]
class CampaignEditFieldsRoute
    extends _i30.PageRouteInfo<CampaignEditFieldsRouteArgs> {
  CampaignEditFieldsRoute({
    _i31.Key? key,
    String? fieldName,
    String? dependency,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         CampaignEditFieldsRoute.name,
         args: CampaignEditFieldsRouteArgs(
           key: key,
           fieldName: fieldName,
           dependency: dependency,
         ),
         rawQueryParams: {'fieldName': fieldName, 'dependency': dependency},
         initialChildren: children,
       );

  static const String name = 'CampaignEditFieldsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<CampaignEditFieldsRouteArgs>(
        orElse: () => CampaignEditFieldsRouteArgs(
          fieldName: queryParams.optString('fieldName'),
          dependency: queryParams.optString('dependency'),
        ),
      );
      return _i7.CampaignEditFieldsScreen(
        key: args.key,
        fieldName: args.fieldName,
        dependency: args.dependency,
      );
    },
  );
}

class CampaignEditFieldsRouteArgs {
  const CampaignEditFieldsRouteArgs({
    this.key,
    this.fieldName,
    this.dependency,
  });

  final _i31.Key? key;

  final String? fieldName;

  final String? dependency;

  @override
  String toString() {
    return 'CampaignEditFieldsRouteArgs{key: $key, fieldName: $fieldName, dependency: $dependency}';
  }
}

/// generated route for
/// [_i8.CampaignFieldsScreen]
class CampaignFieldsRoute extends _i30.PageRouteInfo<void> {
  const CampaignFieldsRoute({List<_i30.PageRouteInfo>? children})
    : super(CampaignFieldsRoute.name, initialChildren: children);

  static const String name = 'CampaignFieldsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i8.CampaignFieldsScreen();
    },
  );
}

/// generated route for
/// [_i9.CampaignNameScreen]
class CampaignNameRoute extends _i30.PageRouteInfo<CampaignNameRouteArgs> {
  CampaignNameRoute({
    _i32.Key? key,
    String? parentProgram,
    String? status,
    String? tacticSubType,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         CampaignNameRoute.name,
         args: CampaignNameRouteArgs(
           key: key,
           parentProgram: parentProgram,
           status: status,
           tacticSubType: tacticSubType,
         ),
         rawPathParams: {'status': status},
         rawQueryParams: {
           'parentProgram': parentProgram,
           'tacticSubType': tacticSubType,
         },
         initialChildren: children,
       );

  static const String name = 'CampaignNameRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<CampaignNameRouteArgs>(
        orElse: () => CampaignNameRouteArgs(
          parentProgram: queryParams.optString('parentProgram'),
          status: pathParams.optString('status'),
          tacticSubType: queryParams.optString('tacticSubType'),
        ),
      );
      return _i9.CampaignNameScreen(
        key: args.key,
        parentProgram: args.parentProgram,
        status: args.status,
        tacticSubType: args.tacticSubType,
      );
    },
  );
}

class CampaignNameRouteArgs {
  const CampaignNameRouteArgs({
    this.key,
    this.parentProgram,
    this.status,
    this.tacticSubType,
  });

  final _i32.Key? key;

  final String? parentProgram;

  final String? status;

  final String? tacticSubType;

  @override
  String toString() {
    return 'CampaignNameRouteArgs{key: $key, parentProgram: $parentProgram, status: $status, tacticSubType: $tacticSubType}';
  }
}

/// generated route for
/// [_i10.CampaignTemplateScreen]
class CampaignTemplateRoute extends _i30.PageRouteInfo<void> {
  const CampaignTemplateRoute({List<_i30.PageRouteInfo>? children})
    : super(CampaignTemplateRoute.name, initialChildren: children);

  static const String name = 'CampaignTemplateRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i10.CampaignTemplateScreen();
    },
  );
}

/// generated route for
/// [_i11.CreateCampaignScreen]
class CreateCampaignRoute extends _i30.PageRouteInfo<CreateCampaignRouteArgs> {
  CreateCampaignRoute({
    _i31.Key? key,
    String? draftId,
    String? parentProgram,
    String? subTactic,
    bool fromCampaignEdit = false,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         CreateCampaignRoute.name,
         args: CreateCampaignRouteArgs(
           key: key,
           draftId: draftId,
           parentProgram: parentProgram,
           subTactic: subTactic,
           fromCampaignEdit: fromCampaignEdit,
         ),
         rawQueryParams: {
           'draftId': draftId,
           'parentProgram': parentProgram,
           'subTactic': subTactic,
           'fromCampaignEdit': fromCampaignEdit,
         },
         initialChildren: children,
       );

  static const String name = 'CreateCampaignRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<CreateCampaignRouteArgs>(
        orElse: () => CreateCampaignRouteArgs(
          draftId: queryParams.optString('draftId'),
          parentProgram: queryParams.optString('parentProgram'),
          subTactic: queryParams.optString('subTactic'),
          fromCampaignEdit: queryParams.getBool('fromCampaignEdit', false),
        ),
      );
      return _i11.CreateCampaignScreen(
        key: args.key,
        draftId: args.draftId,
        parentProgram: args.parentProgram,
        subTactic: args.subTactic,
        fromCampaignEdit: args.fromCampaignEdit,
      );
    },
  );
}

class CreateCampaignRouteArgs {
  const CreateCampaignRouteArgs({
    this.key,
    this.draftId,
    this.parentProgram,
    this.subTactic,
    this.fromCampaignEdit = false,
  });

  final _i31.Key? key;

  final String? draftId;

  final String? parentProgram;

  final String? subTactic;

  final bool fromCampaignEdit;

  @override
  String toString() {
    return 'CreateCampaignRouteArgs{key: $key, draftId: $draftId, parentProgram: $parentProgram, subTactic: $subTactic, fromCampaignEdit: $fromCampaignEdit}';
  }
}

/// generated route for
/// [_i12.CreatePasswordScreen]
class CreatePasswordRoute extends _i30.PageRouteInfo<void> {
  const CreatePasswordRoute({List<_i30.PageRouteInfo>? children})
    : super(CreatePasswordRoute.name, initialChildren: children);

  static const String name = 'CreatePasswordRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i12.CreatePasswordScreen();
    },
  );
}

/// generated route for
/// [_i13.DashboardScreen]
class DashboardRoute extends _i30.PageRouteInfo<void> {
  const DashboardRoute({List<_i30.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i13.DashboardScreen();
    },
  );
}

/// generated route for
/// [_i14.DuplicateCampaignsScreen]
class DuplicateCampaignsRoute
    extends _i30.PageRouteInfo<DuplicateCampaignsRouteArgs> {
  DuplicateCampaignsRoute({
    _i31.Key? key,
    String? campaignId,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         DuplicateCampaignsRoute.name,
         args: DuplicateCampaignsRouteArgs(key: key, campaignId: campaignId),
         rawQueryParams: {'campaignId': campaignId},
         initialChildren: children,
       );

  static const String name = 'DuplicateCampaignsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<DuplicateCampaignsRouteArgs>(
        orElse: () => DuplicateCampaignsRouteArgs(
          campaignId: queryParams.optString('campaignId'),
        ),
      );
      return _i14.DuplicateCampaignsScreen(
        key: args.key,
        campaignId: args.campaignId,
      );
    },
  );
}

class DuplicateCampaignsRouteArgs {
  const DuplicateCampaignsRouteArgs({this.key, this.campaignId});

  final _i31.Key? key;

  final String? campaignId;

  @override
  String toString() {
    return 'DuplicateCampaignsRouteArgs{key: $key, campaignId: $campaignId}';
  }
}

/// generated route for
/// [_i15.ForgetPasswordScreen]
class ForgetPasswordRoute extends _i30.PageRouteInfo<void> {
  const ForgetPasswordRoute({List<_i30.PageRouteInfo>? children})
    : super(ForgetPasswordRoute.name, initialChildren: children);

  static const String name = 'ForgetPasswordRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i15.ForgetPasswordScreen();
    },
  );
}

/// generated route for
/// [_i16.LoginScreen]
class LoginRoute extends _i30.PageRouteInfo<void> {
  const LoginRoute({List<_i30.PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i16.LoginScreen();
    },
  );
}

/// generated route for
/// [_i17.MicrosoftSignInScreen]
class MicrosoftSignInRoute extends _i30.PageRouteInfo<void> {
  const MicrosoftSignInRoute({List<_i30.PageRouteInfo>? children})
    : super(MicrosoftSignInRoute.name, initialChildren: children);

  static const String name = 'MicrosoftSignInRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i17.MicrosoftSignInScreen();
    },
  );
}

/// generated route for
/// [_i18.MicrosoftSsoScreen]
class MicrosoftSsoRoute extends _i30.PageRouteInfo<void> {
  const MicrosoftSsoRoute({List<_i30.PageRouteInfo>? children})
    : super(MicrosoftSsoRoute.name, initialChildren: children);

  static const String name = 'MicrosoftSsoRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i18.MicrosoftSsoScreen();
    },
  );
}

/// generated route for
/// [_i19.NotificationsScreen]
class NotificationsRoute extends _i30.PageRouteInfo<void> {
  const NotificationsRoute({List<_i30.PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i19.NotificationsScreen();
    },
  );
}

/// generated route for
/// [_i20.ProfileScreen]
class ProfileRoute extends _i30.PageRouteInfo<void> {
  const ProfileRoute({List<_i30.PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i20.ProfileScreen();
    },
  );
}

/// generated route for
/// [_i21.ResetPasswordScreen]
class ResetPasswordRoute extends _i30.PageRouteInfo<void> {
  const ResetPasswordRoute({List<_i30.PageRouteInfo>? children})
    : super(ResetPasswordRoute.name, initialChildren: children);

  static const String name = 'ResetPasswordRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i21.ResetPasswordScreen();
    },
  );
}

/// generated route for
/// [_i22.ReviewCampaignDraftScreen]
class ReviewCampaignDraftRoute
    extends _i30.PageRouteInfo<ReviewCampaignDraftRouteArgs> {
  ReviewCampaignDraftRoute({
    _i31.Key? key,
    required String draftId,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         ReviewCampaignDraftRoute.name,
         args: ReviewCampaignDraftRouteArgs(key: key, draftId: draftId),
         rawPathParams: {'draftId': draftId},
         initialChildren: children,
       );

  static const String name = 'ReviewCampaignDraftRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ReviewCampaignDraftRouteArgs>(
        orElse: () => ReviewCampaignDraftRouteArgs(
          draftId: pathParams.getString('draftId'),
        ),
      );
      return _i22.ReviewCampaignDraftScreen(
        key: args.key,
        draftId: args.draftId,
      );
    },
  );
}

class ReviewCampaignDraftRouteArgs {
  const ReviewCampaignDraftRouteArgs({this.key, required this.draftId});

  final _i31.Key? key;

  final String draftId;

  @override
  String toString() {
    return 'ReviewCampaignDraftRouteArgs{key: $key, draftId: $draftId}';
  }
}

/// generated route for
/// [_i23.ServerDownScreen]
class ServerDownRoute extends _i30.PageRouteInfo<ServerDownRouteArgs> {
  ServerDownRoute({
    _i31.Key? key,
    String? returnPath,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         ServerDownRoute.name,
         args: ServerDownRouteArgs(key: key, returnPath: returnPath),
         initialChildren: children,
       );

  static const String name = 'ServerDownRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ServerDownRouteArgs>(
        orElse: () => const ServerDownRouteArgs(),
      );
      return _i23.ServerDownScreen(key: args.key, returnPath: args.returnPath);
    },
  );
}

class ServerDownRouteArgs {
  const ServerDownRouteArgs({this.key, this.returnPath});

  final _i31.Key? key;

  final String? returnPath;

  @override
  String toString() {
    return 'ServerDownRouteArgs{key: $key, returnPath: $returnPath}';
  }
}

/// generated route for
/// [_i24.SignInScreen]
class SignInRoute extends _i30.PageRouteInfo<void> {
  const SignInRoute({List<_i30.PageRouteInfo>? children})
    : super(SignInRoute.name, initialChildren: children);

  static const String name = 'SignInRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i24.SignInScreen();
    },
  );
}

/// generated route for
/// [_i25.SplashScreen]
class SplashRoute extends _i30.PageRouteInfo<void> {
  const SplashRoute({List<_i30.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i25.SplashScreen();
    },
  );
}

/// generated route for
/// [_i26.TacticScreen]
class TacticRoute extends _i30.PageRouteInfo<TacticRouteArgs> {
  TacticRoute({
    _i32.Key? key,
    String? parentProgram,
    String? status,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         TacticRoute.name,
         args: TacticRouteArgs(
           key: key,
           parentProgram: parentProgram,
           status: status,
         ),
         rawPathParams: {'status': status},
         rawQueryParams: {'parentProgram': parentProgram},
         initialChildren: children,
       );

  static const String name = 'TacticRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<TacticRouteArgs>(
        orElse: () => TacticRouteArgs(
          parentProgram: queryParams.optString('parentProgram'),
          status: pathParams.optString('status'),
        ),
      );
      return _i26.TacticScreen(
        key: args.key,
        parentProgram: args.parentProgram,
        status: args.status,
      );
    },
  );
}

class TacticRouteArgs {
  const TacticRouteArgs({this.key, this.parentProgram, this.status});

  final _i32.Key? key;

  final String? parentProgram;

  final String? status;

  @override
  String toString() {
    return 'TacticRouteArgs{key: $key, parentProgram: $parentProgram, status: $status}';
  }
}

/// generated route for
/// [_i27.TeamScreen]
class TeamRoute extends _i30.PageRouteInfo<void> {
  const TeamRoute({List<_i30.PageRouteInfo>? children})
    : super(TeamRoute.name, initialChildren: children);

  static const String name = 'TeamRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i27.TeamScreen();
    },
  );
}

/// generated route for
/// [_i28.UnapprovedCampaignDetailScreen]
class UnapprovedCampaignDetailRoute
    extends _i30.PageRouteInfo<UnapprovedCampaignDetailRouteArgs> {
  UnapprovedCampaignDetailRoute({
    _i31.Key? key,
    bool? isEditable,
    String? campaignId,
    String? tacticSubType,
    String? parentProgram,
    String? status,
    String? draftId,
    List<_i30.PageRouteInfo>? children,
  }) : super(
         UnapprovedCampaignDetailRoute.name,
         args: UnapprovedCampaignDetailRouteArgs(
           key: key,
           isEditable: isEditable,
           campaignId: campaignId,
           tacticSubType: tacticSubType,
           parentProgram: parentProgram,
           status: status,
           draftId: draftId,
         ),
         rawQueryParams: {
           'isEditable': isEditable,
           'campaignId': campaignId,
           'tacticSubType': tacticSubType,
           'parentProgram': parentProgram,
           'status': status,
           'draftId': draftId,
         },
         initialChildren: children,
       );

  static const String name = 'UnapprovedCampaignDetailRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<UnapprovedCampaignDetailRouteArgs>(
        orElse: () => UnapprovedCampaignDetailRouteArgs(
          isEditable: queryParams.optBool('isEditable'),
          campaignId: queryParams.optString('campaignId'),
          tacticSubType: queryParams.optString('tacticSubType'),
          parentProgram: queryParams.optString('parentProgram'),
          status: queryParams.optString('status'),
          draftId: queryParams.optString('draftId'),
        ),
      );
      return _i28.UnapprovedCampaignDetailScreen(
        key: args.key,
        isEditable: args.isEditable,
        campaignId: args.campaignId,
        tacticSubType: args.tacticSubType,
        parentProgram: args.parentProgram,
        status: args.status,
        draftId: args.draftId,
      );
    },
  );
}

class UnapprovedCampaignDetailRouteArgs {
  const UnapprovedCampaignDetailRouteArgs({
    this.key,
    this.isEditable,
    this.campaignId,
    this.tacticSubType,
    this.parentProgram,
    this.status,
    this.draftId,
  });

  final _i31.Key? key;

  final bool? isEditable;

  final String? campaignId;

  final String? tacticSubType;

  final String? parentProgram;

  final String? status;

  final String? draftId;

  @override
  String toString() {
    return 'UnapprovedCampaignDetailRouteArgs{key: $key, isEditable: $isEditable, campaignId: $campaignId, tacticSubType: $tacticSubType, parentProgram: $parentProgram, status: $status, draftId: $draftId}';
  }
}

/// generated route for
/// [_i29.UserScreen]
class UserRoute extends _i30.PageRouteInfo<void> {
  const UserRoute({List<_i30.PageRouteInfo>? children})
    : super(UserRoute.name, initialChildren: children);

  static const String name = 'UserRoute';

  static _i30.PageInfo page = _i30.PageInfo(
    name,
    builder: (data) {
      return const _i29.UserScreen();
    },
  );
}
