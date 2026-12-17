DROP DATABASE IF EXISTS praktikum_modul11_pasar;
CREATE DATABASE praktikum_modul11_pasar
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE praktikum_modul11_pasar;

CREATE TABLE pasar (
    id_pasar   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama_pasar VARCHAR(100) NOT NULL UNIQUE,
    alamat     VARCHAR(200) DEFAULT NULL,
    lokasi     VARCHAR(100) DEFAULT NULL
) ENGINE=InnoDB;

CREATE TABLE kios (
    id_kios   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_pasar  INT UNSIGNED NOT NULL,
    nama_kios VARCHAR(100) NOT NULL,
    ukuran    VARCHAR(50) DEFAULT NULL,
    CONSTRAINT fk_kios_pasar FOREIGN KEY (id_pasar)
        REFERENCES pasar (id_pasar) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pelaku_pasar (
    id_pelaku INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama      VARCHAR(100) NOT NULL,
    alamat    VARCHAR(200) DEFAULT NULL,
    no_hp     VARCHAR(20) DEFAULT NULL,
    KEY idx_pelaku_nama (nama)
) ENGINE=InnoDB;

CREATE TABLE pedagang (
    id_pelaku      INT UNSIGNED PRIMARY KEY,
    id_kios        INT UNSIGNED NOT NULL,
    kategori_usaha VARCHAR(100) DEFAULT NULL,
    CONSTRAINT fk_pedagang_pelaku FOREIGN KEY (id_pelaku)
        REFERENCES pelaku_pasar (id_pelaku) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pedagang_kios FOREIGN KEY (id_kios)
        REFERENCES kios (id_kios) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pembeli (
    id_pelaku INT UNSIGNED PRIMARY KEY,
    CONSTRAINT fk_pembeli_pelaku FOREIGN KEY (id_pelaku)
        REFERENCES pelaku_pasar (id_pelaku) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE barang (
    id_barang    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_kios      INT UNSIGNED NOT NULL,
    nama_barang  VARCHAR(100) NOT NULL,
    kategori     VARCHAR(100) DEFAULT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    satuan       VARCHAR(30) DEFAULT NULL,
    stok_min     INT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT fk_barang_kios FOREIGN KEY (id_kios)
        REFERENCES kios (id_kios) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_harga_barang CHECK (harga_satuan >= 0)
) ENGINE=InnoDB;

CREATE TABLE stok (
    id_stok     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_barang   INT UNSIGNED NOT NULL,
    tanggal     DATE NOT NULL,
    stok_masuk  INT UNSIGNED NOT NULL DEFAULT 0,
    stok_keluar INT UNSIGNED NOT NULL DEFAULT 0,
    stok_akhir  INT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY uq_stok_barang_tanggal (id_barang, tanggal),
    CONSTRAINT fk_stok_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE transaksi (
    id_transaksi      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tanggal           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metode_pembayaran VARCHAR(50) DEFAULT NULL,
    total_bayar       DECIMAL(14,2) NOT NULL DEFAULT 0,
    id_pembeli        INT UNSIGNED NOT NULL,
    id_pedagang       INT UNSIGNED NOT NULL,
    KEY idx_transaksi_tanggal (tanggal),
    CONSTRAINT fk_transaksi_pembeli FOREIGN KEY (id_pembeli)
        REFERENCES pembeli (id_pelaku) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_transaksi_pedagang FOREIGN KEY (id_pedagang)
        REFERENCES pedagang (id_pelaku) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_total_bayar CHECK (total_bayar >= 0)
) ENGINE=InnoDB;

CREATE TABLE detail_transaksi (
    id_detail    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_transaksi INT UNSIGNED NOT NULL,
    id_barang    INT UNSIGNED NOT NULL,
    jumlah       INT UNSIGNED NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    subtotal     DECIMAL(14,2) NOT NULL,
    CONSTRAINT fk_detail_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES transaksi (id_transaksi) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_detail_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_jumlah_detail  CHECK (jumlah > 0),
    CONSTRAINT chk_harga_detail   CHECK (harga_satuan >= 0),
    CONSTRAINT chk_subtotal_detail CHECK (subtotal >= 0)
) ENGINE=InnoDB;
