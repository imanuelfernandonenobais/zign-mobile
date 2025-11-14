enum ApiEndpoints {
  register,
  mailVerifyOtp
}

class ApiEndpoint {
  static String getApiEndpoint(ApiEndpoints endpoint) {
    final baseUrl = '/v1';
    switch (endpoint) {
      case ApiEndpoints.register:
        return '$baseUrl/auth/register';
      case ApiEndpoints.mailVerifyOtp:
        return '$baseUrl/auth/verify-otp';
    }
  }

  static bool isDontNeedToken(String path) {
    if (path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.register))
    ) {
      return true;
    } else {
      return false;
    }
  }
}