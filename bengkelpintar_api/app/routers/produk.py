from pathlib import Path
from typing import Literal
from uuid import uuid4

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app import auth, config
from app.database import get_db
from app.models_db import Kategori, MutasiStok, Pengguna, Produk
from app.schemas import (
    BATAS_STOK,
    MutasiStokOut,
    PenyesuaianStokRequest,
    ProdukBuat,
    ProdukOut,
    ProdukUbah,
    StokBaruResponse,
)
from app.util import IdPath, ambil_atau_404, ke_wib, nama_sudah_ada, pola_cari, simpan

router = APIRouter(tags=["Produk"])
NAMA_DUPLIKAT = "Nama produk sudah dipakai."
BATAS_UKURAN_FOTO = 5 * 1024 * 1024
TIPE_FOTO = {
    "image/jpeg": ".jpg",
    "image/jpg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
}


def _deteksi_ekstensi_gambar(konten: bytes, content_type: str | None) -> str | None:
    if konten.startswith(b"\xff\xd8\xff"):
        return ".jpg"
    if konten.startswith(b"\x89PNG\r\n\x1a\n"):
        return ".png"
    if len(konten) >= 12 and konten[:4] == b"RIFF" and konten[8:12] == b"WEBP":
        return ".webp"
    if content_type and content_type.lower() in TIPE_FOTO:
        return None
    return None


def _hapus_file_foto_lokal(foto_url: str | None) -> None:
    if not foto_url or not foto_url.startswith("/uploads/produk/"):
        return
    nama_file = Path(foto_url).name
    target = (config.UPLOADS_DIR / "produk" / nama_file).resolve()
    akar = (config.UPLOADS_DIR / "produk").resolve()
    if target.parent == akar and target.is_file():
        target.unlink(missing_ok=True)


def _keluar(produk: Produk) -> ProdukOut:
    return ProdukOut(
        id=produk.id,
        nama=produk.nama,
        kategori_id=produk.kategori_id,
        kategori_nama=produk.kategori.nama,
        harga=produk.harga,
        stok=produk.stok,
        stok_minimum=produk.stok_minimum,
        foto_url=produk.foto_url,
        aktif=produk.aktif,
    )


def _kategori_valid(db: Session, kategori_id: int, wajib_aktif: bool) -> Kategori:
    kategori = db.get(Kategori, kategori_id)
    if kategori is None:
        raise HTTPException(status_code=400, detail="Kategori tidak ditemukan.")
    if wajib_aktif and not kategori.aktif:
        raise HTTPException(status_code=400, detail="Kategori sudah nonaktif.")
    return kategori


@router.get("/produk", response_model=list[ProdukOut])
def daftar_produk(
    q: str | None = None,
    stok: Literal["menipis", "habis"] | None = None,
    _: Pengguna = Depends(auth.pengguna_saat_ini),
    db: Session = Depends(get_db),
):
    kueri = select(Produk).options(joinedload(Produk.kategori)).order_by(Produk.id)
    if q:
        kueri = kueri.where(Produk.nama.ilike(pola_cari(q), escape="\\"))
    if stok == "habis":
        kueri = kueri.where(Produk.stok == 0)
    elif stok == "menipis":
        kueri = kueri.where(Produk.stok > 0, Produk.stok <= Produk.stok_minimum)
    return [_keluar(p) for p in db.scalars(kueri).all()]


@router.get("/produk/{produk_id}", response_model=ProdukOut)
def detail_produk(
    produk_id: IdPath,
    _: Pengguna = Depends(auth.pengguna_saat_ini),
    db: Session = Depends(get_db),
):
    produk = db.scalar(
        select(Produk).options(joinedload(Produk.kategori)).where(Produk.id == produk_id)
    )
    if produk is None:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan.")
    return _keluar(produk)


@router.post("/produk", response_model=ProdukOut, status_code=201)
def tambah_produk(
    data: ProdukBuat,
    admin: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    _kategori_valid(db, data.kategori_id, wajib_aktif=data.aktif)
    if nama_sudah_ada(db, Produk, Produk.nama, data.nama):
        raise HTTPException(status_code=409, detail=NAMA_DUPLIKAT)
    produk = Produk(
        nama=data.nama,
        kategori_id=data.kategori_id,
        harga=data.harga,
        stok=data.stok,
        stok_minimum=data.stok_minimum,
        foto_url=data.foto_url or None,
        aktif=data.aktif,
    )
    db.add(produk)
    db.flush()
    if data.stok > 0:
        db.add(
            MutasiStok(
                produk_id=produk.id,
                jumlah=data.stok,
                alasan="Stok awal",
                pengguna_id=admin.id,
            )
        )
    simpan(db, NAMA_DUPLIKAT)
    return _keluar(produk)


@router.put("/produk/{produk_id}", response_model=ProdukOut)
def ubah_produk(
    produk_id: IdPath,
    data: ProdukUbah,
    _: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    produk = ambil_atau_404(db, Produk, produk_id, "Produk tidak ditemukan.")
    _kategori_valid(
        db,
        data.kategori_id,
        wajib_aktif=data.aktif or data.kategori_id != produk.kategori_id,
    )
    if nama_sudah_ada(db, Produk, Produk.nama, data.nama, kecuali_id=produk.id):
        raise HTTPException(status_code=409, detail=NAMA_DUPLIKAT)
    produk.nama = data.nama
    produk.kategori_id = data.kategori_id
    produk.harga = data.harga
    produk.stok_minimum = data.stok_minimum
    if "foto_url" in data.model_fields_set:
        produk.foto_url = data.foto_url or None
    produk.aktif = data.aktif
    simpan(db, NAMA_DUPLIKAT)
    db.refresh(produk)
    return _keluar(produk)


@router.post("/produk/{produk_id}/foto", response_model=ProdukOut)
async def unggah_foto_produk(
    produk_id: IdPath,
    file: UploadFile = File(...),
    _: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    produk = db.scalar(
        select(Produk).options(joinedload(Produk.kategori)).where(Produk.id == produk_id)
    )
    if produk is None:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan.")
    konten = await file.read(BATAS_UKURAN_FOTO + 1)
    if not konten:
        raise HTTPException(status_code=400, detail="File foto kosong.")
    if len(konten) > BATAS_UKURAN_FOTO:
        raise HTTPException(status_code=400, detail="Ukuran foto maksimal 5 MB.")
    ekstensi = _deteksi_ekstensi_gambar(konten, file.content_type)
    if ekstensi is None:
        raise HTTPException(
            status_code=400,
            detail="Format foto harus JPG, PNG, atau WebP.",
        )
    direktori = config.UPLOADS_DIR / "produk"
    direktori.mkdir(parents=True, exist_ok=True)
    nama_file = f"produk_{produk.id}_{uuid4().hex[:12]}{ekstensi}"
    (direktori / nama_file).write_bytes(konten)
    foto_lama = produk.foto_url
    produk.foto_url = f"/uploads/produk/{nama_file}"
    db.commit()
    db.refresh(produk)
    _hapus_file_foto_lokal(foto_lama)
    return _keluar(produk)


@router.post("/produk/{produk_id}/foto/hapus", response_model=ProdukOut)
def hapus_foto_produk(
    produk_id: IdPath,
    _: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    produk = db.scalar(
        select(Produk).options(joinedload(Produk.kategori)).where(Produk.id == produk_id)
    )
    if produk is None:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan.")
    foto_lama = produk.foto_url
    produk.foto_url = None
    db.commit()
    db.refresh(produk)
    _hapus_file_foto_lokal(foto_lama)
    return _keluar(produk)


@router.post("/produk/{produk_id}/stok", response_model=StokBaruResponse)
def sesuaikan_stok(
    produk_id: IdPath,
    data: PenyesuaianStokRequest,
    admin: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    produk = db.scalar(select(Produk).where(Produk.id == produk_id).with_for_update())
    if produk is None:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan.")
    stok_baru = produk.stok + data.jumlah
    if stok_baru < 0:
        raise HTTPException(
            status_code=409,
            detail=f"Stok tidak boleh negatif. Stok saat ini {produk.stok}.",
        )
    if stok_baru > BATAS_STOK:
        raise HTTPException(
            status_code=409,
            detail=f"Stok melebihi batas {BATAS_STOK}. Stok saat ini {produk.stok}.",
        )
    produk.stok = stok_baru
    db.add(
        MutasiStok(
            produk_id=produk.id,
            jumlah=data.jumlah,
            alasan=data.alasan,
            pengguna_id=admin.id,
        )
    )
    db.commit()
    return StokBaruResponse(stok_baru=stok_baru)


@router.get("/produk/{produk_id}/mutasi", response_model=list[MutasiStokOut])
def riwayat_mutasi(
    produk_id: IdPath,
    _: Pengguna = Depends(auth.hanya_admin),
    db: Session = Depends(get_db),
):
    ambil_atau_404(db, Produk, produk_id, "Produk tidak ditemukan.")
    baris = db.execute(
        select(MutasiStok, Pengguna.nama)
        .join(Pengguna, Pengguna.id == MutasiStok.pengguna_id)
        .where(MutasiStok.produk_id == produk_id)
        .order_by(MutasiStok.waktu.desc(), MutasiStok.id.desc())
    ).all()
    return [
        MutasiStokOut(
            id=m.id,
            produk_id=m.produk_id,
            jumlah=m.jumlah,
            alasan=m.alasan,
            waktu=ke_wib(m.waktu),
            dibuat_oleh=nama,
        )
        for m, nama in baris
    ]
