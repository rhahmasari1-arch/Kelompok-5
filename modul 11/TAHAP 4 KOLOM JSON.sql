
ALTER TABLE barang
    ADD COLUMN spesifikasi JSON NULL AFTER stok_min;

UPDATE barang SET spesifikasi = '{
    "asal": "Dusun Sari",
    "organik": true,
    "kesegaran": "panen hari ini",
    "berat_per_ikat": "250g"
}' WHERE id_barang = 1;

UPDATE barang SET spesifikasi = '{
    "asal": "Magetan",
    "organik": false,
    "warna": "oranye"
}' WHERE id_barang = 2;

UPDATE barang SET spesifikasi = '{
    "merek": "Pandan Wangi",
    "kemasan": "karung 25kg",
    "halal": true,
    "kadaluarsa": "2027-06-30"
}' WHERE id_barang = 3;

UPDATE barang SET spesifikasi = '{
    "asal": "Nganjuk",
    "kualitas": "super",
    "ukuran_umbi": "sedang"
}' WHERE id_barang = 4;


INSERT INTO kios (id_pasar, nama_kios, ukuran)
VALUES (1, 'Kios Ikan dan Ayam', '3x2 m');

INSERT INTO pelaku_pasar (nama, alamat, no_hp)
VALUES ('Pak Hasan', 'Madiun', '081355566677');

INSERT INTO pedagang (id_pelaku, id_kios, kategori_usaha)
VALUES (
    (SELECT id_pelaku FROM pelaku_pasar WHERE nama = 'Pak Hasan' LIMIT 1),
    (SELECT id_kios FROM kios WHERE nama_kios = 'Kios Ikan dan Ayam' LIMIT 1),
    'Ikan dan Daging'
);


INSERT INTO barang (id_kios, nama_barang, kategori, harga_satuan, satuan, stok_min, spesifikasi)
VALUES (
    (SELECT id_kios FROM kios WHERE nama_kios = 'Kios Ikan dan Ayam' LIMIT 1),
    'Ikan Lele', 'Ikan', 28000.00, 'kg', 10,
    '{"asal": "Kolam Ngawi", "jenis": "ikan air tawar", "kondisi": "segar"}'
);


ALTER TABLE kios
    ADD COLUMN info_tambahan JSON NULL AFTER ukuran;

UPDATE kios SET info_tambahan = '{
    "jam_operasional": "04:00-12:00",
    "fasilitas": ["timbangan digital", "QRIS"],
    "promosi": "Gratis 1 ikat bayam untuk belanja Rp50.000"
}' WHERE nama_kios = 'Kios Sayur Segar';

UPDATE kios SET info_tambahan = '{
    "jam_operasional": "05:00-15:00",
    "fasilitas": ["QRIS", "parkir"]
}' WHERE nama_kios = 'Kios Beras Makmur';

UPDATE kios SET info_tambahan = '{
    "jam_operasional": "05:00-14:00",
    "fasilitas": ["timbangan digital"]
}' WHERE nama_kios = 'Kios Bumbu Jaya';

UPDATE kios SET info_tambahan = '{
    "jam_operasional": "04:00-11:00",
    "fasilitas": ["freezer", "QRIS"]
}' WHERE nama_kios = 'Kios Ikan dan Ayam';


ALTER TABLE transaksi
    ADD COLUMN detail_pembayaran JSON NULL;

UPDATE transaksi SET detail_pembayaran =
    JSON_OBJECT('uang_diterima', 50000, 'kembalian', 11000)
WHERE id_transaksi = 101;   -- tunai

UPDATE transaksi SET detail_pembayaran =
    JSON_OBJECT('penyedia', 'QRIS', 'id_referensi', 'QR-20261002-0001', 'status', 'berhasil')
WHERE id_transaksi = 102;   -- qris

SELECT nama_kios, info_tambahan FROM kios;
SELECT id_transaksi, metode_pembayaran, total_bayar, detail_pembayaran FROM transaksi;
