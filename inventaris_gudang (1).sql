-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 02, 2026 at 05:38 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `inventaris_gudang`
--

-- --------------------------------------------------------

--
-- Table structure for table `barang`
--

CREATE TABLE `barang` (
  `id` int(10) UNSIGNED NOT NULL,
  `nama_barang` varchar(100) NOT NULL,
  `satuan` varchar(20) NOT NULL DEFAULT 'pcs',
  `deskripsi_barang` varchar(255) DEFAULT NULL,
  `id_kategori` int(10) UNSIGNED NOT NULL,
  `harga` int(10) UNSIGNED NOT NULL,
  `stok` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `stok_minimum` int(10) UNSIGNED NOT NULL DEFAULT 10
) ;

--
-- Dumping data for table `barang`
--

INSERT INTO `barang` (`id`, `nama_barang`, `satuan`, `deskripsi_barang`, `id_kategori`, `harga`, `stok`, `stok_minimum`) VALUES
(1, 'Kardus Besar', 'pcs', 'Kardus ukuran besar', 1, 5000, 120, 10),
(2, 'Lakban Bening', 'roll', 'Lakban bening pengemas', 1, 12000, 8, 10),
(3, 'Rak Besi', 'unit', 'Rak besi penyimpanan', 2, 350000, 15, 10),
(4, 'Troli Barang', 'unit', 'Troli pengangkut barang', 3, 450000, 0, 10),
(5, 'Sarung Tangan Kerja', 'pasang', 'Sarung tangan keselamatan', 4, 25000, 40, 10);

-- --------------------------------------------------------

--
-- Table structure for table `kategori`
--

CREATE TABLE `kategori` (
  `id_kategori` int(10) UNSIGNED NOT NULL,
  `nama_kategori` varchar(50) NOT NULL,
  `deskripsi_kategori` varchar(255) DEFAULT NULL,
  `tgl_input_kategori` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `kategori`
--

INSERT INTO `kategori` (`id_kategori`, `nama_kategori`, `deskripsi_kategori`, `tgl_input_kategori`) VALUES
(1, 'Kemasan', 'Bahan pengemas barang', '2026-12-02 11:38:12'),
(2, 'Perabot', 'Perabot penyimpanan gudang', '2026-12-02 11:38:12'),
(3, 'Peralatan', 'Alat bantu angkut dan kerja', '2026-12-02 11:38:12'),
(4, 'Keselamatan', 'Perlengkapan keselamatan kerja', '2026-12-02 11:38:12');

-- --------------------------------------------------------

--
-- Table structure for table `transaksi_stok`
--

CREATE TABLE `transaksi_stok` (
  `id_transaksi` int(10) UNSIGNED NOT NULL,
  `id_barang` int(10) UNSIGNED NOT NULL,
  `jenis` enum('masuk','keluar') NOT NULL,
  `jumlah` int(10) UNSIGNED NOT NULL,
  `tgl_transaksi` datetime NOT NULL DEFAULT current_timestamp(),
  `keterangan` varchar(255) DEFAULT NULL
) ;

--
-- Dumping data for table `transaksi_stok`
--

INSERT INTO `transaksi_stok` (`id_transaksi`, `id_barang`, `jenis`, `jumlah`, `tgl_transaksi`, `keterangan`) VALUES
(1, 1, 'masuk', 120, '2026-12-01 08:00:00', 'Stok awal'),
(2, 2, 'masuk', 20, '2026-12-01 08:05:00', 'Stok awal'),
(3, 2, 'keluar', 12, '2026-12-01 13:00:00', 'Dipakai pengemasan'),
(4, 3, 'masuk', 15, '2026-12-01 08:10:00', 'Stok awal'),
(5, 4, 'masuk', 5, '2026-12-01 08:15:00', 'Stok awal'),
(6, 4, 'keluar', 5, '2026-12-01 14:00:00', 'Dipindahkan ke gudang lain'),
(7, 5, 'masuk', 40, '2026-12-01 08:20:00', 'Stok awal');

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_barang`
-- (See below for the actual view)
--
CREATE TABLE `v_barang` (
`id` int(10) unsigned
,`nama_barang` varchar(100)
,`nama_kategori` varchar(50)
,`harga` int(10) unsigned
,`stok` int(10) unsigned
,`status` varchar(7)
,`nilai` bigint(20) unsigned
);

-- --------------------------------------------------------

--
-- Structure for view `v_barang`
--
DROP TABLE IF EXISTS `v_barang`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_barang`  AS SELECT `b`.`id` AS `id`, `b`.`nama_barang` AS `nama_barang`, `k`.`nama_kategori` AS `nama_kategori`, `b`.`harga` AS `harga`, `b`.`stok` AS `stok`, CASE WHEN `b`.`stok` = 0 THEN 'Habis' WHEN `b`.`stok` <= `b`.`stok_minimum` THEN 'Menipis' ELSE 'Aman' END AS `status`, `b`.`harga`* `b`.`stok` AS `nilai` FROM (`barang` `b` join `kategori` `k` on(`k`.`id_kategori` = `b`.`id_kategori`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `barang`
--
ALTER TABLE `barang`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_barang_kategori` (`id_kategori`),
  ADD KEY `idx_barang_nama` (`nama_barang`);

--
-- Indexes for table `kategori`
--
ALTER TABLE `kategori`
  ADD PRIMARY KEY (`id_kategori`),
  ADD UNIQUE KEY `uq_nama_kategori` (`nama_kategori`);

--
-- Indexes for table `transaksi_stok`
--
ALTER TABLE `transaksi_stok`
  ADD PRIMARY KEY (`id_transaksi`),
  ADD KEY `idx_transaksi_barang` (`id_barang`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `barang`
--
ALTER TABLE `barang`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `kategori`
--
ALTER TABLE `kategori`
  MODIFY `id_kategori` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `transaksi_stok`
--
ALTER TABLE `transaksi_stok`
  MODIFY `id_transaksi` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `barang`
--
ALTER TABLE `barang`
  ADD CONSTRAINT `fk_barang_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`) ON UPDATE CASCADE;

--
-- Constraints for table `transaksi_stok`
--
ALTER TABLE `transaksi_stok`
  ADD CONSTRAINT `fk_transaksi_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
