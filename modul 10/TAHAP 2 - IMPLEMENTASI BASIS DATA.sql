-- 2.1 Membuat database
CREATE DATABASE praktikum_modul10_pasar;

USE praktikum_modul10_pasar;

-- 2.2 Tabel pasar
CREATE TABLE pasar (
    id_pasar INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama_pasar VARCHAR(100) NOT NULL UNIQUE,
    alamat VARCHAR(200),
    lokasi VARCHAR(100)
) ENGINE=InnoDB;

-- 2.3 Tabel kios
CREATE TABLE kios (
    id_kios INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_pasar INT UNSIGNED NOT NULL,
    nama_kios VARCHAR(100) NOT NULL,
    ukuran VARCHAR(50),

    CONSTRAINT fk_kios_pasar
    FOREIGN KEY (id_pasar)
    REFERENCES pasar(id_pasar)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 2.4 Tabel barang
CREATE TABLE barang (
    id_barang INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_kios INT UNSIGNED NOT NULL,
    nama_barang VARCHAR(100) NOT NULL,
    kategori VARCHAR(100),
    harga_satuan DECIMAL(12,2) NOT NULL,
    satuan VARCHAR(30),
    stok_min INT UNSIGNED NOT NULL DEFAULT 0,

    CONSTRAINT fk_barang_kios
    FOREIGN KEY (id_kios)
    REFERENCES kios(id_kios)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT chk_harga_barang
    CHECK (harga_satuan >= 0)
) ENGINE=InnoDB;

-- 2.5 Tabel stok
CREATE TABLE stok (
    id_stok INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_barang INT UNSIGNED NOT NULL,
    tanggal DATE NOT NULL,
    stok_masuk INT UNSIGNED NOT NULL DEFAULT 0,
    stok_keluar INT UNSIGNED NOT NULL DEFAULT 0,
    stok_akhir INT UNSIGNED NOT NULL DEFAULT 0,

    UNIQUE KEY uq_stok_barang_tanggal (id_barang, tanggal),

    CONSTRAINT fk_stok_barang
    FOREIGN KEY (id_barang)
    REFERENCES barang(id_barang)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 2.6 Tabel pelaku_pasar (induk dari pedagang dan pembeli)
CREATE TABLE pelaku_pasar (
    id_pelaku INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    alamat VARCHAR(200),
    no_hp VARCHAR(20)
) ENGINE=InnoDB;

-- 2.7 Tabel pedagang
CREATE TABLE pedagang (
    id_pelaku INT UNSIGNED PRIMARY KEY,
    id_kios INT UNSIGNED NOT NULL,
    kategori_usaha VARCHAR(100),

    CONSTRAINT fk_pedagang_pelaku
    FOREIGN KEY (id_pelaku)
    REFERENCES pelaku_pasar(id_pelaku)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

    CONSTRAINT fk_pedagang_kios
    FOREIGN KEY (id_kios)
    REFERENCES kios(id_kios)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 2.8 Tabel pembeli
CREATE TABLE pembeli (
    id_pelaku INT UNSIGNED PRIMARY KEY,

    CONSTRAINT fk_pembeli_pelaku
    FOREIGN KEY (id_pelaku)
    REFERENCES pelaku_pasar(id_pelaku)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 2.9 Tabel transaksi
CREATE TABLE transaksi (
    id_transaksi INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metode_pembayaran VARCHAR(50),
    total_bayar DECIMAL(14,2) NOT NULL DEFAULT 0,
    id_pembeli INT UNSIGNED NOT NULL,
    id_pedagang INT UNSIGNED NOT NULL,

    CONSTRAINT fk_transaksi_pembeli
    FOREIGN KEY (id_pembeli)
    REFERENCES pembeli(id_pelaku)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_transaksi_pedagang
    FOREIGN KEY (id_pedagang)
    REFERENCES pedagang(id_pelaku)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT chk_total_bayar
    CHECK (total_bayar >= 0)
) ENGINE=InnoDB;

-- 2.10 Tabel detail_transaksi
CREATE TABLE detail_transaksi (
    id_detail INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_transaksi INT UNSIGNED NOT NULL,
    id_barang INT UNSIGNED NOT NULL,
    jumlah INT UNSIGNED NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(14,2) NOT NULL,

    CONSTRAINT fk_detail_transaksi
    FOREIGN KEY (id_transaksi)
    REFERENCES transaksi(id_transaksi)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_detail_barang
    FOREIGN KEY (id_barang)
    REFERENCES barang(id_barang)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT chk_jumlah_detail
    CHECK (jumlah > 0),

    CONSTRAINT chk_harga_detail
    CHECK (harga_satuan >= 0),

    CONSTRAINT chk_subtotal_detail
    CHECK (subtotal >= 0)
) ENGINE=InnoDB;

-- 2.11 Memeriksa relasi tabel (jalankan satu per satu)
SHOW TABLES;

SHOW CREATE TABLE kios;

SHOW CREATE TABLE barang;

SHOW CREATE TABLE pedagang;

SHOW CREATE TABLE transaksi;

SHOW CREATE TABLE detail_transaksi;

-- Daftar seluruh foreign key
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'praktikum_modul10_pasar'
ORDER BY TABLE_NAME;



-- 2.12 Mengisi data awal (induk dulu, anak kemudian)
INSERT INTO pasar
    (id_pasar, nama_pasar, alamat, lokasi)
VALUES
    (1, 'Pasar Sleko', 'Jl. Pasar Sleko No. 1', 'Madiun'),
    (2, 'Pasar Besar', 'Jl. Pasar Besar No. 5', 'Madiun');

INSERT INTO kios
    (id_kios, id_pasar, nama_kios, ukuran)
VALUES
    (1, 1, 'Kios Sayur Segar', '3x3 m'),
    (2, 1, 'Kios Beras Makmur', '4x3 m'),
    (3, 2, 'Kios Bumbu Jaya', '2x3 m');

INSERT INTO barang
    (id_barang, id_kios, nama_barang, kategori, harga_satuan, satuan, stok_min)
VALUES
    (1, 1, 'Bayam', 'Sayuran', 3000, 'ikat', 20),
    (2, 1, 'Wortel', 'Sayuran', 12000, 'kg', 15),
    (3, 2, 'Beras Premium', 'Sembako', 14000, 'kg', 50),
    (4, 3, 'Bawang Merah', 'Bumbu', 35000, 'kg', 10);

INSERT INTO stok
    (id_stok, id_barang, tanggal, stok_masuk, stok_keluar, stok_akhir)
VALUES
    (1, 1, '2026-11-09', 50, 20, 30),
    (2, 1, '2026-11-10', 40, 45, 25),
    (3, 2, '2026-11-10', 30, 22, 8),
    (4, 3, '2026-11-10', 100, 30, 70),
    (5, 4, '2026-11-10', 20, 12, 8);

INSERT INTO pelaku_pasar
    (id_pelaku, nama, alamat, no_hp)
VALUES
    (1, 'Pak Joko', 'Madiun', '081234567890'),
    (2, 'Bu Sari', 'Madiun', '081298765432'),
    (3, 'Budi', 'Madiun', '081311122233'),
    (4, 'Siti', 'Madiun', '081344455566');

INSERT INTO pedagang
    (id_pelaku, id_kios, kategori_usaha)
VALUES
    (1, 1, 'Sayuran'),
    (2, 2, 'Sembako');

INSERT INTO pembeli
    (id_pelaku)
VALUES
    (3),
    (4);

INSERT INTO transaksi
    (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES
    (101, '2026-10-01 09:00:00', 'tunai', 39000, 3, 1),
    (102, '2026-10-02 10:00:00', 'qris', 140000, 4, 2);

INSERT INTO detail_transaksi
    (id_detail, id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES
    (1, 101, 1, 5, 3000, 15000),     -- 5 ikat Bayam
    (2, 101, 2, 2, 12000, 24000),    -- 2 kg Wortel
    (3, 102, 3, 10, 14000, 140000);  -- 10 kg Beras Premium

-- 2.13 Query gabungan: 3 tabel berhubungan (pasar-kios-barang) + 1 tabel relasi (stok)
SELECT
    p.nama_pasar,
    k.nama_kios,
    b.nama_barang,
    b.stok_min,
    s.tanggal,
    s.stok_masuk,
    s.stok_keluar,
    s.stok_akhir,
    CASE
        WHEN s.stok_akhir = 0 THEN 'HABIS'
        WHEN s.stok_akhir < b.stok_min THEN 'MENIPIS'
        ELSE 'AMAN'
    END AS status_stok
FROM pasar p
INNER JOIN kios k ON p.id_pasar = k.id_pasar
INNER JOIN barang b ON k.id_kios = b.id_kios
INNER JOIN stok s ON b.id_barang = s.id_barang
ORDER BY p.nama_pasar, k.nama_kios, b.nama_barang, s.tanggal;

-- 2.14 Query gabungan transaksi (pedagang dan pembeli memakai pelaku_pasar dua kali)
SELECT
    t.id_transaksi,
    t.tanggal,
    pd.nama AS nama_pedagang,
    pb.nama AS nama_pembeli,
    b.nama_barang,
    d.jumlah,
    d.harga_satuan,
    d.subtotal
FROM transaksi t
INNER JOIN pelaku_pasar pd ON t.id_pedagang = pd.id_pelaku
INNER JOIN pelaku_pasar pb ON t.id_pembeli = pb.id_pelaku
INNER JOIN detail_transaksi d ON t.id_transaksi = d.id_transaksi
INNER JOIN barang b ON d.id_barang = b.id_barang
ORDER BY t.id_transaksi, b.nama_barang;


