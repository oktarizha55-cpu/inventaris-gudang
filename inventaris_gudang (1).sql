CREATE DATABASE IF NOT EXISTS db_inventaris_gudang;
USE db_inventaris_gudang;

-- 1. Tabel Kategori
CREATE TABLE kategori (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL,
    deskripsi_kategori TEXT,
    tgl_input_kategori DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tabel Barang
CREATE TABLE barang (
    id_barang INT AUTO_INCREMENT PRIMARY KEY,
    id_kategori INT NOT NULL,
    kode_barang VARCHAR(30) NOT NULL UNIQUE,
    nama_barang VARCHAR(150) NOT NULL,
    satuan VARCHAR(30) NOT NULL,
    harga_satuan DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    stok INT NOT NULL DEFAULT 0,
    stok_minimum INT NOT NULL DEFAULT 0,
    deskripsi_barang TEXT,
    CONSTRAINT fk_barang_kategori
        FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. Tabel Petugas
CREATE TABLE petugas (
    id_petugas INT AUTO_INCREMENT PRIMARY KEY,
    nama_petugas VARCHAR(100) NOT NULL,
    jabatan VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 4. Tabel Supplier
CREATE TABLE supplier (
    id_supplier INT AUTO_INCREMENT PRIMARY KEY,
    nama_supplier VARCHAR(120) NOT NULL,
    no_telp VARCHAR(20),
    alamat TEXT
) ENGINE=InnoDB;

-- 5. Tabel Mutasi Stok
CREATE TABLE mutasi_stok (
    id_mutasi INT AUTO_INCREMENT PRIMARY KEY,
    id_petugas INT NOT NULL,
    id_supplier INT NULL,
    no_dokumen VARCHAR(50) NOT NULL UNIQUE,
    tgl_mutasi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    jenis_mutasi ENUM('MASUK', 'KELUAR', 'PENYESUAIAN', 'DEAD_STOCK') NOT NULL,
    status ENUM('DRAFT', 'TERVALIDASI', 'DITOLAK') NOT NULL DEFAULT 'DRAFT',
    keterangan TEXT,
    CONSTRAINT fk_mutasi_petugas
        FOREIGN KEY (id_petugas) REFERENCES petugas(id_petugas)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mutasi_supplier
        FOREIGN KEY (id_supplier) REFERENCES supplier(id_supplier)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 6. Tabel Detail Mutasi
CREATE TABLE detail_mutasi (
    id_detail INT AUTO_INCREMENT PRIMARY KEY,
    id_mutasi INT NOT NULL,
    id_barang INT NOT NULL,
    jumlah INT NOT NULL CHECK (jumlah > 0),
    kondisi_barang ENUM('LAYAK', 'RUSAK', 'KEDALUWARSA', 'DEAD_STOCK') NOT NULL DEFAULT 'LAYAK',
    catatan VARCHAR(255),
    CONSTRAINT fk_detail_mutasi
        FOREIGN KEY (id_mutasi) REFERENCES mutasi_stok(id_mutasi)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_barang
        FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
