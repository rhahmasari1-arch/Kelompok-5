SELECT 'pasar' AS tabel, COUNT(*) AS jumlah FROM pasar
UNION ALL SELECT 'kios', COUNT(*) FROM kios
UNION ALL SELECT 'barang', COUNT(*) FROM barang
UNION ALL SELECT 'stok', COUNT(*) FROM stok
UNION ALL SELECT 'pelaku_pasar', COUNT(*) FROM pelaku_pasar
UNION ALL SELECT 'pedagang', COUNT(*) FROM pedagang
UNION ALL SELECT 'pembeli', COUNT(*) FROM pembeli
UNION ALL SELECT 'transaksi', COUNT(*) FROM transaksi
UNION ALL SELECT 'detail_transaksi', COUNT(*) FROM detail_transaksi;
