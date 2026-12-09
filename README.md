# FillMyDish_mobile

Proyek Akhir Semester Pemrograman Berbasis Platform (E-12), Fakultas Ilmu Komputer Universitas Indonesia

## Anggota Kelompok

| Nama Lengkap | NPM | Modul |
|---|---|---|
| Nadhif Aydin Adinandra | 2506537745 | Profile |
| Musthofa Ridho | 2506606212 | Recipe Finder (Input Bahan) |
| Naira Al Humayda | 2506532233 | Saved Recipe |
| Rona Mahira | 2506657314 | Meal Plan |
| Parsya Rifqi Subhani Petrana | 2506535992 | Review |

## Deskripsi Aplikasi

FillMyDish adalah aplikasi mobile yang memberikan rekomendasi resep dan informasi gizi berdasarkan bahan makanan dan alat masak yang dimiliki pengguna. Aplikasi ini merupakan solusi dari permasalahan yang biasanya dialami oleh anak kos di mana mereka memiliki bahan makanan sisa dan alat masak yang terbatas. Melalui FillMyDish, mereka dapat memanfaatkan bahan tersebut dan menemukan resep yang sesuai agar lebih hemat dan lebih sehat.

## Informasi Proyek

### Modul dan Pembagian Kerja

1. Profile (Nadhif)
Pengguna dapat melihat profil, mengubah informasi akun dan bio, mengunggah foto profil, serta menambahkan tautan media sosial melalui fitur Connection.

2. Recipe Finder (Ridho)
Pengguna dapat mencari resep berdasarkan bahan makanan, alat masak yang dimiliki, dan bahan yang dikecualikan dengan memasukkannya ke form input.

3. Saved Recipe (Naira)
Pengguna dapat menyimpan resep yang disukai dengan button yang terdapat pada detail resep, memberikan kategori pada resep, dan menghapus resep dari tersimpan.

4. Meal Plan (Rona)
Pengguna dapat membuat rencana makan dari resep-resep yang sudah tersimpan dan mengeditnya, seperti menambahkan resep baru atau menghapus resep yang sudah ada.

5. Review (Parsya)
Pengguna dapat memberikan ulasan terhadap website, mengedit ulasan, menghapus ulasan, dan memberikan bintang berdasarkan kepuasan mereka.

### Peran Pengguna

| Peran | Akses di aplikasi |
|---|---|
| Guest (belum login) | Home, cari resep, review (hanya lihat), login/register |
| User | Semua fitur: cari resep, simpan resep, meal plan, review, profil |
| Moderator | Fitur User + halaman log request mencurigakan (flag/clear) |
| Admin (Django admin, hanya di web) | Menyembunyikan review lewat `is_visible`; di aplikasi, review tersebut tidak ditampilkan |

### API
Flutter akan meminta data melalui REST API FillMyDish di Django. Django mengambil data dari database dan mengirimkannya sebagai JSON untuk ditampilkan di Flutter. Spoonacular adalah layanan eksternal yang dipanggil oleh Django untuk mencari resep. Pada Checkpoint 1, navigasi Flutter dan endpoint Django disiapkan terpisah, jadi data API belum ditampilkan di Flutter.

https://spoonacular.com/food-api/docs

### Daftar API Tiap Modul
1. Profile : GET /api/profile-page/
2. Recipe Finder : GET /api/recipes/
3. Saved Recipe : GET /api/saved-recipes/
4. Meal Plan : GET /api/meal-plans/ 
5. Review : GET/POST /api/review/ dan PATCH/DELETE /api/review/<id>/

### Figma

https://www.figma.com/files/team/1569679838448420365/folder/655611366?fuid=1687367044933420310

### Menjalankan Review di Android Emulator

Dari repo Django `FillMyDish`, jalankan perintah berikut dengan dependensi
`requirements.txt` sudah terpasang.

```sh
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

Dari repo Flutter, jalankan `flutter run` pada Android Emulator. API lokal
menggunakan `http://10.0.2.2:8000` secara default. Untuk server Django lain,
jalankan `flutter run --dart-define=API_BASE_URL=https://alamat-server`.

Buka tab **Review** untuk membaca ulasan tanpa login. Gunakan akun Django untuk
menulis ulasan serta mengedit atau menghapus ulasan sendiri.

### Cara Menggunakan Recipe Finder

Setelah login, buka tab **Find** atau tombol **Find Recipe** pada home screen. Setelah dibuka akan muncul sebuah menu:
![Input menu](assets/images/image.png)

Ada 3 field yang bisa diisi yaitu: Add Ingredients, Exclude Ingredients, dan Tools. Setiap field wajib diisi menggunakan bahasa Inggris untuk menyesuaikan dengan API eksternal yang dipakai. Add Ingredients merupakan satu-satunya field yang wajib diisi dengan minimal 1 bahan. Alat yang diisi harus disesuaikan dengan ketentuan API sehingga input tidak valid akan melibatkan sebuah error. Alat yang diperbolehkan bisa dilihat [di sini](assets/wordlist/wordlist.txt) Pemencetan enter pada baris terakhir pada suatu field akan menghasilkan sebuah baris baru sehingga jumlah isiannya tidak terbatas. Setelah selesai memasukkan input yang diinginkan akan muncul sebuah popup konfirmasi:   
![Confirmation popup](assets/images/image1.png)

Jika belum susuai bisa kembali ke menu input dengan pencet tombol cancel dan mengganti apa yang diingin. Jika sudah sesuai silahkan pencet tombol confirm dan querynya bakal dikirim ke server. Konfirmasi querynya sudah terkirim merupakan sebuah loading screen yang akal muncul. Setelah sudah mendapat respons dari server hasil pencariannya akan ditambilkan:
![Example results](assets/images/image2.png)

Jika ingin kembali ke menu input tinggal pencet back button yang tersedia atau pun back button pada HP. Setiap resep hasil pencarian dapat dipencet lagi untuk melihat informasi lebih mendalam tentang resep tersebut. 
![Example details](assets/images/image3.png)

Jika tertarik pada resepnya bisa disimpan dengan pencet tombol save recipe. 