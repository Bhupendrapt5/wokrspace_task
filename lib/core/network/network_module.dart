import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/network/dio_client.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Dio get dio => Dio();

  @lazySingleton
  DioClient dioClient(Dio dio) => DioClient(dio: dio);
}
