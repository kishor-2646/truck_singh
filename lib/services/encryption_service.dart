import 'package:encrypt/encrypt.dart' as encrypt;
import 'dart:convert'; // For base64 encoding/decoding

class EncryptionService {
  static encrypt.Key _generateKey(String roomId) {
    // AES-256 requires a 32-byte key.
    final keyString = roomId.padRight(32, '0').substring(0, 32);
    return encrypt.Key.fromUtf8(keyString);
  }

  // Encrypts a plain text message with a random IV
  static String encryptMessage(String plainText, String roomId) {
    final key = _generateKey(roomId);
    // AES requires a 16-byte IV. A new random IV is generated for each message.
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encrypt(plainText, iv: iv);

    // Prepend the IV to the ciphertext for storage.
    // IV (16 bytes) + Ciphertext
    final combined = iv.bytes + encrypted.bytes;
    return base64.encode(combined); // Return as a single Base64 string
  }

  // Decrypts a Base64 string containing both the IV and ciphertext
  static String decryptMessage(String combinedBase64, String roomId) {
    try {
      final key = _generateKey(roomId);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final combinedBytes = base64.decode(combinedBase64);

      // Extract the IV (first 16 bytes)
      final iv = encrypt.IV(combinedBytes.sublist(0, 16));

      // Extract the ciphertext (the rest of the bytes)
      final encrypted = encrypt.Encrypted(combinedBytes.sublist(16));

      final decrypted = encrypter.decrypt(encrypted, iv: iv);
      return decrypted;
    } catch (e) {
      // If decryption fails, it might be a corrupted or unencrypted message.
      // Returning the original text can help debug, but you might want to
      // return a standard error message in production.
      return 'Decryption Failed';
    }
  }
}
