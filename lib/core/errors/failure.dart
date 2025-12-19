class Failure implements Exception {
  final String message;
  const Failure({this.message = "An unexpected error occurred"});
}

// class ServerFailure implements Failure {
//   final String message;
//   const ServerFailure({this.message = "Server Error Occured"});
// }

// class ValidationFailure implements Failure {
//   final String message;
//   const ValidationFailure({this.message = "Validation Error Occured"});
// }

// class AuthFailure implements Failure {
//   final String message;
//   const AuthFailure({this.message = "Unknown Error Occured"});
// }
