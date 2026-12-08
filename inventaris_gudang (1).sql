DROP DATABASE IF EXISTS db_inventaris_gudang;
CREATE DATABASE db_inventaris_gudang;
USE db_inventaris_gudang;

/* 1. Tabel Kategori */
CREATE TABLE kategori (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL,
    deskripsi_kategori TEXT,
    tgl_input_kategori DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

/* 2. Tabel Barang */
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

/* 3. Tabel Petugas */
CREATE TABLE petugas (
    id_petugas INT AUTO_INCREMENT PRIMARY KEY,
    nama_petugas VARCHAR(100) NOT NULL,
    jabatan VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

/* 4. Tabel Supplier */
CREATE TABLE supplier (
    id_supplier INT AUTO_INCREMENT PRIMARY KEY,
    nama_supplier VARCHAR(120) NOT NULL,
    no_telp VARCHAR(20),
    alamat TEXT
) ENGINE=InnoDB;

/* 5. Tabel Mutasi Stok */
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

/* 6. Tabel Detail Mutasi */
CREATE TABLE detail_mutasi (
    id_detail INT AUTO_INCREMENT PRIMARY KEY,
    id_mutasi INT NOT NULL,
    id_barang INT NOT NULL,
    jumlah INT NOT NULL,
    kondisi_barang ENUM('LAYAK', 'RUSAK', 'KEDALUWARSA', 'DEAD_STOCK') NOT NULL DEFAULT 'LAYAK',
    catatan VARCHAR(255),
    CONSTRAINT fk_detail_mutasi
        FOREIGN KEY (id_mutasi) REFERENCES mutasi_stok(id_mutasi)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_barang
        FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

/* Data Simulasi */
INSERT INTO kategori (nama_kategori, deskripsi_kategori) VALUES
('Perangkat Jaringan', 'Router, switch, dan kabel LAN'),
('ATK & Perlengkapan', 'Kertas, tinta printer, dan alat tulis');

INSERT INTO barang (id_kategori, kode_barang, nama_barang, satuan, harga_satuan, stok, stok_minimum, deskripsi_barang) VALUES
(1, 'BRG-001', 'Router MikroTik RB750Gr3', 'Unit', 950000.00, 15, 5, 'Routerboard 5 Port Gigabit'),
(2, 'BRG-002', 'Tinta Printer Epson 003 Black', 'Botol', 85000.00, 8, 5, 'Tinta original hitam 65ml');

INSERT INTO petugas (nama_petugas, jabatan) VALUES
('Rafi Pratama', 'Admin Gudang'),
('Budi Santoso', 'Kepala Gudang');

INSERT INTO supplier (nama_supplier, no_telp, alamat) VALUES
('PT Nusantara Teknologi', '021-5551234', 'Jl. Raya Industri No. 12, Jakarta');

INSERT INTO mutasi_stok (id_petugas, id_supplier, no_dokumen, jenis_mutasi, status, keterangan) VALUES
(1, 1, 'SJ-2026/001', 'MASUK', 'TERVALIDASI', 'Barang masuk dari supplier'),
(1, NULL, 'BPB-2026/002', 'KELUAR', 'TERVALIDASI', 'Permintaan instalasi ruang lab'),
(2, NULL, 'BA-DS-2026/003', 'DEAD_STOCK', 'TERVALIDASI', 'Penghapusan barang kedaluwarsa');

INSERT INTO detail_mutasi (id_mutasi, id_barang, jumlah, kondisi_barang, catatan) VALUES
(1, 1, 5, 'LAYAK', 'Kondisi dus tersegel baik'),
(2, 1, 2, 'LAYAK', 'Diserahkan ke tim teknis'),
(3, 2, 3, 'KEDALUWARSA', 'Tinta mengering dan tidak layak pakai');

/* Query Tampilan Relasi */
SELECT 
    m.no_dokumen,
    m.tgl_mutasi,
    m.jenis_mutasi,
    m.status,
    p.nama_petugas,
    s.nama_supplier,
    b.kode_barang,
    b.nama_barang,
    dm.jumlah,
    dm.kondisi_barang,
    dm.catatan
FROM mutasi_stok m
JOIN petugas p ON m.id_petugas = p.id_petugas
LEFT JOIN supplier s ON m.id_supplier = s.id_supplier
JOIN detail_mutasi dm ON m.id_mutasi = dm.id_mutasi
JOIN barang b ON dm.id_barang = b.id_barang
ORDER BY m.id_mutasi ASC;
