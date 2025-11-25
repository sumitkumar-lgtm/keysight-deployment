import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../utils/app_strrings_const.dart';

const errorGeneral = 'Something went wrong. Please try again!';
const errorRequestTimeOut =
    'Unable to connect to server. Kindly check your internet connection!';

ErrorResponse handleError(final DioException error) {
  var errorDescription = '';
  int? customErrorCode;
  int? statusCode = error.response?.statusCode;

  switch (error.type) {
    case DioExceptionType.cancel:
      errorDescription = 'Request to API server was cancelled';
      break;

    case DioExceptionType.badResponse:
      if ((error.response?.data as Map<String, dynamic>?)?['customErrorCode'] ==
          4042) {
        if (!(getIt.get<AppRouter>().current.name == SignInRoute.name ||
            getIt.get<AppRouter>().current.name == LoginRoute.name)) {
          LogoutHelper.logoutUser();
        }
      }
      if (error.response != null && error.response?.data != null) {
        try {
          if (error.response?.statusCode == 502 ||
              error.response?.statusCode == 503) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              await getIt<AppRouter>().popAndPush(
                ServerDownRoute(
                  returnPath: getIt<AppRouter>().currentPath,
                ),
              );
            });
          }
          if (error.response?.statusCode == 409) {
            customErrorCode = (error.response?.data
                    as Map<String, dynamic>?)?['customErrorCode'] ??
                KApiResponseCodes.requestConflict;
            errorDescription =
                (error.response?.data as Map<String, dynamic>?)?['error'] ??
                    (error.response?.data as Map<String, dynamic>?)?['message'];
          } else if (error.response?.statusCode == 500) {
            errorDescription = errorGeneral;
          } else if (error.response?.data is Map<String, dynamic>) {
            final customError = ErrorResponse.fromJson(error.response?.data);
            errorDescription = customError.message ??
                (error.response?.data as Map<String, dynamic>?)?['error'];
            customErrorCode = customError.customErrorCode;
          } else {
            if (errorDescription.isEmpty) errorDescription = errorGeneral;
          }
        } on Exception {
          errorDescription = errorGeneral;
        }
      }
      if (errorDescription.isEmpty) errorDescription = errorGeneral;
      break;
    case DioExceptionType.connectionTimeout:
      errorDescription = 'CONNECT_TIMEOUT : ${error.message}';
      break;
    case DioExceptionType.receiveTimeout:
      errorDescription = 'RECEIVE_TIMEOUT : ${error.message}';
      break;
    case DioExceptionType.sendTimeout:
      errorDescription = 'SEND_TIMEOUT : ${error.message}';
      break;
    case DioExceptionType.unknown:
      if (error.message!.contains('SocketException')) {
        errorDescription = 'No Internet Connection!';
        break;
      }
      errorDescription = errorRequestTimeOut;
      break;
    case DioExceptionType.badCertificate:
      errorDescription = 'Bad Connection!';
      break;
    case DioExceptionType.connectionError:
      statusCode = 502;
      WidgetsBinding.instance.addPostFrameCallback((final _) async {
        await getIt<AppRouter>().popAndPush(
          ServerDownRoute(
            returnPath: getIt<AppRouter>().currentPath,
          ),
        );
      });
      errorDescription = AppStrrings.serverUnavailable;
      break;
  }
  if (statusCode == 502 || statusCode == 503) {
    errorDescription = AppStrrings.serverUnavailable;
  }
  final errorResponse = ErrorResponse(
    statusCode: statusCode,
    customErrorCode:
        customErrorCode ?? KApiResponseCodes.statusServiceUnavailable,
    message: errorDescription,
  );
  return errorResponse;
}
