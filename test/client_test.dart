import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:checkslip/checkslip.dart';

MockClient fakeMock(Map<String, dynamic> body, {int status = 200}) {
  return MockClient((_) async => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
      ));
}

void main() {
  test('login stores returned token', () async {
    final client = CheckSlipClient('http://fake.test',
        httpClient: fakeMock({
          'success': true, 'access_token': 'tok123', 'user': {}, 'expire_at': '2026-08-24',
        }));
    final result = await client.login('test@example.com', 'password');
    expect(result['access_token'], equals('tok123'));
    expect(client.token, equals('tok123'));
  });

  test('login throws CheckSlipException on failure', () {
    final client = CheckSlipClient('http://fake.test',
        httpClient: fakeMock({'success': false, 'message': 'Invalid Credentials'}));
    expect(
      () => client.login('bad@example.com', 'wrong'),
      throwsA(isA<CheckSlipException>()
          .having((e) => e.message, 'message', 'Invalid Credentials')),
    );
  });

  test('logout returns message', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({'success': true, 'message': 'Successfully logged out'}));
    final result = await client.logout();
    expect(result['message'], equals('Successfully logged out'));
  });

  test('getCreditBalance returns balance', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({
          'success': true, 'data': {'balance': 99.5}, 'message': 'Get credit successfully',
        }));
    final result = await client.getCreditBalance();
    expect((result['data'] as Map)['balance'], equals(99.5));
  });

  test('getBanks returns list', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({
          'success': true, 'data': [{'id': 1, 'short_name': 'SCB'}], 'message': 'Get credit successfully',
        }));
    final result = await client.getBanks();
    expect((result['data'] as List)[0]['short_name'], equals('SCB'));
  });

  test('cancelSlip returns cancel status', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({
          'success': true, 'data': {'orderId': 'ORD-001', 'status': 'cancel'}, 'message': 'Slip is already canceled',
        }));
    final result = await client.cancelSlip('MCH001', 'ORD-001', 'cancel');
    expect((result['data'] as Map)['status'], equals('cancel'));
  });

  test('verifyByMiniQR returns pending', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({
          'success': true,
          'data': {'orderId': 'ORD-001', 'status': 'pending', 'message': 'รอตรวจสอบ'},
          'message': 'Create Verification without image success',
        }));
    final result = await client.verifyByMiniQR({'merchantCode': 'MCH001', 'orderId': 'ORD-001', 'amount': 100});
    expect((result['data'] as Map)['status'], equals('pending'));
  });

  test('resumeHoldSlip returns count', () async {
    final client = CheckSlipClient('http://fake.test',
        apiToken: 'tok123',
        httpClient: fakeMock({'success': true, 'data': 1, 'message': 'Resume Verification success'}));
    final result = await client.resumeHoldSlip('MCH001', 'ORD-001');
    expect(result['data'], equals(1));
  });
}
