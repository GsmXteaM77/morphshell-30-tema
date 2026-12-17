# MorphShell 30 Tema

Tema Termux dengan **30 banner**, **30 motto bahasa Indonesia**, dan efek animasi acak dari TerminalTextEffects (`tte`), semuanya dalam satu file `config.fish`.

Setiap membuka Termux atau mengetik `clear`, kamu mendapatkan kombinasi acak:

- 1 dari 30 tema banner
- 1 dari 30 motto
- 1 dari 37 efek animasi `tte` (termasuk `matrix`)

Tema dan motto tidak mengulang yang sama dua kali berturut-turut. Total kombinasinya 30 × 30 × 37 = **33.300 kemungkinan tampilan**.

## Fitur

- 30 tema banner: CYBER, ROOT, NIGHT, REVERSE, MATRIX, GHOST, PIXEL, OCEAN, FIRE, ICE, GALAXY, SAMURAI, PIRATE, ROBOT, DRAGON, VOID, NEON, STORM, LUNAR, SOLAR, VIPER, WOLF, TIGER, SHARK, PHOENIX, COSMOS, JUNGLE, DESERT, FROST, THUNDER
- 30 motto bahasa Indonesia yang tampil acak
- Info dinamis di bawah banner: salam sesuai jam, tanggal dan jam, sisa storage, baterai dan IP WiFi (bila Termux:API terpasang)
- Warna prompt Starship mengikuti tema banner yang sedang tampil
- Satu file saja, tidak perlu installer dan tidak perlu file tambahan

## Syarat

- Termux dengan shell **fish**
- `tte` (TerminalTextEffects), `starship`, `eza`, dan `bat`
- Opsional: aplikasi Termux:API + `pkg install termux-api` untuk info baterai dan IP

Setup ini dikembangkan dari tema [termuxvoid/MorphShell](https://github.com/termuxvoid/MorphShell). Pasang tema aslinya dulu, lalu timpa `config.fish`-nya dengan file dari repo ini.

## Cara pasang

Struktur repo ini sama seperti repo MorphShell asli, jadi pasangnya cukup clone lalu jalankan installer:

```bash
git clone https://github.com/GsmXteaM77/morphshell-30-tema
cd morphshell-30-tema
bash install.sh
```

Installer akan memasang dependensi yang belum ada (`git`, `tte`, `fish`, `eza`, `bat`, `starship`), mengganti shell ke fish, menanyakan nama prompt, lalu menyalin `assets/config.fish`, `assets/motd` (banner awal ke `~/.config/morphshell`), `assets/colors.properties`, dan `assets/starship.toml` ke tempatnya. Font diunduh dari repo MorphShell asli saat install karena file binary.

Sudah pakai MorphShell dan cuma mau ganti config-nya saja? Backup config lama, lalu download `config.fish` langsung ke tempat aslinya:

```bash
cp ~/.config/fish/config.fish ~/.config/fish/config.fish.bak
curl -L -o ~/.config/fish/config.fish https://raw.githubusercontent.com/GsmXteaM77/morphshell-30-tema/main/config.fish
```

Tutup Termux, buka lagi, lalu ketik `clear` berkali-kali untuk berganti tema. Perintah `morphshell` juga bisa dipakai untuk mengganti tema manual.

`starship.toml` asli dibackup otomatis ke `~/.config/starship.toml.orig` saat pertama kali jalan.

## Isi repo

- `install.sh` — installer, sama seperti repo aslinya
- `assets/config.fish` — config versi 30 tema, semua tema dan motto tertanam di dalamnya
- `assets/motd` — banner awal yang disalin ke `~/.config/morphshell`
- `assets/colors.properties` dan `assets/starship.toml` — dari repo MorphShell asli
- `config.fish` — salinan file utama di root, untuk pasang cepat pakai `curl`
- `themes/` — 30 file banner `.bin` (teks ANSI) sebagai sumber tema
- [`CHANGELOG.md`](CHANGELOG.md) — catatan perubahan

## Changelog

Lihat [CHANGELOG.md](CHANGELOG.md) untuk catatan perubahan.

## Kredit

- Tema dasar: [termuxvoid/MorphShell](https://github.com/termuxvoid/MorphShell)
- Efek animasi: [TerminalTextEffects](https://github.com/ChrisBuilds/terminaltexteffects)
- Pengembangan 30 tema dan 30 motto: GsmXteaM (CrackMe) bersama Muse

Jadilah peretas beretika, bukan penjahat. Nikmati prosesnya.
