.model small
.stack 100h

.data
    ; -------------------------------------------------------------------------
    ; DEKLARASI TEKS BANNER DAN FRAME VISUAL PROGRAM
    ; -------------------------------------------------------------------------
    garis         db 13,10,'==================================================$',0
    header_app    db 13,10,'          SISTEM  ABSENSI SISWA                   $',0
    header_uas    db 13,10,'           UAS BAHASA RAKITAN                     $',0
    
    ; -------------------------------------------------------------------------
    ; STRUKTUR MENU UTAMA APLIKASI
    ; -------------------------------------------------------------------------
    txt_m1        db 13,10,'------------------ MENU UTAMA --------------------$',0
    txt_m2        db 13,10,'1. Input Data Absensi Siswa                       $',0
    txt_m3        db 13,10,'2. Lihat Rekapitulasi & Daftar Nama               $',0
    txt_m4        db 13,10,'3. Lihat Aturan & Kriteria Absensi                $',0
    txt_m5        db 13,10,'4. Reset Semua Data Absensi                       $',0
    txt_m6        db 13,10,'5. Keluar dari Aplikasi                           $',0
    txt_pilih     db 13,10,'Pilihan Anda (1-5): $',0

    ; -------------------------------------------------------------------------
    ; STRUKTUR SUB-MENU OPSI KATEGORI ABSENSI
    ; -------------------------------------------------------------------------
    sub_m1        db 13,10,'------ PILIHAN KATEGORI KEHADIRAN ------$',0
    sub_m2        db 13,10,'[H] Hadir                               $',0
    sub_m3        db 13,10,'[S] Sakit                               $',0
    sub_m4        db 13,10,'[I] Izin                                $',0
    sub_m5        db 13,10,'[A] Alpa                                $',0
    sub_m6        db 13,10,'Pilih Kategori (Gunakan Huruf Kapital): $',0

    ; -------------------------------------------------------------------------
    ; DEKLARASI NOTIFIKASI, WARNING, DAN SISTEM PESAN
    ; -------------------------------------------------------------------------
    prompt_nama   db 13,10,'Masukkan Nama Siswa (Maks 20 Karakter): $',0
    msg_sukses    db 13,10,'>>> DATA ABSENSI BERHASIL DISIMPAN! <<<$',0
    msg_kosong    db 13,10,'[Peringatan] Belum ada data absensi yang tersimpan!$',0
    msg_reset     db 13,10,'>>> DATA ABSENSI TELAH DIKOSONGKAN KEMBALI! <<<$',0
    msg_keluar    db 13,10,'Program dihentikan. Terima kasih telah menggunakan sistem!$',0
    msg_space     db 13,10,'Tekan tombol apa saja untuk melanjutkan...$',0
    
    ; -------------------------------------------------------------------------
    ; KONTEN TEKS INFORMASI AKADEMIK (MENU 3)
    ; -------------------------------------------------------------------------
    rule_hdr      db 13,10,'=========== ATURAN & KRITERIA ABSENSI ===========$',0
    rule1         db 13,10,'1. Batas maksimal toleransi keterlambatan adalah 15 menit.$',0
    rule2         db 13,10,'2. Kategori [Sakit] wajib melampirkan surat dokter dari klinik.$',0
    rule3         db 13,10,'3. Kategori [Izin] harus diajukan H-1 kepada Wali Kelas.$',0
    rule4         db 13,10,'4. Siswa dengan akumulasi [Alpa] > 3 kali akan dipanggil BK.$',0
    rule5         db 13,10,'5. Persentase kehadiran minimal untuk ikutan UAS adalah 75%.$',0

    ; -------------------------------------------------------------------------
    ; LABELED REKAPITULASI DATA STATISTIK
    ; -------------------------------------------------------------------------
    rekap_hdr     db 13,10,'================ REKAP ABSENSI ================$',0
    lbl_total     db 13,10,' Total Siswa Terdata : $',0
    lbl_hadir     db 13,10,' Jumlah Hadir (H)    : $',0
    lbl_sakit     db 13,10,' Jumlah Sakit (S)    : $',0
    lbl_izin      db 13,10,' Jumlah Izin  (I)    : $',0
    lbl_alpa      db 13,10,' Jumlah Alpa  (A)    : $',0
    lbl_daftar    db 13,10,13,10,'Daftar Riwayat Entri Nama:$',0

    ; -------------------------------------------------------------------------
    ; ALOKASI BUFFER MEMORI & VARIABEL DATABASE
    ; -------------------------------------------------------------------------
    buffer        db 22          ; Batas kapasitas string
                  db ?           ; Ukuran input riil dari DOS
                  db 22 dup(?)   ; Tampungan karakter nama
                  
    daftar_nama   db 800 dup('$') ; Database string linear
    
    c_total       db 0           ; Counter Akumulasi
    c_hadir       db 0           ; Counter Hadir
    c_sakit       db 0           ; Counter Sakit
    c_izin        db 0           ; Counter Izin
    c_alpa        db 0           ; Counter Alpa
    
    pilih         db ?
    kat_pilih     db ?

.code
; =============================================================================
; PROSEDUR UTAMA : KONTROL OPERASI ALUR PROGRAM
; =============================================================================
main proc
    ; Inisialisasi Segment Register Data
    mov ax, @data
    mov ds, ax
    
    ; Sinkronisasi Segment Extra demi string operation
    mov es, ax                 

mulai:
    ; Bersihkan layar sebelum memuat menu utama
    call clear_screen
    
    ; Tampilkan Komponen Desain Aplikasi atas
    lea dx, garis
    call print_string
    lea dx, header_app
    call print_string
    lea dx, header_uas
    call print_string
    lea dx, garis
    call print_string
    
    ; Tampilkan Menu Utama satu per satu baris
    lea dx, txt_m1
    call print_string
    lea dx, txt_m2
    call print_string
    lea dx, txt_m3
    call print_string
    lea dx, txt_m4
    call print_string
    lea dx, txt_m5
    call print_string
    lea dx, txt_m6
    call print_string
    lea dx, txt_pilih
    call print_string

    ; Tangkap input satu karakter dari keyboard
    mov ah, 01h
    int 21h
    mov pilih, al

    ; Evaluasi Logika Pilihan Menu Utama
    cmp pilih, '1'
    je target_input
    
    cmp pilih, '2'
    je target_rekap
    
    cmp pilih, '3'
    je target_aturan
    
    cmp pilih, '4'
    je target_reset
    
    cmp pilih, '5'
    je target_keluar
    
    ; Default handling apabila input di luar menu 1-5
    jmp mulai

; Blok Label Menangani Masalah Jarak Jump (Near Jump Handling)
target_input:
    call jalankan_input
    jmp mulai
    
target_rekap:
    call jalankan_rekap
    jmp mulai
    
target_aturan:
    call jalankan_aturan
    jmp mulai
    
target_reset:
    call jalankan_reset
    jmp mulai
    
target_keluar:
    call jalankan_keluar

main endp

; =============================================================================
; PROSEDUR 1 : PROSES PENERIMAAN DATA INPUT ABSENSI
; =============================================================================
jalankan_input proc
    ; Tampilkan batas garis dekoratif
    lea dx, garis
    call print_string
    
    ; Tampilkan perintah input nama
    lea dx, prompt_nama
    call print_string

    ; Ambil data string masukan dari user via DOS interrupt
    mov ah, 0ah
    lea dx, buffer
    int 21h

    ; Cek keamanan apabila pengguna langsung menekan tombol enter
    mov al, [buffer+1]
    cmp al, 0
    je batalkan_input

pilih_kategori_loop:
    ; Tampilkan form sub-menu kategori data
    lea dx, sub_m1
    call print_string
    lea dx, sub_m2
    call print_string
    lea dx, sub_m3
    call print_string
    lea dx, sub_m4
    call print_string
    lea dx, sub_m5
    call print_string
    lea dx, sub_m6
    call print_string
    
    ; Ambil input satu huruf kategori
    mov ah, 01h
    int 21h
    mov kat_pilih, al

    ; Validasi Karakter Masukan Kategori (Case Insensitive)
    cmp kat_pilih, 'H'
    je kat_h
    cmp kat_pilih, 'h'
    je kat_h
    
    cmp kat_pilih, 'S'
    je kat_s
    cmp kat_pilih, 's'
    je kat_s
    
    cmp kat_pilih, 'I'
    je kat_i
    cmp kat_pilih, 'i'
    je kat_i
    
    cmp kat_pilih, 'A'
    je kat_a
    cmp kat_pilih, 'a'
    je kat_a
    
    ; Ulangi jika input tidak sesuai opsi huruf diatas
    jmp pilih_kategori_loop

kat_h:
    ; Tambah nilai statistik hadir
    inc c_hadir
    jmp simpan_ke_database
    
kat_s:
    ; Tambah nilai statistik sakit
    inc c_sakit
    jmp simpan_ke_database
    
kat_i:
    ; Tambah nilai statistik izin
    inc c_izin
    jmp simpan_ke_database
    
kat_a:
    ; Tambah nilai statistik alpa
    inc c_alpa
    jmp simpan_ke_database

simpan_ke_database:
    ; Tambah akumulasi total siswa terdata global
    inc c_total                

    ; Arahkan alamat register tujuan ke awal variabel database besar
    lea di, daftar_nama
    
cari_slot_kosong:
    ; Cari letak karakter pembatas string '$' terakhir
    cmp byte ptr [di], '$'
    je slot_ketemu
    inc di
    jmp cari_slot_kosong

slot_ketemu:
    ; Sisipkan kode enter (Carriage Return & Line Feed)
    mov byte ptr [di], 13
    inc di
    mov byte ptr [di], 10
    inc di

    ; Masukkan panjang karakter nama ke register counter CX
    mov cl, [buffer+1]         
    mov ch, 0
    
    ; Ambil titik koordinat memori string asal
    lea si, [buffer+2]         
    
    ; Reset flag arah memori agar bergerak forward ke depan
    cld                        
    
    ; Jalankan pemindahan data byte per byte dari SI ke DI
    rep movsb

    ; Modifikasi ekor nama dengan tanda spasi dan tanda kurung
    mov byte ptr [di], ' '
    inc di
    mov byte ptr [di], '('
    inc di
    
    ; Masukkan karakter status pilihan kategori ke dalam tanda kurung
    mov al, kat_pilih
    mov byte ptr [di], al
    inc di
    
    ; Tutup kurung status
    mov byte ptr [di], ')'
    inc di

    ; Berikan baris penutup dengan karakter pembatas string '$'
    mov byte ptr [di], '$'

    ; Tampilkan pesan laporan proses berhasil
    lea dx, msg_sukses
    call print_string
    call tahan_layar
    ret

batalkan_input:
    ; Keluar sub-rutin tanpa memproses variabel apapun
    ret
jalankan_input endp

; =============================================================================
; PROSEDUR 2 : PROSES REKAPITULASI DATA STATISTIK DAN NAMA
; =============================================================================
jalankan_rekap proc
    ; Lakukan pemeriksaan proteksi jika total rekap data masih kosong
    cmp c_total, 0
    je data_kosong_notif

    ; Tampilkan dekorasi kepala rekapitulasi data
    lea dx, garis
    call print_string
    lea dx, rekap_hdr
    call print_string
    lea dx, garis
    call print_string

    ; Proses cetak teks label total
    lea dx, lbl_total
    call print_string
    
    ; Muat angka total dari memori untuk diproses cetak secara dinamis
    mov al, c_total
    call cetak_angka_dinamis

    ; Cetak baris data akumulasi hadir
    lea dx, lbl_hadir
    call print_string
    mov al, c_hadir
    call cetak_angka_dinamis

    ; Cetak baris data akumulasi sakit
    lea dx, lbl_sakit
    call print_string
    mov al, c_sakit
    call cetak_angka_dinamis

    ; Cetak baris data akumulasi izin
    lea dx, lbl_izin
    call print_string
    mov al, c_izin
    call cetak_angka_dinamis

    ; Cetak baris data akumulasi alpa
    lea dx, lbl_alpa
    call print_string
    mov al, c_alpa
    call cetak_angka_dinamis

    ; Tampilkan teks pengantar riwayat nama siswa
    lea dx, lbl_daftar
    call print_string
    
    ; Cetak seluruh isi memori database terenkripsi gabungan sekaligus
    lea dx, daftar_nama
    call print_string
    
    ; Cetak penutup garis rekapitulasi
    lea dx, garis
    call print_string
    call tahan_layar
    ret

data_kosong_notif:
    ; Tampilkan pemberitahuan kegagalan karena memori kosong
    lea dx, msg_kosong
    call print_string
    call tahan_layar
    ret
jalankan_rekap endp

; =============================================================================
; PROSEDUR 3 : MENAMPILKAN ATURAN INFORMASI AKADEMIK SEKOLAH
; =============================================================================
jalankan_aturan proc
    ; Tampilkan block baris teks aturan tata tertib akademik
    lea dx, garis
    call print_string
    lea dx, rule_hdr
    call print_string
    lea dx, garis
    call print_string
    
    lea dx, rule1
    call print_string
    lea dx, rule2
    call print_string
    lea dx, rule3
    call print_string
    lea dx, rule4
    call print_string
    lea dx, rule5
    call print_string
    
    lea dx, garis
    call print_string
    call tahan_layar
    ret
jalankan_aturan endp

; =============================================================================
; PROSEDUR 4 : RESET / MENGOSONGKAN SELURUH VARIABEL MEMORI DATA
; =============================================================================
jalankan_reset proc
    ; Kembalikan seluruh nilai register hitung ke angka default awal 0
    mov c_total, 0
    mov c_hadir, 0
    mov c_sakit, 0
    mov c_izin, 0
    mov c_alpa, 0

    ; Alokasikan alamat awal variabel penampung database besar
    lea di, daftar_nama
    
    ; Atur counter perulangan sebanyak alokasi memori awal 800 bytes
    mov cx, 800
    
    ; Karakter pengganti berupa tanda dolar '$'
    mov al, '$'
    
    ; Lakukan kloning karakter ke seluruh blok memori secara berurutan maju
    cld
    rep stosb

    ; Berikan pesan konfirmasi bahwa proses pembersihan selesai dilakukan
    lea dx, msg_reset
    call print_string
    call tahan_layar
    ret
jalankan_reset endp

; =============================================================================
; PROSEDUR 5 : TERMINTASI DAN TUTUP FILE APLIKASI KEMBALI KE DOS
; =============================================================================
jalankan_keluar proc
    ; Cetak salam penutup program aplikasi
    lea dx, garis
    call print_string
    lea dx, msg_keluar
    call print_string
    lea dx, garis
    call print_string
    
    ; Panggil modul Interupsi sistem operasi DOS untuk menutup program exe
    mov ah, 4ch
    int 21h
jalankan_keluar endp

; =============================================================================
; SUB-PROSEDUR UTILITAS 1 : LOGIKA CONVERT INTEGER KE STRINGS DUA DIGIT (DINAMIS)
; =============================================================================
cetak_angka_dinamis proc
    ; Bersihkan isi register AH tingkat atas
    mov ah, 0
    
    ; Isi variabel pembagi angka desimal basis sepuluh
    mov bl, 10
    
    ; Operasi pembagian matematika : AL dibagi BL
    div bl                     
    
    ; Sisa hasil bagi (satuan) diamankan ke register BH sementara waktu
    mov bh, ah                 
    
    ; Hasil pembagian murni (puluhan) dipindah ke register DL tujuan
    mov dl, al                 
    
    ; Lakukan evaluasi apakah digit puluhan berharga nol (0)
    cmp dl, 0                  
    
    ; Jika berharga nol, lewati pencetakan digit depan menuju digit satuan
    je cetak_satuan_saja       
    
    ; Konversi digit puluhan ke format simbol karakter ASCII
    add dl, 48                 
    
    ; Amankan kondisi register AX ke memori stack
    push ax
    
    ; Instruksi DOS untuk menampilkan satu buah karakter dilayar
    mov ah, 02h
    int 21h
    
    ; Kembalikan kondisi register AX semula dari stack
    pop ax

cetak_satuan_saja:
    ; Ambil data digit belakang (satuan) yang diarsip di BH
    mov dl, bh
    
    ; Konversi bilangan satuan ke format karakter tabel ASCII
    add dl, 48                 
    
    ; Eksekusi cetak karakter satuan di monitor
    mov ah, 02h
    int 21h
    ret
cetak_angka_dinamis endp

; =============================================================================
; SUB-PROSEDUR UTILITAS 2 : PRINT STRINGS, HOLD SCREEN, & HARDWARE GRAPHIC REFRESH
; =============================================================================
print_string proc
    ; Prosedur standar menampilkan string berbasis pointer DX
    mov ah, 09h
    int 21h
    ret
print_string endp

tahan_layar proc
    ; Tampilkan panduan instruksi jeda penahanan layar monitor
    lea dx, msg_space
    call print_string
    
    ; Fungsi DOS menanti masukan tombol acak tanpa menampilkan karakter dilayar
    mov ah, 07h                
    int 21h
    ret
tahan_layar endp

clear_screen proc
    ; Akses Interupsi BIOS Layanan Video Display Monitor
    mov ah, 00h
    
    ; Set ulang ke setelan awal Mode Layar DOS Teks Standar 80x25 Karakter
    mov al, 03h                
    int 10h
    ret
clear_screen endp

; =============================================================================
; AKHIR DARI STRUKTUR BARIS DOKUMEN KODE ASSEMBLY TASM/EMU8086
; =============================================================================
end main