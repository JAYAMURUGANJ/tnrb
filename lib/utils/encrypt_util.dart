import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';

const String encryptionKey = 'MyVerySecretKey123'; // Same as PHP
const String encryptionMethod = 'AES-256-CBC';

String? decryptData(String data) {
  try {
    // PHP: $key = hash('sha256', ENCRYPTION_KEY, true);
    final key = sha256.convert(utf8.encode(encryptionKey)).bytes;

    // PHP: urldecode($data)
    final urlDecoded = Uri.decodeComponent(data);

    // PHP: base64_decode($data)
    final decoded = base64.decode(urlDecoded);

    if (decoded.length < 17) {
      debugPrint('❌ Data too short to contain IV.');
      return null;
    }

    // PHP: $iv = substr($decoded, 0, 16);
    final iv = decoded.sublist(0, 16);

    // PHP: $encrypted = substr($decoded, 16);
    final encrypted = decoded.sublist(16);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(
        encrypt.Key(Uint8List.fromList(key)),
        mode: encrypt.AESMode.cbc,
      ),
    );
    final decrypted = encrypter.decrypt(
      encrypt.Encrypted(Uint8List.fromList(encrypted)),
      iv: encrypt.IV(Uint8List.fromList(iv)),
    );

    return decrypted;
  } catch (e) {
    debugPrint('❌ Decryption failed: $e');
    return null;
  }
}
