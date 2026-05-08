
import 'package:hudhud/domain/entities/user.dart';

abstract class SearchRepository {
  Future<List<UserEntity>> searchUsers(String query);
}
