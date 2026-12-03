# BengkelPintar
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Sistem aplikasi diagnosis kerusakan & kasir (POS) bengkel sepeda motor injeksi. Terdiri dari aplikasi mobile Android (Flutter), server REST API (FastAPI + PostgreSQL), dan modul pelatihan model Random Forest.

> ⚠️ Status penelitian — baca dulu. Model Random Forest dilatih dari dataset sintetis (1.080 baris, belum diverifikasi mekanik). Akurasi yang tercatat (±81,8% pada data uji) hanya mengukur seberapa baik model menebak ulang data buatan, bukan kemampuan mendiagnosis motor sungguhan. Hasil diagnosis aplikasi ini bersifat perkiraan, bukan pengganti pemeriksaan mekanik.

---

## Deskripsi Singkat

BengkelPintar membantu bengkel motor dalam dua hal:

1. Diagnosis — mekanik memilih gejala yang dialami motor (mis. "mesin sulit dihidupkan", "tarikan berat"), lalu sistem memberi kerusakan paling mungkin beserta tingkat keyakinan, urgensi, solusi, komponen/jasa terkait, dan estimasi biaya.
2. Kasir (POS) — katalog produk & jasa, draft transaksi, finalisasi, nota/struk (PDF), manajemen stok, dan laporan penjualan.

### Fitur utama

| Area | Fitur |
|---|---|
| Diagnosis | Pilih gejala → prediksi kerusakan + persentase keyakinan, "kemungkinan lain", urgensi, estimasi biaya, riwayat, statistik |
| POS | Katalog produk (dengan foto), jasa, draft transaksi, finalisasi, nota PDF, mutasi stok |
| Laporan | Laporan penjualan, statistik diagnosis (grafik) |
| Admin | Kelola pengguna, kategori, data master gejala & kerusakan, pengaturan bengkel, reset password |
| Keamanan | Login JWT, peran `admin` / `mekanik`, API key, hash password bcrypt |

### Arsitektur

```
┌──────────────────────┐   HTTP + X-API-Key + JWT   ┌──────────────────────┐    ┌────────────┐
│  bengkelpintar       │ ─────────────────────────► │  bengkelpintar_api   │───►│ PostgreSQL │
│  Flutter (Android)   │                            │  FastAPI + SQLAlchemy│    └────────────┘
└──────────────────────┘                            │  └─ classifier (RF / │
                                                    │     aturan tiruan)   │
                                                    └──────────▲───────────┘
                                                               │ rf_model.pkl + model_meta.json
                                                    ┌──────────┴───────────┐
                                                    │ bengkelpintar_backend│
                                                    │ (pelatihan model ML) │
                                                    └──────────────────────┘
```

### Struktur repositori

```
.
├── bengkelpintar/           # Aplikasi mobile Flutter
│   ├── lib/main.dart        #   entry point MODE MOCK (data lokal, tanpa server)
│   ├── lib/main_api.dart    #   entry point MODE API (terhubung ke FastAPI)
│   └── assets/mock/         #   data contoh untuk mode mock
├── bengkelpintar_api/       # Server REST API (satu-satunya server)
│   ├── app/                 #   routers, schemas, models DB, service diagnosis
│   ├── scripts/             #   backup & restore database
│   ├── tests/               #   pengujian pytest
│   ├── seed.py              #   inisialisasi tabel + data awal
│   └── .env.example
└── bengkelpintar_backend/   # Pelatihan & evaluasi model (BUKAN server)
    ├── dataset/             #   dataset sintetis v3 + skrip pembuatnya
    ├── training/            #   train_model.py, cek_kecocokan.py, hasil evaluasi
    └── models_pengembangan/ #   rf_model.pkl + model_meta.json
```

### Teknologi

- Mobile: Flutter / Dart, `provider`, `shared_preferences`, `fl_chart`, `pdf` + `printing`, `image_picker`
- API: Python, FastAPI, Uvicorn, SQLAlchemy 2, PostgreSQL (`psycopg`), PyJWT, bcrypt
- ML: scikit-learn (Random Forest), NumPy, joblib

---

## Prasyarat

| Kebutuhan | Keterangan |
|---|---|
| Flutter SDK | Versi yang memenuhi `environment.sdk` di `bengkelpintar/pubspec.yaml` |
| Android Studio / perangkat Android | Emulator atau HP dengan USB debugging |
| Python | 3.11+ |
| PostgreSQL | 15+ |
| Git | Untuk clone repositori |

---

## Cara Menjalankan

Ada dua jalur. Jalur A paling cepat (tanpa server) untuk melihat tampilan & alur aplikasi. Jalur B menjalankan sistem lengkap.

### Jalur A — Aplikasi saja (mode mock, tanpa server)

```bash
git clone https://github.com/ennuiii-starlium/bengkel-pintar
cd bengkel-pintar/bengkelpintar
```

```bash
flutter pub get
flutter devices        # pastikan emulator / HP terdeteksi
flutter run            # memakai lib/main.dart (data mock)
```

Akun mock

| Peran | Username | Password |
|---|---|---|
| Admin | `admin` | `admin123` |
| Mekanik | `budi` | `budi123` |
| Mekanik | `rina` | `rina123` |

Simulasi server gagal: Profil → Alamat Server → Simulasikan server gagal.

### Jalur B — Sistem lengkap (aplikasi + API + database)

#### 1. Siapkan database PostgreSQL

```sql
CREATE DATABASE bengkelpintar;
CREATE USER bengkel_app WITH ENCRYPTED PASSWORD 'GANTI_DENGAN_PASSWORD_KUAT';
GRANT ALL PRIVILEGES ON DATABASE bengkelpintar TO bengkel_app;
\c bengkelpintar
GRANT ALL ON SCHEMA public TO bengkel_app;
```

(Opsional, untuk pengujian) buat juga database kosong terpisah `bengkelpintar_test`.

#### 2. Jalankan API

```powershell
cd bengkelpintar_api
python -m venv .venv
.venv\Scripts\Activate.ps1          # Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
copy .env.example .env              # Linux/macOS: cp .env.example .env
```

Edit `.env`:

```ini
DATABASE_URL=postgresql+psycopg://bengkel_app:GANTI_PASSWORD@localhost:5432/bengkelpintar
JWT_SECRET=<acak, minimal 32 karakter>
API_KEY=<kunci acak untuk aplikasi mobile>
MODEL_DIR=../bengkelpintar_backend/models_pengembangan
TEST_DATABASE_URL=postgresql+psycopg://bengkel_app:GANTI_PASSWORD@localhost:5432/bengkelpintar_test
```

Buat nilai acak, contoh: `python -c "import secrets; print(secrets.token_hex(32))"`

Isi tabel & data awal, lalu jalankan server:

```powershell
python seed.py
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

- `--host 0.0.0.0` diperlukan agar HP di jaringan Wi-Fi yang sama dapat mengakses server.
- Izinkan port TCP 8000 di firewall. Jangan membuka port PostgreSQL (5432) ke jaringan.
- Cek: `http://localhost:8000/health` → `{"status":"ok", ...}`. Dokumentasi interaktif: `http://localhost:8000/docs`.

Password awal (seed): `admin/admin123`, `budi/budi123`, `rina/rina123`. Untuk mengubahnya sebelum seeding, isi `SEED_PASSWORD_ADMIN`, `SEED_PASSWORD_BUDI`, `SEED_PASSWORD_RINA` di `.env`. Ganti semua password bawaan jika server dapat diakses orang lain.

> Model diagnosis: jika `MODEL_DIR` menunjuk folder yang berisi `rf_model.pkl` dan `model_meta.json`, API memakai model Random Forest; jika tidak ada atau gagal dimuat, API otomatis memakai *aturan tiruan* (bobot manual, bukan hasil pelatihan). Keduanya tidak divalidasi mekanik.

#### 3. Jalankan aplikasi Flutter terhubung ke API

Gunakan entry point `main_api.dart` dan isi `API_BASE_URL` serta `API_KEY` (harus sama dengan `.env` server):

```powershell
cd bengkelpintar
flutter pub get

# Emulator Android (10.0.2.2 = localhost laptop)
flutter run -t lib/main_api.dart --dart-define=API_KEY=<API_KEY_DI_ENV>

# HP fisik (satu Wi-Fi dengan laptop; ganti dengan IP laptop)
flutter run -t lib/main_api.dart `
  --dart-define=API_BASE_URL=http://192.168.1.10:8000 `
  --dart-define=API_KEY=<API_KEY_DI_ENV>
```

Alamat server juga bisa diubah dari dalam aplikasi lewat layar Alamat Server.

Build APK

```powershell
# Debug
flutter build apk --debug -t lib/main_api.dart --dart-define=API_BASE_URL=http://192.168.1.10:8000 --dart-define=API_KEY=<API_KEY>

# Rilis (server produksi dengan HTTPS)
flutter build apk --release -t lib/main_api.dart --dart-define=API_BASE_URL=https://api.contoh.com --dart-define=API_KEY=<API_KEY>
```

APK: `build/app/outputs/flutter-apk/`.

---

## Melatih Ulang Model (opsional)

```powershell
cd bengkelpintar_backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python training\train_model.py        # keluaran: models_pengembangan\ + laporan di training\hasil\
python -m pytest -q
```

Opsi: `--cari-parameter`, `--porsi-uji 0.2`, `--seed 42`, `--dataset <berkas>`, `--keluaran <folder>`.

- Versi `scikit-learn` dan `numpy` di `bengkelpintar_backend/requirements.txt` harus sama persis dengan `bengkelpintar_api/requirements.txt`, karena berkas `.pkl` sensitif terhadap versi.
- Skrip menolak menyimpan model dari data sintetis ke folder `models` kecuali memakai `--izinkan-sintetis`.
- Untuk memastikan kode gejala/kerusakan model cocok dengan database, gunakan `training/cek_kecocokan.py` (lihat `bengkelpintar_backend/README.md`).

---

## Pengujian

```powershell
# API (butuh TEST_DATABASE_URL yang BERBEDA dari DATABASE_URL; jika kosong, tes akan di-skip)
cd bengkelpintar_api
python -m pytest -q

# Aplikasi Flutter
cd bengkelpintar
flutter test
```

> Tes API melakukan `drop_all` pada database uji. Jangan arahkan `TEST_DATABASE_URL` ke data yang penting.

---

## Ringkasan Endpoint API

Semua endpoint (kecuali `/health`) memerlukan header `X-API-Key`; endpoint terproteksi juga memerlukan `Authorization: Bearer <token>`. Operasi tulis pada data master & pengguna dibatasi untuk peran `admin`.

| Kelompok | Endpoint |
|---|---|
| Dasar & auth | `GET /health`, `POST /auth/login`, `GET /auth/me`, `POST /auth/ganti-password` |
| Diagnosis | `POST /diagnosis/predict`, `GET /diagnosis/riwayat`, `GET /diagnosis/riwayat/{id}`, `GET /diagnosis/statistik` |
| Produk & stok | `/produk` (CRUD), `/produk/{id}/foto`, `/produk/{id}/stok`, `/produk/{id}/mutasi` |
| Transaksi | `/transaksi` (CRUD), `/transaksi/{id}/finalisasi`, `/transaksi/{id}/nota` |
| Master data | `/kategori`, `/jasa`, `/gejala`, `/kerusakan`, `/pengguna`, `/pengaturan-bengkel` |
| Laporan | `GET /laporan/penjualan` |

Detail lengkap tersedia di `/docs` saat server berjalan.

---

## Backup, Restore, dan Deployment

```bash
python scripts/backup.py                                   # simpan ke backups/
python scripts/restore.py backups/<berkas>.sql             # tambah --dbname / -y bila perlu
```

Skrip `.ps1` dan `.sh` juga tersedia di folder `scripts/`. Panduan deployment VPS (systemd, Nginx, HTTPS Let's Encrypt, cron backup) ada di `bengkelpintar_api/README.md`.

---

## Keterbatasan yang Diketahui

- Dataset pelatihan sintetis; model belum divalidasi data/mekanik nyata.
- Dataset memakai label tunggal `motor_injeksi`; kerusakan khusus CVT (K2–K4) hanya relevan untuk motor matic.
- Aplikasi ditargetkan untuk Android; platform lain belum diuji.

---

## Keamanan

- Jangan commit file `.env`, kunci API, atau password. `.env` sudah ada di `.gitignore`.
- Ganti seluruh password bawaan dan gunakan `JWT_SECRET` serta `API_KEY` acak pada setiap lingkungan.
- Gunakan HTTPS di produksi; batasi akses jaringan ke PostgreSQL.
- `API_KEY` yang di-*compile* ke APK dapat diekstrak; perlakukan sebagai pembatas dasar, bukan satu-satunya lapisan keamanan.

## Lisensi

Proyek ini dilisensikan di bawah [Lisensi MIT](LICENSE). Anda bebas menggunakan, menyalin, mengubah, dan mendistribusikan kode ini, selama menyertakan pemberitahuan hak cipta dan teks lisensi pada salinannya. Perangkat lunak disediakan "apa adanya", tanpa jaminan apa pun.

Font Plus Jakarta Sans dan Poppins di `bengkelpintar/assets/fonts/` tetap berlisensi SIL OFL (lihat `OFL.txt` di folder tersebut).