import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Şifreleri salt + SHA-256 ile güvenli biçimde saklamak için yardımcı sınıf.
///
/// Önceki sürümde şifreler düz metin olarak saklanıyordu (bkz. README'deki
/// güvenlik notu). Bu sınıf her kullanıcı için rastgele bir salt üretir ve
/// şifreyi bu salt ile birlikte hash'leyerek veritabanına yalnızca hash'in
/// kaydedilmesini sağlar — düz metin şifre hiçbir zaman diske yazılmaz.
class SifreYardimci {
  static const int _saltUzunlukByte = 16;

  /// Kriptografik olarak güvenli, rastgele bir salt üretir (hex string).
  static String rastgeleSaltUret() {
    final rastgele = Random.secure();
    final bytes = List<int>.generate(
      _saltUzunlukByte,
      (_) => rastgele.nextInt(256),
    );
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Şifreyi verilen salt ile SHA-256 kullanarak hash'ler.
  static String hashle(String sifre, String salt) {
    final digest = sha256.convert(utf8.encode('$salt$sifre'));
    return digest.toString();
  }

  /// Girilen şifrenin, saklanan salt + hash ile eşleşip eşleşmediğini
  /// doğrular.
  static bool dogrula(String sifre, String salt, String saklananHash) {
    return hashle(sifre, salt) == saklananHash;
  }
}
