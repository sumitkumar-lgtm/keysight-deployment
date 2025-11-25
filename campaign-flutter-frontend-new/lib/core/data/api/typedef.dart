import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:campaign_flutter_frontend/core/data/api/api_exception.dart';

typedef ExceptionOrResponse
    = Future<Either<APIException, Response<Map<String, dynamic>>>>;
