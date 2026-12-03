# Partitur Suara

Web app untuk scan partitur not angka paduan suara (foto HP) lalu memutarnya per suara (S/A/T/B).
Satu file `index.html`, tanpa server, tanpa build.

## Fitur
- Scan foto partitur (beberapa halaman sekaligus), dibaca oleh Gemini.
- Koreksi hasil scan: edit not per baris, preview langsung, lihat foto asli per halaman.
- Player: mute per suara, "Suaraku" (suara lain dipelankan), tempo, metronom, ulangi per blok, not menyala saat diputar.
- Perpustakaan lagu di browser (localStorage), unduh/buka file `.json`.
- Bagikan lagu lewat link (data lagu ada di dalam link, tidak perlu database). Penerima tidak perlu API key.

## 1. Bikin Gemini API key (gratis, cuma untuk yang nge-scan)
1. Buka https://aistudio.google.com/apikey dan login dengan akun Google.
2. Klik **Create API key**, salin key-nya.
3. Di app: menu **+ Scan**, tempel key, lalu klik **Cek model** (memilih model Flash yang tersedia untuk key itu).

Catatan:
- Key disimpan hanya di browser HP/laptop itu, dan dikirim langsung ke Google. Jangan bagikan key ke orang lain.
- Versi gratis punya batas request per menit/hari. Kalau muncul "batas gratis tercapai", tunggu sebentar.
- Di versi gratis, Google bisa memakai data yang dikirim untuk meningkatkan produknya. Untuk partitur biasanya tidak masalah.

## 2. Online-kan gratis di GitHub Pages
1. Bikin akun di https://github.com (kalau belum).
2. Klik **New repository**, beri nama misalnya `partitur-suara`, pilih **Public**, Create.
3. Di halaman repo: **Add file > Upload files**, upload `index.html` (README opsional), lalu **Commit changes**.
4. **Settings > Pages**: Source = **Deploy from a branch**, Branch = `main`, folder `/ (root)`, Save.
5. Tunggu 1-2 menit. Alamatnya: `https://<username>.github.io/partitur-suara/`

Setelah itu, kirim link lagu dari tombol **Bagikan link** ke grup. Teman yang buka link langsung bisa memutar.

## Format not (untuk edit)
Satu token = satu ketukan, dipisah spasi.

| Token | Arti |
|---|---|
| `6` | nada biasa |
| `1'` / `1''` | satu / dua oktaf naik (titik di atas) |
| `6,` | satu oktaf turun (titik di bawah) |
| `#5` / `b7` | kres / mol (angka dicoret) |
| `-` | tahan nada sebelumnya 1 ketukan |
| `r` | diam 1 ketukan |
| `[7 1']` | beberapa nada dalam 1 ketukan |

Label baris: `S`, `A`, `T`, `B`, atau gabungan `SA`, `TB`, `ST`, `AB`, `ALL`.
Tenor dan Bass dibunyikan satu oktaf di bawah tulisan. Nada `1` = DO di oktaf tengah (antara F3 dan E4).
