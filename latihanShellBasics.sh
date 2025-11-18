#!/usr/bin/env bash
# latihan_shell_basics.sh
# Interaktif: latihan perintah dasar Linux (cd, mkdir, nano, cp, mv, rm)
# Dirancang untuk dijalankan di Ubuntu (VirtualBox) dalam directory home user.
# -------------------------------------------------------------
# Usage:
#   1) Simpan file ini ke ~/Downloads atau langsung di home: ~/latihan_shell_basics.sh
#   2) Bikin executable: chmod +x latihan_shell_basics.sh
#   3) Jalankan: ./latihan_shell_basics.sh
# -------------------------------------------------------------
# Script ini dibuat supaya aman: semua operasi dilakukan di sandbox di dalam
# "$HOME/latihan_shell_sandbox". Jangan jalankan script ini sebagai root.
# -------------------------------------------------------------

set -u

SANDBOX="$HOME/latihan_shell_sandbox"
BACKUP_DIR="$SANDBOX/backup"
LOGFILE="$SANDBOX/session.log"

function header() {
  clear
  echo "========================================"
  echo "  Latihan Shell Dasar — Vibe Hacker"
  echo "  Lokasi sandbox: $SANDBOX"
  echo "========================================="
  echo
}

function pause() {
  read -rp "(Tekan Enter untuk lanjut) " _
}

function safe_mkdir() {
  mkdir -p -- "$1"
}

function setup_sandbox() {
  header
  echo "Membuat sandbox di: $SANDBOX"
  echo "(semua latihan akan berada di dalam folder ini)"
  echo
  if [[ -d "$SANDBOX" ]]; then
    echo "Sandbox sudah ada — membuat backup cepat dari isinya ke: $BACKUP_DIR"
    safe_mkdir "$BACKUP_DIR"
    cp -r -- "$SANDBOX"/* "$BACKUP_DIR" 2>/dev/null || true
  fi

  safe_mkdir "$SANDBOX"
  touch "$LOGFILE"

  # buat beberapa file contoh
  echo "Ingat: file contoh ada di $SANDBOX"
  echo "hello world" > "$SANDBOX/a.txt"
  echo "ini file b" > "$SANDBOX/b.txt"
  echo "ini file c" > "$SANDBOX/c.txt"
  safe_mkdir "$SANDBOX/sample_dir"
  echo "sample inside" > "$SANDBOX/sample_dir/x.txt"

  echo "Sandbox siap."
  echo "Log session akan tersimpan di: $LOGFILE"
  echo
  pause
}

function ex_cd_mkdir() {
  header
  echo "=== Latihan 1: cd & mkdir"
  echo
  echo "Tugas:"
  echo "  1. Pindah ke folder sandbox"
  echo "     -> cd $SANDBOX"
  echo "  2. Buat folder baru bernama 'project' dan masuk ke situ"
  echo "     -> mkdir project && cd project"
  echo
  echo "Contoh (aku akan tunjukkan):"
  echo "\$ cd $SANDBOX"
  echo "\$ mkdir -p project && cd project"
  echo
  read -rp "Ketik 'ready' kalau kamu mau aku jalankan contoh ini secara otomatis (atau Enter untuk skip): " ans
  if [[ "$ans" == "ready" ]]; then
    (cd "$SANDBOX" && mkdir -p project && cd project && pwd) | tee -a "$LOGFILE"
    echo
    echo "Contoh selesai — sekarang folder 'project' ada di sandbox."
  else
    echo "OK — cuma tampilin instruksi saja. Coba sendiri di terminal VM-mu." 
  fi
  pause
}

function ex_nano() {
  header
  echo "=== Latihan 2: nano (editor teks)"
  echo
  echo "Tugas:"
  echo "  1. Buka file b.txt dengan nano"
  echo "     -> nano $SANDBOX/b.txt"
  echo "  2. Tambahkan satu kalimat, lalu simpan (Ctrl+O) dan keluar (Ctrl+X)"
  echo
  echo "NOTE: Script ini tidak membuka nano otomatis agar kamu bisa praktek secara interaktif."
  echo
  echo "Jika ingin, aku bisa membuka nano sekarang pada b.txt."
  read -rp "Buka nano sekarang? (y/n) " c
  if [[ "$c" == "y" || "$c" == "Y" ]]; then
    nano "$SANDBOX/b.txt"
    echo "Setelah keluar nano, isi sekarang:" | tee -a "$LOGFILE"
    sed -n '1,200p' "$SANDBOX/b.txt" | tee -a "$LOGFILE"
  else
    echo "Oke — buka nano sendiri: nano $SANDBOX/b.txt"
  fi
  pause
}

function ex_cp_mv() {
  header
  echo "=== Latihan 3: cp & mv"
  echo
  echo "Tugas:"
  echo "  1. Copy a.txt menjadi a_copy.txt"
  echo "     -> cp $SANDBOX/a.txt $SANDBOX/a_copy.txt"
  echo "  2. Rename a_copy.txt jadi archive.txt (mv)"
  echo "     -> mv $SANDBOX/a_copy.txt $SANDBOX/archive.txt"
  echo "  3. Copy folder sample_dir menjadi sample_dir_backup (recursive)"
  echo "     -> cp -r $SANDBOX/sample_dir $SANDBOX/sample_dir_backup"
  echo
  read -rp "Jalankan contoh otomatis? (y/n) " ans
  if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
    cp -- "$SANDBOX/a.txt" "$SANDBOX/a_copy.txt"
    mv -- "$SANDBOX/a_copy.txt" "$SANDBOX/archive.txt"
    cp -r -- "$SANDBOX/sample_dir" "$SANDBOX/sample_dir_backup"
    ls -la "$SANDBOX" | tee -a "$LOGFILE"
    echo "Selesai: lihat file-file baru di sandbox." 
  else
    echo "Ok, lakukan sendiri di terminal." 
  fi
  pause
}

function ex_rm() {
  header
  echo "=== Latihan 4: rm & rm -r (HATI-HATI)"
  echo
  echo "Ini contoh menghapus file/folder. Kita hanya akan menghapus contoh yang ada di sandbox."
  echo "Tugas:"
  echo "  1. Hapus file message.txt (contoh): rm $SANDBOX/message.txt"
  echo "  2. Hapus folder sample_dir_backup menggunakan rm -r"
  echo
  echo "Untuk mencegah kecelakaan, saya akan meminta konfirmasi kata KERAS sebelum mengeksekusi rm -r."
  echo
  read -rp "Mau coba hapus sample_dir_backup yang ada di sandbox? (ketik 'DELETE' untuk eksekusi): " confirm
  if [[ "$confirm" == "DELETE" ]]; then
    if [[ -d "$SANDBOX/sample_dir_backup" ]]; then
      rm -r -- "$SANDBOX/sample_dir_backup"
      echo "sample_dir_backup telah dihapus." | tee -a "$LOGFILE"
    else
      echo "Tidak ada folder sample_dir_backup untuk dihapus." | tee -a "$LOGFILE"
    fi
  else
    echo "Konfirmasi tidak cocok. Tidak ada yang dihapus." | tee -a "$LOGFILE"
  fi

  echo
  echo "Contoh lain: hapus file archive.txt dengan konfirmasi -i"
  echo "  rm -i $SANDBOX/archive.txt"
  echo
  pause
}

function ex_cleanup() {
  header
  echo "=== Opsional: bersihkan sandbox (undo semua yang dibuat script ini)"
  echo
  read -rp "Jika kamu mau hapus seluruh sandbox, ketik PERMANENT (case-sensitive): " r
  if [[ "$r" == "PERMANENT" ]]; then
    echo "Menghapus $SANDBOX ..."
    rm -rf -- "$SANDBOX"
    echo "Terhapus."
  else
    echo "Tidak dihapus. Sandbox tetap ada di $SANDBOX"
  fi
  pause
}

function show_menu() {
  while true; do
    header
    echo "Pilih latihan yang mau kamu jalankan:"
    echo "  1) Setup sandbox (buat file contoh)"
    echo "  2) Latihan cd & mkdir"
    echo "  3) Latihan nano"
    echo "  4) Latihan cp & mv"
    echo "  5) Latihan rm (aman)"
    echo "  6) Cleanup (hapus sandbox)"
    echo "  7) Exit"
    echo
    read -rp "Nomor pilihan: " choice
    case "$choice" in
      1) setup_sandbox;;
      2) ex_cd_mkdir;;
      3) ex_nano;;
      4) ex_cp_mv;;
      5) ex_rm;;
      6) ex_cleanup;;
      7) echo "Bye — semoga latihan ngebantu!"; exit 0;;
      *) echo "Pilihan tidak valid."; pause;;
    esac
  done
}

# Pastikan user bukan root
if [[ $(id -u) -eq 0 ]]; then
  echo "Jalankan script ini sebagai user biasa, bukan root. Exit."
  exit 1
fi

show_menu
