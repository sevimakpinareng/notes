import '../models/kullanici.dart';
import '../utils/sifre_yardimci.dart';
import 'db_helper.dart';

/// KullaniciDao — kullanicilar tablosuna erişen Data Access Object.
/// VERİTABANI KAYIT KONTROL konusu (Ders-9).
class KullaniciDao {
  // SELECT WHERE kullanici_adi = ?, ardından salt + hash ile doğrulama.
  // Şifre artık düz metin değil, SifreYardimci ile salt'lanmış SHA-256
  // hash'i olarak saklanıyor (bkz. utils/sifre_yardimci.dart).
  Future<Kullanici?> girisDogrula(String kullaniciAdi, String sifre) async {
    final db = await DbHelper.instance.veritabani;
    final satirlar = await db.query(
      'kullanicilar',
      where: 'kullanici_adi = ?',
      whereArgs: [kullaniciAdi],
    );
    if (satirlar.isEmpty) return null;

    final satir = satirlar.first;
    final saklananHash = satir['sifre'] as String;
    final salt = satir['sifre_salt'] as String;
    if (!SifreYardimci.dogrula(sifre, salt, saklananHash)) return null;

    return Kullanici.fromMap(satir);
  }

  // Kullanıcı adının daha önce alınıp alınmadığını kontrol et — SELECT.
  Future<bool> kullaniciAdiVarMi(String kullaniciAdi) async {
    final db = await DbHelper.instance.veritabani;
    final satirlar = await db.query(
      'kullanicilar',
      where: 'kullanici_adi = ?',
      whereArgs: [kullaniciAdi],
    );
    return satirlar.isNotEmpty;
  }

  // Yeni kullanıcı kaydı — INSERT INTO kullanicilar + INSERT INTO ayarlar.
  // Şifre diske yazılmadan önce rastgele bir salt ile hash'lenir.
  Future<Kullanici?> kayitOl(String kullaniciAdi, String sifre) async {
    final db = await DbHelper.instance.veritabani;
    final salt = SifreYardimci.rastgeleSaltUret();
    final hash = SifreYardimci.hashle(sifre, salt);
    final id = await db.insert('kullanicilar', {
      'kullanici_adi': kullaniciAdi,
      'sifre': hash,
      'sifre_salt': salt,
    });
    // Kayıt sonrası varsayılan ayar satırı oluştur.
    await db.insert('ayarlar', {'kullanici_id': id, 'favori_ustte': 1});
    return Kullanici(kullaniciId: id, kullaniciAdi: kullaniciAdi, sifre: hash);
  }
}
