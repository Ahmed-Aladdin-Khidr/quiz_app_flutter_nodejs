class UserModel {
  final String userId;
  final String userName;
  final String? userPassword; // Usually not included in responses

  UserModel({
    required this.userId,
    required this.userName,
    this.userPassword,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] as String,
      userName: json['user_name'] as String? ?? '',
      userPassword: json['user_password'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      if (userPassword != null) 'user_password': userPassword,
    };
  }
}

// Login request model
class LoginRequest {
  final String userName;
  final String userPassword;

  LoginRequest({
    required this.userName,
    required this.userPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_name': userName,
      'user_password': userPassword,
    };
  }
}

// Login response model
class LoginResponse {
  final String userId;

  LoginResponse({required this.userId});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      userId: json['user_id'] as String,
    );
  }
}

// Signup request model
class SignupRequest {
  final String userName;
  final String userPassword;

  SignupRequest({
    required this.userName,
    required this.userPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_name': userName,
      'user_password': userPassword,
    };
  }
}

// Signup response model
class SignupResponse {
  final bool success;
  final String message;

  SignupResponse({
    required this.success,
    required this.message,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }
}
