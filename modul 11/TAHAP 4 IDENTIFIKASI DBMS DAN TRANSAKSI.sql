
SELECT VERSION();

SELECT
    JSON_VALID('{"nama":"Budi"}') AS json_valid,
    JSON_EXTRACT('{"nama":"Budi"}', '$.nama') AS nama;


SELECT @@autocommit;
SELECT @@transaction_isolation;


START TRANSACTION;

UPDATE stok SET stok_akhir = stok_akhir - 5
WHERE id_barang = 1 AND tanggal = '2026-11-10';

SELECT * FROM stok WHERE id_barang = 1;   -- stok_akhir berkurang 5

ROLLBACK;

SELECT * FROM stok WHERE id_barang = 1;   -- kembali seperti semula
