USE `modul 11`;

CREATE TABLE digit (d INT);
INSERT INTO digit VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);

INSERT INTO transaksi (tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
SELECT TIMESTAMP('2026-01-01') + INTERVAL FLOOR(RAND()*334) DAY
                               + INTERVAL FLOOR(RAND()*86400) SECOND,
       CASE WHEN r < 0.60 THEN 'tunai' ELSE 'qris' END,
       0,
       3 + MOD(n, 2),
       1 + MOD(n, 2)
FROM (SELECT n, RAND() AS r FROM (
        SELECT a.d + 10*b.d + 100*c.d + 1000*e.d + 10000*f.d + 100000*g.d AS n
        FROM digit a, digit b, digit c, digit e, digit f, digit g) y
      WHERE n < 200000) z;
INSERT INTO detail_transaksi (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
SELECT t.id_transaksi, b.id_barang, 1 + MOD(t.id_transaksi, 5), b.harga_satuan,
       (1 + MOD(t.id_transaksi, 5)) * b.harga_satuan
FROM transaksi t JOIN barang b ON b.id_barang = 1 + MOD(t.id_transaksi, 5)
WHERE t.id_transaksi > 102;
INSERT INTO detail_transaksi (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
SELECT t.id_transaksi, b.id_barang, 1 + MOD(t.id_transaksi, 3), b.harga_satuan,
       (1 + MOD(t.id_transaksi, 3)) * b.harga_satuan
FROM transaksi t JOIN barang b ON b.id_barang = 1 + MOD(t.id_transaksi + 2, 5)
WHERE t.id_transaksi > 102;

UPDATE transaksi t
JOIN (SELECT id_transaksi, SUM(subtotal) AS s FROM detail_transaksi GROUP BY id_transaksi) x
  ON x.id_transaksi = t.id_transaksi
SET t.total_bayar = x.s
WHERE t.id_transaksi > 102;

DROP TABLE digit;
ANALYZE TABLE transaksi, detail_transaksi, barang;
