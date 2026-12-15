import 'package:pretty_dio_logger/pretty_dio_logger.dart';

PrettyDioLogger createLoggingInterceptor() => PrettyDioLogger(
  requestHeader: false,
  requestBody: false,
  responseHeader: false,
  responseBody: false,
  error: false,
  filter: (options, _) => options.extra['public'] != true,
);
