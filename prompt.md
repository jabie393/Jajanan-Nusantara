Buatkan aplikasi mobile Flutter bernama **"Jajanan Nusantara"** (Ensiklopedia Digital Jajanan Nusantara - Jawa Timur / Se-Blitar Raya) dengan mengikuti secara presisi tata letak, alur halaman, warna, dan komponen dari gambar UI yang saya lampirkan.

### 1. Aturan Bahasa & Standar Kode (Wajib)

- **Tampilan Antarmuka (UI/UX):** 100% menggunakan **Bahasa Indonesia** yang natural dan ramah pembaca (label tombol, judul halaman, placeholder pencarian, deskripsi jajanan, resep, langkah pembuatan, hingga pesan error).
- **Source Code, Struktur & Data:** 100% menggunakan **Bahasa Inggris** (`snake_case` untuk nama file dan key JSON, `PascalCase` untuk nama class/widget, `camelCase` untuk variabel/fungsi, serta komentar kode dalam Bahasa Inggris). Contoh: `snack_model.dart`, `snack_repository.dart`, `home_screen.dart`, `is_favorite`, `origin_region`.

### 2. Optimasi Performa untuk HP Low-Range (Sangat Penting)

Aplikasi ini harus sangat ringan, cepat, hemat RAM, dan lancar di perangkat Android spesifikasi rendah (_low-range_):

- **Arsitektur Offline-First:** Simpan seluruh data teks dan gambar thumbnail di lokal (`assets/data/snacks.json` dan `assets/images/`). Hindari penggunaan library _state management_ yang berat; cukup gunakan `ValueNotifier` / `ChangeNotifier` bawaan Flutter dan `SharedPreferences` untuk menyimpan daftar favorit.
- **Manajemen Memori Gambar:** Gunakan `GridView.builder` dan `ListView.builder` (lazy loading) serta atur parameter `cacheWidth` dan `cacheHeight` pada widget `Image.asset` agar ukuran bitmap di RAM kecil dan tidak menyebabkan _lag_ atau _Out of Memory (OOM)_.
- **Embed YouTube Hemat Memori:** Pada tab **Video Edukasi**, **jangan** langsung memuat `YoutubePlayer` / WebView saat halaman baru dibuka. Tampilkan gambar thumbnail beserta tombol _Play_ terlebih dahulu (seperti di layar ke-6 pada gambar). Widget pemutar YouTube (`youtube_player_flutter`) baru diinisialisasi _hanya_ ketika pengguna menekan tombol _Play_ (dan tampilkan pesan ramah jika sedang offline).
- **Animasi Ringan:** Hindari efek blur berat (`BackdropFilter`) atau animasi kompleks yang membebani GPU.

### 3. Desain & Palet Warna (Sesuai Gambar Referensi)

- **Warna Utama (Primary):** Deep Teal / Hijau Tua (`#0B666A` / `#085457`) untuk AppBar, header, dan tombol aktif.
- **Warna Latar:** Putih bersih (`#FFFFFF`) dan Abu-abu sangat muda (`#F5F7F8`) untuk latar kartu/input.
- **Aksen Splash Screen:** Emas Kuning (`#E5C158`) untuk judul bergaya skrip pada halaman pembuka.

### 4. Struktur Halaman (Samakan dengan 6 Layar di Gambar)

1. **Halaman Pembuka / Welcome Screen (Layar 1):**
   - Latar belakang hijau tua (`#0B666A`) dengan motif batik halus (bisa menggunakan `CustomPainter` atau overlay pola tipis agar ringan).
   - Teks atas: `"Ensiklopedia Digital"`, judul besar kuning emas: `"Jajanan Nusantara"`, badge kapsul putih bertuliskan `"Jawa Timur (Se-Blitar Raya)"`.
   - Ilustrasi tampah berisi aneka jajanan tradisional di bagian tengah.
   - Tombol putih di bagian bawah bertuliskan `"Masuk"` untuk berpindah ke halaman utama.

2. **Halaman Utama & Favorit dengan Floating Bottom Nav (Layar 2 & 3):**
   - **Floating Bottom Navigation:** Kapsul putih melayang di bagian bawah dengan 2 ikon: **Beranda** (ikon rumah) dan **Favorit** (ikon hati).
   - **Tab Beranda ("Koleksi Jajanan"):** Header hijau tua melengkung/tegas di atas dengan judul `"Koleksi Jajanan"` dan kolom pencarian (`"Cari jajanan..."`). Di bawahnya terdapat **Grid 3 kolom** berisi kartu jajanan (foto di atas, nama jajanan di bawah seperti _Klepon, Onde-Onde, Gethuk, Sawut, Nagasari, Mendut_, dll.).
   - **Tab Favorit ("Favorit"):** Tampilan serupa dengan judul `"Favorit"` dan kolom pencarian, namun hanya menampilkan daftar jajanan yang telah ditandai hati (_favorite_) oleh pengguna.

3. **Halaman Detail Jajanan dengan 3 Sub-Tab Internal (Layar 4, 5, 6):**
   - Header hijau tua dengan tombol kembali (`<`) dan judul dinamis sesuai sub-tab yang aktif (`"Sejarah & Budaya"`, `"Bahan"`, atau `"Video Edukasi"`).
   - **Media Banner di Atas:** Foto jajanan ukuran penuh. Khusus saat sub-tab **Video Edukasi** aktif, muncul ikon tombol _Play_ di tengah banner untuk memutar video YouTube tersemat.
   - **Baris Judul & Aksi:** Nama jajanan (misal: `"Klepon"`) di kiri, serta ikon **Favorit (Hati)** dan **Bagikan (Share)** di kanan.
   - **3 Tombol Tab Kapsul (Pill Tabs):** `Profil` | `Bahan` | `Video Edukasi` (tab yang aktif berwarna hijau tua dengan teks putih, yang tidak aktif berwarna abu-abu).
   - **Isi Sub-Tab 1 — `Profil` (Layar 4):**
     - Metadata dengan ikon: **Asal Daerah** (contoh: _Blitar Raya, Jawa Timur_), **Jenis** (contoh: _Kue Tradisional_), **Cita Rasa** (contoh: _Manis, Gurih_).
     - Bagian **"Sejarah Singkat"** beserta teks deskripsi dan tautan/tombol `"Baca selengkapnya"` untuk menampilkan/melipat teks sejarah lengkap.
   - **Isi Sub-Tab 2 — `Bahan` (Layar 5):**
     - Judul bagian `"Bahan"` diikuti daftar bernomor takaran bahan (contoh: _1. 100 gram tepung ketan_, _2. 10 ml air daun pandan_, dst.).
   - **Isi Sub-Tab 3 — `Video Edukasi` (Layar 6):**
     - Judul bagian **"Langkah Pembuatan"**, diikuti baris info singkat (_Estimasi waktu_, _Teknik masak_, _Tingkat kesulitan_).
     - Daftar langkah bernomor dengan lingkaran hijau tua (`1`, `2`, `3`, `4`), judul langkah tebal, dan penjelasan singkat.
     - Kotak tips di bagian paling bawah (contoh: _"Tips: Pastikan adonan tertutup rapat agar gula merah tidak bocor saat direbus."_).

### 5. Data Dummy Awal (`assets/data/snacks.json`)

Buatkan 6–9 data dummy jajanan khas Jawa Timur / Blitar Raya yang lengkap (Klepon, Onde-Onde, Gethuk, Sawut, Nagasari, Mendut) dengan struktur field Bahasa Inggris (`id`, `name`, `origin`, `category`, `taste`, `short_history`, `full_history`, `ingredients`, `cooking_time`, `cooking_method`, `difficulty`, `steps`, `tips`, `image_asset`, `youtube_video_id`).

Buatkan struktur folder yang bersih (`lib/models`, `lib/repositories`, `lib/screens`, `lib/widgets`, `lib/theme`) beserta seluruh kode lengkapnya.
