--Store procedure 1

--Yeni Öðrenci Eklemek Ýçin Kullanýlýr. Aþaðýdaki Kiþisel Bilgiler Doldurularak Yeni Öðrenci Eklenmiþ Olur
EXEC sp_OgrenciEkle 
    @Ad = 'Ahmet',
    @Soyad = 'Can',
    @Numara = '25891738',
    @Sinif = 2,
    @BolumID = 1;


	select * from Ogrenciler

	--store procedure 2 
	--Mevcut Öðrencinin Bilgilerini Güncellemek Ýçin Kullanýlýr
	SELECT * FROM Ogrenciler
WHERE OgrenciID = 33;

EXEC sp_OgrenciGuncelle
    @OgrenciID = 33,
    @Ad = 'Ahmet',
    @Soyad = 'Can',
    @Numara = '25891738',
    @Sinif = 2,
    @BolumID = 1;

	--store proceure 3
	--Yeni Ders Eklemek için kullanýlýr. Önce database'e eklenir ardýndan web sitesinden admin ekler.Bu güvenlik içindir.
	EXEC sp_DersEkle
    @DersAdi = 'Biliþim Teknolojileri',
    @Kredi = 4,
    @OgretmenID = 13;

	SELECT * FROM Ogretmenler;
	SELECT * FROM Dersler;
	SELECT * FROM Ogrenciler

	--store procedure 4 
	--Not Ekleme
	SELECT * FROM Notlar;
	EXEC sp_NotEkle
    @OgrenciID = 18,
    @DersID = 6,
    @Vize = 70,
    @Final = 85;

	--store procedure 5
	--Öðrencinin Tüm Ders Notlarýný Görüntüler

	EXEC sp_OgrenciNotListele @OgrenciID = 18;


--trigger 1
-- Ogrenciler tablosundan bir kayýt silinince
-- OgrenciSilmeLog tablosuna otomatik kayýt atan Trigger

	SELECT * FROM OgrenciSilmeLog;
	SELECT * FROM Ogrenciler;
	DELETE FROM Ogrenciler WHERE OgrenciID = 21


--trigger 2 
-- Güncellenmeden önceki eski notlarý saklamak için log tablosu

	SELECT * FROM Notlar
WHERE OgrenciID = 16 AND DersID = 2;

SELECT * FROM NotGuncellemeLog;

UPDATE Notlar
SET Vize = 70, Final = 80
WHERE OgrenciID = 16 AND DersID = 2;

--trigger 3 
-- Yeni ders eklendiðinde otomatik olarak tarih atan 

SELECT DersID, DersAdi, EklenmeTarihi FROM Dersler;

INSERT INTO Dersler (DersAdi, Kredi, OgretmenID)
VALUES ('Programlama Dilleri', 4, 6);


--trigger 4
-- Kullanicilar tablosuna eklenen rolün sadece
-- Admin, Ogrenci veya Ogretmen olmasýný kontrol eden Trigger

select * from Kullanicilar

INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol)
VALUES ('nida1', '123', 'Ogrenci');


--geçersiz rol
INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol)
VALUES ('mehmet', '123', 'TestRol');
--boþ döner
SELECT * FROM Kullanicilar WHERE KullaniciAdi = 'mehmet';


--trigger 5
-- Notlar tablosunda bir kayýt güncellenmeden önce
-- Eski notlarý NotGuncellemeLog tablosuna kaydeden Trigger
SELECT * FROM NotGuncellemeLog;


UPDATE Notlar
SET Vize = 80, Final = 90
WHERE OgrenciID = 16 AND DersID = 2;


--view
-- Öðrencilerin ders notlarýný toplu halde gösteren View
SELECT * FROM vw_OgrenciNotlari;

INSERT INTO Notlar (OgrenciID, DersID, Vize, Final)
VALUES (18, 6, 70, 80);


--FUNCTION 1 
-- Vize ve Final notuna göre ortalama hesaplayan fonksiyon
SELECT dbo.fn_OrtalamaHesapla(70, 80) AS Ortalama;

--FUNCTION 2 
-- Sayýsal ortalamaya göre harf notu hesaplayan fonksiyon


SELECT dbo.fn_HarfNotuHesapla(76) AS HarfNotu;

--FUNCTION 3
-- Bir öðrencinin aldýðý toplam ders sayýsýný hesaplayan fonksiyon

SELECT dbo.fn_OgrencininDersSayisi(18) AS DersSayisi;

INSERT INTO Ogrenciler (Ad, Soyad, Numara, Sinif, BolumID)
VALUES ('Nida', 'Test', '20231234', 2, 1);



--Öðrenci þifre onaylama
--Önce Trigger 4 ile Öðrenci DataBase'e eklendi


--------------------------

INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol)
VALUES ('Hale', 'hale123', 'Ogrenci');

INSERT INTO Ogrenciler (Ad, Soyad, Numara, Sinif, BolumID)
VALUES ('Hale', 'Uzun', '21231236', 1, 1);


SELECT OgrenciID
FROM Ogrenciler
WHERE Numara = '21231236';


UPDATE Kullanicilar
SET OgrenciID = 34
WHERE KullaniciAdi = 'Hale';


--öðretmen ekleme web için çalýþýr hale getirme

SELECT * FROM Ogretmenler;


INSERT INTO Ogretmenler (Ad, Soyad, BolumID)
VALUES ('Kemal', 'Karatay', 1);


SELECT OgretmenID, Ad, Soyad
FROM Ogretmenler
WHERE Ad = 'Kemal';



--Öðrenci Silme
DELETE FROM Ogrenciler WHERE OgrenciID=@id

--Öðretmen Silme
DELETE FROM Ogretmenler WHERE OgretmenID=@id


