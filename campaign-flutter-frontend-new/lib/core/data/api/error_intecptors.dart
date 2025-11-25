import 'dart:async';
import 'package:dio/dio.dart';
import 'package:campaign_flutter_frontend/core/core.dart';

class ErrorInterceptor {
  bool _isRefreshing = false;
  final List<QueuedRequest> _queue = [];

  Future<void> errorInterceptor(
    final DioException dioException,
    final ErrorInterceptorHandler handler,
  ) async {
    final status = dioException.response?.statusCode;
    // Skip refresh requests to avoid recursion
    if (dioException.requestOptions.extra["skipAuth"] == true) {
      return handler.reject(dioException);
    }
    if (dioException.response != null) {
      if (status == 401) {
        final dio = getIt.get<DioClient>();

        // Create a completer for this request
        final completer = Completer<Response>();

        // Add this request to queue
        _queue.add(
          QueuedRequest(
            requestOptions: dioException.requestOptions,
            completer: completer,
          ),
        );

        // If refresh is already running → just wait
        if (_isRefreshing) {
          return handler.resolve(await completer.future);
        }

        // Start refresh
        _isRefreshing = true;
        RefreshTokenResponse? refresh;

        try {
          // REFRESH TOKEN
          final repo = getIt.get<AppRepository>();
          final client = getIt.get<DioClient>();
          await getIt.get<DioClient>().updateRefreshToken();
          refresh = await repo.refreshToken();

          await repo.saveAccessToken(refresh.tokens!.accessToken);
          await repo.saveRefreshToken(refresh.tokens!.refreshToken);
          await client.updateAuthToken();

          final newToken = refresh.tokens!.accessToken;

          // Retry queued requests
          for (final q in _queue) {
            try {
              q.requestOptions.headers["Authorization"] = "Bearer $newToken";
              final res = await dio.retry(q.requestOptions);
              q.completer.complete(res); // return to UI/Bloc
            } catch (e) {
              q.completer.completeError(e); // return error to UI/Bloc
            }
          }
        } on DioException catch (e) {
          // Refresh failed → logout and return error to all callers
          for (final q in _queue) {
            q.completer.completeError(e);
          }
          if (e.response!.statusCode! == 401) {
            if (!(getIt.get<AppRouter>().current.name == SignInRoute.name ||
                getIt.get<AppRouter>().current.name == LoginRoute.name)) {
              // If the user is not on the login page, show a logout message
              LogoutHelper.logoutOnTokenExpire(
                'Session Expired. Please login again!',
              );
            }
          }
          return handler.reject(dioException);
        } finally {
          _isRefreshing = false;
          _queue.clear();
        }
        // Return THIS request’s result to interceptor
        return handler.resolve(await completer.future);
      }
    }

    // default
    return handler.reject(dioException);
  }
}

class QueuedRequest {
  QueuedRequest({required this.requestOptions, required this.completer});

  final RequestOptions requestOptions;
  final Completer<Response> completer;
}

/// old interceptor in case any issue - remove if no issue
// class ErrorInterceptor {
//   bool _isRefreshing = false;

//   Future<void> errorInterceptor(
//     final DioException dioException,
//     final ErrorInterceptorHandler handler,
//   ) async {
//     // Checking network connection
//     if (dioException.type == DioExceptionType.connectionTimeout) {
//       return handler.reject(
//         DioException(
//           requestOptions: dioException.requestOptions,
//           message: 'Device is Offline!',
//           type: DioExceptionType.connectionTimeout,
//         ),
//       );
//     }

//     // Checking exceptions from API calls
//     if (dioException.response != null) {
//       // Handle 401 and refresh token
//       if ((dioException.response!.statusCode! == 401) && !_isRefreshing) {
//         _isRefreshing = true;
//         RefreshTokenResponse? res;
//         try {
//           await getIt.get<DioClient>().updateRefreshToken();
//           res = await getIt.get<AppRepository>().refreshToken();
//           await getIt
//               .get<AppRepository>()
//               .saveAccessToken(res.tokens!.accessToken);
//           await getIt
//               .get<AppRepository>()
//               .saveRefreshToken(res.tokens!.refreshToken);
//           await getIt.get<DioClient>().updateAuthToken();
//           dioException.requestOptions.headers['Authorization'] =
//               'Bearer ${res.tokens!.accessToken}';
//           final response =
//               await getIt.get<DioClient>().retry(dioException.requestOptions);
//           _isRefreshing = false;
//           return handler.resolve(response); // Resolve and exit
//         } on DioException catch (e) {
//           _isRefreshing = false;
//           if (e.response!.statusCode! == 401) {
//             if (getIt.get<AppRouter>().current.name != SignInRoute.name) {
//               // If the user is not on the login page, show a logout message
//               LogoutHelper.logoutOnTokenExpire(
//                 'Session Expired. Please login again!',
//               );
//             }
//           }
//           return handler.reject(e); // Reject and exit
//         }
//       }
//     }

//     // Default fallback
//     return handler.reject(dioException);
//   }
// }
