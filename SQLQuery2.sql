use OBS_DB
SELECT * FROM Bolumler
INSERT INTO Bolumler (BolumAdi)
VALUES 
('Bilgisayar Mühendisliði'),
('Elektrik Elektronik'),
('Makine Mühendisliði');

SELECT KullaniciAdi, Rol, OgrenciID, OgretmenID
FROM Kullanicilar;


INSERT INTO Ogrenciler (Ad, Soyad, Numara, BolumID, Sinif)
VALUES ('Ayþe', 'Yýlmaz', '2023001', 1, 1);


select * from Ogrenciler
INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol, OgrenciID)
VALUES ('ayse2023', '123', 'Ogrenci', 16);

select * from Ogrenciler
INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol, OgrenciID)
VALUES ('elanur', '123', 'Ogrenci', 17);



select * from Kullanicilar

SELECT * FROM Notlar


--Ders Görüntüleme Ýçin Gerekli Tablo

CREATE TABLE OgrenciDersler (
    OgrenciDersID INT IDENTITY PRIMARY KEY,
    OgrenciID INT NOT NULL,
    DersID INT NOT NULL,
    CONSTRAINT FK_OD_Ogrenci FOREIGN KEY (OgrenciID) REFERENCES Ogrenciler(OgrenciID),
    CONSTRAINT FK_OD_Ders FOREIGN KEY (DersID) REFERENCES Dersler(DersID)
);

INSERT INTO OgrenciDersler (OgrenciID, DersID)
VALUES (16, 1);

SELECT * FROM OgrenciDersler;


SELECT * FROM Ogretmenler;
INSERT INTO Ogretmenler (Ad, Soyad)
VALUES ('Ali', 'Demir');
SELECT * FROM Bolumler;
INSERT INTO Ogretmenler (Ad, Soyad, BolumID)
VALUES ('Ali', 'Demir', 1);


SELECT * FROM Ogretmenler;

INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol, OgretmenID)
VALUES ('alidemir', '123', 'Ogretmen', 3);


INSERT INTO Kullanicilar (KullaniciAdi, Sifre, Rol, OgretmenID)
VALUES ('alidemir', '123', 'Ogretmen', 3);


SELECT KullaniciID, KullaniciAdi, Rol, OgretmenID
FROM Kullanicilar
WHERE KullaniciAdi = 'alidemir';
UPDATE Kullanicilar
SET Rol = 'Ogretmen'
WHERE KullaniciAdi = 'alidemir';


SELECT KullaniciAdi, Sifre, Rol, OgretmenID
FROM Kullanicilar
WHERE KullaniciAdi = 'alidemir';


INSERT INTO Dersler (DersAdi, Kredi, OgretmenID)
VALUES ('Veri Tabaný', 4, 3);


SELECT *
FROM Dersler
WHERE OgretmenID = 3;
  select * from Notlar

  use OBS_DB
--Harf Notu Görüntüleme


ALTER TABLE Notlar
ADD Ortalama AS dbo.fn_OrtalamaHesapla(Vize, Final);

ALTER TABLE Notlar
DROP COLUMN HarfNotu;


ALTER TABLE Notlar
ADD HarfNotu AS dbo.fn_HarfNotuHesapla(
    dbo.fn_OrtalamaHesapla(Vize, Final)
);



--harf notu görünüyo mu kontrol
SELECT DersID, Vize, Final, Ortalama, HarfNotu
FROM Notlar;
INSERT INTO Ogrenciler (Ad, Soyad, Numara, Sinif, BolumID)
VALUES ('Buse', 'Yýlmaz', '2023005', 1, 1);

select * from Ogrenciler

INSERT INTO Ogretmenler (Ad, Soyad, BolumID)
VALUES ('Sude', 'Purmut', 1);
SELECT * FROM Ogretmenler;
select * from Ogrenciler


DECLARE @ogrenciId INT = 16;  -- örnek öðrenci ID



SELECT 
    d.DersAdi,
    n.Vize,
    n.Final,
    n.Ortalama,
    dbo.fn_HarfNotuHesapla(n.Ortalama) AS HarfNotu
FROM Notlar n
JOIN Dersler d ON n.DersID = d.DersID
WHERE n.OgrenciID = @ogrenciId;




