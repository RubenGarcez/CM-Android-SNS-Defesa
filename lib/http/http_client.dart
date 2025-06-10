import 'package:http/http.dart';

class HttpClient {

  final client = Client();

  Future<Response> get({required String url}) {
    return client.get(Uri.parse(url));
  }
}