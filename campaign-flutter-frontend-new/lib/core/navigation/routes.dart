import 'package:auto_route/auto_route.dart';
import '../guard/guard.dart';
import 'routes.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  AppRouter() : super();

  final _authGuard = AuthGuard();
  final _loginGuard = LoginGuard();

  @override
  List<AutoRoute> get routes => [
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: SplashRoute.page,
          guards: [_authGuard],
          initial: true,
          path: '/',
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: SignInRoute.page,
          guards: [_loginGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: MicrosoftSignInRoute.page,
          path: "/microsoft-sign-in",
          guards: [_loginGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: LoginRoute.page,
          guards: [_loginGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: ServerDownRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: MicrosoftSsoRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: AcceptInviteRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CreatePasswordRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: ForgetPasswordRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: ResetPasswordRoute.page,
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: DashboardRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CreateCampaignRoute.page,
          path: "/create-campaign-route",
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: ReviewCampaignDraftRoute.page,
          path: "/review-campaign-draft-route/:draftId",
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: ProfileRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: UserRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: AddUserRoute.page,
          path: "/add-user-route/:mode",
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CampaignFieldsRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CampaignTemplateRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: TeamRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: NotificationsRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: AdditionalFormReviewRoute.page,
          path: '/additional-details-review-route/:draftId',
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: TacticRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CampaignNameRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          path: '/duplicate-campaigns-route/',
          page: DuplicateCampaignsRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CampaignDetailRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: AdditionalDetailsRoute.page,
          path: '/additional-details-route/:draftId',
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: UnapprovedCampaignDetailRoute.page,
          guards: [_authGuard],
        ),
        CustomRoute(
          transitionsBuilder: TransitionsBuilders.noTransition,
          durationInMilliseconds: 0,
          page: CampaignEditFieldsRoute.page,
          guards: [_authGuard],
        ),
        RedirectRoute(path: '*', redirectTo: '/'),
      ];
}
