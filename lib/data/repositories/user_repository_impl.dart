import 'package:hudhud/domain/entities/user_repository.dart';

import '../../domain/entities/user.dart';
import '../datasources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<UserEntity>> searchUser(String username) {
    return remoteDataSource.searchUser(username);
  }
}
