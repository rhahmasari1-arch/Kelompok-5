CREATE INDEX idx_transaksi_metode_tgl ON transaksi (metode_pembayaran, tanggal);
CREATE INDEX idx_detail_cover ON detail_transaksi (id_transaksi, id_barang, subtotal);
ANALYZE TABLE transaksi, detail_transaksi;
SHOW INDEX FROM transaksi;
SHOW INDEX FROM detail_transaksi;
