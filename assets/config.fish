if status is-interactive
    # Commands to run in interactive sessions can go here
end

# morphshell-30-tema v4: 30 tema dan 30 motto tampil acak, tidak
# mengulang tema atau motto yang sama dua kali berturut-turut.
# Fitur: banner berganti tiap buka Termux / clear, info dinamis
# (salam, tanggal, baterai, storage, IP), quote acak, dan warna
# prompt Starship mengikuti tema. Semua dalam satu file config.fish.

function __morphshell_is_root
    test (id -u 2>/dev/null) = 0
end

function __morphshell_starship --argument-names accent
    mkdir -p ~/.config
    set -l starship_file ~/.config/starship.toml
    set -l hash_file ~/.config/morphshell-starship-hash
    # Jangan timpa edit manual: kalau isi file beda dari hash hasil
    # generate terakhir, berarti diubah tangan, biarkan saja.
    if test -e $starship_file; and test -r $hash_file; and command -q sha256sum
        set -l current_hash (sha256sum $starship_file | string split ' ')[1]
        set -l saved_hash (command cat $hash_file)
        if test "$current_hash" != "$saved_hash"
            return
        end
        # Warna tema sama dengan yang sudah tertulis, tidak perlu tulis ulang
        if string match -q "*#$accent*" -- (command cat $starship_file)
            return
        end
    else if test -e $starship_file; and not string match -q '*Dibuat otomatis oleh morphshell*' -- (command cat $starship_file)
        # File bukan hasil morphshell dan belum ada hash: anggap manual.
        if not test -e ~/.config/starship.toml.orig
            cp $starship_file ~/.config/starship.toml.orig
        end
        return
    end
    # Backup starship.toml asli sekali saja
    if test -e $starship_file; and not test -e ~/.config/starship.toml.orig
        cp $starship_file ~/.config/starship.toml.orig
    end
    set -l template '# Dibuat otomatis oleh morphshell, warna mengikuti tema banner.
# Config asli tersimpan di starship.toml.orig
format = "[CrackMe](bold #__COLOR__) \\\\[in $directory\\\\] [◀](#__COLOR__) $time$line_break[╰─](#__COLOR__) $character"
add_newline = false

[directory]
format = "[$path](bold #__COLOR__)"
truncation_length = 3
truncate_to_repo = false

[time]
disabled = false
format = "[$time](#__COLOR__)"
time_format = "%H:%M"

[character]
success_symbol = "[➤](bold #__COLOR__)"
error_symbol = "[➤](bold red)"
'
    printf '%s' $template | string replace --all __COLOR__ $accent > $starship_file
    if command -q sha256sum
        sha256sum $starship_file | string split ' ' | head -1 > $hash_file
    end
end

function __morphshell_info --argument-names accent theme_name
    set -l hour (date +%-H)
    set -l salam "Selamat malam"
    if test $hour -ge 4; and test $hour -lt 11
        set salam "Selamat pagi"
    else if test $hour -ge 11; and test $hour -lt 15
        set salam "Selamat siang"
    else if test $hour -ge 15; and test $hour -lt 18
        set salam "Selamat sore"
    end
    set -l hari Senin Selasa Rabu Kamis Jumat Sabtu Minggu
    set -l day_index (date +%u)
    set -l tanggal "$hari[$day_index], "(date '+%d-%m-%Y • %H:%M')

    set -l baterai ""
    if command -q termux-battery-status
        set -l batt
        if command -q timeout
            set batt (timeout 2 termux-battery-status 2>/dev/null)
        else
            set batt (termux-battery-status 2>/dev/null)
        end
        set -l pct_match (string match -r '"percentage": ([0-9]+)' -- $batt)
        set -l pct ""
        if test (count $pct_match) -ge 2
            set pct $pct_match[2]
        end
        if test -n "$pct"
            set baterai "Baterai $pct%"
            if string match -q '*"status": "CHARGING"*' -- $batt
                set baterai "$baterai (charging)"
            end
        end
    end

    set -l avail (df -h --output=avail ~ 2>/dev/null | tail -1 | string trim)
    if test -z "$avail"
        set avail (df -h ~ 2>/dev/null | awk 'NR==2 {print $4}')
    end
    set -l storage "Storage bebas $avail"

    set -l ip ""
    if command -q termux-wifi-connectioninfo
        set -l wifi
        if command -q timeout
            set wifi (timeout 2 termux-wifi-connectioninfo 2>/dev/null)
        else
            set wifi (termux-wifi-connectioninfo 2>/dev/null)
        end
        set -l ip_match (string match -r '"ip": "([0-9.]+)"' -- $wifi)
        if test (count $ip_match) -ge 2
            set ip $ip_match[2]
        end
        if test "$ip" = "0.0.0.0"
            set ip ""
        end
    end

    set -l quotes \
        "Jadilah peretas beretika, bukan penjahat. Nikmati prosesnya." \
        "Terobos batas kemampuanmu, bukan batas hukum." \
        "Tetap penasaran, tetap beretika." \
        "Burung hantu tak pernah tidur, rasa penasaran pun begitu." \
        "Kekuatan besar datang bersama tanggung jawab besar." \
        "Kode, kopi, dan rasa penasaran." \
        "Pahami dulu, baru utak-atik." \
        "Setiap sistem punya cerita, baca sebelum mengubah." \
        "Keahlian tanpa etika cuma masalah yang menunggu waktu." \
        "Belajar pelan-pelan, yang penting jalan terus." \
        "Izin dulu sebelum masuk, itu bedanya peneliti dan penyusup." \
        "Yang kamu bongkar hari ini, kamu pahami selamanya." \
        "Jangan takut error, error adalah guru yang jujur." \
        "Terminal kosong adalah undangan untuk belajar." \
        "Sedikit demi sedikit, lama-lama jadi root." \
        "Rasa penasaran adalah awal semua penemuan." \
        "Baca dokumentasi, separuh masalah selesai." \
        "Cadangkan dulu, sesali kemudian itu mahal." \
        "Yang penting bukan cepat, tapi paham." \
        "Setiap perintah adalah pelajaran baru." \
        "Jaga etika, jaga nama baikmu." \
        "Ilmu yang dibagikan tidak akan berkurang." \
        "Fokus satu hal, kuasai, lalu lanjut." \
        "Malam yang sunyi, pikiran yang jernih." \
        "Jangan menyerah sebelum mencoba cara ketiga." \
        "Sistem yang aman lahir dari pikiran yang waspada." \
        "Ketik dengan sadar, jalankan dengan tanggung jawab." \
        "Hari ini belajar, besok mengajar." \
        "Batasmu hanya sejauh rasa penasaranmu." \
        "Tetap rendah hati, setinggi apa pun aksesmu." \
        "Hacking is not a crime, curiosity is not a crime." — Emmanuel Goldstein \
        "The best way to predict the future is to invent it." — Alan Kay \
        "Stay hungry, stay foolish." — Steve Jobs \
        "Information wants to be free." — Stewart Brand \
        "Privacy is necessary for an open society." — Eric Hughes \
        "Code is law." — Lawrence Lessig \
        "We are all hackers in our own way." — Kevin Mitnick \
        "Security is a process, not a product." — Bruce Schneier \
        "Trust, but verify." — Ronald Reagan \
        "The quieter you become, the more you can hear." — Kali Linux
    mkdir -p ~/.config
    set -l motto_file ~/.config/morphshell-motto-index
    set -l motto_last -1
    if test -r $motto_file
        read motto_last < $motto_file
    end
    if not contains -- $motto_last 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39
        set motto_last -1
    end
    set -l motto_index (random 0 39)
    while test $motto_index -eq $motto_last
        set motto_index (random 0 39)
    end
    printf '%s\n' $motto_index > $motto_file
    set -l quote $quotes[(math $motto_index + 1)]

    echo
    set_color --bold $accent
    echo "  $salam, CrackMe  •  tema $theme_name"
    set_color normal
    set_color --dim white
    echo "  $tanggal"
    set -l info_line "  $storage"
    if test -n "$baterai"
        set info_line "$info_line  •  $baterai"
    end
    if test -n "$ip"
        set info_line "$info_line  •  IP $ip"
    end
    echo $info_line
    set_color normal
    set_color --italics $accent
    echo "  \"$quote\""
    set_color normal
    echo
end

function fish_greeting
    # MorphShell hanya untuk user Termux biasa. Di root greeting
    # dimatikan total supaya tidak ada banner berulang / prompt hilang.
    if __morphshell_is_root
        return
    end
    mkdir -p ~/.config
    set -l index_file ~/.config/morphshell-index
    set -l last -1
    if test -r $index_file
        read last < $index_file
    end
    if not contains -- $last 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29
        set last -1
    end
    set -l index (random 0 39)
    while test $index -eq $last
        set index (random 0 39)
    end
    set -l theme_name CYBER
    set -l accent 00d7ff
    switch $index
        case 0 # CYBER
            set theme_name CYBER
            set accent 00d7ff
            printf '%s' 'CiAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8gQ1lCRVJT
UEFDRSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAbWzFtG1szODs1OzUxbSDilojiloji
lojilojilojilojilJDilojilojilJAgICDilojilojilJDilojilojilojilojilojilojilJAg
4paI4paI4paI4paI4paI4paI4paI4pSQ4paI4paI4paI4paI4paI4paI4pSQIBtbMG0KICAgICAg
ICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilIzilITilITilITilITilJjilJTilojilojilJAg
4paI4paI4pSM4pSY4paI4paI4pSM4pSE4pSE4paI4paI4pSQ4paI4paI4pSM4pSE4pSE4pSE4pSE
4pSY4paI4paI4pSM4pSE4pSE4paI4paI4pSQG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzM5
beKWiOKWiOKUhiAgICAgIOKUlOKWiOKWiOKWiOKWiOKUjOKUmCDilojilojilojilojilojiloji
lIzilJjilojilojilojilojilojilJAgIOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKUmBtbMG0KICAg
ICAgICAgICAgG1sxbRtbMzg7NTszM23ilojilojilIYgICAgICAg4pSU4paI4paI4pSM4pSYICDi
lojilojilIzilITilITilojilojilJDilojilojilIzilITilITilJggIOKWiOKWiOKUjOKUhOKU
hOKWiOKWiOKUkBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs4Mm3ilJTilojilojilojiloji
lojilojilJAgICDilojilojilIYgICDilojilojilojilojilojilojilIzilJjilojilojiloji
lojilojilojilojilJDilojilojilIYgIOKWiOKWiOKUhhtbMG0gIFwvIDYgNiBcLyAgICAgICAg
ICAgICAgICAgICAbWzFtG1szODs1OzQ2bSDilJTilITilITilITilITilITilJggICDilJTilITi
lJggICDilJTilITilITilITilITilITilJgg4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSY4pSU4pSE
4pSYICDilJTilITilJgbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7Mzlt4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSEICDil4YgIOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhBtbMG0KCiAgICAgICAgG1szODs1OzUxbeKU
jOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUkBtbMG0KICAgICAgICAbWzM4OzU7NTFt
4pSGG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0g
SGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAg
G1szODs1OzUxbeKUhhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAgICAgIBtb
Mzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBTdGF5IEN1cmlvdXMsIFN0YXkgRXRoaWNhbCAgICAbWzM4
OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgfCBbPl0gfCAg
ICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gQnJlYWsgTGltaXRzLCBOb3QgTGF3cyAgICAg
ICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gICct
LS0tLScgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAb
WzM4OzU7NTFt4pSGG1szODs1OzI1NW0gX3xffF98XyAgICAgICAgICAgIBtbMzg7NTs0Nm3imIYg
Q3liZXJfU2VjdXJpdHkg4piGG1szODs1OzI1NW0gICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0K
ICAgICAgICAbWzM4OzU7NTFt4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1sw
bQoK
' | base64 -d > ~/.config/morphshell
        case 1 # ROOT
            set theme_name ROOT
            set accent 5fff5f
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7NDZtwrcgwrcgwrcgIDo6ICBBQ0NFU1MgR1JBTlRF
RCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKW
iOKWiOKWiOKWiOKUkCAg4paI4paI4paI4paI4paI4paI4pSQICDilojilojilojilojilojiloji
lJAg4paI4paI4paI4paI4paI4paI4paI4paI4pSQG1swbQogICAgICAgICAgICAgICAbWzFtG1sz
ODs1OzgybeKWiOKWiOKUjOKUhOKUhOKWiOKWiOKUkOKWiOKWiOKUjOKUhOKUhOKUhOKWiOKWiOKU
kOKWiOKWiOKUjOKUhOKUhOKUhOKWiOKWiOKUkOKUlOKUhOKUhOKWiOKWiOKUjOKUhOKUhOKUmBtb
MG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTht4paI4paI4paI4paI4paI4paI4pSM4pSY
4paI4paI4pSGICAg4paI4paI4pSG4paI4paI4pSGICAg4paI4paI4pSGICAg4paI4paI4pSGICAg
G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzE1NG3ilojilojilIzilITilITilojiloji
lJDilojilojilIYgICDilojilojilIbilojilojilIYgICDilojilojilIYgICDilojilojilIYg
ICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTkwbeKWiOKWiOKUhiAg4paI4paI4pSG
4pSU4paI4paI4paI4paI4paI4paI4pSM4pSY4pSU4paI4paI4paI4paI4paI4paI4pSM4pSYICAg
4paI4paI4pSGICAgG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzIyNm3ilJTilITilJgg
IOKUlOKUhOKUmCDilJTilITilITilITilITilITilJggIOKUlOKUhOKUhOKUhOKUhOKUhOKUmCAg
ICDilJTilITilJggICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTE4beKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhCAg4peGICDilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilIQbWzBtCgogICAgICAgIBtbMzg7NTs4Mm3i
lIzilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilJAbWzBtCiAgICAgICAgG1szODs1Ozgy
beKUhhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgICAgG1szODs1OzQ2beKdrxtbMzg7NTsyNTVt
IEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1swbQogICAgICAg
IBtbMzg7NTs4Mm3ilIYbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgICAgICAb
WzM4OzU7NDZt4p2vG1szODs1OzI1NW0gV2l0aCBHcmVhdCBQb3dlciAgICAgICAgICAgICAgG1sz
ODs1OzgybeKUhhtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSGG1szODs1OzI1NW0gICBcXF9fXy8g
ICAgICAgG1szODs1OzQ2beKdrxtbMzg7NTsyNTVtIENvbWVzIEdyZWF0IFJlc3BvbnNpYmlsaXR5
ICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAgG1szODs1OzgybeKUhhtbMzg7NTsyNTVtICAg
ICB8ICAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAg
G1szODs1OzgybeKUhhtbMzg7NTsyNTVtICAgX198X18gICAgICAgICAgICAbWzM4OzU7MjI2beKY
hiBSb290X0FjY2VzcyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1sw
bQogICAgICAgIBtbMzg7NTs4Mm3ilJTilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilJgb
WzBtCgo=
' | base64 -d > ~/.config/morphshell
        case 2 # NIGHT
            set theme_name NIGHT
            set accent af87ff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7OTltwrcgwrcgwrcgIDo6ICBXRUxDT01FIFRPIFRIRSBO
SUdIVCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs5OW3ilojiloji
lojilJIgICDilojilojilJLilojilojilJIgIOKWiOKWiOKWiOKWiOKWiOKWiOKUkiDilojiloji
lJIgIOKWiOKWiOKUkuKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkhtbMG0KICAgICAgICAgICAg
IBtbMW0bWzM4OzU7MTA1beKWiOKWiOKWiOKWiOKUkiAg4paI4paI4pSC4paI4paI4pSCIOKWiOKW
iOKUjuKUgeKUgeKUgeKUgeKUmiDilojilojilIIgIOKWiOKWiOKUguKUluKUgeKUgeKWiOKWiOKU
juKUgeKUgeKUmhtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbeKWiOKWiOKUjuKWiOKW
iOKUkiDilojilojilILilojilojilIIg4paI4paI4pSCICDilojilojilojilJLilojilojiloji
lojilojilojilojilIIgICDilojilojilIIgICAbWzBtCiAgICAgICAgICAgICAbWzFtG1szODs1
OzE3N23ilojilojilILilJbilojilojilJLilojilojilILilojilojilIIg4paI4paI4pSCICAg
4paI4paI4pSC4paI4paI4pSO4pSB4pSB4paI4paI4pSCICAg4paI4paI4pSCICAgG1swbQogICAg
ICAgICAgICAgG1sxbRtbMzg7NTsyMTNt4paI4paI4pSCIOKUluKWiOKWiOKWiOKWiOKUguKWiOKW
iOKUgiDilJbilojilojilojilojilojilojilI7ilJrilojilojilIIgIOKWiOKWiOKUgiAgIOKW
iOKWiOKUgiAgIBtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE5beKUluKUgeKUmiAg4pSW
4pSB4pSB4pSB4pSa4pSW4pSB4pSaICDilJbilIHilIHilIHilIHilIHilJog4pSW4pSB4pSaICDi
lJbilIHilJogICDilJbilIHilJogICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTQx
beKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgSAg4peGICDilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIEbWzBtCgogICAgICAgIBtb
Mzg7NTsxNDFt4pSO4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSSG1swbQogICAgICAg
IBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAb
WzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAb
WzM4OzU7MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICAvICAq
IFxcICAgICAgIBtbMzg7NTsyMTNt4p2vG1szODs1OzI1NW0gVGhlIE93bCBOZXZlciBTbGVlcHMg
ICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7
MjU1bSAgfCAgICApICAgICAgICAbWzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIENvZGUsIENvZmZl
ZSAmIEN1cmlvc2l0eSAgICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt
4pSCG1szODs1OzI1NW0gIFxcXy4tJyAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAb
WzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE0
MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAg
ICAgICAgG1szODs1OzIxOW3imIYgTmlnaHRfT3dsIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAg
ICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilJbilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilJobWzBtCgo=
' | base64 -d > ~/.config/morphshell
        case 3 # REVERSE
            set theme_name REVERSE
            set accent ff5fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8g
IDo6ICDCtyDCtyDCtxtbMG0KICAgIBtbMW0bWzM4OzU7NTFt4paI4paI4paI4paI4paI4paI4pSQ
IOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKUkCAgIOKWiOKWiOKUkOKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKWiOKUkCDilojilojilojilojilojilojiloji
lJDilojilojilojilojilojilojilojilJAbWzBtCiAgICAbWzFtG1szODs1OzM5beKWiOKWiOKU
jOKUhOKUhOKWiOKWiOKUkOKWiOKWiOKUjOKUhOKUhOKUhOKUhOKUmOKWiOKWiOKUhiAgIOKWiOKW
iOKUhuKWiOKWiOKUjOKUhOKUhOKUhOKUhOKUmOKWiOKWiOKUjOKUhOKUhOKWiOKWiOKUkOKWiOKW
iOKUjOKUhOKUhOKUhOKUhOKUmOKWiOKWiOKUjOKUhOKUhOKUhOKUhOKUmBtbMG0KICAgIBtbMW0b
WzM4OzU7OTlt4paI4paI4paI4paI4paI4paI4pSM4pSY4paI4paI4paI4paI4paI4pSQICDiloji
lojilIYgICDilojilojilIbilojilojilojilojilojilJAgIOKWiOKWiOKWiOKWiOKWiOKWiOKU
jOKUmOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKUkCAgG1swbQogICAg
G1sxbRtbMzg7NTs5OW3ilojilojilIzilITilITilojilojilJDilojilojilIzilITilITilJgg
IOKUlOKWiOKWiOKUkCDilojilojilIzilJjilojilojilIzilITilITilJggIOKWiOKWiOKUjOKU
hOKUhOKWiOKWiOKUkOKUlOKUhOKUhOKUhOKUhOKWiOKWiOKUhuKWiOKWiOKUjOKUhOKUhOKUmCAg
G1swbQogICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4pSGICDilojilojilIbilojilojilojiloji
lojilojilojilJAg4pSU4paI4paI4paI4paI4pSM4pSYIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKU
kOKWiOKWiOKUhiAg4paI4paI4pSG4paI4paI4paI4paI4paI4paI4paI4pSG4paI4paI4paI4paI
4paI4paI4paI4pSQG1swbQogICAgG1sxbRtbMzg7NTsyMDFt4pSU4pSE4pSYICDilJTilITilJji
lJTilITilITilITilITilITilITilJggIOKUlOKUhOKUhOKUhOKUmCAg4pSU4pSE4pSE4pSE4pSE
4pSE4pSE4pSY4pSU4pSE4pSYICDilJTilITilJjilJTilITilITilITilITilITilITilJjilJTi
lITilITilITilITilITilITilJgbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7OTlt4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSEICDil4YgIOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhBtbMG0KCiAgICAgICAgG1szODs1
OzUxbeKUjOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUkBtbMG0KICAgICAgICAbWzM4
OzU7NTFt4pSGG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7
ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs1
MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAg
IBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBCZSBFdGhpY2FsIEhhY2tpbmcgICAgICAgICAgICAb
WzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgXC8gNiA2
IFwvICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gTm90IGEgQ3JpbWluYWwgJiBFbmpveSAg
ICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0g
ICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBt
G1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAg
ICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMDFt
4piGIFJldmVyc2VfRW5naW5lZXJpbmcg4piGG1szODs1OzI1NW0gICAgIBtbMzg7NTs1MW3ilIYb
WzBtCiAgICAgICAgG1szODs1OzUxbeKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
mBtbMG0KCg==
' | base64 -d > ~/.config/morphshell
        case 4 # MATRIX
            set theme_name MATRIX
            set accent 00ff41
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTs0Nm3CtyDCtyDCtyAgOjogIE1BU1VLIEtFIE1BVFJJ
WCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKWiOKUkiAg
IOKWiOKWiOKWiOKUkiDilojilojilojilojilojilJIg4paI4paI4paI4paI4paI4paI4paI4paI
4pSS4paI4paI4paI4paI4paI4paI4pSSIOKWiOKWiOKUkuKWiOKWiOKUkiAg4paI4paI4pSSG1sw
bQogICAgICAgICAbWzFtG1szODs1OzQwbeKWiOKWiOKWiOKWiOKUkiDilojilojilojilojilILi
lojilojilI7ilIHilIHilojilojilJLilJbilIHilIHilojilojilI7ilIHilIHilJrilojiloji
lI7ilIHilIHilojilojilJLilojilojilILilJbilojilojilJLilojilojilI7ilJobWzBtCiAg
ICAgICAgIBtbMW0bWzM4OzU7MzRt4paI4paI4pSO4paI4paI4paI4paI4pSO4paI4paI4pSC4paI
4paI4paI4paI4paI4paI4paI4pSCICAg4paI4paI4pSCICAg4paI4paI4paI4paI4paI4paI4pSO
4pSa4paI4paI4pSCIOKUluKWiOKWiOKWiOKUjuKUmiAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7
Mjht4paI4paI4pSC4pSW4paI4paI4pSO4pSa4paI4paI4pSC4paI4paI4pSO4pSB4pSB4paI4paI
4pSCICAg4paI4paI4pSCICAg4paI4paI4pSO4pSB4pSB4paI4paI4pSS4paI4paI4pSCIOKWiOKW
iOKUjuKWiOKWiOKUkiAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7ODJt4paI4paI4pSCIOKUluKU
geKUmiDilojilojilILilojilojilIIgIOKWiOKWiOKUgiAgIOKWiOKWiOKUgiAgIOKWiOKWiOKU
giAg4paI4paI4pSC4paI4paI4pSC4paI4paI4pSO4pSaIOKWiOKWiOKUkhtbMG0KICAgICAgICAg
G1sxbRtbMzg7NTsxMTht4pSW4pSB4pSaICAgICDilJbilIHilJrilJbilIHilJogIOKUluKUgeKU
miAgIOKUluKUgeKUmiAgIOKUluKUgeKUmiAg4pSW4pSB4pSa4pSW4pSB4pSa4pSW4pSB4pSaICDi
lJbilIHilJobWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MzRt4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSBICDil4YgIOKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgRtbMG0KCiAgICAgICAgG1szODs1OzQ2beKUjuKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUkhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1
OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAwIDEgMCAgICAgICAgIBtbMzg7NTs4Mm3i
na8bWzM4OzU7MjU1bSBJa3V0aSBLZWxpbmNpIFB1dGloICAgICAgICAgICAbWzM4OzU7NDZt4pSC
G1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgMSAwIDEgICAgICAgICAbWzM4
OzU7ODJt4p2vG1szODs1OzI1NW0gRHVuaWEgZGkgQmFsaWsgS29kZSAgICAgICAgICAgG1szODs1
OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gIDAgMSAwICAgICAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0g
ICAgICAgICAgICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt
4pSCG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAgICAgIBtbMzg7NTs4Mm3imIYgTWF0cml4X01v
ZGUg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAb
WzM4OzU7NDZt4pSW4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSaG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 5 # GHOST
            set theme_name GHOST
            set accent d0d0d0
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzI1NW3CtyDCtyDCtyAgOjogIE1PREUgU0lMVU1B
TiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjU1bSDilojilojiloji
lojilojilojilJAg4paI4paI4pSQICDilojilojilJAg4paI4paI4paI4paI4paI4paI4pSQIOKW
iOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkBtbMG0KICAg
ICAgICAgICAbWzFtG1szODs1OzI1MG3ilojilojilIzilYzilYzilYzilYzilJgg4paI4paI4pWO
ICDilojilojilY7ilojilojilIzilYzilYzilYzilojilojilJDilojilojilIzilYzilYzilYzi
lYzilJjilJTilYzilYzilojilojilIzilYzilYzilJgbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7
NTsyNDVt4paI4paI4pWOICDilojilojilojilJDilojilojilojilojilojilojilojilY7iloji
lojilY4gICDilojilojilY7ilojilojilojilojilojilojilojilJAgICDilojilojilY4gICAb
WzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsyNDBt4paI4paI4pWOICAg4paI4paI4pWO4paI4paI
4pSM4pWM4pWM4paI4paI4pWO4paI4paI4pWOICAg4paI4paI4pWO4pSU4pWM4pWM4pWM4pWM4paI
4paI4pWOICAg4paI4paI4pWOICAgG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjUybeKUlOKW
iOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKWiOKWiOKVjiAg4paI4paI4pWO4pSU4paI4paI4paI4paI
4paI4paI4pSM4pSY4paI4paI4paI4paI4paI4paI4paI4pWOICAg4paI4paI4pWOICAgG1swbQog
ICAgICAgICAgIBtbMW0bWzM4OzU7MjQ4bSDilJTilYzilYzilYzilYzilYzilJgg4pSU4pWM4pSY
ICDilJTilYzilJgg4pSU4pWM4pWM4pWM4pWM4pWM4pSYIOKUlOKVjOKVjOKVjOKVjOKVjOKVjOKU
mCAgIOKUlOKVjOKUmCAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyNDVt4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWMICDil4YgIOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjBtbMG0KCiAgICAgICAgG1szODs1OzI1
MG3ilIzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJAbWzBtCiAgICAgICAgG1szODs1
OzI1MG3ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgICAgIBtbMzg7NTsy
NTVt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsy
NTBt4pWOG1swbQogICAgICAgIBtbMzg7NTsyNTBt4pWOG1szODs1OzI1NW0gIChvIG8pICAgICAg
ICAbWzM4OzU7MjU1beKdrxtbMzg7NTsyNTVtIEJlcmdlcmFrIGRhbGFtIFNlbnlhcCAgICAgICAg
IBtbMzg7NTsyNTBtIOKVjhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtICB8
IE8gfCAgICAgICAgG1szODs1OzI1NW3ina8bWzM4OzU7MjU1bSBUYW5wYSBKZWphaywgVGFucGEg
U3VhcmEgICAgICAbWzM4OzU7MjUwbSDilY4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilY4bWzM4
OzU7MjU1bSAgfCAgIHwgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0
ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyNTBtIOKVjhtb
MG0KICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtfn5efl5+Xn5+ICAgICAgG1szODs1
OzI1NW3imIYgR2hvc3RfTW9kZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzI1
MG0gICAgIOKVjhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKUlOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 6 # PIXEL
            set theme_name PIXEL
            set accent ffaf00
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBTSUFQIE5BSUsgTEVW
RUwgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI
4paI4paI4paI4paI4pSQIOKWiOKWiOKUkOKWiOKWiOKUkCAg4paI4paI4pSQ4paI4paI4paI4paI
4paI4paI4paI4pSQ4paI4paI4pSQICAgICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
MjIwbeKWiOKWiOKUjOKUgOKUgOKWiOKWiOKUkOKWiOKWiOKUguKUlOKWiOKWiOKUkOKWiOKWiOKU
jOKUmOKWiOKWiOKUjOKUgOKUgOKUgOKUgOKUmOKWiOKWiOKUgiAgICAgG1swbQogICAgICAgICAg
ICAgICAbWzFtG1szODs1OzIxNG3ilojilojilojilojilojilojilIzilJjilojilojilIIg4pSU
4paI4paI4paI4pSM4pSYIOKWiOKWiOKWiOKWiOKWiOKUkCAg4paI4paI4pSCICAgICAbWzBtCiAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjA4beKWiOKWiOKUjOKUgOKUgOKUgOKUmCDilojiloji
lIIg4paI4paI4pSM4paI4paI4pSQIOKWiOKWiOKUjOKUgOKUgOKUmCAg4paI4paI4pSCICAgICAb
WzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjAybeKWiOKWiOKUgiAgICAg4paI4paI4pSC
4paI4paI4pSM4pSYIOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKUkBtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjBt4pSU4pSA4pSY
ICAgICDilJTilIDilJjilJTilIDilJggIOKUlOKUgOKUmOKUlOKUgOKUgOKUgOKUgOKUgOKUgOKU
mOKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsy
MTRt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAg
G1szODs1OzIxNG3ilIzilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilJAbWzBtCiAgICAg
ICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgICAg
IBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAg
IBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIFtd
W11bXSAgICAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBNYWluIFNlcml1cywgQmVsYWph
ciBTZXJpdXMgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7
NTsyNTVtICBbXSAgW10gICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gU2tvciBUaW5n
Z2ksIEV0aWthIFRpbmdnaSAgICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIx
NG3ilIIbWzM4OzU7MjU1bSAgIFs+IF0gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVt
IBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7
MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICBfX19fXyAgICAg
ICAgICAgICAbWzM4OzU7MjI2beKYhiBQaXhlbF9QbGF5IOKYhhtbMzg7NTsyNTVtICAgICAgICAg
ICAgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUlOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 7 # OCEAN
            set theme_name OCEAN
            set accent 00afff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7NTFtwrcgwrcgwrcgIDo6ICBNRU5ZRUxBTSBMRUJJSCBE
QUxBTSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7NTFtIOKWiOKWiOKW
iOKWiOKWiOKWiOKVriAg4paI4paI4paI4paI4paI4paI4pWu4paI4paI4paI4paI4paI4paI4paI
4pWuIOKWiOKWiOKWiOKWiOKWiOKVriDilojilojilojila4gICDilojilojila4bWzBtCiAgICAg
ICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojila3ilIDilIDilIDilojilojila7ilojilojila3i
lIDilIDilIDilIDila/ilojilojila3ilIDilIDilIDilIDila/ilojilojila3ilIDilIDiloji
lojila7ilojilojilojilojila4gIOKWiOKWiOKUghtbMG0gICAuLSIiIi0uICAgICAgICAgICAg
ICAgIBtbMW0bWzM4OzU7Mzlt4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4pSCICAgICDiloji
lojilojilojilojila4gIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUguKWiOKWiOKVreKWiOKWiOKV
riDilojilojilIIbWzBtICAvIC49PT0uIFwgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTszM23i
lojilojilIIgICDilojilojilILilojilojilIIgICAgIOKWiOKWiOKVreKUgOKUgOKVryAg4paI
4paI4pWt4pSA4pSA4paI4paI4pSC4paI4paI4pSC4pWw4paI4paI4pWu4paI4paI4pSCG1swbSAg
XC8gNiA2IFwvICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7Mjdt4pWw4paI4paI4paI4paI4paI
4paI4pWt4pWv4pWw4paI4paI4paI4paI4paI4paI4pWu4paI4paI4paI4paI4paI4paI4paI4pWu
4paI4paI4pSCICDilojilojilILilojilojilIIg4pWw4paI4paI4paI4paI4pSCG1swbSAgKCBc
X19fLyApICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7NDVtIOKVsOKUgOKUgOKUgOKUgOKUgOKV
ryAg4pWw4pSA4pSA4pSA4pSA4pSA4pWv4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pWv4pWw4pSA4pWv
ICDilbDilIDila/ilbDilIDila8gIOKVsOKUgOKUgOKUgOKVrxtbMG0KICAgICAgICAgICAgICAg
G1sybRtbMzg7NTszOW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1sw
bQoKICAgICAgICAbWzM4OzU7Mzlt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWu
G1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAgICAg
ICAbWzM4OzU7NTFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAg
IBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtICBcLyA2
IDYgXC8gICAgICAgG1szODs1OzUxbeKdrxtbMzg7NTsyNTVtIFRlbmFuZyBkaSBQZXJtdWthYW4g
ICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsy
NTVtICAoIFxfX18vICkgICAgICAgG1szODs1OzUxbeKdrxtbMzg7NTsyNTVtIEt1YXQgZGkgS2Vk
YWxhbWFuICAgICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKU
ghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7
NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAb
WzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgfn5+fn4g
ICAgICAgICAgICAgG1szODs1OzUxbeKYhiBEZWVwX09jZWFuIOKYhhtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilbDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 8 # FIRE
            set theme_name FIRE
            set accent ff5f00
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyNm3CtyDCtyDCtyAgOjogIEFQSSBTRU1BTkdB
VCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI
4paI4paI4paI4paI4paI4paI4pSQ4paI4paI4pSQ4paI4paI4paI4paI4paI4paI4pSQIOKWiOKW
iOKWiOKWiOKWiOKWiOKWiOKUkBtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjIw
beKWiOKWiOKUjOKUhOKUhOKUhOKUhOKUmOKWiOKWiOKUhuKWiOKWiOKUjOKUhOKUhOKWiOKWiOKU
kOKWiOKWiOKUjOKUhOKUhOKUhOKUhOKUmBtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4
OzU7MjE0beKWiOKWiOKWiOKWiOKWiOKUkCAg4paI4paI4pSG4paI4paI4paI4paI4paI4paI4pSM
4pSY4paI4paI4paI4paI4paI4pSQICAbWzBtCiAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1
OzIwOG3ilojilojilIzilITilITilJggIOKWiOKWiOKUhuKWiOKWiOKUjOKUhOKUhOKWiOKWiOKU
kOKWiOKWiOKUjOKUhOKUhOKUmCAgG1swbQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsy
MDJt4paI4paI4pSGICAgICDilojilojilIbilojilojilIYgIOKWiOKWiOKUhuKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKUkBtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTk2beKUlOKU
hOKUmCAgICAg4pSU4pSE4pSY4pSU4pSE4pSYICDilJTilITilJjilJTilITilITilITilITilITi
lITilJgbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjE0beKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhCAg4peGICDilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilIQbWzBtCgogICAgICAgIBtbMzg7NTsyMDht4pSM4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSQG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSGG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUhhtbMG0K
ICAgICAgICAbWzM4OzU7MjA4beKUhhtbMzg7NTsyNTVtICAgLyAgXFwgICAgICAgIBtbMzg7NTsy
MjZt4p2vG1szODs1OzI1NW0gUGFuYXMgdGFwaSBUZXJrZW5kYWxpICAgICAgICAgG1szODs1OzIw
OG3ilIYbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIYbWzM4OzU7MjU1bSAgKCAvXFwgKSAgICAg
ICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEJha2FyIFJhc2EgTWFsYXNtdSAgICAgICAgICAg
IBtbMzg7NTsyMDht4pSGG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSGG1szODs1OzI1NW0gICBc
XCAgLyAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAgICAg
G1szODs1OzIwOG3ilIYbWzM4OzU7MjU1bSAgICBcXC8gICAgICAgICAgICAgG1szODs1OzIyNm3i
mIYgRmlyZV9TcGlyaXQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIwOG3ilIYb
WzBtCiAgICAgICAgG1szODs1OzIwOG3ilJTilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lJgbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 9 # ICE
            set theme_name ICE
            set accent 87d7ff
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsxNTltwrcgwrcgwrcgIDo6ICBESU5HSU4gREFOIEZP
S1VTICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsx
NTlt4paI4paI4pWuIOKWiOKWiOKWiOKWiOKWiOKWiOKVruKWiOKWiOKWiOKWiOKWiOKWiOKWiOKV
rhtbMG0KICAgICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzE1M23ilojilojilILiloji
lojila3ilIDilIDilIDilIDila/ilojilojila3ilIDilIDilIDilIDila8bWzBtCiAgICAgICAg
ICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt4paI4paI4pSC4paI4paI4pSCICAgICDiloji
lojilojilojilojila4gIBtbMG0KICAgICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1Ozgx
beKWiOKWiOKUguKWiOKWiOKUgiAgICAg4paI4paI4pWt4pSA4pSA4pWvICAbWzBtCiAgICAgICAg
ICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilILilbDilojilojilojilojiloji
lojila7ilojilojilojilojilojilojilojila4bWzBtCiAgICAgICAgICAgICAgICAgICAgICAg
G1sxbRtbMzg7NTsxMTdt4pWw4pSA4pWvIOKVsOKUgOKUgOKUgOKUgOKUgOKVr+KVsOKUgOKUgOKU
gOKUgOKUgOKUgOKVrxtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzgxbeKV
reKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7ODFt
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7MTU5beKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSC
G1swbQogICAgICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAtLSAqIC0tICAgICAgICAbWzM4
OzU7MTU5beKdrxtbMzg7NTsyNTVtIEtlcGFsYSBEaW5naW4sIEhhdGkgVGVuYW5nICAgIBtbMzg7
NTs4MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAvIHwgXFwgICAg
ICAgIBtbMzg7NTsxNTlt4p2vG1szODs1OzI1NW0gRm9rdXMgVGFqYW0sIExvZ2lrYSBKZXJuaWgg
ICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0gICAg
fCAgICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAb
WzM4OzU7ODFt4pSCG1szODs1OzI1NW0gICBffF8gICAgICAgICAgICAgIBtbMzg7NTsxNTlt4piG
IEljZV9Gb2N1cyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTs4MW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzgxbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtb
MG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 10 # GALAXY
            set theme_name GALAXY
            set accent 875fff
            printf '%s' 'CiAgICAgICAgICAgICAbWzJtG1szODs1OzE3N23CtyDCtyDCtyAgOjogIE1FTkpFTEFKQUggU0VN
RVNUQSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgIBtbMW0bWzM4OzU7MTc3bSDilojilojiloji
lojilojilojilJMgIOKWiOKWiOKWiOKWiOKWiOKUkyDilojilojilJMgICAgICDilojilojiloji
lojilojilJMg4paI4paI4pSTICDilojilojilJPilojilojilJMgICDilojilojilJMbWzBtCiAg
ICAgICAgG1sxbRtbMzg7NTsxNDFt4paI4paI4pSP4pSB4pSB4pSB4pSB4pSbIOKWiOKWiOKUj+KU
geKUgeKWiOKWiOKUk+KWiOKWiOKUgyAgICAg4paI4paI4pSP4pSB4pSB4paI4paI4pST4pSX4paI
4paI4pST4paI4paI4pSP4pSb4pSX4paI4paI4pSTIOKWiOKWiOKUj+KUmxtbMG0KICAgICAgICAb
WzFtG1szODs1OzEzNW3ilojilojilIMgIOKWiOKWiOKWiOKUk+KWiOKWiOKWiOKWiOKWiOKWiOKW
iOKUg+KWiOKWiOKUgyAgICAg4paI4paI4paI4paI4paI4paI4paI4pSDIOKUl+KWiOKWiOKWiOKU
j+KUmyAg4pSX4paI4paI4paI4paI4pSP4pSbIBtbMG0KICAgICAgICAbWzFtG1szODs1Ozk5beKW
iOKWiOKUgyAgIOKWiOKWiOKUg+KWiOKWiOKUj+KUgeKUgeKWiOKWiOKUg+KWiOKWiOKUgyAgICAg
4paI4paI4pSP4pSB4pSB4paI4paI4pSDIOKWiOKWiOKUj+KWiOKWiOKUkyAgIOKUl+KWiOKWiOKU
j+KUmyAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7NjNt4pSX4paI4paI4paI4paI4paI4paI4pSP
4pSb4paI4paI4pSDICDilojilojilIPilojilojilojilojilojilojilojilJPilojilojilIMg
IOKWiOKWiOKUg+KWiOKWiOKUj+KUmyDilojilojilJMgICDilojilojilIMgICAbWzBtCiAgICAg
ICAgG1sxbRtbMzg7NTsxNDFtIOKUl+KUgeKUgeKUgeKUgeKUgeKUmyDilJfilIHilJsgIOKUl+KU
geKUm+KUl+KUgeKUgeKUgeKUgeKUgeKUgeKUm+KUl+KUgeKUmyAg4pSX4pSB4pSb4pSX4pSB4pSb
ICDilJfilIHilJsgICDilJfilIHilJsgICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7
MTM1beKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgSAg4peGICDi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIEbWzBtCgogICAgICAg
IBtbMzg7NTsxMzVt4pSP4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAg
ICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAg
ICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAg
ICAbWzM4OzU7MTM1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUgxtbMzg7NTsyNTVtICAu
LyAgIFxcLiAgICAgIBtbMzg7NTsxNzdt4p2vG1szODs1OzI1NW0gRGkgQW50YXJhIEJpbnRhbmcg
ICAgICAgICAgICAgG1szODs1OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4
OzU7MjU1bSAgXFwgIG8gIC8gICAgICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIFBlbmFzYXJh
biBUYW5wYSBCYXRhcyAgICAgICAgIBtbMzg7NTsxMzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsx
MzVt4pSDG1szODs1OzI1NW0gICAnLScgICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1
bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1
OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgfn5+fn4gICAg
ICAgICAgICAgG1szODs1OzE3N23imIYgR2FsYXh5X1J1biDimIYbWzM4OzU7MjU1bSAgICAgICAg
ICAgICAgG1szODs1OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilJfilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilJsbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 11 # SAMURAI
            set theme_name SAMURAI
            set accent ff005f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIxMG3CtyDCtyDCtyAgOjogIEpBTEFOIFBFREFO
RyAgOjogIMK3IMK3IMK3G1swbQogICAgIBtbMW0bWzM4OzU7MjEwbeKWiOKWiOKWiOKWiOKWiOKW
iOKWiOKVlSDilojilojilojilojilojilZUg4paI4paI4paI4pWVICAg4paI4paI4paI4pWV4paI
4paI4pWVICAg4paI4paI4pWV4paI4paI4paI4paI4paI4paI4pWVICDilojilojilojilojiloji
lZUg4paI4paI4pWVG1swbQogICAgIBtbMW0bWzM4OzU7MjA0beKWiOKWiOKVkuKVkOKVkOKVkOKV
kOKVm+KWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKWiOKWiOKVlSDilojilojilojiloji
lILilojilojilIIgICDilojilojilILilojilojilZLilZDilZDilojilojilZXilojilojilZLi
lZDilZDilojilojilZXilojilojilIIbWzBtICAgLi0iIiItLiAgICAgICAgICAbWzFtG1szODs1
OzE2OG3ilojilojilojilojilojilojilojilZXilojilojilojilojilojilojilojilILiloji
lojilZLilojilojilojilojilZLilojilojilILilojilojilIIgICDilojilojilILilojiloji
lojilojilojilojilZLilZvilojilojilojilojilojilojilojilILilojilojilIIbWzBtICAv
IC49PT0uIFwgICAgICAgICAgG1sxbRtbMzg7NTsxMzJt4pWY4pWQ4pWQ4pWQ4pWQ4paI4paI4pSC
4paI4paI4pWS4pWQ4pWQ4paI4paI4pSC4paI4paI4pSC4pWY4paI4paI4pWS4pWb4paI4paI4pSC
4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4pWS4pWQ4pWQ4paI4paI4pWV4paI4paI4pWS4pWQ
4pWQ4paI4paI4pSC4paI4paI4pSCG1swbSAgXC8gNiA2IFwvICAgICAgICAgIBtbMW0bWzM4OzU7
OTZt4paI4paI4paI4paI4paI4paI4paI4pSC4paI4paI4pSCICDilojilojilILilojilojilIIg
4pWY4pWQ4pWbIOKWiOKWiOKUguKVmOKWiOKWiOKWiOKWiOKWiOKWiOKVkuKVm+KWiOKWiOKUgiAg
4paI4paI4pSC4paI4paI4pSCICDilojilojilILilojilojilIIbWzBtICAoIFxfX18vICkgICAg
ICAgICAgG1sxbRtbMzg7NTsyMDRt4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWb4pWY4pWQ4pWbICDi
lZjilZDilZvilZjilZDilZsgICAgIOKVmOKVkOKVmyDilZjilZDilZDilZDilZDilZDilZsg4pWY
4pWQ4pWbICDilZjilZDilZvilZjilZDilZsgIOKVmOKVkOKVm+KVmOKVkOKVmxtbMG0KICAgICAg
ICAgICAgICAgG1sybRtbMzg7NTsxNjht4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQICDil4YgIOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkBtbMG0KCiAgICAgICAgG1szODs1OzE2OG3ilZLilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZUbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09
LiBcICAgICAgICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAg
ICAgICAgICAgICAgICAbWzM4OzU7MTY4beKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKUghtb
Mzg7NTsyNTVtICBcLyA2IDYgXC8gICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIERpc2lw
bGluIGFkYWxhaCBTZW5qYXRhICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4
OzU7MTY4beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7
NTsyNTVtIFNhYmFyIGFkYWxhaCBLZWt1YXRhbiAgICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTY4beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4
beKUghtbMzg7NTsyNTVtX19fb29vX19fICAgICAgG1szODs1OzIxMG3imIYgU2FtdXJhaV9XYXkg
4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzE2OG0gICAgIOKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTY4beKVmOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVmxtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 12 # PIRATE
            set theme_name PIRATE
            set accent d7af5f
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjIwbcK3IMK3IMK3ICA6OiAgQkVSTEFZQVIgQkVC
QVMgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzIyMG3ilojilojiloji
lojilojilojilZcg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXICDilojilojilojiloji
lojilZcg4paI4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI4pWX
G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KW
iOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KV
muKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAg
ICAgICAgICAbWzFtG1szODs1OzE3OG3ilojilojilojilojilojilojilZTilZ3ilojilojilZHi
lojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilojilojilZEgICDilojiloji
lZEgICDilojilojilojilojilojilZcgIBtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzE3Mm3i
lojilojilZTilZDilZDilZDilZ0g4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI
4paI4pWU4pWQ4pWQ4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4pWU4pWQ4pWQ4pWdICAb
WzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsxMzZt4paI4paI4pWRICAgICDilojilojilZHiloji
lojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI
4paI4paI4paI4paI4paI4pWXG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKVmuKVkOKV
nSAgICAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnSAg
IOKVmuKVkOKVnSAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAg
G1sybRtbMzg7NTsxNzht4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQICDil4YgIOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkBtb
MG0KCiAgICAgICAgG1szODs1OzE3OG3ilZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZcbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAg
ICAgICAgICAgICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAg
ICAgICAgICAgICAgIBtbMzg7NTsxNzht4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWRG1sz
ODs1OzI1NW0gIC9vIG9cICAgICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFBldGEgZGkg
VGFuZ2FuLCBBbmdpbiBkaSBMYXlhchtbMzg7NTsxNzhtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7
MTc4beKVkRtbMzg7NTsyNTVtICBcX15fLyAgICAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1
bSBIYXJ0YSBLYXJ1biBCZXJuYW1hIElsbXUgICAgICAbWzM4OzU7MTc4bSDilZEbWzBtCiAgICAg
ICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bSAgIHwgfCAgICAgICAgIBtbMzg7NTsyMjZt4peG
G1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTsxNzhtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsyNTVt
X19fb29vX19fICAgICAgG1szODs1OzIyMG3imIYgUGlyYXRlX0xpZmUg4piGG1szODs1OzI1NW0g
ICAgICAgICAgICAgG1szODs1OzE3OG0gICAgIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKV
muKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 13 # ROBOT
            set theme_name ROBOT
            set accent 5fd7d7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Nm3CtyDCtyDCtyAgOjogIE1PREUgTUVTSU4g
IDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAbWzFtG1szODs1Ozg2beKWiOKWiOKWiOKWiOKW
iOKWiOKVlSAg4paI4paI4paI4paI4paI4paI4pWVIOKWiOKWiOKWiOKWiOKWiOKWiOKVlSAg4paI
4paI4paI4paI4paI4paI4pWVIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlRtbMG0KICAgICAg
ICAgICAbWzFtG1szODs1OzgwbeKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKVkuKVkOKV
kOKVkOKWiOKWiOKVleKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKVkuKVkOKVkOKVkOKW
iOKWiOKVleKVmOKVkOKVkOKWiOKWiOKVkuKVkOKVkOKVmxtbMG0KICAgICAgICAgICAbWzFtG1sz
ODs1OzQ0beKWiOKWiOKWiOKWiOKWiOKWiOKVkuKVm+KWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKW
iOKWiOKWiOKWiOKWiOKVkuKVm+KWiOKWiOKUgiAgIOKWiOKWiOKUgiAgIOKWiOKWiOKUgiAgIBtb
MG0KICAgICAgICAgICAbWzFtG1szODs1OzM4beKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKW
iOKUgiAgIOKWiOKWiOKUguKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKUgiAgIOKWiOKW
iOKUgiAgIOKWiOKWiOKUgiAgIBtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzMybeKWiOKWiOKU
giAg4paI4paI4pSC4pWY4paI4paI4paI4paI4paI4paI4pWS4pWb4paI4paI4paI4paI4paI4paI
4pWS4pWb4pWY4paI4paI4paI4paI4paI4paI4pWS4pWbICAg4paI4paI4pSCICAgG1swbQogICAg
ICAgICAgIBtbMW0bWzM4OzU7ODBt4pWY4pWQ4pWbICDilZjilZDilZsg4pWY4pWQ4pWQ4pWQ4pWQ
4pWQ4pWbIOKVmOKVkOKVkOKVkOKVkOKVkOKVmyAg4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWbICAgIOKV
mOKVkOKVmyAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs0NG3ilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAgIOKXhiAg4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQG1swbQoKICAgICAgICAbWzM4OzU7NDRt4pWS4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWVG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIb
WzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAgIBtbMzg7NTs4Nm3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzQ0beKUghtbMG0KICAgICAgICAbWzM4
OzU7NDRt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7
ODZt4p2vG1szODs1OzI1NW0gTG9naWthIGRpIEF0YXMgU2VnYWxhbnlhICAgICAgG1szODs1OzQ0
bSDilIIbWzBtCiAgICAgICAgG1szODs1OzQ0beKUghtbMzg7NTsyNTVtICB8IF8gfCAgICAgICAg
G1szODs1Ozg2beKdrxtbMzg7NTsyNTVtIFByZXNpc2kgVGFucGEgTGVsYWggICAgICAgICAgIBtb
Mzg7NTs0NG0g4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgfF9fX3wg
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQogICAgICAgIBtbMzg7
NTs0NG3ilIIbWzM4OzU7MjU1bV9fX3xffF9fXyAgICAgIBtbMzg7NTs4Nm3imIYgUm9ib3RfTW9k
ZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzQ0bSAgICAg4pSCG1swbQogICAg
ICAgIBtbMzg7NTs0NG3ilZjilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 14 # DRAGON
            set theme_name DRAGON
            set accent ff8700
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3CtyDCtyDCtyAgOjogIE5BR0EgQkFOR0tJ
VCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgG1sxbRtbMzg7NTsyMTRt4paI4paI4paI4paI4paI
4paI4pSSIOKWiOKWiOKWiOKWiOKWiOKWiOKUkiAg4paI4paI4paI4paI4paI4pSSICDilojiloji
lojilojilojilojilJIgIOKWiOKWiOKWiOKWiOKWiOKWiOKUkiDilojilojilojilJIgICDiloji
lojilJIbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilojilojilI7ilIHilIHilojilojilJLi
lojilojilI7ilIHilIHilojilojilJLilojilojilI7ilIHilIHilojilojilJLilojilojilI7i
lIHilIHilIHilIHilJog4paI4paI4pSO4pSB4pSB4pSB4paI4paI4pSS4paI4paI4paI4paI4pSS
ICDilojilojilIIbWzBtICAgLi0iIiItLiAgICAgICAgICAgIBtbMW0bWzM4OzU7MjAybeKWiOKW
iOKUgiAg4paI4paI4pSC4paI4paI4paI4paI4paI4paI4pSO4pSa4paI4paI4paI4paI4paI4paI
4paI4pSC4paI4paI4pSCICDilojilojilojilJLilojilojilIIgICDilojilojilILilojiloji
lI7ilojilojilJIg4paI4paI4pSCG1swbSAgLyAuPT09LiBcICAgICAgICAgICAgG1sxbRtbMzg7
NTsxOTZt4paI4paI4pSCICDilojilojilILilojilojilI7ilIHilIHilojilojilJLilojiloji
lI7ilIHilIHilojilojilILilojilojilIIgICDilojilojilILilojilojilIIgICDilojiloji
lILilojilojilILilJbilojilojilJLilojilojilIIbWzBtICBcLyA2IDYgXC8gICAgICAgICAg
ICAbWzFtG1szODs1OzE2MG3ilojilojilojilojilojilojilI7ilJrilojilojilIIgIOKWiOKW
iOKUguKWiOKWiOKUgiAg4paI4paI4pSC4pSW4paI4paI4paI4paI4paI4paI4pSO4pSa4pSW4paI
4paI4paI4paI4paI4paI4pSO4pSa4paI4paI4pSCIOKUluKWiOKWiOKWiOKWiOKUghtbMG0gICgg
XF9fXy8gKSAgICAgICAgICAgIBtbMW0bWzM4OzU7MjA4beKUluKUgeKUgeKUgeKUgeKUgeKUmiDi
lJbilIHilJogIOKUluKUgeKUmuKUluKUgeKUmiAg4pSW4pSB4pSaIOKUluKUgeKUgeKUgeKUgeKU
geKUmiAg4pSW4pSB4pSB4pSB4pSB4pSB4pSaIOKUluKUgeKUmiAg4pSW4pSB4pSB4pSB4pSaG1sw
bQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIwMm3ilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIEgIOKXhiAg4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSBG1swbQoKICAgICAgICAbWzM4OzU7MjAybeKUjuKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUkhtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7NTsyNTVt
ICAvIC49PT0uIFwgICAgICAgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENy
YWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDJt4pSCG1swbQogICAgICAgIBtbMzg7NTsy
MDJt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1
NW0gS2VrdWF0YW4gZGVuZ2FuIEtlbmRhbGkgICAgICAgG1szODs1OzIwMm0g4pSCG1swbQogICAg
ICAgIBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgIBtbMzg7NTsyMTRt
4p2vG1szODs1OzI1NW0gVGVyYmFuZyBMZWJpaCBUaW5nZ2kgICAgICAgICAgG1szODs1OzIwMm0g
4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18g
ICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1
OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIwMm0g4pSCG1swbQogICAgICAgIBtb
Mzg7NTsyMDJt4pSCG1szODs1OzI1NW1fX19vb29fX18gICAgICAbWzM4OzU7MjE0beKYhiBEcmFn
b25fSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjAybSAgICAg4pSCG1sw
bQogICAgICAgIBtbMzg7NTsyMDJt4pSW4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSa
G1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 15 # VOID
            set theme_name VOID
            set accent 8700ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIFJVQU5HIEhBTVBB
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbeKWiOKW
iOKVriAgIOKWiOKWiOKVriDilojilojilojilojilojilojila4g4paI4paI4pWu4paI4paI4paI
4paI4paI4paI4pWuIBtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMDVt4paI4paI
4pSCICAg4paI4paI4pSC4paI4paI4pWt4pSA4pSA4pSA4paI4paI4pWu4paI4paI4pSC4paI4paI
4pWt4pSA4pSA4paI4paI4pWuG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzY5beKW
iOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUguKWiOKWiOKU
giAg4paI4paI4pSCG1swbSAgLyAuPT09LiBcICAgICAgICAgICAgICAgICAgICAgICAgIBtbMW0b
WzM4OzU7MzNt4pWw4paI4paI4pWuIOKWiOKWiOKVreKVr+KWiOKWiOKUgiAgIOKWiOKWiOKUguKW
iOKWiOKUguKWiOKWiOKUgiAg4paI4paI4pSCG1swbSAgXC8gNiA2IFwvICAgICAgICAgICAgICAg
ICAgICAgICAbWzFtG1szODs1OzU3bSDilbDilojilojilojilojila3ila8g4pWw4paI4paI4paI
4paI4paI4paI4pWt4pWv4paI4paI4pSC4paI4paI4paI4paI4paI4paI4pWt4pWvG1swbQogICAg
ICAgICAgICAgICAgICAbWzFtG1szODs1OzE0MW0gIOKVsOKUgOKUgOKUgOKVryAgIOKVsOKUgOKU
gOKUgOKUgOKUgOKVryDilbDilIDila/ilbDilIDilIDilIDilIDilIDila8gG1swbQogICAgICAg
ICAgICAgICAbWzJtG1szODs1OzY5beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxMDVt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBc
LyAgICAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAg
ICAgICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4
OzU7MjU1bSAgKCBcX19fLyApICAgICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gU3VueWkg
dGFwaSBQZW51aCBBcnRpICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1
OzEwNW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgG1szODs1OzE0MW3i
na8bWzM4OzU7MjU1bSBLb3NvbmcgQnVrYW4gQmVyYXJ0aSBIaWxhbmcgICAbWzM4OzU7MTA1beKU
ghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcXCAgIC8gICAgICAgIBtb
Mzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSC
G1szODs1OzI1NW0gICAnLScgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4piGIFZvaWRfU3BhY2Ug
4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxMDVt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 16 # NEON
            set theme_name NEON
            set accent ff5fff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIwMW3CtyDCtyDCtyAgOjogIENBSEFZQSBORU9O
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4paI
4pSTICAg4paI4paI4pST4paI4paI4paI4paI4paI4paI4paI4pSTIOKWiOKWiOKWiOKWiOKWiOKW
iOKUkyDilojilojilojilJMgICDilojilojilJMbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxNjVt4paI4paI4paI4paI4pSTICDilojilojilIPilojilojilI/ilIHilIHilIHilIHilJvi
lojilojilI/ilIHilIHilIHilojilojilJPilojilojilojilojilJMgIOKWiOKWiOKUgxtbMG0g
ICAuLSIiIi0uICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTI5beKWiOKWiOKUj+KWiOKW
iOKUkyDilojilojilIPilojilojilojilojilojilJMgIOKWiOKWiOKUgyAgIOKWiOKWiOKUg+KW
iOKWiOKUj+KWiOKWiOKUkyDilojilojilIMbWzBtICAvIC49PT0uIFwgICAgICAgICAgICAgICAg
ICAgG1sxbRtbMzg7NTs5M23ilojilojilIPilJfilojilojilJPilojilojilIPilojilojilI/i
lIHilIHilJsgIOKWiOKWiOKUgyAgIOKWiOKWiOKUg+KWiOKWiOKUg+KUl+KWiOKWiOKUk+KWiOKW
iOKUgxtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzUxbeKWiOKW
iOKUgyDilJfilojilojilojilojilIPilojilojilojilojilojilojilojilJPilJfilojiloji
lojilojilojilojilI/ilJvilojilojilIMg4pSX4paI4paI4paI4paI4pSDG1swbSAgKCBcX19f
LyApICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjAxbeKUl+KUgeKUmyAg4pSX4pSB4pSB
4pSB4pSb4pSX4pSB4pSB4pSB4pSB4pSB4pSB4pSbIOKUl+KUgeKUgeKUgeKUgeKUgeKUmyDilJfi
lIHilJsgIOKUl+KUgeKUgeKUgeKUmxtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMjlt
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSBICDil4YgIOKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgRtbMG0KCiAgICAgICAgG1sz
ODs1OzE2NW3ilI/ilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJMbWzBtCiAgICAgICAg
G1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAgICAgICAbWzM4OzU7MjAx
beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTY1
beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAg
ICAgG1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBUZXJhbmcgZGkgVGVuZ2FoIE1hbGFtICAgICAg
ICAbWzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtICAo
IFxfX18vICkgICAgICAgG1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBXYXJuYSB5YW5nIEJlcmFu
aSBIaWR1cCAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsy
NTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4
OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtICAtLS0tLS0g
ICAgICAgICAgICAbWzM4OzU7MjAxbeKYhiBOZW9uX0xpZ2h0cyDimIYbWzM4OzU7MjU1bSAgICAg
ICAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUl+KUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmxtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 17 # STORM
            set theme_name STORM
            set accent 5f87ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1Ozc1bcK3IMK3IMK3ICA6OiAgQkFEQUkgREFUQU5H
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAbWzFtG1szODs1Ozc1beKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVleKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlSDilojilojilojilojilojiloji
lZUg4paI4paI4paI4paI4paI4paI4pWVIOKWiOKWiOKWiOKVlSAgIOKWiOKWiOKWiOKVlRtbMG0K
ICAgICAgICAgIBtbMW0bWzM4OzU7Njlt4paI4paI4pWS4pWQ4pWQ4pWQ4pWQ4pWb4pWY4pWQ4pWQ
4paI4paI4pWS4pWQ4pWQ4pWb4paI4paI4pWS4pWQ4pWQ4pWQ4paI4paI4pWV4paI4paI4pWS4pWQ
4pWQ4paI4paI4pWV4paI4paI4paI4paI4pWVIOKWiOKWiOKWiOKWiOKUghtbMG0gICAuLSIiIi0u
ICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs2M23ilojilojilojilojilojilojilojilZUgICDi
lojilojilIIgICDilojilojilIIgICDilojilojilILilojilojilojilojilojilojilZLilZvi
lojilojilZLilojilojilojilojilZLilojilojilIIbWzBtICAvIC49PT0uIFwgICAgICAgICAg
ICAgICAbWzFtG1szODs1OzU3beKVmOKVkOKVkOKVkOKVkOKWiOKWiOKUgiAgIOKWiOKWiOKUgiAg
IOKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKUguKV
mOKWiOKWiOKVkuKVm+KWiOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgICAgIBtbMW0b
WzM4OzU7NTFt4paI4paI4paI4paI4paI4paI4paI4pSCICAg4paI4paI4pSCICAg4pWY4paI4paI
4paI4paI4paI4paI4pWS4pWb4paI4paI4pSCICDilojilojilILilojilojilIIg4pWY4pWQ4pWb
IOKWiOKWiOKUghtbMG0gICggXF9fXy8gKSAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7NzVt4pWY
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWbICAg4pWY4pWQ4pWbICAgIOKVmOKVkOKVkOKVkOKVkOKVkOKV
myDilZjilZDilZsgIOKVmOKVkOKVm+KVmOKVkOKVmyAgICAg4pWY4pWQ4pWbG1swbQogICAgICAg
ICAgICAgICAbWzJtG1szODs1OzYzbeKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkCAg4peGICDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZAbWzBtCgogICAgICAgIBtbMzg7NTs2OW3ilZLilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZUbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwg
ICAgICAgICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAg
ICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1
NW0gIFwvIDYgNiBcLyAgICAgICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gVGVuYW5nIFNlYmVs
dW0gUGV0aXIgICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSC
G1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gS3Vh
dCBNZW5naGFkYXBpIEFuZ2luICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4
OzU7Njlt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgIBtbMzg7NTsyMjZt
4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAg
ICAgICAgIBtbMzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVt
IC8gLyAvICAgICAgICAgICAgICAbWzM4OzU7NzVt4piGIFN0b3JtX1JpZGVyIOKYhhtbMzg7NTsy
NTVtICAgICAgICAgICAgIBtbMzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKVmOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVmxtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 18 # LUNAR
            set theme_name LUNAR
            set accent afd7ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE4OW3CtyDCtyDCtyAgOjogIENBSEFZQSBCVUxB
TiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MTg5beKWiOKWiOKVriAg
ICAg4paI4paI4pWuICAg4paI4paI4pWu4paI4paI4paI4pWuICAg4paI4paI4pWuIOKWiOKWiOKW
iOKWiOKWiOKVriDilojilojilojilojilojilojila4gG1swbQogICAgICAgICAgIBtbMW0bWzM4
OzU7MTUzbeKWiOKWiOKUgiAgICAg4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4paI4paI4pWu
ICDilojilojilILilojilojila3ilIDilIDilojilojila7ilojilojila3ilIDilIDilojiloji
la4bWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt4paI4paI4pSCICAgICDilojilojilIIg
ICDilojilojilILilojilojila3ilojilojila4g4paI4paI4pSC4paI4paI4paI4paI4paI4paI
4paI4pSC4paI4paI4paI4paI4paI4paI4pWt4pWvG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7
ODFt4paI4paI4pSCICAgICDilojilojilIIgICDilojilojilILilojilojilILilbDilojiloji
la7ilojilojilILilojilojila3ilIDilIDilojilojilILilojilojila3ilIDilIDilojiloji
la4bWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilojilojilojilojilojila7i
lbDilojilojilojilojilojilojila3ila/ilojilojilIIg4pWw4paI4paI4paI4paI4pSC4paI
4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUghtbMG0gICggXF9fXy8gKSAgICAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTg5beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKVryDilbDi
lIDilIDilIDilIDilIDila8g4pWw4pSA4pWvICDilbDilIDilIDilIDila/ilbDilIDila8gIOKV
sOKUgOKVr+KVsOKUgOKVryAg4pWw4pSA4pWvG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1
OzExN23ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAg
ICAbWzM4OzU7MTUzbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAg
ICAgICAbWzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAg
ICAgG1szODs1OzE4OW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAg
ICAgG1szODs1OzE1M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAg
LicgIFxcICAgICAgICAbWzM4OzU7MTg5beKdrxtbMzg7NTsyNTVtIExlbWJ1dCB0YXBpIFBhc3Rp
ICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1sz
ODs1OzI1NW0gIHwgICAgKSAgICAgICAgG1szODs1OzE4OW3ina8bWzM4OzU7MjU1bSBCZXJzaW5h
ciBUYW5wYSBCZXJpc2lrICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7
MTUzbeKUghtbMzg7NTsyNTVtICAnLiAgLyAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1
NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7
NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gICAgJy0nICAg
ICAgICAgICAgIBtbMzg7NTsxODlt4piGIEx1bmFyX0dsb3cg4piGG1szODs1OzI1NW0gICAgICAg
ICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pWw4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 19 # SOLAR
            set theme_name SOLAR
            set accent ffd75f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBFTkVSR0kgTUFUQUhB
UkkgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI4paI
4paI4paI4paI4paI4pSQIOKWiOKWiOKWiOKWiOKWiOKWiOKUkCDilojilojilJAgICAgICDiloji
lojilojilojilojilJAg4paI4paI4paI4paI4paI4paI4pSQIBtbMG0KICAgICAgICAgICAgG1sx
bRtbMzg7NTsyMjBt4paI4paI4pSM4pSA4pSA4pSA4pSA4pSY4paI4paI4pSM4pSA4pSA4pSA4paI
4paI4pSQ4paI4paI4pSCICAgICDilojilojilIzilIDilIDilojilojilJDilojilojilIzilIDi
lIDilojilojilJAbWzBtCiAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKUkOKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUgiAgICAg4paI4paI4paI4paI
4paI4paI4paI4pSC4paI4paI4paI4paI4paI4paI4pSM4pSYG1swbQogICAgICAgICAgICAbWzFt
G1szODs1OzIwOG3ilJTilIDilIDilIDilIDilojilojilILilojilojilIIgICDilojilojilILi
lojilojilIIgICAgIOKWiOKWiOKUjOKUgOKUgOKWiOKWiOKUguKWiOKWiOKUjOKUgOKUgOKWiOKW
iOKUkBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDJt4paI4paI4paI4paI4paI4paI4paI
4pSC4pSU4paI4paI4paI4paI4paI4paI4pSM4pSY4paI4paI4paI4paI4paI4paI4paI4pSQ4paI
4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUghtbMG0gICggXF9fXy8gKSAgICAg
ICAgICAgICAgICAgICAbWzFtG1szODs1OzIyNm3ilJTilIDilIDilIDilIDilIDilIDilJgg4pSU
4pSA4pSA4pSA4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUmOKUlOKUgOKUmCAg4pSU
4pSA4pSY4pSU4pSA4pSYICDilJTilIDilJgbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7
MjE0beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAg
IBtbMzg7NTsyMjBt4pSM4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSQG1swbQogICAg
ICAgIBtbMzg7NTsyMjBt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAg
ICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAg
ICAbWzM4OzU7MjIwbeKUghtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtIC0t
IE8gLS0gICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gVGVyYml0IGRhbiBCZXJzaW5h
ciAgICAgICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4
OzU7MjU1bSAgLyB8IFxcICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbmdhdCB1
bnR1ayBTZW11YSAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsy
MjBt4pSCG1szODs1OzI1NW0gICAuLi4gICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1
bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1
OzIyMG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAg
ICAgICAgICAgG1szODs1OzIyNm3imIYgU29sYXJfUG93ZXIg4piGG1szODs1OzI1NW0gICAgICAg
ICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilJTilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilJgbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 20 # VIPER
            set theme_name VIPER
            set accent 87ff00
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE1NG3CtyDCtyDCtyAgOjogIFVMQVIgQkVSQklT
QSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzE1NG3ilojiloji
lZcgICDilojilojilZfilojilojilZfilojilojilojilojilojilojilZcg4paI4paI4paI4paI
4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAgICAgG1sx
bRtbMzg7NTsxMTht4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ
4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX
G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzgybeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKW
iOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI
4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzQ2beKVmuKW
iOKWiOKVlyDilojilojilZTilZ3ilojilojilZHilojilojilZTilZDilZDilZDilZ0g4paI4paI
4pWU4pWQ4pWQ4pWdICDilojilojilZTilZDilZDilojilojilZcbWzBtCiAgICAgICAgICAgICAg
IBtbMW0bWzM4OzU7NDBtIOKVmuKWiOKWiOKWiOKWiOKVlOKVnSDilojilojilZHilojilojilZEg
ICAgIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRG1swbSAgKCBc
X19fLyApICAgICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTU0bSAg4pWa4pWQ4pWQ4pWQ
4pWdICDilZrilZDilZ3ilZrilZDilZ0gICAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKV
kOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzgybeKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCAg4peGICDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAbWzBtCgogICAgICAgIBtbMzg7NTsxMTht
4pWU4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWXG1swbQogICAgICAgIBtbMzg7NTsx
MTht4pWRG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7MTU0
beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTE4
beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVtICAvIG8gXCAgICAgICAg
G1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBEaWFtLCBDZXBhdCwgVGVwYXQgICAgICAgICAgICAb
WzM4OzU7MTE4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZEbWzM4OzU7MjU1bSAgXF9f
Xy8gICAgICAgIBtbMzg7NTsxNTRt4p2vG1szODs1OzI1NW0gSmFuZ2FuIEdhbmdndSB5YW5nIFRl
bmFuZyAgICAgG1szODs1OzExOG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxMTht4pWRG1szODs1
OzI1NW0gICB+fn4gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTE4bSDilZEbWzBt
CiAgICAgICAgG1szODs1OzExOG3ilZEbWzM4OzU7MjU1bX5+Xn5+fl5+fiAgICAgIBtbMzg7NTsx
NTRt4piGIFZpcGVyX1N0cmlrZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxMTht
ICAgICDilZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZrilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZ0bWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 21 # WOLF
            set theme_name WOLF
            set accent 87afd7
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTUybcK3IMK3IMK3ICA6OiAgU0VSSUdBTEEgTUFM
QU0gIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTJt4paI4paI
4pSTICAgIOKWiOKWiOKUkyDilojilojilojilojilojilojilJMg4paI4paI4pSTICAgICDiloji
lojilojilojilojilojilojilJMbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQ2beKW
iOKWiOKUgyAgICDilojilojilIPilojilojilI/ilIHilIHilIHilojilojilJPilojilojilIMg
ICAgIOKWiOKWiOKUj+KUgeKUgeKUgeKUgeKUmxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxMTBt4paI4paI4pSDIOKWiOKUkyDilojilojilIPilojilojilIMgICDilojilojilIPiloji
lojilIMgICAgIOKWiOKWiOKWiOKWiOKWiOKUkyAgG1swbQogICAgICAgICAgICAgICAbWzFtG1sz
ODs1Ozc0beKWiOKWiOKUg+KWiOKWiOKWiOKUk+KWiOKWiOKUg+KWiOKWiOKUgyAgIOKWiOKWiOKU
g+KWiOKWiOKUgyAgICAg4paI4paI4pSP4pSB4pSB4pSbICAbWzBtCiAgICAgICAgICAgICAgIBtb
MW0bWzM4OzU7Mzht4pSX4paI4paI4paI4pSP4paI4paI4paI4pSP4pSb4pSX4paI4paI4paI4paI
4paI4paI4pSP4pSb4paI4paI4paI4paI4paI4paI4paI4pST4paI4paI4pSDICAgICAbWzBtCiAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTUybSDilJfilIHilIHilJvilJfilIHilIHilJsgIOKU
l+KUgeKUgeKUgeKUgeKUgeKUmyDilJfilIHilIHilIHilIHilIHilIHilJvilJfilIHilJsgICAg
IBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTBt4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSBICDil4YgIOKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgRtbMG0KCiAgICAgICAgG1szODs1OzE0Nm3ilI/ilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilJMbWzBtCiAgICAgICAgG1szODs1OzE0Nm3ilIMbWzM4OzU7
MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgICAgIBtbMzg7NTsxNTJt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQogICAg
ICAgIBtbMzg7NTsxNDZt4pSDG1szODs1OzI1NW0gIChvIG8pICAgICAgICAgG1szODs1OzE1Mm3i
na8bWzM4OzU7MjU1bSBTZXRpYSBwYWRhIEthd2FuYW4gICAgICAgICAgICAbWzM4OzU7MTQ2beKU
gxtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMzg7NTsyNTVtICAgXFxfLyAgICAgICAgIBtb
Mzg7NTsxNTJt4p2vG1szODs1OzI1NW0gQmVyYW5pIEJlcmphbGFuIFNlbmRpcmkgICAgICAgG1sz
ODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1szODs1OzE0Nm3ilIMbWzM4OzU7MjU1bSAgLyAgIFxc
ICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7
MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAbWzM4
OzU7MTQ2beKUgxtbMzg7NTsyNTVtICB+fn5+fiAgICAgICAgICAgICAbWzM4OzU7MTUybeKYhiBX
b2xmX1BhY2sg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0K
ICAgICAgICAbWzM4OzU7MTQ2beKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmxtb
MG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 22 # TIGER
            set theme_name TIGER
            set accent ffaf5f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMTRtwrcgwrcgwrcgIDo6ICBIQVJJTUFVIEJBTkdL
SVQgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG3ilojiloji
lojilojilojilojilojilojilJPilojilojilJMg4paI4paI4paI4paI4paI4paI4pSTIOKWiOKW
iOKWiOKWiOKWiOKWiOKWiOKUk+KWiOKWiOKWiOKWiOKWiOKWiOKUkyAbWzBtCiAgICAgICAgICAg
ICAgG1sxbRtbMzg7NTsyMDht4pSX4pSB4pSB4paI4paI4pSP4pSB4pSB4pSb4paI4paI4pSD4paI
4paI4pSP4pSB4pSB4pSB4pSB4pSbIOKWiOKWiOKUj+KUgeKUgeKUgeKUgeKUm+KWiOKWiOKUj+KU
geKUgeKWiOKWiOKUkxtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzE3Mm0gICDilojiloji
lIMgICDilojilojilIPilojilojilIMgIOKWiOKWiOKWiOKUk+KWiOKWiOKWiOKWiOKWiOKUkyAg
4paI4paI4paI4paI4paI4paI4pSP4pSbG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTM2
bSAgIOKWiOKWiOKUgyAgIOKWiOKWiOKUg+KWiOKWiOKUgyAgIOKWiOKWiOKUg+KWiOKWiOKUj+KU
geKUgeKUmyAg4paI4paI4pSP4pSB4pSB4paI4paI4pSTG1swbQogICAgICAgICAgICAgIBtbMW0b
WzM4OzU7MTAwbSAgIOKWiOKWiOKUgyAgIOKWiOKWiOKUg+KUl+KWiOKWiOKWiOKWiOKWiOKWiOKU
j+KUm+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKUk+KWiOKWiOKUgyAg4paI4paI4pSDG1swbSAgKCBc
X19fLyApICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMTRtICAg4pSX4pSB4pSbICAg
4pSX4pSB4pSbIOKUl+KUgeKUgeKUgeKUgeKUgeKUmyDilJfilIHilIHilIHilIHilIHilIHilJvi
lJfilIHilJsgIOKUl+KUgeKUmxtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxNzJt4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSBICDil4YgIOKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgRtbMG0KCiAgICAgICAgG1szODs1
OzIwOG3ilI/ilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJMbWzBtCiAgICAgICAgG1sz
ODs1OzIwOG3ilIMbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgICAgIBtbMzg7
NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7
NTsyMDht4pSDG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1OzI1NW0gKCBvLm8gKSAg
ICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEJlbGFuZyBCdWthbiBTZWthZGFyIENvcmFr
ICAgIBtbMzg7NTsyMDhtIOKUgxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUgxtbMzg7NTsyNTVt
ICA9IF4gPSAgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBHYWdhaCBUYW5wYSBQYW1l
ciAgICAgICAgICAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIMb
WzM4OzU7MjU1bSAvfCAgIHxcICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdz
bVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDhtIOKU
gxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUgxtbMzg7NTsyNTVtX19fb29vX19fICAgICAgG1sz
ODs1OzIxNG3imIYgVGlnZXJfSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1
OzIwOG0gICAgIOKUgxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUl+KUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUmxtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 23 # SHARK
            set theme_name SHARK
            set accent 5f87d7
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzgxbcK3IMK3IMK3ICA6OiAgSElVIFBFTUJVUlUg
IDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4paI4paI4paI4paI
4paI4paI4paI4pSQ4paI4paI4pSQICDilojilojilJAg4paI4paI4paI4paI4paI4pSQIOKWiOKW
iOKWiOKWiOKWiOKWiOKUkCDilojilojilJAgIOKWiOKWiOKUkBtbMG0KICAgICAgICAgICAgIBtb
MW0bWzM4OzU7NzVt4paI4paI4pSM4pSA4pSA4pSA4pSA4pSY4paI4paI4pSCICDilojilojilILi
lojilojilIzilIDilIDilojilojilJDilojilojilIzilIDilIDilojilojilJDilojilojilIIg
4paI4paI4pSM4pSYG1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs2OW3ilojilojilojiloji
lojilojilojilJDilojilojilojilojilojilojilojilILilojilojilojilojilojilojiloji
lILilojilojilojilojilojilojilIzilJjilojilojilojilojilojilIzilJggG1swbQogICAg
ICAgICAgICAgG1sxbRtbMzg7NTs2M23ilJTilIDilIDilIDilIDilojilojilILilojilojilIzi
lIDilIDilojilojilILilojilojilIzilIDilIDilojilojilILilojilojilIzilIDilIDiloji
lojilJDilojilojilIzilIDilojilojilJAgG1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs1
N23ilojilojilojilojilojilojilojilILilojilojilIIgIOKWiOKWiOKUguKWiOKWiOKUgiAg
4paI4paI4pSC4paI4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUkBtbMG0KICAg
ICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSY4pSU4pSA4pSY
ICDilJTilIDilJjilJTilIDilJggIOKUlOKUgOKUmOKUlOKUgOKUmCAg4pSU4pSA4pSY4pSU4pSA
4pSYICDilJTilIDilJgbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7Njlt4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1Ozc1beKU
jOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgICAbWzM4OzU7NzVt
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAbWzM4OzU7ODFt4p2v
G1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs3NW3ilIIb
WzBtCiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtICAvICBcICAgICAgICAgG1szODs1
OzgxbeKdrxtbMzg7NTsyNTVtIFRlcnVzIEJlcmdlcmFrIE1hanUgICAgICAgICAgIBtbMzg7NTs3
NW0g4pSCG1swbQogICAgICAgIBtbMzg7NTs3NW3ilIIbWzM4OzU7MjU1bSA8IG8gICkgICAgICAg
IBtbMzg7NTs4MW3ina8bWzM4OzU7MjU1bSBGb2t1cyBwYWRhIFR1anVhbiAgICAgICAgICAgICAb
WzM4OzU7NzVtIOKUghtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gIFxfXy8g
ICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7
MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NzVtIOKUghtbMG0KICAgICAgICAbWzM4
OzU7NzVt4pSCG1szODs1OzI1NW1+fn5efn5+Xn4gICAgICAbWzM4OzU7ODFt4piGIFNoYXJrX01v
ZGUg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTs3NW0gICAgIOKUghtbMG0KICAg
ICAgICAbWzM4OzU7NzVt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoK
Cg==
' | base64 -d > ~/.config/morphshell
        case 24 # PHOENIX
            set theme_name PHOENIX
            set accent ff5f5f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjBtwrcgwrcgwrcgIDo6ICBCQU5HS0lUIERBUkkg
QUJVICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgIBtbMW0bWzM4OzU7MjIwbeKWiOKWiOKWiOKWiOKW
iOKWiOKVlyDilojilojilZcgIOKWiOKWiOKVlyDilojilojilojilojilojilojilZcg4paI4paI
4paI4paI4paI4paI4paI4pWX4paI4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4pWX4paI4paI
4pWXICDilojilojilZcbWzBtCiAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKVlOKVkOKVkOKW
iOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI
4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4paI4paI4pWXICDilojilojilZHilojilojilZHi
lZrilojilojilZfilojilojilZTilZ0bWzBtCiAgICAgIBtbMW0bWzM4OzU7MjA4beKWiOKWiOKW
iOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKW
iOKVkeKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWU4paI4paI4pWXIOKWiOKWiOKVkeKWiOKW
iOKVkSDilZrilojilojilojilZTilZ0gG1swbQogICAgICAbWzFtG1szODs1OzIwMm3ilojiloji
lZTilZDilZDilZDilZ0g4paI4paI4pWU4pWQ4pWQ4paI4paI4pWR4paI4paI4pWRICAg4paI4paI
4pWR4paI4paI4pWU4pWQ4pWQ4pWdICDilojilojilZHilZrilojilojilZfilojilojilZHiloji
lojilZEg4paI4paI4pWU4paI4paI4pWXIBtbMG0KICAgICAgG1sxbRtbMzg7NTsxOTZt4paI4paI
4pWRICAgICDilojilojilZEgIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSDilZrilojilojilojilojilZHilojiloji
lZHilojilojilZTilZ0g4paI4paI4pWXG1swbQogICAgICAbWzFtG1szODs1OzIyMG3ilZrilZDi
lZ0gICAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDi
lZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVneKVmuKVkOKVneKVmuKV
kOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIwOG3ilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAgIOKXhiAg4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQG1swbQoKICAgICAgICAbWzM4OzU7MjE0
beKVlOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAgICAgICAbWzM4OzU7
MjE0beKVkRtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAgICAgG1szODs1OzIy
MG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIx
NG3ilZEbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilZEbWzM4OzU7MjU1bSAgLyAgXCAgICAgICAg
IBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSmF0dWggQnVrYW4gQWtoaXIgICAgICAgICAgICAg
G1szODs1OzIxNG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW0gPCBv
IG8+ICAgICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFRlcmJha2FyIGxhbHUgVGVyYmFu
ZyBMYWdpICAgIBtbMzg7NTsyMTRtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVkRtbMzg7
NTsyNTVtICBcL1wvICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRl
YU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIxNG0g4pWRG1sw
bQogICAgICAgIBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW1+fn5efn5+Xn4gICAgICAbWzM4OzU7
MjIwbeKYhiBQaG9lbml4X1Jpc2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjE0
bSAgICAg4pWRG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWdG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 25 # COSMOS
            set theme_name COSMOS
            set accent 875fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIEFMQU0gU0VNRVNU
QSAgOjogIMK3IMK3IMK3G1swbQogICAgICAbWzFtG1szODs1OzE0MW0g4paI4paI4paI4paI4paI
4paI4pSQIOKWiOKWiOKWiOKWiOKWiOKWiOKUkCDilojilojilojilojilojilojilojilJDiloji
lojilojilJAgICDilojilojilojilJAg4paI4paI4paI4paI4paI4paI4pSQIOKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKUkBtbMG0KICAgICAgG1sxbRtbMzg7NTsxMDVt4paI4paI4pSM4pSA4pSA4pSA
4pSA4pSY4paI4paI4pSM4pSA4pSA4pSA4paI4paI4pSQ4paI4paI4pSM4pSA4pSA4pSA4pSA4pSY
4paI4paI4paI4paI4pSQIOKWiOKWiOKWiOKWiOKUguKWiOKWiOKUjOKUgOKUgOKUgOKWiOKWiOKU
kOKWiOKWiOKUjOKUgOKUgOKUgOKUgOKUmBtbMG0KICAgICAgG1sxbRtbMzg7NTs2OW3ilojiloji
lIIgICAgIOKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKW
iOKUjOKWiOKWiOKWiOKWiOKUjOKWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKW
iOKWiOKWiOKWiOKWiOKUkBtbMG0KICAgICAgG1sxbRtbMzg7NTszM23ilojilojilIIgICAgIOKW
iOKWiOKUgiAgIOKWiOKWiOKUguKUlOKUgOKUgOKUgOKUgOKWiOKWiOKUguKWiOKWiOKUguKUlOKW
iOKWiOKUjOKUmOKWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKUlOKUgOKUgOKUgOKUgOKW
iOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgICAbWzFtG1szODs1OzI3beKUlOKWiOKW
iOKWiOKWiOKWiOKWiOKUkOKUlOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKUguKWiOKWiOKUgiDilJTilIDilJgg4paI4paI4pSC4pSU4paI4paI4paI4paI4paI
4paI4pSM4pSY4paI4paI4paI4paI4paI4paI4paI4pSCG1swbSAgKCBcX19fLyApICAgICAgICAg
ICAbWzFtG1szODs1OzE0MW0g4pSU4pSA4pSA4pSA4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKUgOKU
gOKUmCDilJTilIDilIDilIDilIDilIDilIDilJjilJTilIDilJggICAgIOKUlOKUgOKUmCDilJTi
lIDilIDilIDilIDilIDilJgg4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQogICAgICAgICAg
ICAgICAbWzJtG1szODs1OzY5beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIAbWzBtCgogICAgICAgIBtbMzg7NTsxMDVt4pSM4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSQG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAg
ICAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAg
ICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7
MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBL
ZWNpbCBkaSBIYWRhcGFuIExhbmdpdCAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAb
WzM4OzU7MTA1beKUghtbMzg7NTsyNTVtIC4gIEAgIC4gICAgICAgIBtbMzg7NTsxNDFt4p2vG1sz
ODs1OzI1NW0gQmVzYXIgZGFsYW0gUmFzYSBJbmdpbiBUYWh1ICAgG1szODs1OzEwNW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgLiAgIC4gICAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7
NTsyNTVtICAgICogICAgICAgICAgICAgICAbWzM4OzU7MTQxbeKYhiBDb3Ntb3NfUnVuIOKYhhtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7
MTA1beKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 26 # JUNGLE
            set theme_name JUNGLE
            set accent 00d75f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzgybcK3IMK3IMK3ICA6OiAgSFVUQU4gUklNQkEg
IDo6ICDCtyDCtyDCtxtbMG0KICAgICAgIBtbMW0bWzM4OzU7ODJtICAgICDilojilojilJDiloji
lojilJAgICDilojilojilJDilojilojilojilJAgICDilojilojilJAg4paI4paI4paI4paI4paI
4paI4pSQIOKWiOKWiOKUkCAgICAg4paI4paI4paI4paI4paI4paI4paI4pSQG1swbQogICAgICAg
G1sxbRtbMzg7NTs0Nm0gICAgIOKWiOKWiOKVjuKWiOKWiOKVjiAgIOKWiOKWiOKVjuKWiOKWiOKW
iOKWiOKUkCAg4paI4paI4pWO4paI4paI4pSM4pWM4pWM4pWM4pWM4pSYIOKWiOKWiOKVjiAgICAg
4paI4paI4pSM4pWM4pWM4pWM4pWM4pSYG1swbQogICAgICAgG1sxbRtbMzg7NTs0MG0gICAgIOKW
iOKWiOKVjuKWiOKWiOKVjiAgIOKWiOKWiOKVjuKWiOKWiOKUjOKWiOKWiOKUkCDilojilojilY7i
lojilojilY4gIOKWiOKWiOKWiOKUkOKWiOKWiOKVjiAgICAg4paI4paI4paI4paI4paI4pSQICAb
WzBtCiAgICAgICAbWzFtG1szODs1OzM0beKWiOKWiCAgIOKWiOKWiOKVjuKWiOKWiOKVjiAgIOKW
iOKWiOKVjuKWiOKWiOKVjuKUlOKWiOKWiOKUkOKWiOKWiOKVjuKWiOKWiOKVjiAgIOKWiOKWiOKV
juKWiOKWiOKVjiAgICAg4paI4paI4pSM4pWM4pWM4pSYICAbWzBtCiAgICAgICAbWzFtG1szODs1
OzI4beKUlOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKUlOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKW
iOKWiOKVjiDilJTilojilojilojilojilY7ilJTilojilojilojilojilojilojilIzilJjiloji
lojilojilojilojilojilojilJDilojilojilojilojilojilojilojilJAbWzBtCiAgICAgICAb
WzFtG1szODs1OzgybSDilJTilYzilYzilYzilYzilJggIOKUlOKVjOKVjOKVjOKVjOKVjOKUmCDi
lJTilYzilJggIOKUlOKVjOKVjOKVjOKUmCDilJTilYzilYzilYzilYzilYzilJgg4pSU4pWM4pWM
4pWM4pWM4pWM4pWM4pSY4pSU4pWM4pWM4pWM4pWM4pWM4pWM4pSYG1swbQogICAgICAgICAgICAg
ICAbWzJtG1szODs1OzQwbeKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjCAg4peGICDilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYwb
WzBtCgogICAgICAgIBtbMzg7NTs0Nm3ilIzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lJAbWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAg
ICAgICAgICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAg
ICAgICAgICAgICAbWzM4OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7
MjU1bSAgIC8gIFxcICAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gTGlhciB0YXBpIFRl
cmF0dXIgICAgICAgICAgICAgG1szODs1OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWO
G1szODs1OzI1NW0gIC8gL1xcIFxcICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEFsYW0g
UHVueWEgQXR1cmFubnlhICAgICAgICAgIBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1
OzQ2beKVjhtbMzg7NTsyNTVtICAgIHx8ICAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1
NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7
NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtICAgX3x8XyAgICAg
ICAgICAgICAbWzM4OzU7ODJt4piGIEp1bmdsZV9MaWZlIOKYhhtbMzg7NTsyNTVtICAgICAgICAg
ICAgIBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKUlOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 27 # DESERT
            set theme_name DESERT
            set accent d7af87
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyM23CtyDCtyDCtyAgOjogIFBBREFORyBQQVNJ
UiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgIBtbMW0bWzM4OzU7MjIzbeKWiOKWiOKWiOKWiOKW
iOKWiOKUkCDilojilojilojilojilojilojilojilJDilojilojilojilojilojilojilojilJDi
lojilojilojilojilojilojilojilJDilojilojilojilojilojilojilJAg4paI4paI4paI4paI
4paI4paI4paI4paI4pSQG1swbQogICAgICAgIBtbMW0bWzM4OzU7MjE3beKWiOKWiOKUjOKVjOKV
jOKWiOKWiOKUkOKWiOKWiOKUjOKVjOKVjOKVjOKVjOKUmOKWiOKWiOKUjOKVjOKVjOKVjOKVjOKU
mOKWiOKWiOKUjOKVjOKVjOKVjOKVjOKUmOKWiOKWiOKUjOKVjOKVjOKWiOKWiOKUkOKUlOKVjOKV
jOKWiOKWiOKUjOKVjOKVjOKUmBtbMG0KICAgICAgICAbWzFtG1szODs1OzE4MW3ilojilojilY4g
IOKWiOKWiOKVjuKWiOKWiOKWiOKWiOKWiOKUkCAg4paI4paI4paI4paI4paI4paI4paI4pSQ4paI
4paI4paI4paI4paI4pSQICDilojilojilojilojilojilojilIzilJggICDilojilojilY4gICAb
WzBtCiAgICAgICAgG1sxbRtbMzg7NTsxNzlt4paI4paI4pWOICDilojilojilY7ilojilojilIzi
lYzilYzilJggIOKUlOKVjOKVjOKVjOKVjOKWiOKWiOKVjuKWiOKWiOKUjOKVjOKVjOKUmCAg4paI
4paI4pSM4pWM4pWM4paI4paI4pSQICAg4paI4paI4pWOICAgG1swbQogICAgICAgIBtbMW0bWzM4
OzU7MTQzbeKWiOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVjuKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKVjiAg
4paI4paI4pWOICAg4paI4paI4pWOICAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7MjIzbeKUlOKV
jOKVjOKVjOKVjOKVjOKUmCDilJTilYzilYzilYzilYzilYzilYzilJjilJTilYzilYzilYzilYzi
lYzilYzilJjilJTilYzilYzilYzilYzilYzilYzilJjilJTilYzilJggIOKUlOKVjOKUmCAgIOKU
lOKVjOKUmCAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxODFt4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWMICDil4YgIOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjBtbMG0KCiAgICAgICAgG1szODs1OzIxN23ilIzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJAbWzBtCiAgICAgICAgG1szODs1OzIxN23i
lY4bWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAgIBtbMzg7NTsyMjNt4p2vG1szODs1OzI1NW0g
SGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pWOG1swbQogICAgICAg
IBtbMzg7NTsyMTdt4pWOG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgICAgICAg
G1szODs1OzIyM23ina8bWzM4OzU7MjU1bSBTZXBpIHlhbmcgTWVuZ3VhdGthbiAgICAgICAgICAb
WzM4OzU7MjE3beKVjhtbMG0KICAgICAgICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICB8X3xf
fCAgICAgICAgIBtbMzg7NTsyMjNt4p2vG1szODs1OzI1NW0gQmVydGFoYW4gZGkgU2VnYWxhIE11
c2ltICAgICAgG1szODs1OzIxN23ilY4bWzBtCiAgICAgICAgG1szODs1OzIxN23ilY4bWzM4OzU7
MjU1bSAgICB8ICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0K
ICAgICAgICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICAgX3xfICAgICAgICAgICAgICAbWzM4
OzU7MjIzbeKYhiBEZXNlcnRfV2FsayDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7
MjE3beKVjhtbMG0KICAgICAgICAbWzM4OzU7MjE3beKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 28 # FROST
            set theme_name FROST
            set accent afffff
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxOTVtwrcgwrcgwrcgIDo6ICBFTUJVTiBCRUtV
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgIBtbMW0bWzM4OzU7MTk1beKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKWiOKUkCAg4paI4paI4paI4paI4paI4paI4pSQ
IOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkBtbMG0K
ICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTlt4paI4paI4pSM4pWM4pWM4pWM4pWM4pSY4paI4paI
4pSM4pWM4pWM4paI4paI4pSQ4paI4paI4pSM4pWM4pWM4pWM4paI4paI4pSQ4paI4paI4pSM4pWM
4pWM4pWM4pWM4pSY4pSU4pWM4pWM4paI4paI4pSM4pWM4pWM4pSYG1swbQogICAgICAgICAgICAb
WzFtG1szODs1OzEyM23ilojilojilojilojilojilJAgIOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKU
mOKWiOKWiOKVjiAgIOKWiOKWiOKVjuKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUkCAgIOKWiOKWiOKV
jiAgIBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs4N23ilojilojilIzilYzilYzilJggIOKW
iOKWiOKUjOKVjOKVjOKWiOKWiOKUkOKWiOKWiOKVjiAgIOKWiOKWiOKVjuKUlOKVjOKVjOKVjOKV
jOKWiOKWiOKVjiAgIOKWiOKWiOKVjiAgIBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs1MW3i
lojilojilY4gICAgIOKWiOKWiOKVjiAg4paI4paI4pWO4pSU4paI4paI4paI4paI4paI4paI4pSM
4pSY4paI4paI4paI4paI4paI4paI4paI4pWOICAg4paI4paI4pWOICAgG1swbQogICAgICAgICAg
ICAbWzFtG1szODs1OzE5NW3ilJTilYzilJggICAgIOKUlOKVjOKUmCAg4pSU4pWM4pSYIOKUlOKV
jOKVjOKVjOKVjOKVjOKUmCDilJTilYzilYzilYzilYzilYzilYzilJggICDilJTilYzilJggICAb
WzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTIzbeKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjCAg4peGICDilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYwbWzBtCgogICAgICAgIBtbMzg7NTsxNTlt4pSM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pSQG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pWOG1szODs1OzI1
NW0gICggXF9fXy8gKSAgICAgICAbWzM4OzU7MTk1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFj
a01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAgICAgICAbWzM4OzU7MTU5
beKVjhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAgICAgIBtbMzg7NTsxOTVt
4p2vG1szODs1OzI1NW0gRGluZ2luIHlhbmcgTWVuZW5hbmdrYW4gICAgICAgG1szODs1OzE1OW3i
lY4bWzBtCiAgICAgICAgG1szODs1OzE1OW3ilY4bWzM4OzU7MjU1bSAgPCAqKiA+ICAgICAgICAb
WzM4OzU7MTk1beKdrxtbMzg7NTsyNTVtIEplcm5paCBzZXBlcnRpIEVzICAgICAgICAgICAgIBtb
Mzg7NTsxNTlt4pWOG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pWOG1szODs1OzI1NW0gICBcXCAg
LyAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1
OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1sz
ODs1OzE1OW3ilY4bWzM4OzU7MjU1bSAgICBcXC8gICAgICAgICAgICAgG1szODs1OzE5NW3imIYg
RnJvc3RfQml0ZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBt
CiAgICAgICAgG1szODs1OzE1OW3ilJTilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJgb
WzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 29 # THUNDER
            set theme_name THUNDER
            set accent ffff87
            printf '%s' 'CiAgICAgICAgICAgICAbWzJtG1szODs1OzIyN23CtyDCtyDCtyAgOjogIEdVTlRVUiBCRVJHRU1V
UlVIICA6OiAgwrcgwrcgwrcbWzBtCiAgIBtbMW0bWzM4OzU7MjI3beKWiOKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVl+KWiOKWiOKVlyAg4paI4paI4pWX4paI4paI4pWXICAg4paI4paI4pWX4paI4paI
4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKW
iOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAbWzBtCiAgIBtbMW0bWzM4OzU7MTkxbeKVmuKV
kOKVkOKWiOKWiOKVlOKVkOKVkOKVneKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRICAg4paI
4paI4pWR4paI4paI4paI4paI4pWXICDilojilojilZHilojilojilZTilZDilZDilojilojilZfi
lojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilojilojilZcbWzBtCiAgIBtb
MW0bWzM4OzU7MTU1bSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKW
iOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKWiOKWiOKVlyDilojilojilZHilojilojilZEgIOKW
iOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQog
ICAbWzFtG1szODs1OzExOW0gICDilojilojilZEgICDilojilojilZTilZDilZDilojilojilZHi
lojilojilZEgICDilojilojilZHilojilojilZHilZrilojilojilZfilojilojilZHilojiloji
lZEgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX
G1swbQogICAbWzFtG1szODs1OzgzbSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAg4paI4paI4pWR
4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRIOKVmuKWiOKWiOKWiOKWiOKVkeKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg
4paI4paI4pWRG1swbSAgKCBcX19fLyApICAgICAgICAgIBtbMW0bWzM4OzU7MjI3bSAgIOKVmuKV
kOKVnSAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDi
lZ0gIOKVmuKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDi
lZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7
NTsxNTVt4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQICDil4Yg
IOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkBtbMG0KCiAgICAg
ICAgG1szODs1OzE5MW3ilZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZcbWzBtCiAg
ICAgICAgG1szODs1OzE5MW3ilZEbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAg
ICAgIBtbMzg7NTsyMjdt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAg
ICAgIBtbMzg7NTsxOTFt4pWRG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW0g
ICAgL18gICAgICAgICAgG1szODs1OzIyN23ina8bWzM4OzU7MjU1bSBTdWFyYSBTZXRlbGFoIEtp
bGF0ICAgICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtb
Mzg7NTsyNTVtICAgLyAvICAgICAgICAgIBtbMzg7NTsyMjdt4p2vG1szODs1OzI1NW0gQ2VwYXQs
IFRlcGF0LCBNZW5nZ2VsZWdhciAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAgICAgG1szODs1
OzE5MW3ilZEbWzM4OzU7MjU1bSAgL18vICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsy
NTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4
OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAgLyAgICAg
ICAgICAgICAgICAbWzM4OzU7MjI3beKYhiBUaHVuZGVyX0JvbHQg4piGG1szODs1OzI1NW0gICAg
ICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVmuKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
    end
    printf '%s\n' $index > $index_file
    __morphshell_starship $accent
    if command -q tte
        tte --frame-rate 666 -i ~/.config/morphshell --random-effect
    else if test -r ~/.config/morphshell
        command cat ~/.config/morphshell
    end
    __morphshell_info $accent $theme_name
end

function morphshell
    fish_greeting
end

# navigation
alias ..='cd ..'
alias ....='cd ../..'
alias ......='cd ../../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

# clear: bersihkan layar lalu tampilkan greeting (mode biasa saja)
function clear
    bash -c "clear"
    if not __morphshell_is_root
        fish_greeting
    end
end
alias clr='tput clear'


# colorfull ls using eza (hanya kalau eza terpasang)
if command -q eza
    alias la='eza -al --color=always --group-directories-first'
    alias ls='eza --color=always --group-directories-first'
    alias ll='eza -l --color=always --group-directories-first'
    alias lt='eza -a --color=always --group-directories-first'
end

# colors for man page and less output
export LESS_TERMCAP_mb=$(tput bold; tput setaf 1)
export LESS_TERMCAP_md=$(tput bold; tput setaf 1)
export LESS_TERMCAP_me=$(tput sgr0)
export LESS_TERMCAP_se=$(tput sgr0)
export LESS_TERMCAP_so=$(tput bold; tput setaf 3; tput setab 4)
export LESS_TERMCAP_ue=$(tput sgr0)
export LESS_TERMCAP_us=$(tput smul; tput bold; tput setaf 2)
export LESS_TERMCAP_mr=$(tput rev)
export LESS_TERMCAP_mh=$(tput dim)

# colorizes cat output replacing it with bat (hanya kalau bat terpasang)
if command -q bat
    alias cat='bat -pp'
end

if command -q starship
    starship init fish | source
end
