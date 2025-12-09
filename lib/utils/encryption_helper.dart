import 'dart:convert';
import 'package:crypto/crypto.dart';

class EncryptionHelper {
 
  static String encryptPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  static bool verifyPassword(String inputPassword, String hashedPassword) {
    final inputHash = encryptPassword(inputPassword);
    return inputHash == hashedPassword;
  }
}
