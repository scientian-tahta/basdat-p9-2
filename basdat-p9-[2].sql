CREATE TABLE tamu (
    tamu_id CHAR(10) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    NIK CHAR(16) NOT NULL UNIQUE
        CHECK (NIK ~ '^[0-9]{16}$'),
    alamat TEXT,
    no_telepon VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE
);



CREATE TABLE kamar (
    no_kamar CHAR(3) PRIMARY KEY,
    fasilitas TEXT,
    tipe_kamar VARCHAR(20) NOT NULL
        CHECK (tipe_kamar IN ('Standard', 'Deluxe')),
    harga_per_malam NUMERIC(12,2) NOT NULL
        CHECK (harga_per_malam > 0),
    status_kamar VARCHAR(20) NOT NULL DEFAULT 'Tersedia'
        CHECK (status_kamar IN (
            'Tersedia',
            'Terpakai',
            'Dibersihkan',
            'Dalam Perbaikan'
        )),
    lantai INT
);



CREATE TABLE staff (
    staff_id CHAR(10) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    NIK CHAR(16) NOT NULL UNIQUE
        CHECK (NIK ~ '^[0-9]{16}$'),
    alamat TEXT,
    no_telepon VARCHAR(20),
    jabatan VARCHAR(30) NOT NULL
        CHECK (jabatan IN (
            'Manager',
            'Resepsionis',
            'Koki',
            'Cleaning Service'
        )),
    manager_id CHAR(10)
        REFERENCES staff(staff_id)
        ON DELETE SET NULL
);



CREATE TABLE manager (
    staff_id CHAR(10) PRIMARY KEY
        REFERENCES staff(staff_id)
        ON DELETE CASCADE,
    hak_otoritas VARCHAR(100)
);


CREATE TABLE resepsionis (
    staff_id CHAR(10) PRIMARY KEY
        REFERENCES staff(staff_id)
        ON DELETE CASCADE,
    shift VARCHAR(100) NOT NULL
);


CREATE TABLE koki (
    staff_id CHAR(10) PRIMARY KEY
        REFERENCES staff(staff_id)
        ON DELETE CASCADE,
    spesialisasi_makanan VARCHAR(100) NOT NULL
);


CREATE TABLE cleaning_service (
    staff_id CHAR(10) PRIMARY KEY
        REFERENCES staff(staff_id)
        ON DELETE CASCADE,
    area_tanggung_jawab VARCHAR(100) NOT NULL
);



CREATE TABLE reservasi (
    reservasi_id CHAR(10) PRIMARY KEY,

    tamu_id CHAR(10) NOT NULL
        REFERENCES tamu(tamu_id)
        ON DELETE RESTRICT,

    staff_id CHAR(10) NOT NULL
        REFERENCES staff(staff_id)
        ON DELETE RESTRICT,

    tanggal_reservasi DATE NOT NULL,

    status_reservasi VARCHAR(20) NOT NULL
        CHECK (status_reservasi IN (
            'Dipesan',
            'Check-in',
            'Check-out',
            'Dibatalkan'
        ))
);



CREATE TABLE detail_reservasi (
    detail_reservasi_id CHAR(10) PRIMARY KEY,

    reservasi_id CHAR(10) NOT NULL
        REFERENCES reservasi(reservasi_id)
        ON DELETE CASCADE,

    no_kamar CHAR(3) NOT NULL
        REFERENCES kamar(no_kamar)
        ON DELETE RESTRICT,

    waktu_masuk TIMESTAMP NOT NULL,

    waktu_keluar TIMESTAMP NOT NULL,

    CONSTRAINT ck_waktu
        CHECK (waktu_keluar > waktu_masuk),

    CONSTRAINT uq_detail
        UNIQUE (reservasi_id, no_kamar, waktu_masuk)
);



CREATE TABLE layanan (
    layanan_id CHAR(3) PRIMARY KEY,

    staff_id CHAR(10) NOT NULL
        REFERENCES staff(staff_id)
        ON DELETE RESTRICT,

    detail_reservasi_id CHAR(10) NOT NULL
        REFERENCES detail_reservasi(detail_reservasi_id)
        ON DELETE RESTRICT
);


CREATE TABLE cleaning_room (
    layanan_id CHAR(3) PRIMARY KEY
        REFERENCES layanan(layanan_id)
        ON DELETE CASCADE,

    jadwal_pembersihan TIMESTAMP,

    status_pembersihan VARCHAR(20)
);


CREATE TABLE sarapan (
    layanan_id CHAR(3) PRIMARY KEY
        REFERENCES layanan(layanan_id)
        ON DELETE CASCADE,

    jam_mulai TIME,

    jam_selesai TIME,

    jenis_menu VARCHAR(100),

    CONSTRAINT ck_jam_sarapan
        CHECK (jam_selesai > jam_mulai)
);


CREATE TABLE tagihan (
    reservasi_id CHAR(10) PRIMARY KEY
        REFERENCES reservasi(reservasi_id)
        ON DELETE CASCADE,

    total_biaya NUMERIC(14,2) NOT NULL DEFAULT 0
        CHECK (total_biaya >= 0),

    status_pembayaran VARCHAR(20) NOT NULL DEFAULT 'Belum Lunas'
        CHECK (status_pembayaran IN (
            'Belum Lunas',
            'Lunas',
            'Sebagian'
        ))
);



CREATE TABLE pembayaran (
    pembayaran_id CHAR(10) PRIMARY KEY,

    reservasi_id CHAR(10) NOT NULL
        REFERENCES reservasi(reservasi_id)
        ON DELETE RESTRICT,

    jumlah_bayar NUMERIC(14,2) NOT NULL
        CHECK (jumlah_bayar > 0),

    metode_pembayaran VARCHAR(30) NOT NULL
        CHECK (metode_pembayaran IN (
            'Tunai',
            'Kartu Debit',
            'Kartu Kredit',
            'Transfer',
            'QRIS'
        )),

    tanggal_pembayaran DATE NOT NULL
);


--CREATE INDEX idx_staff_manager
--    ON staff(manager_id);
--
--CREATE INDEX idx_reservasi_tamu
--    ON reservasi(tamu_id);
--
--CREATE INDEX idx_reservasi_staff
--    ON reservasi(staff_id);
--
--CREATE INDEX idx_detail_reservasi
--    ON detail_reservasi(reservasi_id);
--
--CREATE INDEX idx_detail_kamar
--    ON detail_reservasi(no_kamar);
--
--CREATE INDEX idx_layanan_staff
--    ON layanan(staff_id);
--
--CREATE INDEX idx_layanan_detail
--    ON layanan(detail_reservasi_id);
--
--CREATE INDEX idx_pembayaran_reservasi
--    ON pembayaran(reservasi_id);
--
--CREATE INDEX idx_kamar_status
--    ON kamar(status_kamar);

-- tamu
INSERT INTO tamu VALUES
('TM001', 'Mutawali', '3171011508900001', 'Jl. Cempaka No. 7, Jakarta', '085698765432', 'mutawali@mail.com'),
('TM002', 'Siti Rahma', '3171012003950002', 'Jl. T. Nyak Arief, Banda Aceh', '081234567890', NULL),
('TM003', 'Teuku Budi', '3275010707880003', 'Jl. Merdeka No. 21, Bekasi', '081355577799', 'budi.santoso@mail.com'),
('TM004', 'Teuku Alfarizi', '1171012505920004', 'Jl. Teuku Umar, Banda Aceh', '082167788990', NULL),
('TM005', 'Anisa Putri', '3201014409970005', 'Jl. Pajajaran No. 3, Bogor', '081977665544', 'anisa.putri@mail.com');


-- kamar
INSERT INTO kamar VALUES
('101', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 1),
('102', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 1),
('103', 'TV 43", Wifi, Water Heater', 'Deluxe', 350000, 'Tersedia', 1),
('104', 'TV 43", Wifi, Water Heater', 'Deluxe', 350000, 'Tersedia', 1),
('105', 'TV 43", Wifi, Water Heater', 'Deluxe', 350000, 'Terpakai', 1),
('106', 'TV 43", Wifi, Water Heater', 'Deluxe', 350000, 'Tersedia', 1),
('201', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 2),
('202', 'TV 43", Wifi, Water Heater', 'Deluxe', 350000, 'Tersedia', 2),
('204', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 2),
('205', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 2),
('206', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 2),
('207', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Dalam Perbaikan', 2),
('301', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('302', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('303', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('304', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('305', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('306', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Dibersihkan', 3),
('307', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('308', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('309', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3),
('310', 'TV 32", Wifi, Water Heater', 'Standard', 250000, 'Tersedia', 3);

-- staff
INSERT INTO staff VALUES
('ST001', 'Ahmad Zulkarnain', '1104010503880001', 'Jl. Yos Sudarso No. 12, Takengon', '081260001001', 'Manager', NULL);

INSERT INTO staff VALUES
('ST002', 'Fahmi Iskandar', '1104021208940002', 'Jl. Lebe Kader No. 5, Takengon', '081260001002', 'Resepsionis', 'ST001'),
('ST003', 'Nurul Hidayati', '1117032509960003', 'Simpang Tiga Redelong, Bener Meriah', '081260001003', 'Resepsionis', 'ST001'),
('ST004', 'Irwansyah', '1117011103910004', 'Pondok Baru, Bener Meriah', '081260001004', 'Koki', 'ST001'),
('ST005', 'Salmiati', '1104030707930005', 'Jl. Mess Pegasing, Takengon', '081260001005', 'Koki', 'ST001'),
('ST006', 'Zulfikar', '1117040101900006', 'Bandar, Bener Meriah', '081260001006', 'Koki', 'ST001'),
('ST007', 'Rahmawati', '1104011606970007', 'Blang Kolak, Takengon', '081260001007', 'Cleaning Service', 'ST001'),
('ST008', 'Jamaluddin', '1117021010890008', 'Wih Pesam, Bener Meriah', '081260001008', 'Cleaning Service', 'ST001');

-- generalisasi
INSERT INTO manager VALUES
('ST001', 'Full Access (Approval & Finance)');


INSERT INTO resepsionis VALUES
('ST002', 'Pagi-Siang (00.00 - 12.00)'),
('ST003', 'Siang-Malam (12.00 - 00.00)');


INSERT INTO koki VALUES
('ST004', 'Masakan Gayo'),
('ST005', 'Pastry & Bakery'),
('ST006', 'Asian Fusion & Western');


INSERT INTO cleaning_service VALUES
('ST007', 'Kamar Hotel Lantai 1 dan 2'),
('ST008', 'Kamar Hotel Lantai 3');

-- reservasi
INSERT INTO reservasi VALUES
('RSV001', 'TM001', 'ST002', '2026-09-21', 'Check-out'),
('RSV002', 'TM002', 'ST003', '2026-10-02', 'Check-out'),
('RSV003', 'TM003', 'ST002', '2026-10-05', 'Check-out'),
('RSV004', 'TM004', 'ST003', '2026-11-10', 'Check-in'),
('RSV005', 'TM005', 'ST002', '2026-11-14', 'Dipesan');

-- detail reservasi
INSERT INTO detail_reservasi VALUES
('DRSV001', 'RSV001', '104', '2026-09-21 14:00', '2026-09-23 12:00'),
('DRSV002', 'RSV002', '101', '2026-10-10 14:00', '2026-10-12 12:00'),
('DRSV003', 'RSV002', '103', '2026-10-10 14:00', '2026-10-12 12:00'),
('DRSV004', 'RSV003', '201', '2026-10-15 14:00', '2026-10-18 12:00'),
('DRSV005', 'RSV004', '105', '2026-11-15 14:00', '2026-11-18 12:00'),
('DRSV006', 'RSV005', '301', '2026-11-25 14:00', '2026-11-27 12:00');


-- tagihan
INSERT INTO tagihan VALUES
('RSV001', 700000, 'Lunas'),
('RSV002', 1200000, 'Lunas'),
('RSV003', 750000, 'Lunas'),
('RSV004', 1050000, 'Sebagian'),
('RSV005', 500000, 'Belum Lunas');

-- pembayaran
INSERT INTO pembayaran VALUES
('PAY001', 'RSV001', 700000, 'Kartu Debit', '2026-09-21'),
('PAY002', 'RSV002', 700000, 'Tunai', '2026-10-02'),
('PAY003', 'RSV002', 500000, 'Transfer', '2026-10-10'),
('PAY004', 'RSV003', 750000, 'Transfer', '2026-10-15'),
('PAY005', 'RSV004', 500000, 'QRIS', '2026-11-15');

-- layanan
INSERT INTO layanan VALUES
('L01', 'ST004', 'DRSV001'),
('L02', 'ST005', 'DRSV002'),
('L03', 'ST005', 'DRSV003'),
('L04', 'ST004', 'DRSV004'),
('L05', 'ST006', 'DRSV005'),
('L06', 'ST007', 'DRSV001'),
('L07', 'ST007', 'DRSV002'),
('L08', 'ST007', 'DRSV003'),
('L09', 'ST007', 'DRSV004'),
('L10', 'ST008', 'DRSV006');

-- sarapan
INSERT INTO sarapan VALUES
('L01', '06:00', '07:00', 'Buffet Nasi Goreng & Pastry'),
('L02', '06:30', '08:00', 'Nasi Gurih Gayo'),
('L03', '06:30', '08:00', 'Pancake & Fruit Platter'),
('L04', '06:00', '07:30', 'Continental Breakfast'),
('L05', '07:00', '08:30', 'Mie Aceh & Kopi Gayo');

-- cleaning
INSERT INTO cleaning_room VALUES
('L06', '2026-09-21 10:00', 'Selesai'),
('L07', '2026-10-10 10:00', 'Selesai'),
('L08', '2026-10-10 10:30', 'Selesai'),
('L09', '2026-10-15 10:00', 'Selesai'),
('L10', '2026-11-25 10:00', 'Dijadwalkan');


--mission objectives

-- pemeliharaan
-- 1. tamu
-- menambah tamu
INSERT INTO tamu (
tamu_id, nama, nik, alamat, no_telepon, email)
VALUES (
'TM006', 'Scientian Tahta', '3201012345678901', 'Jl TGK KAOY', '082273606475', 'scientiantahta@apps.ipb.ac.id');
-- mengubah data tamu
UPDATE tamu
SET alamat = 'Jl. Sudirman No. 25'
WHERE tamu_id = 'TM006';
-- menghapus tamu
DELETE FROM tamu
WHERE tamu_id = 'TM006';

-- 2. layanan
-- menambah layanan baru
INSERT INTO layanan (
layanan_id, staff_id, detail_reservasi_id)
VALUES (
'L11', 'ST008', 'DRSV006');
-- mengubah staff layanan
UPDATE layanan
SET staff_id = 'ST007'
WHERE layanan_id = 'L11';
-- menghapus layanan
DELETE FROM layanan
WHERE layanan_id = 'L11';

-- pencarian
-- menggunakan ilike agar bisa huruf besar dan kecil
-- Pencarian ketersediaan kamar berdasarkan tipe atau fasilitas
SELECT no_kamar, tipe_kamar, fasilitas, harga_per_malam, lantai
FROM kamar
WHERE status_kamar = 'Tersedia'
  AND (tipe_kamar ILIKE '%Deluxe%' OR fasilitas ILIKE '%TV 43%');

-- Pencarian data tamu berdasarkan kata kunci (nama, NIK, no_telepon, atau email)
SELECT tamu_id, nama, nik, alamat, no_telepon, email
FROM tamu
WHERE nama ILIKE '%Teuku%'
   OR nik ILIKE '%1171%'
   OR no_telepon ILIKE '%0821%'
   OR email ILIKE '%teuku%';


-- pelacakan
-- Pencarian status reservasi berdasarkan nama tamu atau ID reservasi
SELECT r.reservasi_id, t.nama AS nama_tamu, r.tanggal_reservasi, r.status_reservasi, s.nama AS staff_bertugas
FROM reservasi r
JOIN tamu t ON r.tamu_id = t.tamu_id
JOIN staff s ON r.staff_id = s.staff_id
WHERE r.reservasi_id ILIKE '%RSV%'
   OR t.nama ILIKE '%Mutawali%';

-- Melacak status ketersediaan kamar beserta jadwal pembersihan (jika sedang dibersihkan)
SELECT k.no_kamar, k.tipe_kamar, k.lantai, k.status_kamar, cr.jadwal_pembersihan
FROM kamar k
LEFT JOIN detail_reservasi dr ON k.no_kamar = dr.no_kamar
LEFT JOIN layanan l ON dr.detail_reservasi_id = l.detail_reservasi_id
LEFT JOIN cleaning_room cr ON l.layanan_id = cr.layanan_id
WHERE k.status_kamar IN ('Tersedia', 'Terpakai', 'Dibersihkan')
ORDER BY k.no_kamar;

-- Melacak status reservasi beserta kamar yang ditempati dan waktu menginap
SELECT r.reservasi_id, t.nama AS nama_tamu, dr.no_kamar, 
       dr.waktu_masuk, dr.waktu_keluar, r.status_reservasi
FROM reservasi r
JOIN tamu t ON r.tamu_id = t.tamu_id
JOIN detail_reservasi dr ON r.reservasi_id = dr.reservasi_id
WHERE r.status_reservasi IN ('Dipesan', 'Check-in', 'Check-out', 'Dibatalkan')
ORDER BY dr.waktu_masuk DESC;

-- Melacak status pembayaran, total tagihan, total yang sudah dibayar, dan sisa tagihan
SELECT tg.reservasi_id, t.nama AS nama_tamu, tg.total_biaya,
       COALESCE(SUM(p.jumlah_bayar), 0) AS sudah_dibayar,
       (tg.total_biaya - COALESCE(SUM(p.jumlah_bayar), 0)) AS sisa_tagihan,
       tg.status_pembayaran
FROM tagihan tg
JOIN reservasi r ON tg.reservasi_id = r.reservasi_id
JOIN tamu t ON r.tamu_id = t.tamu_id
LEFT JOIN pembayaran p ON tg.reservasi_id = p.reservasi_id
GROUP BY tg.reservasi_id, t.nama, tg.total_biaya, tg.status_pembayaran
ORDER BY tg.status_pembayaran;

-- pelaporan
-- Laporan jumlah reservasi berdasarkan status dan bulan
SELECT TO_CHAR(tanggal_reservasi, 'YYYY-MM') AS periode,
       status_reservasi,
       COUNT(reservasi_id) AS jumlah_reservasi
FROM reservasi
GROUP BY periode, status_reservasi
ORDER BY periode DESC, status_reservasi;

-- Laporan okupansi kamar (persentase kamar yang sedang terpakai vs total kamar)
SELECT COUNT(*) AS total_kamar,
       COUNT(*) FILTER (WHERE status_kamar = 'Terpakai') AS kamar_terpakai,
       COUNT(*) FILTER (WHERE status_kamar = 'Tersedia') AS kamar_tersedia,
       ROUND(
           (COUNT(*) FILTER (WHERE status_kamar = 'Terpakai')::NUMERIC / COUNT(*)) * 100, 2
       ) AS persentase_okupansi
FROM kamar;

-- Laporan pendapatan berdasarkan metode pembayaran dan periode
SELECT TO_CHAR(tanggal_pembayaran, 'YYYY-MM') AS bulan,
       metode_pembayaran,
       COUNT(pembayaran_id) AS jumlah_transaksi,
       SUM(jumlah_bayar) AS total_pendapatan
FROM pembayaran
GROUP BY bulan, metode_pembayaran
ORDER BY bulan DESC, total_pendapatan DESC;

-- Laporan kinerja layanan hotel (jumlah layanan yang ditangani tiap staff)
SELECT s.staff_id, s.nama, s.jabatan,
       COUNT(l.layanan_id) AS total_layanan_ditangani,
       COUNT(cr.layanan_id) FILTER (WHERE cr.status_pembersihan = 'Selesai') AS cleaning_selesai,
       COUNT(sr.layanan_id) AS sarapan_disajikan
FROM staff s
LEFT JOIN layanan l ON s.staff_id = l.staff_id
LEFT JOIN cleaning_room cr ON l.layanan_id = cr.layanan_id
LEFT JOIN sarapan sr ON l.layanan_id = sr.layanan_id
WHERE s.jabatan IN ('Koki', 'Cleaning Service')
GROUP BY s.staff_id, s.nama, s.jabatan
ORDER BY total_layanan_ditangani DESC;

-- pencadangan
#!/bin/bash
# 1. Dump database ke file SQL terkompresi
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="/tmp/backup_hotel_$TIMESTAMP.sql.gz"
pg_dump -U postgres -d db_hotel | gzip > $BACKUP_FILE

# 2. Unggah otomatis ke folder Google Drive menggunakan rclone
rclone copy $BACKUP_FILE gdrive:Backup_Database_Hotel/

# 3. Hapus file sementara di server lokal
rm $BACKUP_FILE


