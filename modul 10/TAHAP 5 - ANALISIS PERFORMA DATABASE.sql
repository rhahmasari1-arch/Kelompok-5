--Generate 1.000 pelaku_pasar sebagai pembeli
SET SESSION cte_max_recursion_depth = 1000000;

INSERT INTO pelaku_pasar (nama, alamat, no_hp)
WITH RECURSIVE seq (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
)
SELECT
    CONCAT('Pembeli ', n),
    'Madiun',
    CONCAT('08', LPAD(n, 10, '0'))
FROM seq;

INSERT INTO pembeli (id_pelaku)
SELECT id_pelaku
FROM pelaku_pasar
WHERE id_pelaku > 4;

--Generate 1.000.000 transaksi (SATU kali Go, termasuk baris SET)
SET SESSION cte_max_recursion_depth = 1000000;
SET @p0 = (SELECT MIN(id_pelaku) FROM pembeli WHERE id_pelaku > 4);

INSERT INTO transaksi (tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang)
WITH RECURSIVE seq (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000000
)
SELECT
    DATE_ADD('2026-01-01', INTERVAL FLOOR(RAND() * 314 * 86400) SECOND),
    ELT(1 + FLOOR(RAND() * 3), 'tunai', 'transfer', 'qris'),
    0,
    @p0 + FLOOR(RAND() * 1000),
    1 + FLOOR(RAND() * 2)
FROM seq;

--Generate detail (2 barang per transaksi, sekitar 2.000.000 baris)
INSERT INTO detail_transaksi (id_transaksi, id_barang, jumlah, harga_satuan, subtotal)
SELECT
    t.id_transaksi,
    b.id_barang,
    1 + MOD(t.id_transaksi + b.id_barang, 10),
    b.harga_satuan,
    (1 + MOD(t.id_transaksi + b.id_barang, 10)) * b.harga_satuan
FROM transaksi t
INNER JOIN barang b
    ON MOD(t.id_transaksi + b.id_barang, 2) = 0
WHERE t.id_transaksi > 104;

--(Opsional, berat) isi total_bayar data massal dari jumlah subtotal
-- UPDATE transaksi t
-- INNER JOIN (
--     SELECT id_transaksi, SUM(subtotal) AS total
--     FROM detail_transaksi
--     GROUP BY id_transaksi
-- ) d ON d.id_transaksi = t.id_transaksi
-- SET t.total_bayar = d.total
-- WHERE t.id_transaksi > 104;

--Cek jumlah data dan perbarui statistik
SELECT COUNT(*) AS jml_pelaku FROM pelaku_pasar;
SELECT COUNT(*) AS jml_transaksi FROM transaksi;
SELECT COUNT(*) AS jml_detail FROM detail_transaksi;

ANALYZE TABLE pelaku_pasar, transaksi, detail_transaksi;


-- A. SEBELUM INDEKS 
SHOW INDEX FROM transaksi;

-- Q1: pencarian berdasarkan rentang tanggal
EXPLAIN
SELECT
    id_transaksi,
    id_pembeli,
    tanggal,
    metode_pembayaran
FROM transaksi
WHERE tanggal >= '2026-10-01'
  AND tanggal < '2026-11-01';

-- Q2: pencarian pelaku berdasarkan nama
EXPLAIN
SELECT *
FROM pelaku_pasar
WHERE nama = 'Pembeli 500';

-- Q3: simulasi JOIN + filter tanggal
EXPLAIN
SELECT
    b.nama_barang,
    SUM(d.jumlah) AS total_terjual
FROM transaksi t
INNER JOIN detail_transaksi d ON t.id_transaksi = d.id_transaksi
INNER JOIN barang b ON d.id_barang = b.id_barang
WHERE t.tanggal >= '2026-10-01'
  AND t.tanggal < '2026-11-01'
GROUP BY b.id_barang, b.nama_barang;

-- Catat waktu nyata (MySQL 8):
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM transaksi
WHERE tanggal >= '2026-10-01'
  AND tanggal < '2026-11-01';


-- B. MEMBUAT INDEKS

CREATE INDEX idx_transaksi_tanggal
ON transaksi(tanggal);

CREATE INDEX idx_pelaku_nama
ON pelaku_pasar(nama);

ANALYZE TABLE transaksi, pelaku_pasar;

SHOW INDEX FROM transaksi;

SHOW INDEX FROM pelaku_pasar;


-- C. SESUDAH INDEKS

EXPLAIN
SELECT
    id_transaksi,
    id_pembeli,
    tanggal,
    metode_pembayaran
FROM transaksi
WHERE tanggal >= '2026-10-01'
  AND tanggal < '2026-11-01';

EXPLAIN
SELECT *
FROM pelaku_pasar
WHERE nama = 'Pembeli 500';

EXPLAIN
SELECT
    b.nama_barang,
    SUM(d.jumlah) AS total_terjual
FROM transaksi t
INNER JOIN detail_transaksi d ON t.id_transaksi = d.id_transaksi
INNER JOIN barang b ON d.id_barang = b.id_barang
WHERE t.tanggal >= '2026-10-01'
  AND t.tanggal < '2026-11-01'
GROUP BY b.id_barang, b.nama_barang;

EXPLAIN ANALYZE
SELECT COUNT(*)
FROM transaksi
WHERE tanggal >= '2026-10-01'
  AND tanggal < '2026-11-01';

-
EXPLAIN
SELECT *
FROM transaksi
WHERE tanggal >= '2026-01-01'
  AND tanggal < '2026-12-01';



