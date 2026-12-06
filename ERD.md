# ERD Database Rental Mobil (Pengguna: Z)

Database: `rental_mobil_z` — charset `utf8mb4`, collation `utf8mb4_unicode_ci`, seluruh tabel `ENGINE=InnoDB`.

## Daftar tabel

| Tabel | Fungsi | Jumlah baris contoh |
|---|---|---|
| `pelanggan` | Data penyewa mobil | 10 |
| `mobil` | Armada yang disewakan beserta tarif harian | 10 |
| `sopir` | Data pengemudi yang dapat ditugaskan | 10 |
| `sewa` | Transaksi penyewaan utama | 10 |
| `sewa_mobil` | Tabel penghubung sewa dengan mobil (many-to-many) | 12 |
| `pembayaran` | Pembayaran atas sewa | 10 |
| `denda` | Denda atas sewa | 10 |

## Detail kolom, tipe, dan kunci

### pelanggan
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_pelanggan | INT UNSIGNED AUTO_INCREMENT | PK | ID penyewa |
| nama | VARCHAR(100) | | Nama penyewa |
| no_telepon | VARCHAR(20) | UNIQUE | Nomor telepon |
| alamat | VARCHAR(255) | | Alamat |
| no_sim | VARCHAR(30) | UNIQUE | Nomor SIM |
| tanggal_daftar | DATE | | Tanggal pendaftaran |

### mobil
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_mobil | INT UNSIGNED AUTO_INCREMENT | PK | ID mobil |
| plat_nomor | VARCHAR(15) | UNIQUE | Nomor plat |
| merk | VARCHAR(50) | | Merk mobil |
| model | VARCHAR(50) | | Model mobil |
| tahun | SMALLINT UNSIGNED | | Tahun pembuatan |
| tarif_harian | DECIMAL(12,2) | | Tarif per hari |
| status | ENUM('tersedia','disewa','servis') | | Status armada |

### sopir
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_sopir | INT UNSIGNED AUTO_INCREMENT | PK | ID sopir |
| nama | VARCHAR(100) | | Nama sopir |
| no_sim | VARCHAR(30) | UNIQUE | Nomor SIM |
| tarif_harian | DECIMAL(12,2) | | Tarif per hari |
| status | ENUM('aktif','nonaktif') | | Status ketersediaan |

### sewa
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_sewa | INT UNSIGNED AUTO_INCREMENT | PK | ID transaksi sewa |
| id_pelanggan | INT UNSIGNED | FK -> pelanggan(id_pelanggan) | Penyewa |
| id_sopir | INT UNSIGNED NULL | FK -> sopir(id_sopir) | Sopir, boleh kosong |
| tanggal_sewa | DATE | | Tanggal mulai sewa |
| tanggal_kembali | DATE | | Tanggal pengembalian (rencana) |
| tanggal_kembali_aktual | DATE NULL | | Tanggal pengembalian sebenarnya |
| status | ENUM('dipesan','berjalan','selesai','batal') | | Status sewa |
| total_biaya | DECIMAL(12,2) | | Total biaya mobil + sopir |

### sewa_mobil
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_sewa_mobil | INT UNSIGNED AUTO_INCREMENT | PK | ID detail sewa mobil |
| id_sewa | INT UNSIGNED | FK -> sewa(id_sewa), UNIQUE bersama id_mobil | Transaksi sewa |
| id_mobil | INT UNSIGNED | FK -> mobil(id_mobil), UNIQUE bersama id_sewa | Mobil yang disewa |
| tarif_harian | DECIMAL(12,2) | | Tarif saat transaksi |
| subtotal | DECIMAL(12,2) | | Tarif harian dikali jumlah hari |

### pembayaran
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_pembayaran | INT UNSIGNED AUTO_INCREMENT | PK | ID pembayaran |
| id_sewa | INT UNSIGNED | FK -> sewa(id_sewa) | Transaksi sewa |
| tanggal_bayar | DATETIME | | Waktu pembayaran |
| metode | ENUM('tunai','transfer','kartu','e_wallet') | | Metode pembayaran |
| jumlah | DECIMAL(12,2) | | Jumlah bayar |
| status | ENUM('pending','lunas','gagal') | | Status pembayaran |

### denda
| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| id_denda | INT UNSIGNED AUTO_INCREMENT | PK | ID denda |
| id_sewa | INT UNSIGNED | FK -> sewa(id_sewa) | Transaksi sewa |
| jenis | ENUM('terlambat','kerusakan','bahan_bakar','lainnya') | | Jenis denda |
| jumlah | DECIMAL(12,2) | | Nominal denda |
| keterangan | VARCHAR(255) | | Penjelasan denda |

## Relasi dan aksi foreign key

| Relasi | Kardinalitas | Foreign key | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| pelanggan -> sewa | one-to-many | sewa.id_pelanggan | CASCADE | RESTRICT |
| sopir -> sewa | one-to-many (nullable) | sewa.id_sopir | CASCADE | SET NULL |
| sewa -> sewa_mobil -> mobil | many-to-many | sewa_mobil.id_sewa, sewa_mobil.id_mobil | CASCADE, CASCADE | CASCADE, RESTRICT |
| sewa -> pembayaran | one-to-many | pembayaran.id_sewa | CASCADE | CASCADE |
| sewa -> denda | one-to-many | denda.id_sewa | CASCADE | CASCADE |

Relasi many-to-many terwujud lewat `sewa_mobil`: satu `sewa` dapat memuat beberapa `mobil`, dan satu `mobil` dapat muncul di beberapa `sewa` (misalnya mobil id 1 di sewa 1 dan sewa 9).

## Diagram

```mermaid
erDiagram
    pelanggan ||--o{ sewa : "melakukan"
    sopir ||--o{ sewa : "ditugaskan"
    sewa ||--o{ sewa_mobil : "memuat"
    mobil ||--o{ sewa_mobil : "disewa"
    sewa ||--o{ pembayaran : "dibayar"
    sewa ||--o{ denda : "dikenai"
```
