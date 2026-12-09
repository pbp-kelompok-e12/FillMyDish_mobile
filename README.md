# FillMyDish Mobile

Proyek Akhir Semester Pemrograman Berbasis Platform (PBP), kelompok E-12, Fakultas Ilmu Komputer, Universitas Indonesia.

## Deskripsi Aplikasi

**FillMyDish** adalah aplikasi mobile untuk membantu pengguna menemukan resep berdasarkan bahan makanan dan alat masak yang tersedia. Aplikasi juga menampilkan informasi resep dan gizi, serta menyediakan fitur untuk menyimpan resep, menyusun meal plan, mengelola profil, dan memberi ulasan. FillMyDish membantu pengguna—termasuk anak kos yang memiliki sisa bahan makanan dan alat masak terbatas—memanfaatkan bahan tersebut agar dapat memasak dengan lebih praktis, hemat, dan sehat.

## Anggota Kelompok

| Nama Lengkap | NPM | Modul |
|---|---:|---|
| Nadhif Aydin Adinandra | 2506537745 | Profile |
| Musthofa Ridho | 2506606212 | Recipe Finder (Input Bahan) |
| Naira Al Humayda | 2506532233 | Saved Recipe |
| Rona Mahira | 2506657314 | Meal Plan |
| Parsya Rifqi Subhani Petrana | 2506535992 | Review |

## Modul Aplikasi

| Modul | Penanggung jawab | Fungsi utama |
|---|---|---|
| Profile | Nadhif Aydin Adinandra | Melihat dan memperbarui informasi akun, foto profil, bio, dan tautan Connections. |
| Recipe Finder | Musthofa Ridho | Mencari resep berdasarkan bahan, alat masak, dan bahan yang ingin dikecualikan. |
| Saved Recipe | Naira Al Humayda | Menyimpan, mencari, memfilter, mengubah kategori/Favorite, melihat detail, dan menghapus resep tersimpan. |
| Meal Plan | Rona Mahira | Membuat, melihat, mengedit, dan menghapus kumpulan resep sebagai rencana makan. |
| Review | Parsya Rifqi Subhani Petrana | Membaca, memfilter, mengurutkan, menulis, mengedit, dan menghapus ulasan. |

## Modul dan Pembagian Kerja

1. **Profile — Nadhif Aydin Adinandra**  
   Pengguna dapat melihat dan memperbarui informasi akun dan bio, mengunggah foto profil, serta menambahkan tautan media sosial melalui fitur Connections.

2. **Recipe Finder — Musthofa Ridho**  
   Pengguna dapat mencari resep berdasarkan bahan makanan, alat masak yang dimiliki, dan bahan yang ingin dikecualikan melalui formulir input.

3. **Saved Recipe — Naira Al Humayda**  
   Pengguna dapat menyimpan resep dari halaman detail, memberi kategori, mencari dan memfilter resep, mengubah status Favorite, melihat detail, serta menghapus resep tersimpan.

4. **Meal Plan — Rona Mahira**  
   Pengguna dapat membuat dan mengelola rencana makan dari resep yang sudah disimpan, termasuk memperbarui judul, deskripsi, dan daftar resep.

5. **Review — Parsya Rifqi Subhani Petrana**  
   Pengguna dapat membaca, memberi rating, menulis, mengedit, dan menghapus ulasan.

## Peran Pengguna

| Peran | Akses di aplikasi |
|---|---|
| Guest (belum login) | Home, membaca ulasan, serta masuk atau mendaftar melalui Profile. Pencarian resep dan fitur pengelolaan data memerlukan login. |
| User | Fitur pencarian resep, Saved Recipe, Meal Plan, Review, dan Profile setelah login. |
| Moderator | Fitur User dan halaman Logs untuk melihat atau menangani request mencurigakan (flag/clear). |
| Admin Django | Administrasi di situs Django, termasuk menyembunyikan ulasan melalui `is_visible`. Ulasan tersembunyi tidak ditampilkan di aplikasi. |

## Integrasi Data Mobile dan Website PWS

Aplikasi Flutter dan situs web FillMyDish dari Proyek Tengah Semester berkomunikasi dengan backend Django yang sama saat terhubung ke deployment PWS. Aplikasi mobile mengirim HTTP request ke endpoint **Django REST Framework (DRF)**. DRF memvalidasi request dan autentikasi, Django memproses operasi melalui model serta database, lalu backend mengembalikan response JSON untuk ditampilkan di aplikasi.

Untuk endpoint yang membutuhkan autentikasi, aplikasi menyertakan token pada header:

```http
Authorization: Token <token>
```

Karena website dan aplikasi mobile terhubung ke backend serta database yang sama, data seperti resep tersimpan, Meal Plan, profil, dan ulasan dapat diakses dari kedua platform menggunakan akun yang sama, sesuai izin pengguna. Recipe Finder meminta data melalui backend Django; Django yang berkomunikasi dengan Spoonacular. Aplikasi mobile tidak mengakses Spoonacular secara langsung.

```text
Flutter Mobile ─┐
                ├──> Django REST Framework (PWS) <──> Database
Website (PWS) ──┘               │
                                └──> Spoonacular (pencarian resep)
```

Pada Checkpoint 1, navigasi Flutter dan endpoint Django disiapkan terpisah. Integrasi data mobile dilanjutkan melalui DRF pada pengembangan berikutnya; README ini menjelaskan alur dan endpoint yang digunakan oleh modul-modul aplikasi.

### Endpoint API Tiap Modul

| Modul | Method dan endpoint | Kegunaan |
|---|---|---|
| Profile | `GET /api/profile-page/`, `PATCH /api/profile-page/` | Mengambil dan memperbarui profil. Pembaruan foto menggunakan `multipart/form-data`. |
| Recipe Finder | `GET /api/recipes/`, `GET /api/recipes/<id>/` | Mencari resep dan mengambil detail resep. |
| Saved Recipe | `GET`, `POST /api/saved-recipes/`; `GET`, `PATCH`, `DELETE /api/saved-recipes/<id>/` | Mengelola resep tersimpan milik pengguna. |
| Meal Plan | `GET`, `POST /api/meal-plans/`; `GET`, `PATCH`, `DELETE /api/meal-plans/<id>/` | Mengelola Meal Plan dan item resepnya. |
| Review | `GET`, `POST /api/review/`; `PATCH`, `DELETE /api/review/<id>/` | Membaca ulasan dan mengelola ulasan milik pengguna. |

Referensi layanan resep eksternal: [Spoonacular Food API](https://spoonacular.com/food-api/docs).

## Desain Figma

[Buka desain FillMyDish di Figma](https://www.figma.com/files/team/1569679838448420365/folder/655611366?fuid=1687367044933420310)

## APK

Tautan APK dapat ditambahkan setelah Checkpoint 1. APK belum disertakan pada README ini.

## Menjalankan Aplikasi

### Backend Django Lokal

Dari repositori Django `FillMyDish`, pastikan dependensi pada `requirements.txt` sudah terpasang. Jalankan migrasi dan server:

```sh
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### Aplikasi Flutter

Dari direktori repositori Flutter:

```sh
flutter pub get
flutter run
```

Secara default, Android Emulator mengakses backend lokal melalui `http://10.0.2.2:8000`. Untuk menggunakan deployment PWS, tentukan base URL backend:

```sh
flutter run --dart-define=API_BASE_URL=https://alamat-pws
```

Ganti `https://alamat-pws` dengan base URL deployment Django kelompok.

Untuk membaca ulasan, buka tab **Review**. Gunakan akun Django untuk menulis ulasan serta mengedit atau menghapus ulasan sendiri.

### Menjalankan Review di Android Emulator

Pastikan backend Django berjalan pada `0.0.0.0:8000`, lalu jalankan aplikasi Flutter pada Android Emulator. Alamat backend lokal untuk emulator adalah `http://10.0.2.2:8000`. Buka tab **Review** untuk membaca ulasan tanpa login; gunakan akun Django untuk menulis, mengedit, atau menghapus ulasan sendiri.

## Cara Menggunakan Recipe Finder

Setelah login, buka tab **Find** atau tekan **Find Recipe** pada Home. Form pencarian memiliki tiga kolom: **Add Ingredients**, **Exclude Ingredients**, dan **Tools**. Masukkan istilah bahan dan alat masak dalam bahasa Inggris agar sesuai dengan layanan pencarian. **Add Ingredients** adalah satu-satunya kolom wajib diisi dan harus berisi minimal satu bahan. Daftar alat yang didukung dapat dilihat pada [wordlist](assets/wordlist/wordlist.txt).

Tekan Enter pada baris terakhir suatu kolom untuk menambahkan baris input. Setelah mengisi form, periksa kriteria pada dialog konfirmasi. Tekan **Cancel** untuk kembali mengubah input atau **Confirm** untuk mengirim pencarian. Aplikasi menampilkan indikator loading saat menunggu respons backend, lalu menampilkan hasil pencarian.

![Form pencarian resep](assets/images/image.png)

![Dialog konfirmasi pencarian](assets/images/image1.png)

Tekan salah satu kartu hasil untuk membuka detail resep. Untuk kembali, gunakan tombol kembali pada halaman atau perangkat. Tekan **Save Recipe** pada detail resep untuk menyimpannya.

![Hasil pencarian resep](assets/images/image2.png)

![Detail resep](assets/images/image3.png)

## Dokumentasi Modul

### Profile Page

Halaman **Profile** digunakan untuk melihat dan memperbarui informasi akun pengguna. Pengguna perlu login, lalu memilih tab **Profile** pada bottom navigation bar.

#### Melihat Profil

Setelah halaman Profile dibuka, aplikasi mengambil data dari `GET /api/profile-page/` dengan token autentikasi. Informasi yang ditampilkan meliputi:

- **Profile Picture**: foto profil. Jika belum tersedia, aplikasi menampilkan inisial nama pengguna.
- **Username**: nama pengguna yang diawali `@`.
- **Full Name**: nama lengkap pengguna.
- **Bio**: deskripsi singkat. Jika belum diisi, halaman menampilkan `No bio yet`.
- **Connections**: tautan media sosial atau platform lain. Jika belum ada, halaman menampilkan `No connections yet`.

Saat data sedang dimuat, aplikasi menampilkan indikator loading. Jika request gagal, pesan error ditampilkan dan pengguna dapat menekan **Try again**.

#### Mengedit Profil

Tekan **Edit** untuk membuka formulir **Edit Profile**. Pengguna dapat memperbarui:

1. **Profile Picture** — pilih foto melalui **Choose a photo**.
2. **Full Name** — nama lengkap.
3. **Username** — nama pengguna.
4. **Email** — alamat email.
5. **Date of Birth** — tanggal lahir melalui date picker.
6. **Bio** — deskripsi singkat.
7. **Connections** — tautan media sosial.

Platform dan URL Connection harus diisi berpasangan. URL harus valid dan menyertakan skema, misalnya `https://instagram.com/username`. Tekan **Update Profile** untuk menyimpan atau **Cancel** untuk membatalkan. Jika berhasil, aplikasi menampilkan `Profile updated successfully.` dan memperbarui informasi profil.

#### Connections, Login, dan Logout

- Tekan salah satu Connection untuk membuka URL melalui aplikasi eksternal yang tersedia.
- Pengguna perlu login untuk melihat dan mengubah informasi profil.
- Tekan **Logout** untuk keluar. Token autentikasi dihapus dan pengguna diarahkan ke halaman autentikasi.

#### Integrasi API Profile

| Kebutuhan | Method | Endpoint |
|---|---|---|
| Mengambil data profil | `GET` | `/api/profile-page/` |
| Memperbarui data profil | `PATCH` | `/api/profile-page/` |

Request menggunakan `Authorization: Token <token>`. Pembaruan memakai `multipart/form-data` agar teks dan foto dapat dikirim bersama. Data dipetakan menggunakan model `ProfileData`.

### Saved Recipe

Modul **Saved Recipe** memungkinkan pengguna menyimpan dan mengelola resep yang disukai dari Recipe Finder serta menggunakannya dalam Meal Plan.

#### Fitur

- Menampilkan daftar resep tersimpan milik pengguna.
- Menyimpan resep dari Recipe Details dan mencegah duplikasi.
- Mencari resep berdasarkan nama dan memfilter kategori makanan.
- Melihat detail resep, foto, informasi gizi, bahan makanan, dan langkah memasak.
- Mengubah kategori melalui popup **Edit**.
- Mengubah status Favorite melalui ikon love.
- Menghapus resep melalui popup konfirmasi.
- Mengintegrasikan resep tersimpan dengan Meal Plan.
- Membatasi akses agar pengguna hanya dapat mengelola resep miliknya.

#### Alur Penggunaan

1. Login dan buka **Find Recipe**.
2. Pilih resep, lalu tekan **Save Recipe** pada halaman detail.
3. Setelah tersimpan, tombol berubah menjadi **View Saved Recipes**.
4. Buka **Saved Recipe** untuk melihat dan mengelola koleksi.
5. Gunakan Search, Filter, Favorite, Edit, atau Delete sesuai kebutuhan.

#### Integrasi Data Mobile dan Web (PWS)

`SavedRecipeService` mengirim HTTP request melalui `ApiClient` ke backend Django pada PWS melalui DRF. Request menggunakan token autentikasi. Backend memproses operasi database dan mengembalikan JSON yang dipetakan menjadi objek `SavedRecipe` untuk ditampilkan di aplikasi.

Website dan aplikasi mobile menggunakan database yang sama ketika terhubung ke PWS. Karena itu, resep yang disimpan dapat diakses melalui kedua platform menggunakan akun yang sama.

```text
Flutter → REST API → Django (PWS) → Database → JSON Response → Flutter
```

#### Endpoint API Saved Recipe

| Method | Endpoint | Fungsi |
|---|---|---|
| `GET` | `/api/saved-recipes/` | Menampilkan daftar resep. |
| `POST` | `/api/saved-recipes/` | Menyimpan resep. |
| `GET` | `/api/saved-recipes/<id>/` | Mengambil detail resep. |
| `PATCH` | `/api/saved-recipes/<id>/` | Mengubah kategori atau Favorite. |
| `DELETE` | `/api/saved-recipes/<id>/` | Menghapus resep. |

#### File Utama Saved Recipe

- `lib/models/saved_recipe.dart` — model data resep tersimpan.
- `lib/screens/saved_recipe_page.dart` — tampilan dan pengelolaan resep.
- `lib/widgets/saved_recipe_card.dart` — komponen kartu resep.
- `lib/services/saved_recipe_service.dart` — integrasi REST API.
- `lib/screens/details_page.dart` — detail resep untuk Recipe Finder dan Saved Recipe.
- `lib/screens/details_loader.dart` — pengambilan detail dan penyimpanan resep.

### Recipe Finder

Halaman **Recipe Finder** digunakan untuk mencari resep berdasarkan bahan dan alat yang ditentukan. Pengguna dapat membuka halaman melalui tombol pada Home atau tab **Find**. Pengguna perlu login untuk mengakses fitur pencarian.

#### Finding Recipes

Setelah pengguna mengirim form, aplikasi mengirim request `GET /api/recipes/` dengan kriteria pencarian. JSON dari backend diubah menjadi kartu resep. Setiap kartu dapat dibuka untuk mengambil detail melalui `GET /api/recipes/<id>/`. Aplikasi menyediakan penanganan untuk resep yang tidak ditemukan atau ketika request mengalami masalah.

#### Integrasi API Recipe Finder

| Kebutuhan | Method | Endpoint |
|---|---|---|
| Mencari resep berdasarkan input | `GET` | `/api/recipes/` |
| Melihat detail resep | `GET` | `/api/recipes/<id>/` |

Request menggunakan `Authorization: Token <token>`. Data pencarian dipetakan ke model `RecipeSummary`, sedangkan detail dipetakan ke `RecipeDetail`.

#### Penggunaan AI pada Recipe Finder

AI digunakan untuk membantu pembuatan kode frontend, menerjemahkan desain yang sudah ditentukan menjadi antarmuka Flutter, membantu beberapa bagian kode backend saat mengadaptasi kode ke DRF, serta menganalisis error. Hasil bantuan AI tetap diperiksa dan diuji agar endpoint sesuai kebutuhan dan tidak menghilangkan fungsionalitas.

- [Percakapan AI Recipe Finder 1](https://claude.ai/share/0e394779-872f-4640-bc39-82e5318d97b3)
- [Percakapan AI Recipe Finder 2](https://claude.ai/share/65c24b02-1c31-4633-8f86-e23704985afd)

### Meal Plan

Halaman **Meal Plan** digunakan untuk membuat dan mengelola kumpulan resep milik pengguna. Pengguna perlu login, lalu memilih tab **Plan** pada bottom navigation bar.

#### Melihat Meal Plan

Saat halaman Plan dibuka, aplikasi mengambil daftar Meal Plan milik pengguna dari `GET /api/meal-plans/` menggunakan token autentikasi. Jika belum ada Meal Plan, aplikasi menampilkan pesan bahwa daftar masih kosong.

Pengguna dapat menekan Meal Plan untuk membuka detail. Halaman detail mengambil data melalui `GET /api/meal-plans/<id>/` dan menampilkan resep yang ada. Jika belum ada resep, halaman menampilkan pesan bahwa Meal Plan tersebut masih kosong.

#### Membuat Meal Plan

Tekan **Make a New One**, isi judul dan deskripsi, lalu tekan **Add** untuk membuka pemilihan resep dari Saved Recipe. Setelah memilih resep, tekan **Save Meal Plan**. Meal Plan baru hanya dapat disimpan jika setidaknya satu resep dipilih.

#### Mengedit Meal Plan

Pada halaman detail, tekan **Edit Your Plan** untuk membuka formulir judul dan deskripsi. Tekan **Cancel** untuk membatalkan, **Skip** untuk melewati perubahan judul dan deskripsi, atau **Next** untuk lanjut memilih resep. Perubahan judul, deskripsi, dan daftar resep baru disimpan setelah pengguna menekan **Save Changes** pada halaman pemilihan resep.

#### Menghapus Meal Plan

Tekan **Delete** pada Meal Plan, lalu pilih **Yes** pada dialog konfirmasi. Tekan **Cancel** untuk membatalkan. Penghapusan menggunakan `DELETE /api/meal-plans/<id>/`; endpoint tersebut harus tersedia pada backend deployment yang digunakan.

#### Integrasi API Meal Plan

| Kebutuhan | Method | Endpoint |
|---|---|---|
| Mengambil daftar Meal Plan | `GET` | `/api/meal-plans/` |
| Membuat Meal Plan | `POST` | `/api/meal-plans/` |
| Mengambil detail Meal Plan | `GET` | `/api/meal-plans/<id>/` |
| Memperbarui Meal Plan | `PATCH` | `/api/meal-plans/<id>/` |
| Menghapus Meal Plan | `DELETE` | `/api/meal-plans/<id>/` |
| Mengambil resep untuk dipilih | `GET` | `/api/saved-recipes/` |

Request menggunakan `Authorization: Token <token>`. Data dipetakan menggunakan model `MealPlan`, `MealPlanItem`, dan `MealPlanRecipe`. Resep yang tersedia untuk dipilih berasal dari Saved Recipe milik pengguna.

#### File Utama Meal Plan

- `lib/models/meal_plan.dart` — model Meal Plan, item Meal Plan, dan resep.
- `lib/screens/meal_plan_page.dart` — daftar Meal Plan dan aksi penghapusan.
- `lib/screens/meal_plan_detail_page.dart` — detail Meal Plan dan tombol **Edit Your Plan**.
- `lib/screens/meal_plan_form_page.dart` — formulir judul dan deskripsi.
- `lib/screens/meal_plan_recipe_selection_page.dart` — pemilihan resep dan penyimpanan perubahan.
- `lib/services/meal_plan_api.dart` — request API untuk operasi Meal Plan.
- `lib/services/saved_recipe_service.dart` — mengambil resep tersimpan untuk dipilih.

### Review Page

Halaman **Review** digunakan untuk membaca dan memberikan ulasan tentang FillMyDish. Pengunjung dapat membaca ulasan tanpa login.

#### Melihat, Memfilter, dan Mengurutkan Ulasan

Aplikasi mengambil ulasan yang terlihat dari `GET /api/review/`. Setiap ulasan menampilkan nama penulis, tanggal, pesan, dan rating. Tarik daftar ke bawah untuk memuat ulang atau tekan **Retry** jika daftar gagal dimuat.

- **All Reviews** menampilkan seluruh ulasan yang terlihat. Setelah login, **My Reviews** menampilkan ulasan sendiri.
- **Rating** memfilter ulasan dari satu hingga lima bintang. **All ratings** menampilkan semua rating; **Clear rating filter** menghapus filter.
- **Sort by** mengurutkan berdasarkan **Newest** (bawaan), **Oldest**, **Highest rated**, atau **Lowest rated**. Pengurutan berlaku pada hasil filter yang aktif.

#### Menulis, Mengedit, dan Menghapus Ulasan

Tekan **Write a review** dan login jika diminta. Pilih rating dari satu hingga lima, isi pesan, lalu tekan **Save**. Jika penyimpanan gagal, formulir tetap terbuka agar request dapat dicoba kembali.

Untuk mengedit atau menghapus, buka menu pada ulasan milik sendiri. Pilih **Edit** untuk mengubah pesan atau rating, lalu tekan **Save**. Pilih **Delete** untuk menghapus, lalu konfirmasi dengan **Delete** atau batalkan dengan **Cancel**.

#### Integrasi API Review

| Kebutuhan | Method | Endpoint |
|---|---|---|
| Mengambil daftar ulasan | `GET` | `/api/review/` |
| Membuat ulasan | `POST` | `/api/review/` |
| Memperbarui ulasan sendiri | `PATCH` | `/api/review/<id>/` |
| Menghapus ulasan sendiri | `DELETE` | `/api/review/<id>/` |

Operasi tulis menggunakan `Authorization: Token <token>`. Saat login, aplikasi juga mengirim token pada request `GET`. Respons JSON dipetakan ke model `Review`. Field `is_owner` menentukan isi **My Reviews** serta akses ke menu edit dan hapus.

#### File Utama Review

- `lib/screens/review_page.dart` — daftar, filter, pengurutan, dan formulir ulasan.
- `lib/models/review.dart` — model data ulasan.
- `lib/services/api_client.dart` — request API dan header autentikasi.
- `test/review_page_test.dart` — pengujian widget Review.

### Penggunaan AI pada Review

AI digunakan untuk membantu menghubungkan antarmuka Flutter dengan API Django, mengimplementasikan fitur ulasan, menambahkan filter dan pengurutan, menganalisis serta memperbaiki bug, dan membantu menyelesaikan konflik saat proses merge branch. Hasil bantuan AI ditinjau kembali selama pengembangan.

### Video

https://drive.google.com/file/d/1Y7Gbet81PW4F854ODueq2LPVhf9zkHdF/view?usp=sharing

### APK

https://github.com/pbp-kelompok-e12/FillMyDish_mobile/actions/runs/48343577542/artifacts/16305901327
