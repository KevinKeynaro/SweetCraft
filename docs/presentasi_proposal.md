# **PENJELASAN PROPOSAL SweetCraft**

## **1. Identifikasi Kebutuhan/Peluang**

SweetCraft dibuat karena banyak penjual kue masih menggunakan WhatsApp dan Instagram untuk berjualan. Namun, pembeli sering kesulitan mengetahui ketersediaan produk. Oleh karena itu, SweetCraft hadir untuk mempermudah penjual mengelola stok dan pesanan serta membantu pembeli memesan kue.

## **2. Kreativitas Gagasan**

SweetCraft merupakan aplikasi mobile yang menyediakan dua jenis pemesanan, yaitu Ready Stock untuk kue yang tersedia dan Custom Pre-Order untuk kue pesanan khusus yang harganya disepakati antara penjual dan pembeli. Aplikasi ini dikembangkan menggunakan Flutter, Express.js, dan MySQL.

## **3. Inovasi/Nilai Tambah**

Keunggulan SweetCraft adalah pengelolaan stok otomatis, kesepakatan harga untuk kue custom, pengaturan status pesanan, serta batas pembatalan pesanan ready-stock selama 60 menit. Dengan begitu, pembeli lebih mudah mengetahui ketersediaan kue, sedangkan penjual dapat mengelola stok dan pesanan tanpa pencatatan manual.

## **4. Perencanaan dan Pengelolaan**

Pengerjaan SweetCraft dilakukan melalui empat tahap, yaitu pembuatan backend dan autentikasi, pengelolaan produk, pembuatan sistem pesanan, dan pengembangan tampilan Flutter. Teknologi yang digunakan meliputi Flutter, Express.js, MySQL, dan Cloudinary. Biaya pengembangan hampir nol karena menggunakan layanan gratis.

## **5. Sikap Kewirausahaan**

SweetCraft ditujukan untuk penjual kue rumahan dan pembeli. Aplikasi ini membantu penjual mengelola produk serta pesanan, sementara pembeli dapat melihat ketersediaan kue dan memesan dengan lebih mudah. Pengembangannya disesuaikan dengan kebutuhan kedua pihak.

# **ENGLISH PRESENTATION — SweetCraft**

## **1. Understanding Information**

During the SweetCraft project, I used English technical documentation from Flutter and Express.js. These documents helped me understand programming instructions, create application features, and solve errors.

## **2. Vocabulary and Technical Terms**

One of the technical terms I learned is REST API, which stands for Representational State Transfer Application Programming Interface. It is a communication system that connects the mobile application with the backend using HTTP methods such as GET, POST, PUT, and DELETE.

## **3. Oral Communication**

My project is called SweetCraft. It is a mobile bakery ordering application developed using Flutter, Express.js, MySQL, and Cloudinary. This application allows buyers to browse available cakes, order custom cakes, and track their order status. Meanwhile, sellers can manage products, update stock, set custom cake prices, and manage customer orders.

## **4. Writing**

I used several English words in the SweetCraft application interface, such as Home, Search, Pre-Order, Cart, Profile, Categories, and Products. These words are used as navigation labels and section titles to help users understand the application's features.

## **5. Accuracy of Presentation**

I chose English terms because they are short, familiar, and commonly used in mobile applications. They also make the interface look clean and modern while keeping the application easy to understand and use.

## PRESENTASI MATEMATIKA

1.
Saya membuat aplikasi pesan kue bernama SweetCraft. Bagian yang saya kerjakan meliputi backend Express.js dan MySQL, aplikasi Flutter untuk penjual dan pembeli, serta pengujian otomatis untuk memastikan keduanya berjalan benar.

2. 
Ya. Saya menggunakan jumlah (stok kue dan kuantitas pesanan), angka (harga satuan dan total harga), waktu (batas pembatalan 60 menit dan tanggal pengambilan), serta data (data produk, pesanan, dan kategori dari database).

3. 
Saya menghitung total harga dengan mengalikan harga satuan dengan jumlah pesanan, membatasi jumlah pesanan agar tidak melebihi stok, mengurangi dan mengembalikan stok, serta membandingkan umur pesanan dengan batas 60 menit.

4. 
Saya menentukan hasilnya dengan rumus matematika sederhana dan struktur data. Perkalian untuk total harga, nilai minimum dan maksimum untuk batas jumlah pesanan, modulus (sisa bagi) untuk pemisah ribuan, serta pertidaksamaan waktu untuk batas pembatalan. Semuanya ditulis sebagai kode dan diperiksa dengan tes otomatis.

5.
Bisa. Perkalian total harga ada di `create_order_page.dart` (`unitPrice * _quantity`). Pemisah ribuan memakai modulus di `product_card.dart`. Pengurangan stok `stock = stock - 1` dan batas waktu `NOW() - INTERVAL 60 MINUTE` ada di `orderController.js`.