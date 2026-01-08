// // data/login_repository_impl.dart
//
//
// import '../../domain/repositories/login_repository.dart';
// import '../datasources/login_remote_data_source.dart';
//
// class LoginRepositoryImpl implements LoginRepository {
//   final LoginRemoteDataSource remoteDataSource;
//
//   LoginRepositoryImpl(this.remoteDataSource);
//
//   @override
//   Future<Map<String, dynamic>> login(String emailId, String password) {
//     return remoteDataSource.login(emailId: emailId, password: password);
//   }
// }
