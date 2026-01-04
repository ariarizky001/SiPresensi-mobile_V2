# Dokumentasi Implementasi Login Satu Perangkat - Flutter

## Overview
Implementasi login satu perangkat di Flutter yang memastikan satu akun hanya dapat digunakan di satu perangkat mobile. Sistem ini menggunakan device ID sebagai identifier unik perangkat.

## Fitur yang Diimplementasikan

### 1. Device ID Detection
- Menggunakan `device_info_plus` package untuk mendapatkan Android ID
- Fallback ke timestamp jika device info gagal
- Device ID dikirim ke backend saat login

### 2. Login dengan Device Validation
- Request login mengirim `email`, `password`, dan `device_imei`
- Field `email` dapat berupa email atau NIK 16 digit
- Backend memvalidasi apakah device sudah terikat dengan akun lain
- Response success/error sesuai dengan status device binding

### 3. Device Conflict Handling
- Dialog khusus untuk konflik device
- Opsi untuk meminta admin reset device binding
- Informasi yang jelas tentang status device

## File yang Dimodifikasi

### 1. `pubspec.yaml`
```yaml
dependencies:
  device_info_plus: ^9.1.0
```

### 2. `lib/app/data/models/login_response_model.dart`
- Menambahkan field `success` untuk response status
- Menambahkan field `isLocked` dan `lastLogin` pada UserData
- Menambahkan null safety untuk semua field yang required
- Sesuai dengan format response backend

### 3. `lib/app/data/services/api_service.dart`
- Menambahkan method `getDeviceIMEI()` untuk mendapatkan device ID
- Memodifikasi method `login()` untuk mengirim device_imei
- Menggunakan field `email` di request body (backend expects email field)
- Field email dapat berupa email atau NIK 16 digit
- Menangani response status 403 untuk device conflict

### 4. `lib/app/modules/login/controllers/login_controller.dart`
- Menambahkan dialog untuk device conflict
- Menambahkan dialog untuk request reset device
- Memodifikasi logic login untuk menangani response success

### 5. `lib/app/data/services/device_service.dart` (Baru)
- Service untuk mengelola device operations
- Method `resetDeviceBinding()` untuk admin
- Method `logout()` untuk revoke token

### 6. `lib/app/core/bindings/initial_binding.dart`
- Menambahkan DeviceService ke dependency injection

## Alur Login

### 1. Login Pertama Kali
```dart
// User memasukkan email/NIK dan password
// Aplikasi mendapatkan device ID
String deviceIMEI = await getDeviceIMEI();

// Request ke backend
POST /api/login
{
  "email": "3313092203040003",
  "password": "password123",
  "device_imei": "123456789012345"
}

// Backend response (success)
{
  "success": true,
  "message": "Login berhasil",
  "access_token": "1|abc123...",
  "token_type": "Bearer",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "user@example.com",
    "is_locked": true,
    "last_login": "2024-01-15T10:30:00.000000Z"
  }
}
```

### 2. Login dengan Device Berbeda
```dart
// User mencoba login dari device lain
// Backend response (error)
{
  "success": false,
  "message": "Akun ini sudah digunakan di perangkat lain."
}

// Aplikasi menampilkan dialog device conflict
_showDeviceConflictDialog(response.message);
```

### 3. Device Conflict Dialog
- Menampilkan pesan error
- Opsi untuk meminta admin reset device
- Informasi tentang proses reset

## Testing

### 1. Test Login Pertama
1. Install aplikasi di device pertama
2. Login dengan akun baru
3. Verifikasi login berhasil
4. Cek di backend bahwa `imei_device` terisi

### 2. Test Device Conflict
1. Install aplikasi di device kedua
2. Login dengan akun yang sama
3. Verifikasi dialog device conflict muncul
4. Cek response error dari backend

### 3. Test Reset Device
1. Admin menggunakan endpoint `/api/reset-device`
2. User login kembali dari device baru
3. Verifikasi login berhasil

## Debugging

### 1. Device ID Logs
```dart
print('Generated Device ID: $deviceId');
print('Device IMEI: $deviceIMEI');
```

### 2. Login Request Logs
```dart
print('Attempting login for email/NIK: $emailOrNik');
print('Request body: $requestBody');
print('Login response status: ${response.statusCode}');
print('Login response body: ${response.body}');
```

### 3. Detailed Response Logs
```dart
print('=== LOGIN RESPONSE DETAILS ===');
print('Status Code: ${response.statusCode}');
print('Success: ${loginResponse.success}');
print('Message: ${loginResponse.message}');
print('Access Token: ${loginResponse.accessToken}');
print('Token Type: ${loginResponse.tokenType}');
print('--- USER DATA ---');
print('User ID: ${loginResponse.user!.id}');
print('Name: ${loginResponse.user!.name}');
print('Email: ${loginResponse.user!.email}');
print('Username: ${loginResponse.user!.username}');
print('Role: ${loginResponse.user!.role}');
print('Is Locked: ${loginResponse.user!.isLocked}');
print('Last Login: ${loginResponse.user!.lastLogin}');
print('=== END LOGIN RESPONSE ===');
```

### 4. Token Storage Logs
```dart
print('=== SAVING TOKEN TO STORAGE ===');
print('Token Key: auth_token');
print('Token Value: $token');
print('Token Length: ${token.length}');
print('Token saved successfully');
print('=== END SAVING TOKEN ===');
```

### 5. AuthService Logs
```dart
print('=== SETTING TOKEN IN AUTH SERVICE ===');
print('New Token: $newToken');
print('Token Length: ${newToken.length}');
print('Token set in AuthService successfully');
print('Current token value: ${_token.value}');
print('=== END SETTING TOKEN ===');
```

### 6. Login Controller Logs
```dart
print('=== LOGIN SUCCESS - PROCESSING RESPONSE ===');
print('Response Success: ${response.success}');
print('Access Token: ${response.accessToken}');
print('User: ${response.user?.name}');
print('--- Saving Token to Storage ---');
print('--- Saving User Data to Storage ---');
print('--- Setting Token in AuthService ---');
print('--- Clearing Inputs ---');
print('--- Disposing Controllers ---');
print('--- Navigating to Main Screen ---');
print('--- Showing Success Snackbar ---');
print('=== LOGIN SUCCESS COMPLETED ===');
```

## Error Handling

### 1. Device Info Error
```dart
catch (e) {
  print('Error getting device ID: $e');
  // Generate fallback device ID
  String fallbackId = 'FALLBACK_${DateTime.now().millisecondsSinceEpoch}';
  return fallbackId;
}
```

### 2. Validation Error (422)
```dart
else if (response.statusCode == 422) {
  // Handle validation errors
  final data = jsonDecode(response.body);
  String errorMessage = 'Validation error occurred';
  
  if (data['message'] != null) {
    errorMessage = data['message'];
  } else if (data['errors'] != null) {
    // Extract first error message
    Map<String, dynamic> errors = data['errors'];
    if (errors.isNotEmpty) {
      String firstField = errors.keys.first;
      List<dynamic> fieldErrors = errors[firstField];
      if (fieldErrors.isNotEmpty) {
        errorMessage = fieldErrors.first.toString();
      }
    }
  }
  
  return LoginResponseModel(
    success: false,
    message: errorMessage,
    accessToken: '',
    tokenType: 'Bearer',
  );
}
```

### 3. Network Error
```dart
catch (e) {
  print('Login error: $e');
  return LoginResponseModel(
    success: false,
    message: 'Error occurred: ${e.toString()}',
    accessToken: '',
    tokenType: 'Bearer',
  );
}
```

### 4. Device Conflict Error
```dart
if (response.message.contains('perangkat lain')) {
  _showDeviceConflictDialog(response.message);
}
```

## Security Considerations

### 1. Device ID Storage
- Device ID disimpan sebagai plain text di backend
- Pertimbangkan enkripsi untuk keamanan lebih tinggi

### 2. Token Management
- Token Sanctum memiliki masa berlaku
- Token di-revoke saat logout atau reset device

### 3. Admin Access
- Endpoint reset-device hanya untuk admin
- Validasi role admin di backend

## Troubleshooting

### 1. Error 422 - Validation Error
- **Penyebab**: Request body tidak sesuai dengan validasi backend
- **Solusi**: 
  - Pastikan `email` field dikirim (backend expects email field)
  - Field email dapat berupa email atau NIK 16 digit
  - Pastikan `password` tidak kosong
  - Pastikan `device_imei` minimal 10 karakter
  - Cek log untuk melihat request body yang dikirim

### 2. Device ID Tidak Valid
- **Penyebab**: Device info gagal diambil atau kosong
- **Solusi**: 
  - Fallback device ID sudah diimplementasikan
  - Cek log untuk melihat device ID yang dihasilkan
  - Pastikan aplikasi memiliki permission untuk mengakses device info

### 3. Login Gagal
- **Penyebab**: Backend endpoint tidak tersedia
- **Solusi**: Pastikan backend sudah running dan endpoint `/api/login` aktif

### 4. Device Conflict Dialog Tidak Muncul
- **Penyebab**: Response message tidak mengandung keyword "perangkat lain"
- **Solusi**: Sesuaikan keyword detection dengan response backend

### 5. "No Device IMEI" Error
- **Penyebab**: Backend tidak menerima device_imei atau kosong
- **Solusi**:
  - Cek log untuk memastikan device_imei dikirim
  - Pastikan format request body benar
  - Verifikasi backend menerima field device_imei

### 6. "type 'Null' is not a subtype of type 'String'" Error
- **Penyebab**: Backend mengirim field null tetapi model mengharapkan String
- **Solusi**:
  - Menambahkan null safety pada semua field required
  - Menggunakan operator `??` untuk memberikan default value
  - Cek log untuk melihat field mana yang null

## Dependencies

### Flutter Packages:
```yaml
dependencies:
  device_info_plus: ^9.1.0
  http: ^1.1.0
  get: ^4.6.5
```

### Backend Requirements:
- Laravel Sanctum
- Kolom `imei_device`, `is_locked`, `last_login` di tabel users
- Endpoint `/api/login` dengan validasi device

## Changelog

### Version 1.0.0
- Implementasi login satu perangkat
- Device ID detection
- Device conflict handling
- Dialog untuk request reset device
- Integration dengan backend API

## Next Steps

### 1. Admin Panel
- Implementasi UI untuk admin reset device
- List user dengan device binding
- Bulk reset functionality

### 2. Notification System
- Notifikasi ke admin saat ada request reset
- Email notification untuk user

### 3. Analytics
- Tracking device usage
- Login attempt monitoring
- Security audit logs
