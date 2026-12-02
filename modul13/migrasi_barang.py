import mysql.connector
import redis

MYSQL = dict(
    host="localhost",
    user="root",
    password="",          # sesuaikan dengan password MySQL
    database="modul 11"    # sesuaikan dengan nama database sumber
)
TTL_KATALOG = 86400  # katalog harian: kedaluwarsa 24 jam


def teks(v):
    """Ubah nilai MySQL (NULL / bytes / angka) menjadi string untuk Redis."""
    if v is None:
        return ""
    if isinstance(v, (bytes, bytearray)):
        return v.decode("utf-8")
    return str(v)


def slug(nama):
    """Nama kategori -> bagian key Redis (huruf kecil, tanpa spasi)."""
    nama = (nama or "tanpa_kategori").strip().lower()
    return nama.replace(" ", "_")


# Koneksi ke MySQL dan Redis
my = mysql.connector.connect(**MYSQL)
r = redis.Redis(host="localhost", port=6379, decode_responses=True)

cur = my.cursor(dictionary=True)

# Stok saat ini = baris stok dengan tanggal terbaru untuk tiap barang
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

# Bersihkan key katalog lama supaya migrasi bisa diulang dengan hasil sama
for pola in ("barang:*", "kios:*:barang", "kategori:*:barang"):
    for k in r.scan_iter(pola):
        r.delete(k)
r.delete("idx:nama_barang")

pipe = r.pipeline()
for b in rows:
    key = f"barang:{b['id_barang']}"
    pipe.hset(key, mapping={
        "id_kios": b["id_kios"],
        "nama_barang": b["nama_barang"],
        "kategori": teks(b["kategori"]),
        "harga": int(b["harga_satuan"]),  # DECIMAL -> angka bulat (rupiah)
        "satuan": teks(b["satuan"]),
        "stok": b["stok_akhir"] if b["stok_akhir"] is not None else 0,
        "stok_min": b["stok_min"],
        "tanggal_stok": teks(b["tanggal_stok"]),
        "spesifikasi": teks(b["spesifikasi"]),  # JSON disimpan sebagai string
    })
    pipe.expire(key, TTL_KATALOG)
    pipe.sadd(f"kios:{b['id_kios']}:barang", b["id_barang"])
    pipe.sadd(f"kategori:{slug(b['kategori'])}:barang", b["id_barang"])
    pipe.zadd(
        "idx:nama_barang",
        {f"{b['nama_barang'].lower()}:{b['id_barang']}": 0}
    )

pipe.execute()

# Masa berlaku untuk Set dan indeks (ikut kedaluwarsa bersama katalog)
for pola in ("kios:*:barang", "kategori:*:barang"):
    for k in r.scan_iter(pola):
        r.expire(k, TTL_KATALOG)
r.expire("idx:nama_barang", TTL_KATALOG)

# Validasi
jumlah_key = sum(1 for _ in r.scan_iter("barang:*"))
selisih = 0
for b in rows:
    stok = b["stok_akhir"] if b["stok_akhir"] is not None else 0
    h = r.hmget(f"barang:{b['id_barang']}", "harga", "stok")
    if h != [str(int(b["harga_satuan"])), str(stok)]:
        selisih += 1
        print("Tidak cocok: barang", b["id_barang"], h)

print("Jumlah baris MySQL (barang) :", len(rows))
print("Jumlah key barang:* di Redis :", jumlah_key)
print("Jumlah anggota idx:nama_barang:", r.zcard("idx:nama_barang"))
print("Baris dengan harga/stok beda :", selisih)
print(
    "TTL contoh key (detik)       :",
    r.ttl(f"barang:{rows[0]['id_barang']}") if rows else "-"
)

cur.close()
my.close()
