
import mysql.connector
import redis

# 1. Konfigurasi koneksi MySQL
MYSQL = dict(
    host="localhost",
    user="root",
    password="",
    database="modul 11"
)

# Masa berlaku katalog selama 24 jam
TTL_KATALOG = 86400


# 2. Fungsi mengubah data menjadi teks
def teks(v):
    """Ubah nilai MySQL (NULL / bytes / angka) menjadi string untuk Redis."""
    if v is None:
        return ""
    if isinstance(v, (bytes, bytearray)):
        return v.decode("utf-8")
    return str(v)


# 3. Fungsi mengubah nama kategori
def slug(nama):
    """Nama kategori menjadi huruf kecil tanpa spasi."""
    nama = (nama or "tanpa_kategori").strip().lower()
    return nama.replace(" ", "_")


# 4. Menghubungkan MySQL dan Redis
my = mysql.connector.connect(**MYSQL)

r = redis.Redis(
    host="localhost",
    port=6379,
    decode_responses=True
)

cur = my.cursor(dictionary=True)


# 5. Mengambil data barang dan stok terbaru dari MySQL
cur.execute("""
    SELECT b.id_barang, b.id_kios, b.nama_barang, b.kategori,
           b.harga_satuan, b.satuan, b.stok_min, b.spesifikasi,
           s.stok_akhir, s.tanggal AS tanggal_stok
    FROM barang b
    LEFT JOIN stok s ON s.id_stok = (
        SELECT s2.id_stok
        FROM stok s2
        WHERE s2.id_barang = b.id_barang
        ORDER BY s2.tanggal DESC, s2.id_stok DESC
        LIMIT 1
    )
""")

rows = cur.fetchall()


# 6. Membersihkan data katalog lama di Redis
for pola in ("barang:*", "kios:*:barang", "kategori:*:barang"):
    for k in r.scan_iter(pola):
        r.delete(k)

r.delete("idx:nama_barang")


# 7. Memindahkan data MySQL ke Redis
pipe = r.pipeline()

for b in rows:
    key = f"barang:{b['id_barang']}"

    pipe.hset(key, mapping={
        "id_kios": b["id_kios"],
        "nama_barang": b["nama_barang"],
        "kategori": teks(b["kategori"]),
        "harga": int(b["harga_satuan"]),
        "satuan": teks(b["satuan"]),
        "stok": b["stok_akhir"] if b["stok_akhir"] is not None else 0,
        "stok_min": b["stok_min"],
        "tanggal_stok": teks(b["tanggal_stok"]),
        "spesifikasi": teks(b["spesifikasi"]),
    })

    # Memberikan masa berlaku pada data barang
    pipe.expire(key, TTL_KATALOG)

    # Membuat daftar barang berdasarkan kios
    pipe.sadd(
        f"kios:{b['id_kios']}:barang",
        b["id_barang"]
    )

    # Membuat daftar barang berdasarkan kategori
    pipe.sadd(
        f"kategori:{slug(b['kategori'])}:barang",
        b["id_barang"]
    )

    # Membuat indeks pencarian nama barang
    pipe.zadd(
        "idx:nama_barang",
        {f"{b['nama_barang'].lower()}:{b['id_barang']}": 0}
    )

pipe.execute()


# 8. Memberikan masa berlaku pada Set dan indeks
for pola in ("kios:*:barang", "kategori:*:barang"):
    for k in r.scan_iter(pola):
        r.expire(k, TTL_KATALOG)

r.expire("idx:nama_barang", TTL_KATALOG)


# 9. Validasi hasil migrasi
jumlah_key = sum(1 for _ in r.scan_iter("barang:*"))
selisih = 0

for b in rows:
    stok = b["stok_akhir"] if b["stok_akhir"] is not None else 0

    h = r.hmget(
        f"barang:{b['id_barang']}",
        "harga",
        "stok"
    )

    if h != [str(int(b["harga_satuan"])), str(stok)]:
        selisih += 1
        print("Tidak cocok: barang", b["id_barang"], h)


# 10. Menampilkan hasil migrasi
print("Jumlah baris MySQL (barang)    :", len(rows))
print("Jumlah key barang:* di Redis   :", jumlah_key)
print("Jumlah anggota idx:nama_barang :", r.zcard("idx:nama_barang"))
print("Baris dengan harga/stok beda   :", selisih)

print(
    "TTL contoh key (detik)         :",
    r.ttl(f"barang:{rows[0]['id_barang']}") if rows else "-"
)


# 11. Menutup koneksi database
cur.close()
my.close()
