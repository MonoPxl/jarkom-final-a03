# Panduan Praktikum Final Jaringan Komputer — Bagian B

Panduan ini membantu kelompok memindahkan hasil simulasi Bagian A (GNS3) ke perangkat fisik: tiga MikroTik RouterBOARD, switch Mercusys, PC fisik, dan Ubuntu VM sebagai SRV-Yan.

> **Fokus utama Bagian B:** Ubuntu VM harus terhubung ke LAN Yan melalui **Bridged Networking pada adapter Ethernet fisik**. VM memperoleh `192.171.2.130` dari DHCP R3 melalui **static lease berdasarkan MAC address virtual NIC Ubuntu**.

> **Sumber spesifikasi:** Praktikum Final Jaringan Komputer, Bagian B (halaman 7 PDF), dengan topologi, pemetaan port, subnet, dan policy dari Bagian A. Bila instruksi asisten/penguji berbeda, ikuti instruksi praktikum yang berlaku.

---

## 1. Apa yang berubah dari Bagian A ke Bagian B?

| Komponen | Bagian A — GNS3 | Bagian B — Perangkat fisik |
|---|---|---|
| R1, R2, R3 | MikroTik CHR | MikroTik RouterBOARD |
| Backbone | Ethernet Switch GNS3 | Switch Mercusys (unmanaged) |
| RhodesIsland, Ursus, Laterano | `netics-pc` | PC fisik |
| SRV-Yan | `netics-pc` berbasis Alpine Linux | Ubuntu VM di laptop kelompok, bridged ke Ethernet |
| WAN R1 | NAT1 GNS3 | Kabel WAN ITS dari ruang LP2 |
| Pengelolaan router | Console GNS3 | Laptop manajemen melalui jaringan Backbone |

**Ketentuan penting dari PDF:** laptop yang menjalankan Ubuntu VM SRV-Yan harus berbeda dari laptop yang digunakan untuk mengelola MikroTik melalui Backbone.

### Pembagian peran kelompok yang disarankan

1. **Laptop manajemen:** mengakses R1, R2, dan R3 melalui WinBox/terminal dari Backbone.
2. **Laptop server:** menjalankan Ubuntu VM untuk BIND dan NGINX; Ethernet laptop ini di-bridge ke R3 ether1.
3. **Operator router/kabel:** memasang kabel, memeriksa port, dan membantu reset/import konfigurasi.
4. **Penguji/dokumentasi:** menguji DHCP, OSPF, DNS, HTTP, policy firewall, serta mengambil bukti.

Satu orang boleh merangkap tugas, tetapi laptop server dan laptop manajemen tetap harus berbeda.

---

## 2. Rancangan IP yang digunakan kelompok

Alamat berikut memakai prefix kelompok `192.171.0.0/22` seperti yang digunakan pada penyelesaian Bagian A. Jika prefix resmi kelompok berbeda, ganti seluruh alamat secara konsisten mengikuti alokasi asisten.

### 2.1 Tabel subnet

| Segmen | Network/prefix | Gateway atau IP interface | Broadcast | Pool DHCP |
|---|---|---|---|---|
| RhodesIsland | `192.171.0.0/24` | R1 ether1: `192.171.0.1` | `192.171.0.255` | `192.171.0.10–192.171.0.254` |
| Ursus | `192.171.1.0/24` | R2 ether4: `192.171.1.1` | `192.171.1.255` | `192.171.1.10–192.171.1.254` |
| Laterano | `192.171.2.0/25` | R3 ether4: `192.171.2.1` | `192.171.2.127` | `192.171.2.10–192.171.2.126` |
| Yan | `192.171.2.128/27` | R3 ether1: `192.171.2.129` | `192.171.2.159` | `192.171.2.140–192.171.2.158` |
| Backbone | `192.171.2.160/27` | R1 `.161`, R2 `.162`, R3 `.163` | `192.171.2.191` | Tidak ada pool DHCP |
| Link R1–R2 | `192.171.2.192/30` | R1 `.193`, R2 `.194` | `192.171.2.195` | Tidak ada |
| Link R1–R3 | `192.171.2.196/30` | R1 `.197`, R3 `.198` | `192.171.2.199` | Tidak ada |
| Link R2–R3 | `192.171.2.200/30` | R2 `.201`, R3 `.202` | `192.171.2.203` | Tidak ada |

Alamat penting:

- SRV-Yan Ubuntu VM: **`192.171.2.130/27`** melalui static lease R3.
- Gateway SRV-Yan: `192.171.2.129`.
- DNS server: `192.171.2.130`.
- Domain: `netics.org`.
- Web: `www.netics.org`.
- Nameserver: `ns1.netics.org`.
- Contoh IP laptop manajemen pada Backbone: `192.171.2.164/27` (pastikan belum dipakai perangkat lain).

> **Peringatan alamat IP:** rentang privat RFC1918 adalah `10.0.0.0/8`, `172.16.0.0/12`, dan `192.168.0.0/16`; `192.171.0.0/22` bukan salah satu rentang privat tersebut. Panduan ini mempertahankan prefix yang disebutkan untuk kelompok karena mengikuti alokasi praktikum, tetapi pastikan prefix itu memang telah diumumkan/diizinkan untuk kelompok dan tidak bertabrakan dengan jaringan WAN ITS. Jangan mengubah prefix sendiri tanpa konfirmasi asisten.

### 2.2 Pemetaan interface router

**R1**

| Interface | Terhubung ke | IP |
|---|---|---|
| ether1 | PC RhodesIsland | `192.171.0.1/24` |
| ether2 | R2 ether2 | `192.171.2.193/30` |
| ether3 | R3 ether3 | `192.171.2.197/30` |
| ether4 | WAN ITS | DHCP Client (sesuai layanan WAN ITS) |
| ether5 | SW-Backbone | `192.171.2.161/27` |

**R2**

| Interface | Terhubung ke | IP |
|---|---|---|
| ether2 | R1 ether2 | `192.171.2.194/30` |
| ether3 | R3 ether2 | `192.171.2.201/30` |
| ether4 | PC Ursus | `192.171.1.1/24` |
| ether5 | SW-Backbone | `192.171.2.162/27` |

**R3**

| Interface | Terhubung ke | IP |
|---|---|---|
| ether1 | Ethernet laptop server (Ubuntu VM bridged) | `192.171.2.129/27` |
| ether2 | R2 ether3 | `192.171.2.202/30` |
| ether3 | R1 ether3 | `192.171.2.198/30` |
| ether4 | PC Laterano | `192.171.2.1/25` |
| ether5 | SW-Backbone | `192.171.2.163/27` |

---

## 3. Persiapan sebelum sesi praktikum

PDF menyebutkan Bagian B dilaksanakan dalam sesi praktikum terbatas. Karena itu, persiapan Ubuntu dan pemeriksaan file sebaiknya dilakukan sebelum hari pelaksanaan.

### 3.1 Peralatan dan file yang disiapkan

- Tiga MikroTik RouterBOARD.
- Satu switch Mercusys unmanaged.
- Kabel Ethernet sesuai jumlah link pada topologi.
- Dua laptop berbeda: laptop manajemen dan laptop server Ubuntu.
- Ubuntu VM sudah terpasang dan bisa boot.
- File `R1-export.rsc`, `R2-export.rsc`, `R3-export.rsc` dari Bagian A.
- File `index.html` praktikum. Salinan contoh tersedia pada folder `srv-yan/index.html` di repository ini.
- WinBox di laptop manajemen.
- Catatan MAC address, port, dan IP untuk membantu troubleshooting.

**Jangan mengandalkan file `.backup` CHR untuk memindahkan konfigurasi ke RouterBOARD.** Untuk migrasi antarperangkat, gunakan file `.rsc` setelah diperiksa. Binary backup lebih tepat disimpan sebagai pemulihan perangkat asal; backup RouterOS menyimpan informasi yang terkait dengan perangkat seperti MAC address dan material sertifikat. Lihat dokumentasi MikroTik.

### 3.2 Persiapkan Ubuntu VM dan paket sebelum praktikum

PDF mensyaratkan Ubuntu VM dengan `bind9/named` dan `nginx` sudah terpasang. Sebelum sesi, gunakan jaringan sementara yang memiliki akses paket (misalnya NAT pada hypervisor) untuk instalasi berikut:

```bash
sudo apt update
sudo apt install bind9 bind9-utils dnsutils nginx curl -y
```

Verifikasi:

```bash
named -v
nginx -v
which named-checkconf
which named-checkzone
dig -v
```

Setelah paket terpasang, matikan VM sebelum mengganti mode network adapter ke Bridged untuk sesi fisik. Pada saat implementasi, jangan biarkan NIC NAT menjadi jalur utama SRV-Yan; SRV-Yan harus terhubung ke LAN Yan melalui Ethernet bridged.

---

## 4. Menyiapkan topologi fisik

### 4.1 Pemetaan kabel

Pasang kabel sesuai tabel berikut. Pastikan kedua ujung kabel masuk ke port yang benar.

| Link | Ujung pertama | Ujung kedua |
|---|---|---|
| LAN RhodesIsland | R1 ether1 | PC RhodesIsland Ethernet |
| Link R1–R2 | R1 ether2 | R2 ether2 |
| Link R1–R3 | R1 ether3 | R3 ether3 |
| Link R2–R3 | R2 ether3 | R3 ether2 |
| LAN Ursus | R2 ether4 | PC Ursus Ethernet |
| LAN SRV-Yan | R3 ether1 | Port Ethernet laptop server (Ubuntu VM bridged) |
| LAN Laterano | R3 ether4 | PC Laterano Ethernet |
| Backbone | R1 ether5 | Port switch Mercusys |
| Backbone | R2 ether5 | Port switch Mercusys |
| Backbone | R3 ether5 | Port switch Mercusys |
| Manajemen | Port laptop manajemen | Port switch Mercusys yang kosong |
| WAN ITS | R1 ether4 | Kabel WAN ITS dari ruang LP2 |

Switch Mercusys pada topologi ini berfungsi sebagai switch unmanaged untuk Backbone; tidak diperlukan konfigurasi VLAN pada switch.

### 4.2 Pemeriksaan sebelum dinyalakan

1. Cocokkan label router dan nomor port.
2. Pastikan kabel WAN ITS hanya menuju R1 ether4.
3. Pastikan ketiga ether5 menuju switch Backbone yang sama.
4. Pastikan laptop server berbeda dari laptop manajemen.
5. Jangan hubungkan WAN ITS ke switch Backbone.

---

## 5. Reset dan menyiapkan MikroTik RouterBOARD

> **Peringatan:** reset menghapus konfigurasi router. Lakukan hanya pada RouterBOARD yang memang disediakan untuk praktikum dan setelah mendapat izin. Catat konfigurasi lama jika diperlukan.

### 5.1 Cek RouterOS dan interface

Akses setiap RouterBOARD menggunakan WinBox melalui tab **Neighbors** dan koneksi MAC address, atau melalui akses lokal yang disediakan asisten.

Jalankan:

```routeros
/system resource print
/system routerboard print
/interface print
```

Usahakan RouterOS RouterBOARD berada pada major version yang sama dengan CHR Bagian A (RouterOS v7). Periksa juga bahwa port yang digunakan memang bernama `ether1` sampai `ether5`.

### 5.2 Simpan keadaan awal, lalu reset

Jika perangkat memiliki konfigurasi yang perlu dipulihkan, simpan dahulu:

```routeros
/export file=before-praktikum
/system backup save name=before-praktikum
```

Setelah dipastikan benar perangkatnya, reset ke konfigurasi kosong agar tidak bentrok dengan konfigurasi bawaan:

```routeros
/system reset-configuration no-defaults=yes
```

Konfirmasi reset. Router akan reboot. Hubungkan kembali melalui WinBox MAC address.

### 5.3 Import file `.rsc` dari Bagian A

Lakukan satu router pada satu waktu:

1. Buka WinBox → **Files**.
2. Drag file export yang sesuai ke daftar Files pada router.
3. Pastikan nama file sesuai router.
4. Jalankan pemeriksaan syntax terlebih dahulu:

```routeros
/import file-name=R1-export.rsc verbose=yes dry-run
```

Ganti `R1-export.rsc` dengan file yang sesuai. Jika tidak ada syntax error, lakukan import sesungguhnya:

```routeros
/import file-name=R1-export.rsc verbose=yes
```

Mapping file:

| Router fisik | File export dari Bagian A |
|---|---|
| RouterBOARD R1 | `R1-export.rsc` |
| RouterBOARD R2 | `R2-export.rsc` |
| RouterBOARD R3 | `R3-export.rsc` |

Setelah import, set identity yang sesuai:

```routeros
/system identity set name=R1
```

Ganti `R1` menjadi `R2` atau `R3` pada router lain. Buat password admin yang kuat dan jangan simpan password di repository.

**Penting saat import:**

- Gunakan file `.rsc`, bukan `.backup` CHR.
- Import menambahkan konfigurasi ke konfigurasi yang ada; import tidak otomatis menghapus konfigurasi lama. Karena itu panduan meminta reset `no-defaults=yes` lebih dahulu.
- Bila import berhenti pada suatu baris, jangan langsung mengulang import tanpa pemeriksaan. Perintah sebelum baris error mungkin sudah diterapkan.
- Periksa kecocokan nama interface dan RouterOS. Jika ada interface yang tidak tersedia pada model RouterBOARD, sesuaikan file sebelum import.
- Jangan memasukkan password, secret, atau credential ke GitHub.

### 5.4 Verifikasi hasil import

Pada masing-masing router:

```routeros
/ip address print
/ip pool print
/ip dhcp-server print detail
/routing ospf neighbor print detail
/ip firewall filter print
```

Pastikan IP ether5 benar:

- R1 ether5: `192.171.2.161/27`
- R2 ether5: `192.171.2.162/27`
- R3 ether5: `192.171.2.163/27`

Pastikan DHCP, OSPF, NAT, dan firewall juga ikut terimpor.

---

## 6. Mengakses semua router melalui Backbone

Bagian B meminta pengelolaan seluruh RouterBOARD melalui Backbone menggunakan laptop kelompok.

### 6.1 Hubungkan laptop manajemen

1. Hubungkan laptop manajemen ke port kosong pada switch Mercusys.
2. Atur alamat IPv4 Ethernet laptop secara manual.
3. Gunakan alamat contoh berikut (pastikan belum dipakai):

| Pengaturan | Nilai |
|---|---|
| IPv4 address | `192.171.2.164` |
| Subnet mask | `255.255.255.224` (`/27`) |
| Default gateway | Kosong |
| DNS | Kosong |

Pada Windows 11: **Settings → Network & Internet → Ethernet → IP assignment → Edit → Manual → IPv4**. Isi alamat dan subnet mask; gateway dan DNS boleh dibiarkan kosong untuk NIC manajemen ini. Jika laptop menggunakan Wi-Fi untuk koneksi lain, Wi-Fi dapat tetap aktif.

### 6.2 Tes koneksi Backbone

Dari terminal/Command Prompt laptop manajemen:

```powershell
ping 192.171.2.161
ping 192.171.2.162
ping 192.171.2.163
```

Semua router seharusnya membalas. Setelah itu, masukkan IP tersebut pada WinBox untuk mengelola R1, R2, dan R3.

Jika tidak berhasil, periksa:

- laptop benar-benar terhubung ke switch Backbone;
- IP laptop memakai `/27`, bukan `/24`;
- ether5 RouterBOARD sudah mendapat IP yang benar;
- kabel ether5 dan lampu link switch menyala;
- tidak ada perangkat lain menggunakan `192.171.2.164`.

---

## 7. Menyiapkan Ubuntu VM sebagai SRV-Yan

Bagian ini merupakan perubahan paling penting dibanding Bagian A. Di GNS3, SRV-Yan adalah `netics-pc` berbasis Alpine. Di Bagian B, SRV-Yan harus berupa **Ubuntu VM** pada laptop server dan NIC virtualnya di-bridge ke port Ethernet fisik laptop.

### 7.1 Hubungkan Ethernet laptop server

1. Gunakan laptop yang berbeda dari laptop manajemen.
2. Hubungkan kabel Ethernet laptop server ke R3 ether1.
3. Di hypervisor, pastikan network adapter Ubuntu VM menggunakan **Bridged**, bukan NAT atau Host-only.
4. Pilih adapter fisik **Ethernet kabel** yang benar, bukan Wi-Fi atau adapter virtual yang tidak terhubung ke R3 ether1.
5. Centang opsi adapter agar tetap Connected saat VM dinyalakan.

**VMware Workstation:**

1. Matikan Ubuntu VM.
2. Buka **VM → Settings → Network Adapter**.
3. Pilih **Bridged: Connected directly to the physical network**.
4. Jika menggunakan Virtual Network Editor, arahkan VMnet0 ke adapter Ethernet fisik laptop yang tersambung ke R3 ether1. Hindari automatic bridging bila sering memilih adapter yang salah.
5. Pastikan **Connected** dan **Connect at power on** aktif.

**VirtualBox (bila digunakan):**

1. Matikan VM.
2. Buka **Settings → Network → Adapter 1**.
3. Pilih **Enable Network Adapter**.
4. Pada **Attached to**, pilih **Bridged Adapter**.
5. Pilih adapter Ethernet fisik laptop pada **Name**.

Bridged membuat VM tampak sebagai perangkat tersendiri pada jaringan fisik dan memungkinkan VM menerima alamat dari DHCP jaringan tersebut. NAT/Host-only tidak memenuhi maksud koneksi langsung ke LAN Yan pada topologi praktikum.

### 7.2 Temukan nama interface dan MAC address Ubuntu

Boot Ubuntu lalu jalankan:

```bash
ip -br link
ip -br address
```

Interface dapat bernama `ens33`, `ens160`, `enp0s3`, atau nama lain. **Jangan menganggap namanya selalu `eth0`.**

Untuk melihat MAC address, misalnya interface bernama `ens33`:

```bash
cat /sys/class/net/ens33/address
```

Catat MAC address yang tampil, misalnya `00:0c:29:aa:bb:cc` (contoh saja). Gunakan MAC milik VM kalian yang sebenarnya.

> Jangan mengganti/regenerate MAC virtual NIC setelah static lease dibuat. Jika MAC berubah, static lease R3 harus diperbarui.

### 7.3 Pastikan Ubuntu menggunakan DHCP

Ubuntu tidak perlu diberi IP statis manual. Router R3 memberikan alamat tetap berdasarkan MAC address melalui DHCP static lease.

**Ubuntu Server dengan Netplan:**

Periksa file yang tersedia:

```bash
ls -l /etc/netplan/
```

Edit konfigurasi Netplan yang digunakan (jangan membuat dua file yang mendefinisikan interface yang sama tanpa memahami gabungannya):

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

Nama file dapat berbeda. Contoh isi untuk interface `ens33`:

```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: true
      dhcp6: false
```

Ganti `ens33` sesuai nama interface Ubuntu. Simpan lalu jalankan:

```bash
sudo netplan generate
sudo netplan try
sudo netplan apply
```

**Ubuntu Desktop:** buka **Settings → Network → Wired → tombol gear → IPv4** lalu pilih **Automatic (DHCP)**. Terapkan/reconnect koneksi.

### 7.4 Ganti static lease R3 dari MAC Alpine ke MAC Ubuntu

Static lease Bagian A sebelumnya memakai MAC virtual NIC node Alpine di GNS3. Pada Bagian B, R3 harus menggunakan **MAC address Ubuntu VM**.

Di R3:

```routeros
/ip dhcp-server lease print detail
```

Cari lease SRV-Yan dengan alamat `192.171.2.130`. Jika lease lama sudah ada, gunakan nomor/index entri yang terlihat untuk mengganti MAC address:

```routeros
/ip dhcp-server lease set <ID_LEASE> address=192.171.2.130 mac-address=AA:BB:CC:DD:EE:FF server=dhcp-yan comment="SRV-Yan Ubuntu VM"
```

Ganti `<ID_LEASE>` dengan nomor entri dan `AA:BB:CC:DD:EE:FF` dengan MAC Ubuntu yang sebenarnya.

Jika belum ada lease untuk alamat tersebut, tambahkan:

```routeros
/ip dhcp-server lease add address=192.171.2.130 mac-address=AA:BB:CC:DD:EE:FF server=dhcp-yan comment="SRV-Yan Ubuntu VM"
```

Pastikan `192.171.2.130` berada di luar pool Yan (`192.171.2.140–192.171.2.158`). Jangan membuat dua static lease berbeda yang memakai alamat sama.

### 7.5 Renew dan verifikasi IP Ubuntu

Terapkan ulang DHCP/network pada Ubuntu. Untuk Netplan:

```bash
sudo netplan apply
```

Jika Ubuntu Desktop, disconnect/reconnect Wired atau reboot VM. Kemudian:

```bash
ip -4 -br address
ip route
resolvectl status
```

Target SRV-Yan:

| Item | Target |
|---|---|
| IPv4 | `192.171.2.130/27` |
| Default gateway | `192.171.2.129` |
| DNS dari DHCP | `192.171.2.130` |

Pada R3, periksa lagi:

```routeros
/ip dhcp-server lease print detail
```

Lease SRV-Yan seharusnya menunjukkan alamat `192.171.2.130`, MAC Ubuntu, server `dhcp-yan`, dan status `bound` setelah Ubuntu meminta lease.

---

## 8. Konfigurasi BIND9 pada Ubuntu

Kerjakan bagian ini setelah Ubuntu memperoleh `192.171.2.130`. File yang diminta oleh praktikum adalah `named.conf.options`, `named.conf.local`, dan `db.netics.org`.

### 8.1 Instalasi dan pengecekan paket

Jika paket belum dipasang saat persiapan:

```bash
sudo apt update
sudo apt install bind9 bind9-utils dnsutils -y
```

Periksa lokasi konfigurasi:

```bash
ls -l /etc/bind/
```

Ubuntu menggunakan `/etc/bind/named.conf` sebagai konfigurasi utama dan file `named.conf.options`, `named.conf.local`, serta `named.conf.default-zones` sebagai bagian konfigurasi. Jangan menimpa file utama atau default zones tanpa alasan.

### 8.2 Konfigurasi `/etc/bind/named.conf.options`

```bash
sudo nano /etc/bind/named.conf.options
```

Gunakan konfigurasi berikut di dalam blok `options { ... };`:

```conf
options {
    directory "/var/cache/bind";

    listen-on {
        127.0.0.1;
        192.171.2.130;
    };

    listen-on-v6 { none; };

    recursion yes;

    allow-query {
        localhost;
        192.171.0.0/22;
    };

    allow-recursion {
        localhost;
        192.171.0.0/22;
    };

    allow-query-cache {
        localhost;
        192.171.0.0/22;
    };

    forwarders {
        1.1.1.1;
        8.8.8.8;
    };

    dnssec-validation auto;

    allow-transfer { none; };
};
```

Pastikan tidak ada dua blok `options` yang saling bertentangan. Sesuaikan blok yang sudah ada, jangan menambahkan blok `options` kedua.

### 8.3 Konfigurasi `/etc/bind/named.conf.local`

Tambahkan deklarasi zona berikut. Pertahankan konfigurasi zona lain yang sudah tersedia:

```conf
zone "netics.org" {
    type master;
    file "/etc/bind/db.netics.org";
    allow-update { none; };
};
```

### 8.4 Buat database zona `/etc/bind/db.netics.org`

```bash
sudo nano /etc/bind/db.netics.org
```

Isi:

```dns
$TTL 86400

@   IN  SOA ns1.netics.org. hostmaster.netics.org. (
        2026121201 ; serial - naikkan setiap mengubah record
        3600       ; refresh
        1800       ; retry
        604800     ; expire
        86400      ; negative cache TTL
)

@       IN  NS  ns1.netics.org.
@       IN  A   192.171.2.130
ns1     IN  A   192.171.2.130
www     IN  A   192.171.2.130
```

`ns1.netics.org` dan `www.netics.org` sama-sama menunjuk ke alamat Ubuntu VM SRV-Yan. Jika file zona diubah, naikkan serial SOA.

### 8.5 Validasi dan jalankan BIND9

```bash
sudo named-checkconf
sudo named-checkzone netics.org /etc/bind/db.netics.org
```

`named-checkconf` yang berhasil biasanya tidak mengeluarkan output. `named-checkzone` harus menampilkan `OK`.

Jalankan dan aktifkan service:

```bash
sudo systemctl enable --now bind9
sudo systemctl status bind9
```

Jika gagal, periksa log:

```bash
sudo journalctl -u bind9 -n 50 --no-pager
```

Pastikan IP `192.171.2.130` sudah aktif di interface Ubuntu sebelum BIND mulai listen pada IP tersebut.

### 8.6 Pengujian BIND

Dari Ubuntu VM:

```bash
dig @192.171.2.130 ns1.netics.org
dig @192.171.2.130 www.netics.org
dig @192.171.2.130 google.com
```

Untuk `www.netics.org`, target jawaban:

- `status: NOERROR`
- flag `aa` (authoritative answer)
- answer A `192.171.2.130`

`google.com` menguji forwarding. Pengujian forwarding memerlukan jalur WAN dan rule firewall yang mengizinkan DNS dari SRV-Yan ke forwarder.

Dari PC client, setelah DHCP DNS diperbarui:

```bash
nslookup www.netics.org
```

Pada Windows:

```powershell
ipconfig /all
nslookup www.netics.org
```

DNS server yang diterima client harus `192.171.2.130`.

---

## 9. Konfigurasi NGINX pada Ubuntu

### 9.1 Instalasi

```bash
sudo apt update
sudo apt install nginx -y
nginx -v
```

### 9.2 Salin `index.html` praktikum

Repository panduan ini menyediakan file `srv-yan/index.html`. Dari root repository pada Ubuntu, jalankan:

```bash
sudo mkdir -p /var/www/netics.org
sudo cp srv-yan/index.html /var/www/netics.org/index.html
```

Buka file dan ganti placeholder kode kelompok:

```bash
sudo nano /var/www/netics.org/index.html
```

Ganti teks `[Kasih kode kelompok kalian disini]` dengan kode kelompok. Jangan menghapus struktur HTML yang diminta praktikum.

Atur permission:

```bash
sudo chown -R www-data:www-data /var/www/netics.org
sudo find /var/www/netics.org -type d -exec chmod 755 {} \;
sudo find /var/www/netics.org -type f -exec chmod 644 {} \;
```

### 9.3 Buat server block `www.netics.org`

```bash
sudo nano /etc/nginx/sites-available/netics.org
```

Isi:

```nginx
server {
    listen 80;
    listen [::]:80;

    server_name netics.org www.netics.org;

    root /var/www/netics.org;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Aktifkan site dan nonaktifkan default site agar tidak mengambil alih permintaan:

```bash
sudo ln -s /etc/nginx/sites-available/netics.org /etc/nginx/sites-enabled/netics.org
sudo rm -f /etc/nginx/sites-enabled/default
```

Jika symlink `netics.org` sudah ada, periksa dengan `ls -l /etc/nginx/sites-enabled/` sebelum membuat ulang.

### 9.4 Validasi dan jalankan NGINX

```bash
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl status nginx
```

Jika mengubah konfigurasi setelah service berjalan:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### 9.5 Pengujian HTTP

Dari Ubuntu:

```bash
curl -I -H 'Host: www.netics.org' http://127.0.0.1/
curl -H 'Host: www.netics.org' http://127.0.0.1/
```

Dari PC client:

```bash
curl -I http://www.netics.org/
curl http://www.netics.org/
```

Atau buka `http://www.netics.org` melalui browser. Halaman yang terlihat harus berupa `index.html` praktikum, bukan halaman default “Welcome to nginx!”.

---

## 10. Firewall host Ubuntu

Filter firewall RouterOS Bagian A mengizinkan layanan DNS (UDP/TCP 53), HTTP (TCP 80), dan ICMP menuju SRV-Yan untuk ruang client. Namun, firewall lokal Ubuntu juga dapat memblokir paket.

Periksa dahulu:

```bash
sudo ufw status verbose
```

Jika UFW **inactive**, tidak perlu mengaktifkannya hanya untuk praktikum. Jika UFW aktif dan default policy memblokir incoming, tambahkan izin yang dibutuhkan:

```bash
sudo ufw allow from 192.171.0.0/22 to any port 53 proto udp
sudo ufw allow from 192.171.0.0/22 to any port 53 proto tcp
sudo ufw allow from 192.171.0.0/22 to any port 80 proto tcp
```

Policy RouterOS hanya mengizinkan SSH dari RhodesIsland. Jika layanan SSH benar-benar dipasang dan diperlukan, izin host dapat dibatasi:

```bash
sudo ufw allow from 192.171.0.0/24 to any port 22 proto tcp
```

Jangan memasang atau membuka layanan tambahan yang tidak diperlukan.

> **Catatan DNS forwarding dan final drop:** `named` perlu mengirim query keluar ke forwarder `1.1.1.1` atau `8.8.8.8` melalui UDP/TCP 53. Jika rule final drop RouterOS menolak traffic awal dari `192.171.2.130` menuju forwarder, recursive lookup eksternal tidak akan bekerja walaupun authoritative lookup `www.netics.org` tetap berhasil. Jika forwarding diwajibkan untuk diuji, koordinasikan dengan asisten. Bila disetujui, tambahkan pengecualian sempit **sebelum rule final log+drop** pada R1, R2, dan R3:
>
> ```routeros
> /ip firewall address-list
> add list=DNS-FORWARDERS address=1.1.1.1 comment="BIND forwarder"
> add list=DNS-FORWARDERS address=8.8.8.8 comment="BIND forwarder"
>
> /ip firewall filter
> add chain=forward action=accept src-address=192.171.2.130 dst-address-list=DNS-FORWARDERS protocol=udp dst-port=53 place-before=[find where comment="A10-11 Final Log and Drop"] comment="Allow SRV-Yan DNS UDP to forwarders"
> add chain=forward action=accept src-address=192.171.2.130 dst-address-list=DNS-FORWARDERS protocol=tcp dst-port=53 place-before=[find where comment="A10-11 Final Log and Drop"] comment="Allow SRV-Yan DNS TCP to forwarders"
> ```
>
> Pastikan nama komentar final-drop cocok dengan konfigurasi yang benar-benar terpasang. Jangan menambahkan rule duplikat jika pengecualian sudah ada. Jangan membuka seluruh traffic server ke Internet tanpa kebutuhan. Karena policy memakai default drop, koneksi client umum ke Internet juga dapat terblokir setelah A10 meskipun NAT dan default route masih aktif; hal ini berbeda dari kerusakan NAT/OSPF.

---

## 11. WAN ITS menggantikan NAT1

Pada Bagian A, R1 ether4 terhubung ke NAT1 GNS3. Pada Bagian B, PDF meminta kabel WAN ITS dari ruang LP2 dipasang ke R1 ether4.

Jika file `.rsc` Bagian A sudah di-import, periksa DHCP Client R1:

```routeros
/ip dhcp-client print detail
```

Jika kebijakan jaringan ITS menyediakan DHCP, status pada ether4 diharapkan `bound`. Periksa default route:

```routeros
/ip route print where dst-address=0.0.0.0/0
```

Pastikan rule masquerade tetap mengarah ke ether4:

```routeros
/ip firewall nat print detail
```

R1 harus mengiklankan default route melalui OSPF seperti yang diuji di Bagian A. Verifikasi pada R2 dan R3:

```routeros
/ip route print where dst-address=0.0.0.0/0
```

**Jangan menebak konfigurasi WAN ITS.** Jika DHCP Client tidak mendapatkan lease, jangan mengubah ke IP statis, VLAN, PPPoE, atau autentikasi berdasarkan tebakan. Tanyakan parameter yang benar kepada asisten/pengelola jaringan LP2. Jangan menghubungkan perangkat ke port jaringan lain selain yang diarahkan asisten.

---

## 12. Pemeriksaan akhir dan matriks pengujian

Lakukan tes dari lapisan bawah ke atas. Jangan langsung menguji domain jika IP server atau routing belum benar.

### 12.1 Fisik dan Backbone

- [ ] Semua kabel sesuai pemetaan port.
- [ ] R1/R2/R3 ether5 terhubung ke switch Backbone.
- [ ] Laptop manajemen dapat ping `192.171.2.161`, `.162`, dan `.163`.
- [ ] WinBox dapat mengelola ketiga RouterBOARD melalui Backbone.

### 12.2 Router dan routing

Pada setiap RouterBOARD:

```routeros
/ip address print
/ip dhcp-server print detail
/ip dhcp-server network print detail
/routing ospf neighbor print detail
/ip route print
/ip firewall filter print
```

- [ ] IP interface sesuai tabel.
- [ ] DHCP Server aktif pada LAN yang benar.
- [ ] OSPF neighbors antar-router berstatus `Full`.
- [ ] Rute LAN remote dipelajari melalui OSPF.
- [ ] R1 ether4 sesuai instruksi WAN ITS.
- [ ] Default route R1 tersebar ke R2 dan R3 melalui OSPF.

### 12.3 DHCP dan SRV-Yan Ubuntu

- [ ] RhodesIsland memperoleh IP `192.171.0.10–192.171.0.254`.
- [ ] Ursus memperoleh IP `192.171.1.10–192.171.1.254`.
- [ ] Laterano memperoleh IP `192.171.2.10–192.171.2.126`.
- [ ] Ubuntu VM memperoleh `192.171.2.130/27`.
- [ ] Lease `192.171.2.130` di R3 terikat ke MAC virtual NIC Ubuntu dan berstatus `bound`.
- [ ] Gateway Ubuntu adalah `192.171.2.129`.
- [ ] DNS yang diterima LAN adalah `192.171.2.130`.

### 12.4 DNS dan HTTP

Dari RhodesIsland, Ursus, dan Laterano:

```bash
nslookup ns1.netics.org
nslookup www.netics.org
```

Dari Linux client:

```bash
curl -I http://www.netics.org/
```

Dari Windows client:

```powershell
nslookup www.netics.org
curl.exe -I http://www.netics.org/
```

Target DNS: `www.netics.org` → `192.171.2.130`. Target HTTP: status sukses (misalnya `HTTP/1.1 200 OK`) dan halaman `index.html` tampil.

### 12.5 Firewall policy

Jalankan pengujian sesuai tabel Policy Access Bagian A. Setelah firewall aktif, jangan mengharapkan semua client bebas ping satu sama lain seperti sebelum firewall diterapkan.

| Sumber | Tujuan | Layanan | Hasil sesuai policy |
|---|---|---|---|
| Semua ruang | SRV-Yan | DNS UDP/TCP 53 | Accept |
| Semua ruang | SRV-Yan | HTTP TCP 80 | Accept |
| Semua ruang | SRV-Yan | ICMP | Accept |
| RhodesIsland | SRV-Yan | SSH TCP 22 | Accept |
| Ruang lain | SRV-Yan | Layanan selain yang diizinkan | Drop |
| Ursus | Tujuan selain SRV-Yan | Semua layanan | Drop |
| RhodesIsland dan Laterano | Ursus | Semua layanan | Accept |
| Traffic lain | Tujuan lain | Tidak ada izin khusus | Final log + drop |

Periksa hit counter dan log pada RouterOS:

```routeros
/ip firewall filter print stats
/log print where message~"A10-DROP"
```

---

## 13. Troubleshooting cepat

| Gejala | Pemeriksaan awal |
|---|---|
| Ubuntu tidak mendapat IP | Pastikan VM NIC Bridged ke Ethernet yang tersambung ke R3 ether1; periksa MAC lease di R3; periksa `ip -br link` dan Netplan. |
| Ubuntu mendapat IP selain `.130` | Periksa static lease R3, MAC address VM, DHCP server `dhcp-yan`, dan kemungkinan lease lama. |
| Lease R3 belum `bound` | Pastikan link fisik aktif dan Ubuntu mengirim DHCP request. Renew/reconnect NIC Ubuntu. |
| Ubuntu punya IP tetapi tidak ada gateway | Periksa DHCP Network Yan di R3: gateway harus `192.171.2.129`. |
| DNS query ke IP server berhasil, tetapi `nslookup` biasa gagal | Periksa DNS yang dikirim DHCP, renew lease client, `resolvectl status`, serta UFW dan firewall RouterOS. |
| `named-checkconf` gagal | Baca pesan error; cek kurung kurawal, titik koma, dan jangan membuat dua blok `options`. |
| BIND tidak bisa start | Pastikan IP `.130` sudah aktif; periksa `sudo systemctl status bind9` dan `journalctl -u bind9`. |
| `dig www.netics.org` memberi IP salah | Periksa serial SOA, record A, file zona yang direferensikan, lalu jalankan `named-checkzone` dan restart/reload BIND. |
| `dig google.com` gagal tetapi `www.netics.org` berhasil | Periksa jalur WAN/default route, forwarders, dan apakah firewall mengizinkan query keluar SRV-Yan ke forwarder. |
| NGINX menampilkan Welcome page | Periksa server block, symlink `sites-enabled`, `root`, dan lokasi `index.html`. Jalankan `sudo nginx -t`. |
| HTTP lokal berhasil, tetapi client tidak bisa mengakses | Periksa DNS client, TCP 80 pada firewall RouterOS, UFW Ubuntu, dan route ke Yan. |
| OSPF neighbor tidak Full | Periksa kabel/interface, IP link `/30`, area 0, router ID unik, dan firewall input yang mungkin memblokir OSPF. |
| Router tidak bisa diakses melalui Backbone | Periksa IP laptop `192.171.2.164/27`, sambungan ke switch, ether5, dan alamat `.161–.163`. |
| DHCP Client WAN R1 tidak bound | Konfirmasi jenis alamat dan autentikasi WAN ITS kepada asisten; jangan menebak parameter. |

---

## 14. Backup setelah implementasi fisik

Selain file export CHR dari Bagian A, simpan juga hasil konfigurasi RouterBOARD setelah Bagian B selesai.

Pada R1:

```routeros
/system backup save name=RB-R1-final
/export file=RB-R1-final
```

Pada R2:

```routeros
/system backup save name=RB-R2-final
/export file=RB-R2-final
```

Pada R3:

```routeros
/system backup save name=RB-R3-final
/export file=RB-R3-final
```

Unduh file dari menu **Files** WinBox. Backup biner mengandung informasi sensitif; jangan commit file `.backup`, password, atau credential ke repository publik. Simpan backup di penyimpanan kelompok yang aksesnya dibatasi. File `.rsc` juga perlu diperiksa dahulu sebelum dibagikan karena konfigurasi dapat mengungkap detail jaringan.

---

## 15. Checklist kesiapan kelompok

### Sebelum sesi

- [ ] Tiga file `.rsc` CHR tersedia dan sudah diperiksa.
- [ ] Ubuntu VM sudah terpasang.
- [ ] BIND9, DNS utilities, dan NGINX sudah terinstal.
- [ ] File `index.html` tersedia dan kode kelompok sudah diketahui.
- [ ] MAC address virtual NIC Ubuntu sudah dicatat.
- [ ] Ubuntu VM sudah dicoba boot dan dapat memakai Bridged Ethernet.
- [ ] WinBox tersedia di laptop manajemen.
- [ ] Dua laptop yang berbeda sudah disiapkan.
- [ ] Kabel dan label port sudah disiapkan.

### Saat sesi

- [ ] Reset RouterBOARD sesuai arahan asisten.
- [ ] Import file `.rsc` yang sesuai ke R1, R2, dan R3.
- [ ] Hubungkan ether5 ketiga router dan laptop manajemen ke switch Backbone.
- [ ] Verifikasi pengelolaan router melalui Backbone.
- [ ] Hubungkan PC fisik dan Ubuntu VM ke port LAN masing-masing.
- [ ] Perbarui static lease SRV-Yan menggunakan MAC Ubuntu VM.
- [ ] Verifikasi IP `.130`, gateway, dan DNS Ubuntu.
- [ ] Verifikasi OSPF, DHCP, WAN ITS, dan NAT.
- [ ] Verifikasi BIND dan NGINX.
- [ ] Jalankan tes DNS, HTTP, dan firewall policy.
- [ ] Simpan backup dan export RouterBOARD.

---

## 16. Referensi

### Dokumen praktikum

- `Praktikum Final.pdf` — terutama halaman 2–7 untuk topologi, pemetaan port, subnet, layanan SRV-Yan, dan implementasi Bagian B.

### Dokumentasi resmi

- [Ubuntu Server — Network configuration / Netplan](https://ubuntu.com/server/docs/network-configuration/)
- [Ubuntu Server — Install and configure BIND9 DNS](https://ubuntu.com/server/docs/how-to/networking/install-dns/)
- [Ubuntu Server — Install NGINX](https://ubuntu.com/server/docs/how-to/web-services/install-nginx/)
- [Oracle VirtualBox — Bridged Networking](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/networkingdetails.html)
- [Broadcom — Understanding VMware hosted networking types](https://knowledge.broadcom.com/external/article?legacyId=1006480)
- [MikroTik RouterOS — Configuration Management, export/import/reset](https://manual.mikrotik.com/docs/getting-started/configuration-management/)
- [MikroTik RouterOS — Binary Backup](https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/)
- [MikroTik RouterOS — DHCP Server and static leases](https://manual.mikrotik.com/docs/network-management/dhcp/server/)
- [IANA — Private-use IPv4 addresses](https://www.iana.org/help/private-addresses)

---

**Catatan akhir:** panduan ini mengikuti rancangan Bagian A kelompok (`192.171.0.0/22`) dan spesifikasi Bagian B pada PDF. Konfirmasi detail WAN ITS, ketersediaan port fisik, dan prosedur reset kepada asisten sebelum mengubah perangkat laboratorium.
