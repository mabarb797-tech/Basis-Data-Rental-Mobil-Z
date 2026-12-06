-- Skrip database rental mobil untuk pengguna Z (MySQL 8 / MariaDB 10.4+)
CREATE DATABASE IF NOT EXISTS rental_mobil_z
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE rental_mobil_z;

-- Tabel pelanggan menyimpan data penyewa mobil
CREATE TABLE pelanggan (
  id_pelanggan INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama VARCHAR(100) NOT NULL,
  no_telepon VARCHAR(20) NOT NULL,
  alamat VARCHAR(255) NOT NULL,
  no_sim VARCHAR(30) NOT NULL,
  tanggal_daftar DATE NOT NULL,
  PRIMARY KEY (id_pelanggan),
  UNIQUE KEY uq_pelanggan_no_telepon (no_telepon),
  UNIQUE KEY uq_pelanggan_no_sim (no_sim)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel mobil menyimpan armada yang disewakan
CREATE TABLE mobil (
  id_mobil INT UNSIGNED NOT NULL AUTO_INCREMENT,
  plat_nomor VARCHAR(15) NOT NULL,
  merk VARCHAR(50) NOT NULL,
  model VARCHAR(50) NOT NULL,
  tahun SMALLINT UNSIGNED NOT NULL,
  tarif_harian DECIMAL(12,2) NOT NULL,
  status ENUM('tersedia','disewa','servis') NOT NULL DEFAULT 'tersedia',
  PRIMARY KEY (id_mobil),
  UNIQUE KEY uq_mobil_plat_nomor (plat_nomor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel sopir menyimpan data pengemudi yang dapat ditugaskan
CREATE TABLE sopir (
  id_sopir INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama VARCHAR(100) NOT NULL,
  no_sim VARCHAR(30) NOT NULL,
  tarif_harian DECIMAL(12,2) NOT NULL,
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (id_sopir),
  UNIQUE KEY uq_sopir_no_sim (no_sim)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel sewa menyimpan transaksi penyewaan utama
CREATE TABLE sewa (
  id_sewa INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_pelanggan INT UNSIGNED NOT NULL,
  id_sopir INT UNSIGNED NULL,
  tanggal_sewa DATE NOT NULL,
  tanggal_kembali DATE NOT NULL,
  tanggal_kembali_aktual DATE NULL,
  status ENUM('dipesan','berjalan','selesai','batal') NOT NULL DEFAULT 'dipesan',
  total_biaya DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (id_sewa),
  KEY idx_sewa_pelanggan (id_pelanggan),
  KEY idx_sewa_sopir (id_sopir),
  CONSTRAINT fk_sewa_pelanggan FOREIGN KEY (id_pelanggan)
    REFERENCES pelanggan (id_pelanggan)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_sewa_sopir FOREIGN KEY (id_sopir)
    REFERENCES sopir (id_sopir)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel sewa_mobil menghubungkan sewa dan mobil (relasi many-to-many)
CREATE TABLE sewa_mobil (
  id_sewa_mobil INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sewa INT UNSIGNED NOT NULL,
  id_mobil INT UNSIGNED NOT NULL,
  tarif_harian DECIMAL(12,2) NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_sewa_mobil),
  UNIQUE KEY uq_sewa_mobil (id_sewa, id_mobil),
  KEY idx_sewa_mobil_mobil (id_mobil),
  CONSTRAINT fk_sewa_mobil_sewa FOREIGN KEY (id_sewa)
    REFERENCES sewa (id_sewa)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_sewa_mobil_mobil FOREIGN KEY (id_mobil)
    REFERENCES mobil (id_mobil)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel pembayaran menyimpan pembayaran untuk setiap sewa
CREATE TABLE pembayaran (
  id_pembayaran INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sewa INT UNSIGNED NOT NULL,
  tanggal_bayar DATETIME NOT NULL,
  metode ENUM('tunai','transfer','kartu','e_wallet') NOT NULL,
  jumlah DECIMAL(12,2) NOT NULL,
  status ENUM('pending','lunas','gagal') NOT NULL DEFAULT 'pending',
  PRIMARY KEY (id_pembayaran),
  KEY idx_pembayaran_sewa (id_sewa),
  CONSTRAINT fk_pembayaran_sewa FOREIGN KEY (id_sewa)
    REFERENCES sewa (id_sewa)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel denda menyimpan denda keterlambatan atau kerusakan per sewa
CREATE TABLE denda (
  id_denda INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sewa INT UNSIGNED NOT NULL,
  jenis ENUM('terlambat','kerusakan','bahan_bakar','lainnya') NOT NULL,
  jumlah DECIMAL(12,2) NOT NULL,
  keterangan VARCHAR(255) NOT NULL,
  PRIMARY KEY (id_denda),
  KEY idx_denda_sewa (id_sewa),
  CONSTRAINT fk_denda_sewa FOREIGN KEY (id_sewa)
    REFERENCES sewa (id_sewa)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data contoh pelanggan
INSERT INTO pelanggan (id_pelanggan, nama, no_telepon, alamat, no_sim, tanggal_daftar) VALUES
(1, 'Z', '0811000001', 'Jl. Merdeka No. 1, Jakarta', 'SIM-0001', '2025-11-02'),
(2, 'Budi Santoso', '0811000002', 'Jl. Sudirman No. 12, Bandung', 'SIM-0002', '2025-11-05'),
(3, 'Siti Aminah', '0811000003', 'Jl. Diponegoro No. 7, Surabaya', 'SIM-0003', '2025-11-10'),
(4, 'Andi Wijaya', '0811000004', 'Jl. Gatot Subroto No. 21, Semarang', 'SIM-0004', '2025-11-15'),
(5, 'Rina Kartika', '0811000005', 'Jl. Ahmad Yani No. 9, Yogyakarta', 'SIM-0005', '2025-11-20'),
(6, 'Dedi Kurniawan', '0811000006', 'Jl. Pahlawan No. 33, Malang', 'SIM-0006', '2025-12-01'),
(7, 'Maya Sari', '0811000007', 'Jl. Melati No. 4, Denpasar', 'SIM-0007', '2025-12-05'),
(8, 'Fajar Nugroho', '0811000008', 'Jl. Kenanga No. 18, Medan', 'SIM-0008', '2025-12-10'),
(9, 'Lestari Putri', '0811000009', 'Jl. Anggrek No. 2, Makassar', 'SIM-0009', '2025-12-15'),
(10, 'Hendra Gunawan', '0811000010', 'Jl. Cendana No. 25, Palembang', 'SIM-0010', '2025-12-20');

-- Data contoh mobil
INSERT INTO mobil (id_mobil, plat_nomor, merk, model, tahun, tarif_harian, status) VALUES
(1, 'B 1234 ZA', 'Toyota', 'Avanza', 2022, 350000.00, 'tersedia'),
(2, 'B 2345 ZB', 'Toyota', 'Innova', 2023, 550000.00, 'disewa'),
(3, 'D 3456 ZC', 'Honda', 'Brio', 2021, 300000.00, 'tersedia'),
(4, 'D 4567 ZD', 'Suzuki', 'Ertiga', 2022, 350000.00, 'tersedia'),
(5, 'B 5678 ZE', 'Mitsubishi', 'Xpander', 2023, 400000.00, 'disewa'),
(6, 'B 6789 ZF', 'Toyota', 'Hiace', 2020, 900000.00, 'tersedia'),
(7, 'F 7890 ZG', 'Daihatsu', 'Terios', 2022, 450000.00, 'disewa'),
(8, 'B 8901 ZH', 'Honda', 'CR-V', 2023, 700000.00, 'tersedia'),
(9, 'L 9012 ZI', 'Toyota', 'Alphard', 2022, 1200000.00, 'tersedia'),
(10, 'B 1122 ZJ', 'Nissan', 'Livina', 2021, 320000.00, 'tersedia');

-- Data contoh sopir
INSERT INTO sopir (id_sopir, nama, no_sim, tarif_harian, status) VALUES
(1, 'Agus Salim', 'SIM-S01', 150000.00, 'aktif'),
(2, 'Bambang Susilo', 'SIM-S02', 175000.00, 'aktif'),
(3, 'Cecep Hidayat', 'SIM-S03', 150000.00, 'aktif'),
(4, 'Darto Wibowo', 'SIM-S04', 200000.00, 'aktif'),
(5, 'Eko Prasetyo', 'SIM-S05', 175000.00, 'aktif'),
(6, 'Firman Maulana', 'SIM-S06', 150000.00, 'aktif'),
(7, 'Gita Permata', 'SIM-S07', 200000.00, 'nonaktif'),
(8, 'Haris Munandar', 'SIM-S08', 175000.00, 'aktif'),
(9, 'Indra Lesmana', 'SIM-S09', 150000.00, 'aktif'),
(10, 'Joko Santoso', 'SIM-S10', 200000.00, 'aktif');

-- Data contoh sewa
INSERT INTO sewa (id_sewa, id_pelanggan, id_sopir, tanggal_sewa, tanggal_kembali, tanggal_kembali_aktual, status, total_biaya) VALUES
(1, 1, 1, '2026-01-05', '2026-01-07', '2026-01-08', 'selesai', 1000000.00),
(2, 2, 2, '2026-01-10', '2026-01-13', '2026-01-13', 'selesai', 2175000.00),
(3, 3, NULL, '2026-02-01', '2026-02-03', '2026-02-03', 'selesai', 1240000.00),
(4, 4, 3, '2026-11-10', '2026-11-14', NULL, 'berjalan', 2200000.00),
(5, 5, 4, '2026-11-15', '2026-11-18', NULL, 'berjalan', 1950000.00),
(6, 6, 5, '2026-03-01', '2026-03-05', NULL, 'dipesan', 4300000.00),
(7, 7, NULL, '2026-03-03', '2026-03-04', NULL, 'dipesan', 700000.00),
(8, 8, 6, '2026-03-10', '2026-03-13', '2026-03-15', 'selesai', 4050000.00),
(9, 9, NULL, '2026-03-12', '2026-03-15', NULL, 'batal', 2100000.00),
(10, 10, 8, '2026-11-20', '2026-11-25', NULL, 'berjalan', 3625000.00);

-- Data contoh relasi sewa dan mobil
INSERT INTO sewa_mobil (id_sewa_mobil, id_sewa, id_mobil, tarif_harian, subtotal) VALUES
(1, 1, 1, 350000.00, 700000.00),
(2, 2, 2, 550000.00, 1650000.00),
(3, 3, 3, 300000.00, 600000.00),
(4, 3, 10, 320000.00, 640000.00),
(5, 4, 5, 400000.00, 1600000.00),
(6, 5, 7, 450000.00, 1350000.00),
(7, 6, 6, 900000.00, 3600000.00),
(8, 7, 8, 700000.00, 700000.00),
(9, 8, 9, 1200000.00, 3600000.00),
(10, 9, 4, 350000.00, 1050000.00),
(11, 9, 1, 350000.00, 1050000.00),
(12, 10, 2, 550000.00, 2750000.00);

-- Data contoh pembayaran
INSERT INTO pembayaran (id_pembayaran, id_sewa, tanggal_bayar, metode, jumlah, status) VALUES
(1, 1, '2026-01-05 10:00:00', 'tunai', 700000.00, 'lunas'),
(2, 2, '2026-01-10 09:30:00', 'transfer', 1650000.00, 'lunas'),
(3, 3, '2026-02-01 08:00:00', 'e_wallet', 1240000.00, 'lunas'),
(4, 4, '2026-02-10 13:00:00', 'transfer', 800000.00, 'pending'),
(5, 5, '2026-02-15 07:45:00', 'kartu', 1350000.00, 'lunas'),
(6, 6, '2026-03-01 11:15:00', 'transfer', 1000000.00, 'pending'),
(7, 7, '2026-03-03 16:20:00', 'tunai', 700000.00, 'lunas'),
(8, 8, '2026-03-10 10:05:00', 'kartu', 3600000.00, 'lunas'),
(9, 9, '2026-03-12 09:00:00', 'transfer', 500000.00, 'gagal'),
(10, 10, '2026-03-20 14:30:00', 'e_wallet', 2750000.00, 'lunas');

-- Data contoh denda
INSERT INTO denda (id_denda, id_sewa, jenis, jumlah, keterangan) VALUES
(1, 1, 'terlambat', 100000.00, 'Pengembalian terlambat 1 hari'),
(2, 2, 'kerusakan', 250000.00, 'Bumper belakang lecet'),
(3, 3, 'bahan_bakar', 80000.00, 'Bahan bakar tidak penuh saat kembali'),
(4, 4, 'terlambat', 150000.00, 'Terlambat 6 jam'),
(5, 5, 'kerusakan', 300000.00, 'Kaca spion pecah'),
(8, 8, 'terlambat', 200000.00, 'Pengembalian terlambat 2 hari'),
(9, 9, 'lainnya', 75000.00, 'Biaya administrasi pembatalan'),
(10, 10, 'kerusakan', 120000.00, 'Ban depan aus');
