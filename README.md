# CheckSlip Dart SDK

Official Dart/Flutter SDK for the [CheckSlip](https://github.com/hyphen-plus/checkslip-dart-sdk) payment slip verification API. Works with both Flutter and plain Dart (no Flutter dependency).

## Requirements

- Dart SDK `>=2.17.0 <4.0.0`

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  checkslip:
    git:
      url: https://github.com/hyphen-plus/checkslip-dart-sdk.git
```

Then run:

```bash
dart pub get
# or for Flutter:
flutter pub get
```

## Authentication

There are two ways to authenticate:

**Option 1 — Login with email/password:**

```dart
import 'package:checkslip/checkslip.dart';

final client = CheckSlipClient('https://your-api-url.com');
await client.login('your@email.com', 'yourpassword');
// Token is stored automatically — all subsequent calls use it
```

**Option 2 — Pass an API token directly (skip `login()`):**

```dart
final client = CheckSlipClient('https://your-api-url.com', apiToken: 'your-api-token');
```

## Quick Start

```dart
import 'package:checkslip/checkslip.dart';

void main() async {
  final client = CheckSlipClient('https://your-api-url.com');
  await client.login('your@email.com', 'yourpassword');

  // Verify a payment slip
  final result = await client.verify({
    'merchantCode': 'MCH001',
    'orderId': 'ORD-001',
    'paymentSlip': '/path/to/slip.jpg',
    'amount': 100,
    'orderDate': '2026-01-01 10:00:00',
  });

  print(result['data']['status']); // e.g. "success" or "pending"
}
```

**Flutter — camera/gallery capture** (pass `Uint8List` bytes instead of a file path):

```dart
import 'dart:typed_data';
import 'package:checkslip/checkslip.dart';

// imageBytes is a Uint8List from image_picker, camera, etc.
final result = await client.verify({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-001',
  'paymentSlip': imageBytes,   // Uint8List — no temp file needed
  'amount': 100,
  'orderDate': '2026-01-01 10:00:00',
});
```

## Methods

### `login(String email, String password)`

Authenticates and stores the Bearer token internally.

```dart
final result = await client.login('your@email.com', 'yourpassword');
// result['access_token'] — token (also stored for you)
// result['token_type']   — "Bearer"
```

---

### `logout()`

Revokes the current token.

```dart
final result = await client.logout();
// result['message'] — "Successfully logged out"
```

---

### `verify(Map<String, dynamic> params)`

Verifies a payment slip image. Sends `multipart/form-data`.

| Parameter | Type | Required | Description |
|---|---|---|---|
| `merchantCode` | String | Yes | Your merchant code |
| `orderId` | String | Yes | Unique order identifier |
| `paymentSlip` | String or Uint8List | Yes | File path string **or** raw bytes (Flutter) |
| `amount` | num | Yes | Expected payment amount |
| `orderDate` | String | Yes | Order date `YYYY-MM-DD HH:MM:SS` |

```dart
final result = await client.verify({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-001',
  'paymentSlip': '/var/uploads/slip.jpg', // or Uint8List
  'amount': 250,
  'orderDate': '2026-01-01 10:00:00',
});
print(result['data']['status']); // "success" | "pending" | "failed"
```

---

### `quickVerify(Map<String, dynamic> params)`

Faster verification. If `paymentSlip` is present the request is multipart; otherwise JSON.

| Parameter | Type | Required | Description |
|---|---|---|---|
| `merchantCode` | String | Yes | Your merchant code |
| `orderId` | String | Yes | Unique order identifier |
| `paymentSlip` | String or Uint8List | No | File path or bytes (required if `miniQR` not provided) |
| `miniQR` | String | No | Mini QR code string (required if `paymentSlip` not provided) |
| `amount` | num | Yes | Expected payment amount |
| `orderDate` | String | Yes | Order date `YYYY-MM-DD HH:MM:SS` |

```dart
// With image
final result = await client.quickVerify({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-002',
  'paymentSlip': '/var/uploads/slip.jpg',
  'amount': 100,
  'orderDate': '2026-01-01 10:00:00',
});

// With miniQR only
final result = await client.quickVerify({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-002',
  'miniQR': '004500...',
  'amount': 100,
  'orderDate': '2026-01-01 10:00:00',
});
```

---

### `verifyByMiniQR(Map<String, dynamic> params)`

Verifies using only the mini QR code — no image upload.

| Parameter | Type | Required | Description |
|---|---|---|---|
| `merchantCode` | String | Yes | Your merchant code |
| `orderId` | String | Yes | Unique order identifier |
| `miniQR` | String | Yes | Mini QR code string from the slip |
| `amount` | num | Yes | Expected payment amount |
| `orderDate` | String | Yes | Order date `YYYY-MM-DD HH:MM:SS` |

```dart
final result = await client.verifyByMiniQR({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-003',
  'miniQR': '004500...',
  'amount': 99,
  'orderDate': '2026-01-01 10:00:00',
});
```

---

### `resumeHoldSlip(String merchantCode, String orderId)`

Resumes a slip that was placed on hold. Pass a comma-separated string for multiple orders.

```dart
// Single order
final result = await client.resumeHoldSlip('MCH001', 'ORD-004');

// Multiple orders
final result = await client.resumeHoldSlip('MCH001', 'ORD-004,ORD-005,ORD-006');
```

---

### `updateSlip(Map<String, dynamic> params)`

Updates metadata on an existing slip.

| Parameter | Type | Required | Description |
|---|---|---|---|
| `merchantCode` | String | Yes | Your merchant code |
| `orderId` | String | Yes | The order to update |
| `status` | String | Yes | New status value |

```dart
final result = await client.updateSlip({
  'merchantCode': 'MCH001',
  'orderId': 'ORD-001',
  'status': 'approved',
});
```

---

### `cancelSlip(String merchantCode, String orderId, String status)`

Cancels a slip.

```dart
final result = await client.cancelSlip('MCH001', 'ORD-001', 'cancelled');
```

---

### `getCreditBalance()`

Returns the remaining API credit balance for your account.

```dart
final result = await client.getCreditBalance();
print(result['data']['balance']); // e.g. 500
```

---

### `getBanks()`

Returns the list of supported banks.

```dart
final result = await client.getBanks();
final banks = result['data'] as List;
for (final bank in banks) {
  print(bank['name']);
}
```

---

## Error Handling

All errors throw `CheckSlipException`.

| Scenario | Exception thrown |
|---|---|
| `success: false` in API response | `CheckSlipException` with API message |
| HTTP 4xx / 5xx | `CheckSlipException` with status and body |
| Network / timeout | `CheckSlipException` wrapping http error |

```dart
import 'package:checkslip/checkslip.dart';

try {
  final result = await client.verify({
    'merchantCode': 'MCH001',
    'orderId': 'ORD-001',
    'paymentSlip': '/path/to/slip.jpg',
    'amount': 100,
    'orderDate': '2026-01-01 10:00:00',
  });
  print(result['data']['status']);
} on CheckSlipException catch (e) {
  print(e.message); // "Merchant not found"
  print(e.data);    // additional API error data (may be null)
}
```

## License

MIT
