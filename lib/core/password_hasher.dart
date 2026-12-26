import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

String createSalt() {
  final random = Random.secure();
  return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
}

String hashPassword(String password, String salt) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var bytes = hmac.convert(utf8.encode(salt)).bytes;
  for (var i = 0; i < 10000; i++) {
    bytes = hmac.convert(bytes).bytes;
  }
  return base64Url.encode(bytes);
}
