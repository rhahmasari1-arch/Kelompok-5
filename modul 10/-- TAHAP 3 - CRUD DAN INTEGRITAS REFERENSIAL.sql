--CREATE
INSERT INTO pelaku_pasar
    (nama, alamat, no_hp)
VALUES
    ('Andi', 'Madiun', '081355566677');

SELECT * FROM pelaku_pasar;

--READ
SELECT
    id_pelaku,
    nama,
    no_hp
FROM pelaku_pasar;

SELECT *
FROM barang
WHERE harga_satuan > 10000;

--UPDATE
UPDATE barang
SET harga_satuan = 13000
WHERE id_barang = 2;

SELECT *
FROM barang
WHERE id_barang = 2;


--(Andi belum terdaftar sebagai pedagang/pembeli, jadi berhasil)
DELETE FROM pelaku_pasar
WHERE no_hp = '081355566677';

SELECT * FROM pelaku_pasar;

--UJI INTEGRITAS (SENGAJA GAGAL, jalankan satu per satu, screenshot error)

-- (a) FK: pembeli 999 tidak ada -> GAGAL (error 1452)
INSERT INTO transaksi
    (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
VALUES
    (105, '2026-10-05 10:00:00', 'tunai', 1000, 999, 1);

-- (b) FK RESTRICT: pembeli 3 (Budi) masih punya transaksi -> GAGAL (error 1451)
DELETE FROM pelaku_pasar
WHERE id_pelaku = 3;

-- (c) FK RESTRICT: kios 1 masih punya barang dan pedagang -> GAGAL (error 1451)
DELETE FROM kios
WHERE id_kios = 1;

-- (d) FK: barang 99 tidak ada -> GAGAL (error 1452)
INSERT INTO detail_transaksi
    (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
VALUES
    (101, 99, 1, 1000, 1000);

-- (e) UNIQUE: nama pasar kembar -> GAGAL (error 1062)
INSERT INTO pasar
    (nama_pasar, alamat, lokasi)
VALUES
    ('Pasar Sleko', 'Jl. Lain', 'Madiun');

-- (f) CHECK: harga negatif -> GAGAL (error 3819)
INSERT INTO barang
    (id_kios, nama_barang, kategori, harga_satuan, satuan, stok_min)
VALUES
    (1, 'Barang Uji', 'Uji', -5, 'kg', 1);

-- (g) UNIQUE gabungan: stok barang 1 pada tanggal yang sama -> GAGAL (error 1062)
INSERT INTO stok
    (id_barang, tanggal, stok_masuk, stok_keluar, stok_akhir)
VALUES
    (1, '2026-11-10', 10, 0, 10);





