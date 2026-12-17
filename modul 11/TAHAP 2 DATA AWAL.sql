
USE praktikum_modul11_pasar;

INSERT INTO pasar (id_pasar, nama_pasar, alamat, lokasi) VALUES
(1, 'Pasar Sleko', 'Jl. Pasar Sleko No. 1', 'Madiun'),
(2, 'Pasar Besar', 'Jl. Pasar Besar No. 5', 'Madiun');

INSERT INTO kios (id_kios, id_pasar, nama_kios, ukuran) VALUES
(1, 1, 'Kios Sayur Segar', '3x3 m'),
(2, 1, 'Kios Beras Makmur', '4x3 m'),
(3, 2, 'Kios Bumbu Jaya', '2x3 m');

INSERT INTO pelaku_pasar (id_pelaku, nama, alamat, no_hp) VALUES
(1, 'Pak Joko', 'Madiun', '081234567890'),
(2, 'Bu Sari', 'Madiun', '081298765432'),
(3, 'Budi', 'Madiun', '081311122233'),
(4, 'Siti', 'Madiun', '081344455566');

INSERT INTO pedagang (id_pelaku, id_kios, kategori_usaha) VALUES
(1, 1, 'Sayuran'),
(2, 2, 'Sembako');

INSERT INTO pembeli (id_pelaku) VALUES (3), (4);

INSERT INTO barang (id_barang, id_kios, nama_barang, kategori, harga_satuan, satuan, stok_min) VALUES
(1, 1, 'Bayam', 'Sayuran', 3000.00, 'ikat', 20),
(2, 1, 'Wortel', 'Sayuran', 12000.00, 'kg', 15),
(3, 2, 'Beras Premium', 'Sembako', 14000.00, 'kg', 50),
(4, 3, 'Bawang Merah', 'Bumbu', 35000.00, 'kg', 10);

INSERT INTO stok (id_stok, id_barang, tanggal, stok_masuk, stok_keluar, stok_akhir) VALUES
(1, 1, '2026-11-09', 50, 20, 30),
(2, 1, '2026-11-10', 40, 45, 25),
(3, 2, '2026-11-10', 30, 22, 8),
(4, 3, '2026-11-10', 100, 30, 70),
(5, 4, '2026-11-10', 20, 12, 8);

INSERT INTO transaksi (id_transaksi, tanggal, metode_pembayaran, total_bayar, id_pembeli, id_pedagang) VALUES
(101, '2026-10-01 09:00:00', 'tunai', 39000, 3, 1),
(102, '2026-10-02 10:00:00', 'qris', 140000, 4, 2);

INSERT INTO detail_transaksi (id_detail, id_transaksi, id_barang, jumlah, harga_satuan, subtotal) VALUES
(1, 101, 1, 5, 3000, 15000),    -- 5 ikat Bayam
(2, 101, 2, 2, 12000, 24000),   -- 2 kg Wortel
(3, 102, 3, 10, 14000, 140000); -- 10 kg Beras Premium
