# 🔐 Login Validation System - Update Documentation

## Problem Statement

**Error**: `422 Unprocessable Entity - The email field is required`

**Root Cause**: 
- Backend Laravel API requires `email` field to be always present
- Old implementation only sent NISN without email field
- When only NISN was sent, backend rejected the request

---

## Solution Implementation

### 1. Smart Input Detection

The system now automatically detects whether the user input is:

#### **Email Format** (standard email)
- Pattern: `[user]@[domain].[extension]`
- Regex: `^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$`
- Example: `siswa@school.com`
- Action: Sent directly as `email` field

#### **NISN Format** (Indonesian Student ID)
- Pattern: Exactly 10 digits (0-9)
- Regex: `^\d{10}$`
- Example: `1234567890`
- Action: Converted to `1234567890@school.local` + included as `nisn` field

---

## API Request Format

### Before (❌ Error 422)
```json
{
  "nisn": "1234567890",
  "password": "password123",
  "device_name": "flutter-client"
}
// ❌ Missing required 'email' field
```

### After (✅ Success)
```json
{
  "email": "1234567890@school.local",
  "nisn": "1234567890",
  "password": "password123",
  "device_name": "flutter-client"
}
// ✅ Email field present + NISN included for backend matching
```

**Or with actual email:**
```json
{
  "email": "siswa@school.com",
  "password": "password123",
  "device_name": "flutter-client"
}
// ✅ Direct email login works too
```

---

## Code Implementation

### Location: `lib/features/auth/auth_service.dart`

```dart
/// Cek apakah identifier adalah email format yang valid
bool _isValidEmail(String input) {
  final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  return emailRegex.hasMatch(input);
}

/// Cek apakah identifier adalah NISN (numeric, length 10)
bool _isValidNisn(String input) {
  final RegExp nisnRegex = RegExp(r'^\d{10}$');
  return nisnRegex.hasMatch(input);
}

Future<void> login({required String identifier, required String password}) async {
  // Deteksi apakah identifier adalah email atau NISN
  final bool isEmail = _isValidEmail(identifier);
  final bool isNisn = _isValidNisn(identifier);
  
  // Kirim email ke field email (backend membutuhkannya)
  // Jika input adalah NISN, gunakan placeholder email atau kirim nisn juga
  final Map<String, String> payload = {
    'email': isEmail ? identifier : '$identifier@school.local',
    if (isNisn) 'nisn': identifier,
    'password': password,
    'device_name': 'flutter-client',
  };
  
  // Send to API...
}
```

---

## Validation Rules

| Input Type | Format | Valid | Invalid | Backend Field |
|-----------|--------|-------|---------|----------------|
| **Email** | `user@domain.ext` | `siswa@school.com` | `siswa@com` | `email` |
| **NISN** | `0000000000` (10 digits) | `1234567890` | `123456789` (9 digits) | `email` + `nisn` |

---

## UI/UX Updates

### Login Page Label
- **Before**: "NISN"
- **After**: "NISN / Email" ← Indicates both are accepted

### Keyboard Type
- Kept as `TextInputType.emailAddress` to allow:
  - Email keyboard: `@` symbol visible
  - NISN support: Numeric input still works (validates on backend)

### Validation Messages
- Validates input length ✓
- Validates password requirements ✓
- Shows backend error messages clearly ✓

---

## Error Handling

### Validation Flow
```
User Input
    ↓
Is it Email? → YES → Send as email field ✓
    ↓ NO
Is it NISN (10 digits)? → YES → Send as 1234567890@school.local + nisn field ✓
    ↓ NO
Show error: "Format NISN/email tidak valid"
```

### Backend Response Handling

| Status | Message | Action |
|--------|---------|--------|
| **200** | Token received | Login success ✓ |
| **401** | Invalid credentials | Show: "NISN/email atau password salah" |
| **422** | Validation error | Show backend error message |
| **500** | Server error | Show: "Terjadi kesalahan sistem" |

---

## Testing Scenarios

### ✅ Valid Cases

1. **NISN Login**
   - Input: `1234567890`
   - Sent: `email: 1234567890@school.local`, `nisn: 1234567890`
   - Expected: Login success (if credentials match)

2. **Email Login**
   - Input: `siswa@school.com`
   - Sent: `email: siswa@school.com`
   - Expected: Login success (if credentials match)

### ❌ Invalid Cases

1. **NISN too short**
   - Input: `123456789` (9 digits)
   - Error: Validation fails at controller level

2. **NISN with letters**
   - Input: `12345678ab`
   - Error: Validation fails at controller level

3. **Invalid email**
   - Input: `siswa@.com`
   - Error: Validation fails at controller level

---

## Backend Integration Notes

### Required Laravel Validation Rules

```php
// Laravel validation should accept:
'email' => 'required|email|exists:users,email',
'nisn' => 'nullable|digits:10|exists:users,nisn',

// Or use custom logic:
// If email contains @school.local, extract NISN and validate
// Otherwise, validate as standard email
```

### Suggested Backend Update

```php
protected function authenticate(Request $request)
{
    $input = $request->only('email', 'nisn', 'password');
    
    // If email contains @school.local, extract NISN
    if (strpos($input['email'], '@school.local') !== false) {
        $nisn = str_replace('@school.local', '', $input['email']);
        $user = User::where('nisn', $nisn)->first();
    } else {
        $user = User::where('email', $input['email'])->first();
    }
    
    if ($user && Hash::check($input['password'], $user->password)) {
        return $this->respondWithToken($this->guard()->login($user));
    }
    
    return response()->json(['message' => 'Invalid credentials'], 401);
}
```

---

## Future Enhancements

1. **Multi-factor authentication support**
   - Add SMS verification for NISN login
   - Add email verification for email login

2. **Biometric login**
   - Store NISN/email with biometric data
   - Allow fingerprint/face recognition

3. **Social login**
   - Connect with school directory
   - Google/Microsoft SSO integration

4. **Session management**
   - Device tracking
   - Multi-device login limits
   - Session timeout policies

---

## References

- **File Modified**: `lib/features/auth/auth_service.dart`
- **Related Files**: 
  - `lib/features/auth/login_controller.dart`
  - `lib/features/auth/login_page.dart`
- **Error Code**: 422 Unprocessable Entity (RFC 4918)
- **Standards**: RFC 5322 (Email), Indonesian NISN Format

---

**Last Updated**: 2026-05-25
**Version**: 1.0
**Status**: Production Ready ✓

