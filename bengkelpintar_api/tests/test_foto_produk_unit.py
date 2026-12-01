from app.routers.produk import _deteksi_ekstensi_gambar, _hapus_file_foto_lokal
from app.schemas import ProdukBuat, ProdukOut, ProdukUbah


def test_deteksi_ekstensi_gambar_valid_dan_tidak_valid():
    assert _deteksi_ekstensi_gambar(b"\xff\xd8\xff\xe0abc", "image/jpeg") == ".jpg"
    assert _deteksi_ekstensi_gambar(b"\x89PNG\r\n\x1a\n1234", "image/png") == ".png"
    assert _deteksi_ekstensi_gambar(b"RIFF1234WEBPxxxx", "image/webp") == ".webp"
    assert _deteksi_ekstensi_gambar(b"plain text", "text/plain") is None
    assert _deteksi_ekstensi_gambar(b"fake png", "image/png") is None


def test_skema_produk_mendukung_foto_url_opsional():
    buat = ProdukBuat(nama="Busi", kategori_id=1, harga=25000)
    assert buat.foto_url is None

    ubah_tanpa_foto = ProdukUbah(
        nama="Busi", kategori_id=1, harga=25000, stok_minimum=2, aktif=True
    )
    assert "foto_url" not in ubah_tanpa_foto.model_fields_set

    keluar = ProdukOut(
        id=1,
        nama="Busi",
        kategori_id=1,
        kategori_nama="Pengapian",
        harga=25000,
        stok=4,
        stok_minimum=2,
        foto_url="/uploads/produk/produk_1_abc.jpg",
        aktif=True,
    )
    assert keluar.foto_url == "/uploads/produk/produk_1_abc.jpg"


def test_hapus_file_foto_lokal_aman_terhadap_path_traversal(tmp_path, monkeypatch):
    from app import config

    monkeypatch.setattr(config, "UPLOADS_DIR", tmp_path)
    produk_dir = tmp_path / "produk"
    produk_dir.mkdir(parents=True)
    sah = produk_dir / "produk_1_ok.png"
    sah.write_bytes(b"ok")
    luar = tmp_path / "rahasia.txt"
    luar.write_bytes(b"jangan hapus")

    _hapus_file_foto_lokal("/uploads/produk/produk_1_ok.png")
    assert not sah.exists()

    _hapus_file_foto_lokal("/uploads/produk/../rahasia.txt")
    assert luar.exists()
