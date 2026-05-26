import 'dart:convert';
import 'package:http/http.dart' as http;
import 'exceptions.dart';

class CheckSlipClient {
  final String baseUrl;
  String? token;
  final http.Client _http;

  CheckSlipClient(
    String baseUrl, {
    String? apiToken,
    http.Client? httpClient,
  })  : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        token = apiToken,
        _http = httpClient ?? http.Client();

  Map<String, String> _headers() {
    final h = <String, String>{'Accept': 'application/json'};
    if (token != null) h['Authorization'] = 'Bearer $token';
    return h;
  }

  Map<String, dynamic> _parse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['success'] == false) {
      throw CheckSlipException(
        (body['message'] as String?) ?? 'API error',
        data: body['data'],
      );
    }
    if (response.statusCode >= 400) {
      throw CheckSlipException('HTTP ${response.statusCode}', data: body);
    }
    return body;
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/api$path');
    final response = await _http.post(
      uri,
      headers: {..._headers(), 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _parse(response);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await _http.get(Uri.parse('$baseUrl/api$path'), headers: _headers());
    return _parse(response);
  }

  Future<Map<String, dynamic>> _postMultipart(String path, Map<String, dynamic> params) async {
    final uri = Uri.parse('$baseUrl/api$path');
    final req = http.MultipartRequest('POST', uri)..headers.addAll(_headers());
    for (final entry in params.entries) {
      if (entry.key == 'paymentSlip') {
        if (entry.value is String) {
          req.files.add(await http.MultipartFile.fromPath('paymentSlip', entry.value as String));
        } else if (entry.value is List<int>) {
          req.files.add(http.MultipartFile.fromBytes(
            'paymentSlip', entry.value as List<int>, filename: 'slip.jpg',
          ));
        }
      } else {
        req.fields[entry.key] = entry.value.toString();
      }
    }
    final streamed = await _http.send(req);
    return _parse(await http.Response.fromStream(streamed));
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await _post('/login', {'email': email, 'password': password});
    token = result['access_token'] as String?;
    return result;
  }

  Future<Map<String, dynamic>> logout() => _post('/logout', {});

  Future<Map<String, dynamic>> verify(Map<String, dynamic> params) =>
      _postMultipart('/verify', params);

  Future<Map<String, dynamic>> quickVerify(Map<String, dynamic> params) =>
      params.containsKey('paymentSlip')
          ? _postMultipart('/quickVerify', params)
          : _post('/quickVerify', params);

  Future<Map<String, dynamic>> verifyByMiniQR(Map<String, dynamic> params) =>
      _post('/verifyByMiniQR', params);

  Future<Map<String, dynamic>> resumeHoldSlip(String merchantCode, String orderId) =>
      _post('/resumeHoldSlip', {'merchantCode': merchantCode, 'orderId': orderId});

  Future<Map<String, dynamic>> updateSlip(Map<String, dynamic> params) =>
      _post('/updateSlip', params);

  Future<Map<String, dynamic>> cancelSlip(String merchantCode, String orderId, String status) =>
      _post('/cancel', {'merchantCode': merchantCode, 'orderId': orderId, 'status': status});

  Future<Map<String, dynamic>> getCreditBalance() => _get('/creditBalance');

  Future<Map<String, dynamic>> getBanks() => _get('/banks');
}
