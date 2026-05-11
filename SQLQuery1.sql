Use OBS_DB

-- Üniversitedeki bölümleri tutar (Bilgisayar, Elektronik vb.)
CREATE TABLE Bolumler (
    BolumID INT PRIMARY KEY IDENTITY(1,1), -- Otomatik artan bölüm ID
    BolumAdi NVARCHAR(100) NOT NULL        -- Bölüm adý
);


-- Öðrenci bilgilerini tutar
CREATE TABLE Ogrenciler (
    OgrenciID INT PRIMARY KEY IDENTITY(1,1), -- Öðrenci benzersiz ID
    Ad NVARCHAR(50) NOT NULL,                -- Öðrenci adý
    Soyad NVARCHAR(50) NOT NULL,             -- Öðrenci soyadý
    Numara NVARCHAR(20) NOT NULL UNIQUE,     -- Öðrenci numarasý (benzersiz)
    Sinif INT NOT NULL,                      -- Öðrencinin sýnýfý
    BolumID INT NOT NULL,                    -- Hangi bölüme ait olduðu
    FOREIGN KEY (BolumID) REFERENCES Bolumler(BolumID)
);

--Öðrencileri görüntülemek için:select * from Ogrenciler



-- Öðretim görevlilerini tutar
CREATE TABLE Ogretmenler (
    OgretmenID INT PRIMARY KEY IDENTITY(1,1), -- Öðretmen benzersiz ID
    Ad NVARCHAR(50) NOT NULL,                 -- Öðretmen adý
    Soyad NVARCHAR(50) NOT NULL,              -- Öðretmen soyadý
    BolumID INT NOT NULL,                     -- Baðlý olduðu bölüm
    FOREIGN KEY (BolumID) REFERENCES Bolumler(BolumID)
);
--select * from Ogretmenler


-- Üniversitedeki dersleri tutar
CREATE TABLE Dersler (
    DersID INT PRIMARY KEY IDENTITY(1,1), -- Ders benzersiz ID
    DersAdi NVARCHAR(100) NOT NULL,       -- Dersin adý
    Kredi INT NOT NULL,                   -- Dersin kredisi
    OgretmenID INT NOT NULL,              -- Dersi veren öðretmen
    FOREIGN KEY (OgretmenID) REFERENCES Ogretmenler(OgretmenID)
);
--SELECT * FROM DERSLER


-- Öðrencilerin derslerden aldýðý notlarý tutar
CREATE TABLE Notlar (
    NotID INT PRIMARY KEY IDENTITY(1,1), -- Not benzersiz ID
    OgrenciID INT NOT NULL,              -- Hangi öðrenci
    DersID INT NOT NULL,                 -- Hangi ders
    Vize INT NOT NULL,                   -- Vize notu
    Final INT NOT NULL,                  -- Final notu
    Ortalama AS (Vize*0.4 + Final*0.6),  -- Otomatik hesaplanan ortalama
    FOREIGN KEY (OgrenciID) REFERENCES Ogrenciler(OgrenciID),
    FOREIGN KEY (DersID) REFERENCES Dersler(DersID)
);


-- Sisteme giriþ yapan kullanýcýlarý tutar
CREATE TABLE Kullanicilar (
    KullaniciID INT PRIMARY KEY IDENTITY(1,1), -- Kullanýcý benzersiz ID
    KullaniciAdi NVARCHAR(50) NOT NULL UNIQUE, -- Giriþ kullanýcý adý
    Sifre NVARCHAR(255) NOT NULL,              -- Þifre (ileride hash yapýlacak)
    Rol NVARCHAR(20) NOT NULL,                 -- Admin / Ogrenci / Ogretmen
    OgrenciID INT NULL,                        -- Eðer öðrenci ise baðlý ID
    OgretmenID INT NULL,                       -- Eðer öðretmen ise baðlý ID

    FOREIGN KEY (OgrenciID) REFERENCES Ogrenciler(OgrenciID),
    FOREIGN KEY (OgretmenID) REFERENCES Ogretmenler(OgretmenID)
);
go

--STORED PROCEDURE 1
-- Yeni öðrenci eklemek için kullanýlan Stored Procedure
CREATE PROCEDURE sp_OgrenciEkle   
    @Ad NVARCHAR(50),
    @Soyad NVARCHAR(50),
    @Numara NVARCHAR(20),
    @Sinif INT,
    @BolumID INT
AS
BEGIN
    INSERT INTO Ogrenciler (Ad, Soyad, Numara, Sinif, BolumID)
    VALUES (@Ad, @Soyad, @Numara, @Sinif, @BolumID);
END



go
--STORED PROCEDURE 2
-- Mevcut öðrencinin bilgilerini güncellemek için kullanýlýr
CREATE PROCEDURE sp_OgrenciGuncelle
    @OgrenciID INT,
    @Ad NVARCHAR(50),
    @Soyad NVARCHAR(50),
    @Numara NVARCHAR(20),
    @Sinif INT,
    @BolumID INT
AS
BEGIN
    UPDATE Ogrenciler
    SET 
        Ad = @Ad,
        Soyad = @Soyad,
        Numara = @Numara,
        Sinif = @Sinif,
        BolumID = @BolumID
    WHERE OgrenciID = @OgrenciID;
END
go
--STORED PROCEDURE 3
-- Yeni ders eklemek için kullanýlan Stored Procedure
CREATE PROCEDURE sp_DersEkle
    @DersAdi NVARCHAR(100),
    @Kredi INT,
    @OgretmenID INT
AS
BEGIN
    INSERT INTO Dersler (DersAdi, Kredi, OgretmenID)
    VALUES (@DersAdi, @Kredi, @OgretmenID);
END

go
--STORED PROCEDURE 4
-- Öðrencinin bir dersten aldýðý notu eklemek için kullanýlýr
CREATE PROCEDURE sp_NotEkle
    @OgrenciID INT,   -- Not girilecek öðrencinin ID'si
    @DersID INT,      -- Not girilecek dersin ID'si
    @Vize INT,        -- Vize notu
    @Final INT        -- Final notu
AS
BEGIN
    INSERT INTO Notlar (OgrenciID, DersID, Vize, Final)
    VALUES (@OgrenciID, @DersID, @Vize, @Final);
END
go
--STORED PROCEDURE 5
-- Öðrencinin tüm ders notlarýný listelemek için kullanýlan Stored Procedure
CREATE PROCEDURE sp_OgrenciNotListele
    @OgrenciID INT
AS
BEGIN
    SELECT 
        O.Ad,
        O.Soyad,
        D.DersAdi,
        N.Vize,
        N.Final,
        N.Ortalama
    FROM Notlar N
    INNER JOIN Ogrenciler O ON N.OgrenciID = O.OgrenciID
    INNER JOIN Dersler D ON N.DersID = D.DersID
    WHERE O.OgrenciID = @OgrenciID;
END


-- Silinen öðrencileri kayýt altýna almak için log tablosu
CREATE TABLE OgrenciSilmeLog (
    LogID INT PRIMARY KEY IDENTITY(1,1),  -- Log kaydý ID
    OgrenciID INT,                        -- Silinen öðrencinin ID'si
    SilinmeTarihi DATETIME DEFAULT GETDATE() -- Silinme zamaný
);
go
--TRIGGER 1
-- Ogrenciler tablosundan bir kayýt silinince
-- OgrenciSilmeLog tablosuna otomatik kayýt atan Trigger
CREATE TRIGGER trg_OgrenciSilmeLog
ON Ogrenciler
AFTER DELETE
AS
BEGIN
    INSERT INTO OgrenciSilmeLog (OgrenciID)
    SELECT OgrenciID FROM deleted;
END


--TRIGGER 2
-- Güncellenmeden önceki eski notlarý saklamak için log tablosu
CREATE TABLE NotGuncellemeLog (
    LogID INT PRIMARY KEY IDENTITY(1,1),  -- Log kayýt ID
    OgrenciID INT,
    DersID INT,
    EskiVize INT,
    EskiFinal INT,
    GuncellemeTarihi DATETIME DEFAULT GETDATE()
);

go


--Trigger 3
-- Yeni ders eklendiðinde otomatik olarak tarih atan 
CREATE TRIGGER trg_DersEklemeTarihi
ON Dersler
AFTER INSERT
AS
BEGIN
    UPDATE Dersler
    SET EklenmeTarihi = GETDATE()
    WHERE DersID IN (SELECT DersID FROM inserted);
END
go

--TRIGGER 4
-- Kullanicilar tablosuna eklenen rolün sadece
-- Admin, Ogrenci veya Ogretmen olmasýný kontrol eden Trigger
CREATE TRIGGER trg_KullaniciRolKontrol
ON Kullanicilar
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM inserted
        WHERE Rol NOT IN ('Admin', 'Ogrenci', 'Ogretmen')
    )
    BEGIN
        RAISERROR('Gecersiz rol girildi! Rol sadece Admin, Ogrenci veya Ogretmen olabilir.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
go
--TRIGGER 5
-- Notlar tablosunda bir kayýt güncellenmeden önce
-- Eski notlarý NotGuncellemeLog tablosuna kaydeden Trigger
CREATE TRIGGER trg_NotGuncellemeLog
ON Notlar
AFTER UPDATE
AS
BEGIN
    INSERT INTO NotGuncellemeLog (OgrenciID, DersID, EskiVize, EskiFinal)
    SELECT 
        d.OgrenciID,
        d.DersID,
        d.Vize,
        d.Final
    FROM deleted d;
END


-- Dersin eklendiði tarihi otomatik tutmak için kolon ekleniyor
ALTER TABLE Dersler
ADD EklenmeTarihi DATETIME;


--VIEW
-- Öðrencilerin ders notlarýný toplu halde gösteren View
CREATE VIEW vw_OgrenciNotlari
AS
SELECT 
    O.OgrenciID,
    O.Ad,
    O.Soyad,
    D.DersAdi,
    N.Vize,
    N.Final,
    N.Ortalama
FROM Ogrenciler O
INNER JOIN Notlar N ON O.OgrenciID = N.OgrenciID
INNER JOIN Dersler D ON N.DersID = D.DersID;


--FONKSÝYON 1
-- Vize ve Final notuna göre ortalama hesaplayan fonksiyon
CREATE FUNCTION fn_OrtalamaHesapla
(
    @Vize INT,
    @Final INT
)
RETURNS FLOAT
AS
BEGIN
    RETURN (@Vize * 0.4 + @Final * 0.6);
END
go

--FONKSÝYON 2
-- Sayýsal ortalamaya göre harf notu hesaplayan fonksiyon
CREATE FUNCTION dbo.fn_HarfNotuHesapla
(
    @Ortalama FLOAT
)
RETURNS NVARCHAR(2)
AS
BEGIN
    DECLARE @HarfNotu NVARCHAR(2);

    IF @Ortalama >= 90 AND @Ortalama <= 100 SET @HarfNotu = 'AA';
    ELSE IF @Ortalama >= 80 SET @HarfNotu = 'BA';
    ELSE IF @Ortalama >= 70 SET @HarfNotu = 'BB';
    ELSE IF @Ortalama >= 60 SET @HarfNotu = 'CB';
    ELSE IF @Ortalama >= 51 SET @HarfNotu = 'CC';
    ELSE IF @Ortalama >= 50 SET @HarfNotu = 'DC';
    ELSE SET @HarfNotu = 'FF';

    RETURN @HarfNotu;
END;
GO



 --Deneme

 SELECT 
    dbo.fn_HarfNotuHesapla(50)  AS N1,
    dbo.fn_HarfNotuHesapla(55)  AS N2,
    dbo.fn_HarfNotuHesapla(65)  AS N3,
    dbo.fn_HarfNotuHesapla(75)  AS N4,
    dbo.fn_HarfNotuHesapla(85)  AS N5,
    dbo.fn_HarfNotuHesapla(95)  AS N6;
go



--FONKSÝYON 3
-- Bir öðrencinin aldýðý toplam ders sayýsýný hesaplayan fonksiyon
CREATE FUNCTION fn_OgrencininDersSayisi
(
    @OgrenciID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @DersSayisi INT;

    SELECT @DersSayisi = COUNT(*)
    FROM Notlar
    WHERE OgrenciID = @OgrenciID;

    RETURN @DersSayisi;
END
