import 'package:cats_offline/core/constants/storage_keys.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'cats_api_client.g.dart';

@RestApi(baseUrl: EnvironmentKeys.baseUrl)
abstract class CatsApiClient {
  factory CatsApiClient(Dio dio, {String? baseUrl}) = _CatsApiClient;

  @GET('/cat')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getRandomCatImage();
}
