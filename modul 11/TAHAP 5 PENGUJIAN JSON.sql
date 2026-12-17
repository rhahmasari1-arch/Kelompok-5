
SELECT nama_barang, JSON_EXTRACT(spesifikasi, '$.asal') AS asal FROM barang;
SELECT nama_barang, JSON_EXTRACT(spesifikasi, '$.merek') AS merek FROM barang;
SELECT nama_barang, JSON_EXTRACT(spesifikasi, '$.potongan') AS potongan FROM barang;


SELECT nama_barang, harga_satuan, satuan
FROM barang
WHERE JSON_UNQUOTE(JSON_EXTRACT(spesifikasi, '$.asal')) = 'Magetan';


SELECT nama_barang, harga_satuan
FROM barang
WHERE JSON_CONTAINS(spesifikasi, 'true', '$.organik');


SELECT nama_barang, kategori
FROM barang
WHERE JSON_CONTAINS(spesifikasi, 'true', '$.halal');


UPDATE barang
SET spesifikasi = JSON_SET(spesifikasi, '$.kesegaran', 'panen kemarin')
WHERE nama_barang = 'Bayam';

SELECT nama_barang, JSON_EXTRACT(spesifikasi, '$.kesegaran') AS kesegaran
FROM barang
WHERE nama_barang = 'Bayam';

UPDATE barang
SET spesifikasi = JSON_SET(spesifikasi, '$.promo', 'Diskon 10% sebelum jam 08.00')
WHERE nama_barang = 'Wortel';

SELECT nama_barang, spesifikasi FROM barang WHERE nama_barang = 'Wortel';


UPDATE barang
SET spesifikasi = JSON_REMOVE(spesifikasi, '$.promo')
WHERE nama_barang = 'Wortel';

SELECT nama_barang, spesifikasi FROM barang;


SELECT nama_barang, harga_satuan, spesifikasi
FROM barang
WHERE JSON_UNQUOTE(JSON_EXTRACT(spesifikasi, '$.asal')) = 'Magetan';


SELECT JSON_OBJECT(
    'nama', 'Pak Joko',
    'kios', 'Kios Sayur Segar',
    'pasar', 'Pasar Sleko'
) AS data_pedagang;

SELECT JSON_ARRAY('Sayuran', 'Sembako', 'Bumbu', 'Ikan', 'Daging') AS kategori_barang;

SELECT JSON_VALID('{"pasar":"Pasar Sleko","buka":true}') AS json_valid;

SELECT nama_barang, JSON_LENGTH(spesifikasi) AS jumlah_atribut FROM barang;


SELECT nama_kios,
       JSON_UNQUOTE(JSON_EXTRACT(info_tambahan, '$.jam_operasional')) AS jam_operasional
FROM kios;


SELECT nama_kios
FROM kios
WHERE JSON_CONTAINS(info_tambahan, '"QRIS"', '$.fasilitas');


UPDATE kios
SET info_tambahan = JSON_SET(info_tambahan, '$.jam_operasional', '04:00-13:00')
WHERE nama_kios = 'Kios Sayur Segar';


UPDATE kios
SET info_tambahan = JSON_SET(info_tambahan, '$.promosi', 'Beras 5kg gratis ongkos angkut')
WHERE nama_kios = 'Kios Beras Makmur';

UPDATE kios
SET info_tambahan = JSON_REMOVE(info_tambahan, '$.promosi')
WHERE nama_kios = 'Kios Beras Makmur';

SELECT nama_kios, info_tambahan FROM kios;


SELECT id_transaksi, total_bayar
FROM transaksi
WHERE JSON_UNQUOTE(JSON_EXTRACT(detail_pembayaran, '$.status')) = 'berhasil';


SELECT id_transaksi, total_bayar,
       JSON_EXTRACT(detail_pembayaran, '$.kembalian') AS kembalian
FROM transaksi
WHERE metode_pembayaran = 'tunai';


UPDATE transaksi
SET detail_pembayaran = JSON_SET(detail_pembayaran, '$.catatan', 'dikonfirmasi pedagang')
WHERE id_transaksi = 102;

UPDATE transaksi
SET detail_pembayaran = JSON_REMOVE(detail_pembayaran, '$.catatan')
WHERE id_transaksi = 102;

SELECT id_transaksi, detail_pembayaran FROM transaksi;
