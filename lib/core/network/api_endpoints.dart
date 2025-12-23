enum ApiEndpoints {
  login,
  register,
  mailVerifyOtp,
  verificationOcr,
  verificationFace,
  documentUpload,
  documentList,
  signatureList,
  signatureUpload,
  signDocument,
  userProfile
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
      case ApiEndpoints.documentList:
        return '$baseUrl/document/list';
      case ApiEndpoints.documentUpload:
        return '$baseUrl/document/upload';
      case ApiEndpoints.signatureList:
        return '$baseUrl/sign/specimen';
      case ApiEndpoints.signatureUpload:
        return '$baseUrl/sign/upload';
      case ApiEndpoints.signDocument:
        return '$baseUrl/document/sign';
      case ApiEndpoints.userProfile:
        return '$baseUrl/user/profile';
    }
  }

  static bool isNeedAuthToken(String path) {
    if (path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationOcr)) || 
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationFace)) ||
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.documentList)) ||
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.documentUpload)) || 
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.signatureList)) || 
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.signatureUpload)) ||
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.signDocument)) ||
        path.contains(ApiEndpoint.getApiEndpoint(ApiEndpoints.userProfile))) {
      return true;
    } else {
      return false;
    }
  }
}