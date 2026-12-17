--COMMIT: transaksi baru + detailnya tersimpan bersama
START TRANSACTION;

INSERT INTO transaksi
    (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES
    (103, '2026-10-05 09:00:00', 'tunai', 36000, 3, 1);

INSERT INTO detail_transaksi
    (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES
    (103, 2, 3, 12000, 36000);   -- 3 kg Wortel

COMMIT;

-- Periksa hasil (satu per satu)
SELECT *
FROM transaksi
WHERE id_transaksi = 103;

SELECT *
FROM detail_transaksi
WHERE id_transaksi = 103;

-- Hasil yang diharapkan: transaksi dan detailnya tersimpan.

--ROLLBACK: seluruh perubahan dibatalkan
START TRANSACTION;

INSERT INTO transaksi
    (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES
    (104, '2026-10-06 10:00:00', 'qris', 14000, 4, 2);

INSERT INTO detail_transaksi
    (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES
    (104, 3, 1, 14000, 14000);

ROLLBACK;

-- Periksa hasil
SELECT *
FROM transaksi
WHERE id_transaksi = 104;

SELECT *
FROM detail_transaksi
WHERE id_transaksi = 104;

