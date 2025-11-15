enum ApiEndpoints {
  login,
  register,
  mailVerifyOtp,
  verificationOcr,
  verificationFace
}

class ApiEndpoint {
  static String getApiEndpoint(ApiEndpoints endpoint) {
    final baseUrl = '/v1';
    switch (endpoint) {
      case ApiEndpoints.login:
        return '$baseUrl/auth/login';
      case ApiEndpoints.register:
        return '$baseUrl/auth/register';
      case ApiEndpoints.mailVerifyOtp:
        return '$baseUrl/auth/verify-otp';
      case ApiEndpoints.verificationOcr:
        return '$baseUrl/verification/ocr';
      case ApiEndpoints.verificationFace:
        return '$baseUrl/verification/face-recognition';
    }
  }

  static bool isNeedAuthToken(String path) {
    if (path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationOcr)) || 
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationFace))) {
      return true;
    } else {
      return false;
    }
  }
}