-- Migration 001 (aman untuk data lama): tidak menghapus tabel, kolom, maupun baris.
-- Ditujukan untuk MariaDB (XAMPP). Jalankan lewat phpMyAdmin > Import, boleh berulang kali.
USE pendaftaran_skripsi;

-- 1. Index agar pencarian dan filter lebih cepat.
ALTER TABLE pengajuan_skripsi
    ADD INDEX IF NOT EXISTS idx_pengajuan_nim (nim),
    ADD INDEX IF NOT EXISTS idx_pengajuan_status (status);

ALTER TABLE riwayat_status_pengajuan
    ADD INDEX IF NOT EXISTS idx_history_nim (nim);

-- 2. PEMERIKSAAN dahulu sebelum constraint di bawah diaktifkan.
--    Kedua query ini harus menghasilkan 0 baris.
-- 2a. Pengajuan yang NIM-nya tidak ada di tabel mahasiswa:
SELECT p.nim, COUNT(*) AS jumlah
FROM pengajuan_skripsi p
LEFT JOIN mahasiswa m ON m.nim = p.nim
WHERE m.nim IS NULL
GROUP BY p.nim;
-- 2b. Status di luar tiga nilai yang dipakai aplikasi:
SELECT id, status FROM pengajuan_skripsi
WHERE status NOT IN ('Menunggu Verifikasi', 'Disetujui', 'Ditolak');

-- 3. OPSIONAL: aktifkan hanya jika 2a dan 2b kosong (hapus tanda -- di depan baris).
-- ALTER TABLE pengajuan_skripsi
--     ADD CONSTRAINT chk_pengajuan_status
--     CHECK (status IN ('Menunggu Verifikasi', 'Disetujui', 'Ditolak'));
-- ALTER TABLE pengajuan_skripsi
--     ADD CONSTRAINT fk_pengajuan_mahasiswa
--     FOREIGN KEY (nim) REFERENCES mahasiswa (nim) ON UPDATE CASCADE;
