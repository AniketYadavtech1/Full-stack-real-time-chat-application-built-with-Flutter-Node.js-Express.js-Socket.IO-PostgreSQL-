import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'dio_client.dart';

final getIt = GetIt.instance;

setUp() async {
  getIt.registerSingleton(Dio());
  getIt.registerSingleton(DioClient(getIt<Dio>()));
}
