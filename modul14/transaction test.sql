USE `modul 11`;

-- ============================================================
-- B0. Persiapan tabel salinan
-- ============================================================
DROP TABLE IF EXISTS detail_transaksi_uji;
DROP TABLE IF EXISTS transaksi_uji;
DROP TABLE IF EXISTS stok_uji;

CREATE TABLE stok_uji LIKE stok;
CREATE TABLE transaksi_uji LIKE transaksi;
CREATE TABLE detail_transaksi_uji LIKE detail_transaksi;

INSERT INTO stok_uji SELECT * FROM stok;
INSERT INTO transaksi_uji SELECT * FROM transaksi WHERE id_transaksi IN (101, 102);

SELECT id_barang, tanggal, stok_akhir FROM stok_uji ORDER BY id_stok;

-- ============================================================
-- Skenario 1: Berhasil (UPDATE + COMMIT)
-- ============================================================
START TRANSACTION;
UPDATE stok_uji SET stok_akhir = stok_akhir - 3
WHERE id_barang = 4 AND tanggal = '2026-11-10';
SELECT * FROM stok_uji WHERE id_barang = 4;   -- sudah berkurang
COMMIT;
SELECT * FROM stok_uji WHERE id_barang = 4;   -- tetap berkurang

-- ============================================================
-- Skenario 2: Dibatalkan (UPDATE + ROLLBACK)
-- ============================================================
START TRANSACTION;
UPDATE stok_uji SET stok_akhir = stok_akhir - 10
WHERE id_barang = 3 AND tanggal = '2026-11-10';
SELECT * FROM stok_uji WHERE id_barang = 3;   -- sementara berkurang
ROLLBACK;
SELECT * FROM stok_uji WHERE id_barang = 3;   -- kembali seperti awal

-- ============================================================
-- Skenario 3: Beberapa operasi sekaligus (pesanan lengkap + COMMIT)
-- ============================================================
START TRANSACTION;

INSERT INTO transaksi_uji (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES (201, '2026-11-10 08:00:00', 'tunai', 39000, 3, 1);

INSERT INTO detail_transaksi_uji (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES (201, 1, 5, 3000, 15000),
       (201, 2, 2, 12000, 24000);

UPDATE stok_uji SET stok_akhir = stok_akhir - 5
WHERE id_barang = 1 AND tanggal = '2026-11-10';
UPDATE stok_uji SET stok_akhir = stok_akhir - 2
WHERE id_barang = 2 AND tanggal = '2026-11-10';

COMMIT;

SELECT * FROM transaksi_uji;
SELECT * FROM detail_transaksi_uji;
SELECT id_barang, stok_akhir FROM stok_uji WHERE tanggal = '2026-11-10';

-- ============================================================
-- Skenario 4: Terjadi kesalahan sebelum COMMIT
-- stok_akhir bertipe BIGINT UNSIGNED -> pengurangan menjadi negatif ditolak (ERROR 1690)
-- ============================================================
START TRANSACTION;

INSERT INTO transaksi_uji (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES (202, '2026-11-10 09:00:00', 'qris', 120000, 4, 1);

INSERT INTO detail_transaksi_uji (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES (202, 2, 10, 12000, 120000);

UPDATE stok_uji SET stok_akhir = stok_akhir - 10      -- <- error 1690 di sini
WHERE id_barang = 2 AND tanggal = '2026-11-10';

SELECT * FROM transaksi_uji WHERE id_transaksi = 202;  -- dua INSERT masih menunggu keputusan

ROLLBACK;

SELECT * FROM transaksi_uji WHERE id_transaksi = 202;          -- harus kosong
SELECT * FROM detail_transaksi_uji WHERE id_transaksi = 202;   -- harus kosong
SELECT stok_akhir FROM stok_uji WHERE id_barang = 2 AND tanggal = '2026-11-10';  -- tidak berubah
