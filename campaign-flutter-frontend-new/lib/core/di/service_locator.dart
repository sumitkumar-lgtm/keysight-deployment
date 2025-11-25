import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/data/api/campaign_template/campaign_template_api.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/campaign_template_repository.dart';
import 'package:dio/dio.dart';
import 'package:campaign_flutter_frontend/core/data/api/auth/app_api.dart';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyLocator() async {
  FlavorConfig.initialize();
  final appRouter = AppRouter();
  getIt
    ..registerSingleton<AppRouter>(appRouter)
    ..registerSingleton<DioClient>(DioClient(Dio()))
    ..registerLazySingleton(AppApi.new)
    ..registerLazySingleton(() => AppRepository(getIt<AppApi>()))
    ..registerLazySingleton(CampaignApi.new)
    ..registerLazySingleton(() => CampaignRepository(getIt<CampaignApi>()))
    ..registerSingleton<UsersApi>(UsersApi())
    ..registerSingleton<UsersApiRepository>(
      UsersApiRepository(usersApi: getIt<UsersApi>()),
    )
    ..registerSingleton<ValueNotifier<int>>(ValueNotifier<int>(0))
    ..registerSingleton<AdminCampaignFieldsApi>(AdminCampaignFieldsApi())
    ..registerSingleton<CampaignTemplateApi>(CampaignTemplateApi())
    ..registerSingleton<AdminCampaignFieldsRepository>(
      AdminCampaignFieldsRepository(
        adminCampaignFieldsApi: getIt<AdminCampaignFieldsApi>(),
      ),
    )
    ..registerSingleton<CampaignTemplateRepository>(
      CampaignTemplateRepository(
        campaignTemplateApi: getIt<CampaignTemplateApi>(),
      ),
    );

  await getIt.get<DioClient>().updateAuthToken();
}
