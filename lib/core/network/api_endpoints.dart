enum ApiEndpoints {
  register,
  mailVerifyOtp,
  verificationOcr
}

class ApiEndpoint {
  static String getApiEndpoint(ApiEndpoints endpoint) {
    final baseUrl = '/v1';
    switch (endpoint) {
      case ApiEndpoints.register:
        return '$baseUrl/auth/register';
      case ApiEndpoints.mailVerifyOtp:
        return '$baseUrl/auth/verify-otp';
      case ApiEndpoints.verificationOcr:
        return '$baseUrl/verification/ocr';
    }
  }

  static bool isNeedAuthToken(String path) {
    if (path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationOcr))) {
      return true;
    } else {
      return false;
    }
  }
}