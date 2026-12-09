-----EXPLAIN SELECT-------
EXPLAIN
SELECT k.nama_kios, b.kategori,
       COUNT(DISTINCT t.id_transaksi) AS jumlah_transaksi,
       SUM(d.subtotal)                AS total_penjualan
FROM transaksi t
JOIN detail_transaksi d ON d.id_transaksi = t.id_transaksi
JOIN barang b           ON b.id_barang    = d.id_barang
JOIN kios k             ON k.id_kios      = b.id_kios
WHERE t.metode_pembayaran = 'qris'
  AND YEAR(t.tanggal)  = 2026
  AND MONTH(t.tanggal) = 10
GROUP BY k.id_kios, k.nama_kios, b.kategori
ORDER BY total_penjualan DESC;

--------EXPLAIN ANALYZE SELECT---------
EXPLAIN ANALYZE
SELECT k.nama_kios, b.kategori,
       COUNT(DISTINCT t.id_transaksi) AS jumlah_transaksi,
       SUM(d.subtotal)                AS total_penjualan
FROM transaksi t
JOIN detail_transaksi d ON d.id_transaksi = t.id_transaksi
JOIN barang b           ON b.id_barang    = d.id_barang
JOIN kios k             ON k.id_kios      = b.id_kios
WHERE t.metode_pembayaran = 'qris'
  AND YEAR(t.tanggal)  = 2026
  AND MONTH(t.tanggal) = 10
GROUP BY k.id_kios, k.nama_kios, b.kategori
ORDER BY total_penjualan DESC;
