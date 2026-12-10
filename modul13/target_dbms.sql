---create
HSET barang:9001 id_kios 1 nama_barang "Bawang Merah" kategori Sayuran harga 38000 satuan kg stok 25 stok_min 5 tanggal_stok 2026-12-01 spesifikasi ""
SADD kios:1:barang 9001
SADD kategori:sayuran:barang 9001
ZADD idx:nama_barang 0 "bawang merah:9001"
EXPIRE barang:9001 86400
HSET pesanan:201 id_pembeli 3 id_pedagang 1 metode_pembayaran tunai status_pesanan menunggu status_pembayaran belum_bayar total_bayar 39000
HSET pesanan:202 id_pembeli 3 id_pedagang 2 metode_pembayaran qris status_pesanan menunggu status_pembayaran belum_bayar total_bayar 76000
SADD pembeli:3:pesanan_aktif 201 202
EXPIRE pesanan:201 86400
EXPIRE pesanan:202 86400
HSET keranjang:3 1 2 2 1
EXPIRE keranjang:3 604800

---read
HGETALL barang:1
HMGET barang:1 nama_barang harga satuan stok
SMEMBERS kios:1:barang
HGETALL pesanan:201
SMEMBERS pembeli:3:pesanan_aktif
HGETALL keranjang:3
TTL barang:1

---update
HSET barang:9001 harga 45000
HINCRBY barang:9001 stok -2
HGET barang:9001 stok
HSET pesanan:201 status_pesanan dikonfirmasi
HSET pesanan:201 status_pembayaran berhasil
HINCRBY keranjang:3 1 3

---delete
HDEL keranjang:3 2
DEL pesanan:201
SREM pembeli:3:pesanan_aktif 201
DEL barang:9001
SREM kios:1:barang 9001
SREM kategori:sayuran:barang 9001
ZREM idx:nama_barang "bawang merah:9001"
EXISTS barang:9001
EXISTS pesanan:201

---Query Sesuai Workload
-- 1. Ambil harga dan stok lewat key
HMGET barang:1 nama_barang harga stok

-- 2. Daftar barang satu kios tanpa JOIN
SMEMBERS kios:1:barang

-- 3. Pencarian awalan nama (KF-04); ganti "bawang" dengan awalan nama barang pada data
ZRANGEBYLEX idx:nama_barang "[bawang" "[bawang\xff"

-- 4. Pesanan aktif satu pembeli dan batas bayar QRIS 15 menit
SMEMBERS pembeli:3:pesanan_aktif
EXPIRE pesanan:202 900
TTL pesanan:202

-- 5. Kedaluwarsa otomatis
SET uji:ttl "x" EX 20
TTL uji:ttl
-- tunggu 20 detik
GET uji:ttl
