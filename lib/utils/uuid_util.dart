import 'package:uuid/uuid.dart';

class UuidUtil {
  static const _uuid = Uuid();

  static String getNewUuid() => _uuid.v4();
}