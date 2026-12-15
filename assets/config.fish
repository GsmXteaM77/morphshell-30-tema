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
lojilojilojilojilJDilojilojilIYgIOKWiOKWiOKUhhtbMG0gIFwvIDYgNiBcLyAgICAgG1sx
bRtbMzg7NTs0Nm0g4pSU4pSE4pSE4pSE4pSE4pSE4pSYICAg4pSU4pSE4pSYICAg4pSU4pSE4pSE
4pSE4pSE4pSE4pSYIOKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUmOKUlOKUhOKUmCAg4pSU4pSE4pSY
G1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzM5beKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhCAg4peGICDilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilIQbWzBtCgogICAgICAgIBtbMzg7NTs1MW3ilIzilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilJAbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVt
ICAoIFxfX18vICkgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAg
ICAgICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBTdGF5
IEN1cmlvdXMsIFN0YXkgRXRoaWNhbCAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7
NTs1MW3ilIYbWzM4OzU7MjU1bSAgfCBbPl0gfCAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1
NW0gQnJlYWsgTGltaXRzLCBOb3QgTGF3cyAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAg
ICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gICctLS0tLScgICAgICAgG1szODs1OzIyNm3il4Yb
WzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAg
ICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gX3xf
fF98XyAgICAgICAgICAgIBtbMzg7NTs0Nm3imIYgQ3liZXJfU2VjdXJpdHkg4piGG1szODs1OzI1
NW0gICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSU4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1swbQoK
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
beKUhhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTs0Nm3ina8bWzM4OzU7MjU1bSBI
YWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzgybeKUhhtbMG0KICAgICAgICAb
WzM4OzU7ODJt4pSGG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs0Nm3ina8b
WzM4OzU7MjU1bSBXaXRoIEdyZWF0IFBvd2VyICAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1sw
bQogICAgICAgIBtbMzg7NTs4Mm3ilIYbWzM4OzU7MjU1bSAgIFxcX19fLyAgICAgICAbWzM4OzU7
NDZt4p2vG1szODs1OzI1NW0gQ29tZXMgR3JlYXQgUmVzcG9uc2liaWxpdHkgICAgG1szODs1Ozgy
beKUhhtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSGG1szODs1OzI1NW0gICAgIHwgICAgICAgICAg
G1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAg
ICAgICAgICAgICAgICAgICAgG1szODs1OzgybeKUhhtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSG
G1szODs1OzI1NW0gICBfX3xfXyAgICAgICAgICAgIBtbMzg7NTsyMjZt4piGIFJvb3RfQWNjZXNz
IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAgG1sz
ODs1OzgybeKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUmBtbMG0KCg==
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
IBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMTNt
4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0gIC8gICogXFwgICAgICAg
G1szODs1OzIxM23ina8bWzM4OzU7MjU1bSBUaGUgT3dsIE5ldmVyIFNsZWVwcyAgICAgICAgICAb
WzM4OzU7MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICB8ICAg
ICkgICAgICAgIBtbMzg7NTsyMTNt4p2vG1szODs1OzI1NW0gQ29kZSwgQ29mZmVlICYgQ3VyaW9z
aXR5ICAgICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7
MjU1bSAgXFxfLi0nICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTQxbeKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICB+fn5+fiAgICAgICAgICAgICAbWzM4
OzU7MjE5beKYhiBOaWdodF9Pd2wg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgICAbWzM4OzU7
MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUluKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUmhtbMG0KCg==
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
OzU7NTFt4pSGG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Mm3ina8bWzM4
OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0K
ICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1Ozgy
beKdrxtbMzg7NTsyNTVtIEJlIEV0aGljYWwgSGFja2luZyAgICAgICAgICAgIBtbMzg7NTs1MW3i
lIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtb
Mzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBOb3QgYSBDcmltaW5hbCAmIEVuam95ICAgICAgICAbWzM4
OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgKCBcX19fLyAp
ICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1
bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1
MW3ilIYbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIwMW3imIYgUmV2ZXJz
ZV9FbmdpbmVlcmluZyDimIYbWzM4OzU7MjU1bSAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAg
ICAbWzM4OzU7NTFt4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1swbQoK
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
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4
OzU7NDZt4pSCG1szODs1OzI1NW0gIDAgMSAwICAgICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsy
NTVtIElrdXRpIEtlbGluY2kgUHV0aWggICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAxIDAgMSAgICAgICAgIBtbMzg7NTs4Mm3ina8b
WzM4OzU7MjU1bSBEdW5pYSBkaSBCYWxpayBLb2RlICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1sw
bQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgMCAxIDAgICAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7
MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1OzgybeKYhiBNYXRyaXhfTW9kZSDimIYbWzM4
OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3i
lJbilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJobWzBtCgoK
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
OzI1MG3ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzI1NW3ina8bWzM4
OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzI1MG3ilY4bWzBt
CiAgICAgICAgG1szODs1OzI1MG3ilY4bWzM4OzU7MjU1bSAgKG8gbykgICAgICAgIBtbMzg7NTsy
NTVt4p2vG1szODs1OzI1NW0gQmVyZ2VyYWsgZGFsYW0gU2VueWFwICAgICAgICAgG1szODs1OzI1
MG0g4pWOG1swbQogICAgICAgIBtbMzg7NTsyNTBt4pWOG1szODs1OzI1NW0gIHwgTyB8ICAgICAg
ICAbWzM4OzU7MjU1beKdrxtbMzg7NTsyNTVtIFRhbnBhIEplamFrLCBUYW5wYSBTdWFyYSAgICAg
IBtbMzg7NTsyNTBtIOKVjhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtICB8
ICAgfCAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzI1MG0g4pWOG1swbQogICAgICAg
IBtbMzg7NTsyNTBt4pWOG1szODs1OzI1NW1+fl5+Xn5efn4gICAgICAbWzM4OzU7MjU1beKYhiBH
aG9zdF9Nb2RlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MjUwbSAgICAg4pWO
G1swbQogICAgICAgIBtbMzg7NTsyNTBt4pSU4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pSYG1swbQoKCg==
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
ICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIy
Nm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIx
NG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgW11bXVtdICAgICAg
ICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIE1haW4gU2VyaXVzLCBCZWxhamFyIFNlcml1cyAg
IBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIFtd
ICBbXSAgICAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBTa29yIFRpbmdnaSwgRXRpa2Eg
VGluZ2dpICAgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7
NTsyNTVtICAgWz4gXSAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0
ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIF9fX19fICAgICAgICAgICAgIBtb
Mzg7NTsyMjZt4piGIFBpeGVsX1BsYXkg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7
NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSYG1swbQoKCg==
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
lojila7ilojilojilojilojila4gIOKWiOKWiOKUghtbMG0gICAuLSIiIi0uICAgICAbWzFtG1sz
ODs1OzM5beKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUgiAgICAg4paI4paI4paI4paI4paI
4pWuICDilojilojilojilojilojilojilojilILilojilojila3ilojilojila4g4paI4paI4pSC
G1swbSAgLyAuPT09LiBcICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MzNt4paI4paI4pSCICAg
4paI4paI4pSC4paI4paI4pSCICAgICDilojilojila3ilIDilIDila8gIOKWiOKWiOKVreKUgOKU
gOKWiOKWiOKUguKWiOKWiOKUguKVsOKWiOKWiOKVruKWiOKWiOKUghtbMG0gIFwvIDYgNiBcLyAg
ICAgICAgICAgICAgICAbWzFtG1szODs1OzI3beKVsOKWiOKWiOKWiOKWiOKWiOKWiOKVreKVr+KV
sOKWiOKWiOKWiOKWiOKWiOKWiOKVruKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVruKWiOKWiOKUgiAg
4paI4paI4pSC4paI4paI4pSCIOKVsOKWiOKWiOKWiOKWiOKUghtbMG0gICggXF9fXy8gKSAgICAg
ICAgICAgICAgICAbWzFtG1szODs1OzQ1bSDilbDilIDilIDilIDilIDilIDila8gIOKVsOKUgOKU
gOKUgOKUgOKUgOKVr+KVsOKUgOKUgOKUgOKUgOKUgOKUgOKVr+KVsOKUgOKVryAg4pWw4pSA4pWv
4pWw4pSA4pWvICDilbDilIDilIDilIDila8bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7
Mzlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAg
G1szODs1OzM5beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAg
ICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzUxbeKdrxtb
Mzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7Mzlt4pSCG1sw
bQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7
NTFt4p2vG1szODs1OzI1NW0gVGVuYW5nIGRpIFBlcm11a2FhbiAgICAgICAgICAgG1szODs1OzM5
beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAg
G1szODs1OzUxbeKdrxtbMzg7NTsyNTVtIEt1YXQgZGkgS2VkYWxhbWFuICAgICAgICAgICAgIBtb
Mzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtX19fb29vX19f
b29vX19fICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4
OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtb
Mzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1OzUxbeKYhiBE
ZWVwX09jZWFuIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQog
ICAgICAgIBtbMzg7NTszOW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBt
CgoK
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
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQogICAgICAgIBtb
Mzg7NTsyMDht4pSGG1szODs1OzI1NW0gICAvICBcXCAgICAgICAgG1szODs1OzIyNm3ina8bWzM4
OzU7MjU1bSBQYW5hcyB0YXBpIFRlcmtlbmRhbGkgICAgICAgICAbWzM4OzU7MjA4beKUhhtbMG0K
ICAgICAgICAbWzM4OzU7MjA4beKUhhtbMzg7NTsyNTVtICAoIC9cXCApICAgICAgIBtbMzg7NTsy
MjZt4p2vG1szODs1OzI1NW0gQmFrYXIgUmFzYSBNYWxhc211ICAgICAgICAgICAgG1szODs1OzIw
OG3ilIYbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIYbWzM4OzU7MjU1bSAgIFxcICAvICAgICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUhhtbMG0KICAgICAgICAbWzM4OzU7MjA4
beKUhhtbMzg7NTsyNTVtICAgIFxcLyAgICAgICAgICAgICAbWzM4OzU7MjI2beKYhiBGaXJlX1Nw
aXJpdCDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MjA4beKUhhtbMG0KICAgICAg
ICAbWzM4OzU7MjA4beKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUmBtbMG0KCgo=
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
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxNTlt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtIC0tICogLS0gICAgICAgIBtbMzg7NTsxNTlt4p2v
G1szODs1OzI1NW0gS2VwYWxhIERpbmdpbiwgSGF0aSBUZW5hbmcgICAgG1szODs1OzgxbeKUghtb
MG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0gIC8gfCBcXCAgICAgICAgG1szODs1
OzE1OW3ina8bWzM4OzU7MjU1bSBGb2t1cyBUYWphbSwgTG9naWthIEplcm5paCAgICAbWzM4OzU7
ODFt4pSCG1swbQogICAgICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAgICB8ICAgICAgICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAgIBtbMzg7NTs4MW3i
lIIbWzM4OzU7MjU1bSAgIF98XyAgICAgICAgICAgICAgG1szODs1OzE1OW3imIYgSWNlX0ZvY3Vz
IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAb
WzM4OzU7ODFt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
ICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsx
Nzdt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsx
MzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW0gIC4vICAgXFwuICAg
ICAgG1szODs1OzE3N23ina8bWzM4OzU7MjU1bSBEaSBBbnRhcmEgQmludGFuZyAgICAgICAgICAg
ICAbWzM4OzU7MTM1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUgxtbMzg7NTsyNTVtICBc
XCAgbyAgLyAgICAgIBtbMzg7NTsxNzdt4p2vG1szODs1OzI1NW0gUGVuYXNhcmFuIFRhbnBhIEJh
dGFzICAgICAgICAgG1szODs1OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4
OzU7MjU1bSAgICctJyAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21Y
dGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTM1beKUgxtb
MG0KICAgICAgICAbWzM4OzU7MTM1beKUgxtbMzg7NTsyNTVtICB+fn5+fiAgICAgICAgICAgICAb
WzM4OzU7MTc3beKYhiBHYWxheHlfUnVuIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4
OzU7MTM1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUl+KUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUmxtbMG0KCgo=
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
lZDilZDilojilojilZXilojilojilIIbWzBtICAgLi0iIiItLiAgICAgG1sxbRtbMzg7NTsxNjht
4paI4paI4paI4paI4paI4paI4paI4pWV4paI4paI4paI4paI4paI4paI4paI4pSC4paI4paI4pWS
4paI4paI4paI4paI4pWS4paI4paI4pSC4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4paI4paI
4paI4paI4pWS4pWb4paI4paI4paI4paI4paI4paI4paI4pSC4paI4paI4pSCG1swbSAgLyAuPT09
LiBcICAgICAgICAgIBtbMW0bWzM4OzU7MTMybeKVmOKVkOKVkOKVkOKVkOKWiOKWiOKUguKWiOKW
iOKVkuKVkOKVkOKWiOKWiOKUguKWiOKWiOKUguKVmOKWiOKWiOKVkuKVm+KWiOKWiOKUguKWiOKW
iOKUgiAgIOKWiOKWiOKUguKWiOKWiOKVkuKVkOKVkOKWiOKWiOKVleKWiOKWiOKVkuKVkOKVkOKW
iOKWiOKUguKWiOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAbWzFtG1szODs1Ozk2beKW
iOKWiOKWiOKWiOKWiOKWiOKWiOKUguKWiOKWiOKUgiAg4paI4paI4pSC4paI4paI4pSCIOKVmOKV
kOKVmyDilojilojilILilZjilojilojilojilojilojilojilZLilZvilojilojilIIgIOKWiOKW
iOKUguKWiOKWiOKUgiAg4paI4paI4pSC4paI4paI4pSCG1swbSAgKCBcX19fLyApICAgICAgICAg
IBtbMW0bWzM4OzU7MjA0beKVmOKVkOKVkOKVkOKVkOKVkOKVkOKVm+KVmOKVkOKVmyAg4pWY4pWQ
4pWb4pWY4pWQ4pWbICAgICDilZjilZDilZsg4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWbIOKVmOKVkOKV
myAg4pWY4pWQ4pWb4pWY4pWQ4pWbICDilZjilZDilZvilZjilZDilZsbWzBtCiAgICAgICAgICAg
ICAgIBtbMm0bWzM4OzU7MTY4beKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkCAg4peGICDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZAbWzBtCgogICAgICAgIBtbMzg7NTsxNjht4pWS4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWVG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAg
ICAgG1szODs1OzIxMG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAg
ICAgG1szODs1OzE2OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bSAg
XC8gNiA2IFwvICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIERpc2lwbGluIGFkYWxhaCBT
ZW5qYXRhICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKUghtb
Mzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gU2FiYXIg
YWRhbGFoIEtla3VhdGFuICAgICAgICAgG1szODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtbMzg7
NTsxNjht4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjZt4peGG1sz
ODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAg
IBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKUghtbMzg7NTsyNTVtX19f
b29vX19fICAgICAgG1szODs1OzIxMG3imIYgU2FtdXJhaV9XYXkg4piGG1szODs1OzI1NW0gICAg
ICAgICAgICAgG1szODs1OzE2OG0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKVmOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVmxtbMG0KCgo=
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
ICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAg
ICAgG1szODs1OzE3OG3ilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bSAg
L28gb1wgICAgICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gUGV0YSBkaSBUYW5nYW4sIEFu
Z2luIGRpIExheWFyG1szODs1OzE3OG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWRG1sz
ODs1OzI1NW0gIFxfXl8vICAgICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIEhhcnRhIEth
cnVuIEJlcm5hbWEgSWxtdSAgICAgIBtbMzg7NTsxNzhtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7
MTc4beKVkRtbMzg7NTsyNTVtICAgfCB8ICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1
bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1
OzE3OG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWRG1szODs1OzI1NW1fX19vb29fX18g
ICAgICAbWzM4OzU7MjIwbeKYhiBQaXJhdGVfTGlmZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAg
ICAbWzM4OzU7MTc4bSAgICAg4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWa4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQoKCg==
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
WzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7ODZt4p2vG1szODs1OzI1NW0gSGFsbG8s
IENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs0NG3ilIIbWzBtCiAgICAgICAgG1szODs1
OzQ0beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7ODZt4p2vG1szODs1
OzI1NW0gTG9naWthIGRpIEF0YXMgU2VnYWxhbnlhICAgICAgG1szODs1OzQ0bSDilIIbWzBtCiAg
ICAgICAgG1szODs1OzQ0beKUghtbMzg7NTsyNTVtICB8IF8gfCAgICAgICAgG1szODs1Ozg2beKd
rxtbMzg7NTsyNTVtIFByZXNpc2kgVGFucGEgTGVsYWggICAgICAgICAgIBtbMzg7NTs0NG0g4pSC
G1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgfF9fX3wgICAgICAgIBtbMzg7
NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAg
ICAgICAgICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4
OzU7MjU1bV9fX3xffF9fXyAgICAgIBtbMzg7NTs4Nm3imIYgUm9ib3RfTW9kZSDimIYbWzM4OzU7
MjU1bSAgICAgICAgICAgICAgG1szODs1OzQ0bSAgICAg4pSCG1swbQogICAgICAgIBtbMzg7NTs0
NG3ilZjilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
ICDilojilojilIIbWzBtICAgLi0iIiItLiAgICAgG1sxbRtbMzg7NTsyMDJt4paI4paI4pSCICDi
lojilojilILilojilojilojilojilojilojilI7ilJrilojilojilojilojilojilojilojilILi
lojilojilIIgIOKWiOKWiOKWiOKUkuKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUjuKWiOKW
iOKUkiDilojilojilIIbWzBtICAvIC49PT0uIFwgICAgICAgICAgICAbWzFtG1szODs1OzE5Nm3i
lojilojilIIgIOKWiOKWiOKUguKWiOKWiOKUjuKUgeKUgeKWiOKWiOKUkuKWiOKWiOKUjuKUgeKU
geKWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKW
iOKUguKUluKWiOKWiOKUkuKWiOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgIBtbMW0b
WzM4OzU7MTYwbeKWiOKWiOKWiOKWiOKWiOKWiOKUjuKUmuKWiOKWiOKUgiAg4paI4paI4pSC4paI
4paI4pSCICDilojilojilILilJbilojilojilojilojilojilojilI7ilJrilJbilojilojiloji
lojilojilojilI7ilJrilojilojilIIg4pSW4paI4paI4paI4paI4pSCG1swbSAgKCBcX19fLyAp
ICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDht4pSW4pSB4pSB4pSB4pSB4pSB4pSaIOKUluKUgeKU
miAg4pSW4pSB4pSa4pSW4pSB4pSaICDilJbilIHilJog4pSW4pSB4pSB4pSB4pSB4pSB4pSaICDi
lJbilIHilIHilIHilIHilIHilJog4pSW4pSB4pSaICDilJbilIHilIHilIHilJobWzBtCiAgICAg
ICAgICAgICAgIBtbMm0bWzM4OzU7MjAybeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgSAg4peGICDilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIEbWzBtCgogICAgICAgIBtbMzg7NTsyMDJt4pSO4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSSG1swbQogICAgICAgIBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW0gIC8gLj09
PS4gXCAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAg
ICAgICAgICAgG1szODs1OzIwMm3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7
MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEtla3VhdGFuIGRl
bmdhbiBLZW5kYWxpICAgICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAy
beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0g
VGVyYmFuZyBMZWJpaCBUaW5nZ2kgICAgICAgICAgG1szODs1OzIwMm0g4pSCG1swbQogICAgICAg
IBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjZt
4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAg
ICAgICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7NTsy
NTVtX19fb29vX19fICAgICAgG1szODs1OzIxNG3imIYgRHJhZ29uX0hlYXJ0IOKYhhtbMzg7NTsy
NTVtICAgICAgICAgICAgG1szODs1OzIwMm0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAy
beKUluKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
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
giAg4paI4paI4pSCG1swbSAgLyAuPT09LiBcICAgICAbWzFtG1szODs1OzMzbeKVsOKWiOKWiOKV
riDilojilojila3ila/ilojilojilIIgICDilojilojilILilojilojilILilojilojilIIgIOKW
iOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1
N20g4pWw4paI4paI4paI4paI4pWt4pWvIOKVsOKWiOKWiOKWiOKWiOKWiOKWiOKVreKVr+KWiOKW
iOKUguKWiOKWiOKWiOKWiOKWiOKWiOKVreKVrxtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtb
Mzg7NTsxNDFtICDilbDilIDilIDilIDila8gICDilbDilIDilIDilIDilIDilIDila8g4pWw4pSA
4pWv4pWw4pSA4pSA4pSA4pSA4pSA4pWvIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2
OW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAb
WzM4OzU7MTA1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAg
ICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxNDFt4p2v
G1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSC
G1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1sz
ODs1OzE0MW3ina8bWzM4OzU7MjU1bSBTdW55aSB0YXBpIFBlbnVoIEFydGkgICAgICAgICAbWzM4
OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtX19fb29vX19f
b29vX19fICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEtvc29uZyBCdWthbiBCZXJhcnRp
IEhpbGFuZyAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1
OzI1NW0gIFxcICAgLyAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRl
YU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgICctJyAgICAgICAgICAgICAgG1sz
ODs1OzE0MW3imIYgVm9pZF9TcGFjZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1
OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilbDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDila8bWzBtCgoK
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
ICAuLSIiIi0uICAgICAbWzFtG1szODs1OzEyOW3ilojilojilI/ilojilojilJMg4paI4paI4pSD
4paI4paI4paI4paI4paI4pSTICDilojilojilIMgICDilojilojilIPilojilojilI/ilojiloji
lJMg4paI4paI4pSDG1swbSAgLyAuPT09LiBcICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
OTNt4paI4paI4pSD4pSX4paI4paI4pST4paI4paI4pSD4paI4paI4pSP4pSB4pSB4pSbICDiloji
lojilIMgICDilojilojilIPilojilojilIPilJfilojilojilJPilojilojilIMbWzBtICBcLyA2
IDYgXC8gICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1MW3ilojilojilIMg4pSX4paI4paI
4paI4paI4pSD4paI4paI4paI4paI4paI4paI4paI4pST4pSX4paI4paI4paI4paI4paI4paI4pSP
4pSb4paI4paI4pSDIOKUl+KWiOKWiOKWiOKWiOKUgxtbMG0gICggXF9fXy8gKSAgICAgICAgICAg
ICAgICAgICAbWzFtG1szODs1OzIwMW3ilJfilIHilJsgIOKUl+KUgeKUgeKUgeKUm+KUl+KUgeKU
geKUgeKUgeKUgeKUgeKUmyDilJfilIHilIHilIHilIHilIHilJsg4pSX4pSB4pSbICDilJfilIHi
lIHilIHilJsbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTI5beKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgSAg4peGICDilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIEbWzBtCgogICAgICAgIBtbMzg7NTsxNjVt4pSP4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAgICAgIBtbMzg7NTsxNjVt4pSD
G1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzE2NW3ilIMbWzBtCiAgICAgICAgG1sz
ODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjAxbeKdrxtbMzg7
NTsyNTVtIFRlcmFuZyBkaSBUZW5nYWggTWFsYW0gICAgICAgIBtbMzg7NTsxNjVt4pSDG1swbQog
ICAgICAgIBtbMzg7NTsxNjVt4pSDG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIw
MW3ina8bWzM4OzU7MjU1bSBXYXJuYSB5YW5nIEJlcmFuaSBIaWR1cCAgICAgICAbWzM4OzU7MTY1
beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtX19fb29vX19fb29vX19f
ICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1
bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7
MTY1beKUgxtbMzg7NTsyNTVtICAtLS0tLS0gICAgICAgICAgICAbWzM4OzU7MjAxbeKYhiBOZW9u
X0xpZ2h0cyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0KICAg
ICAgICAbWzM4OzU7MTY1beKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmxtbMG0K
Cgo=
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
ICAgICAbWzFtG1szODs1OzYzbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlSAgIOKWiOKWiOKUgiAg
IOKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKWiOKWiOKWiOKWiOKVkuKVm+KWiOKWiOKVkuKW
iOKWiOKWiOKWiOKVkuKWiOKWiOKUghtbMG0gIC8gLj09PS4gXCAgICAgICAgICAgICAgIBtbMW0b
WzM4OzU7NTdt4pWY4pWQ4pWQ4pWQ4pWQ4paI4paI4pSCICAg4paI4paI4pSCICAg4paI4paI4pSC
ICAg4paI4paI4pSC4paI4paI4pWS4pWQ4pWQ4paI4paI4pWV4paI4paI4pSC4pWY4paI4paI4pWS
4pWb4paI4paI4pSCG1swbSAgXC8gNiA2IFwvICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1MW3i
lojilojilojilojilojilojilojilIIgICDilojilojilIIgICDilZjilojilojilojilojiloji
lojilZLilZvilojilojilIIgIOKWiOKWiOKUguKWiOKWiOKUgiDilZjilZDilZsg4paI4paI4pSC
G1swbSAgKCBcX19fLyApICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs3NW3ilZjilZDilZDilZDi
lZDilZDilZDilZsgICDilZjilZDilZsgICAg4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWbIOKVmOKVkOKV
myAg4pWY4pWQ4pWb4pWY4pWQ4pWbICAgICDilZjilZDilZsbWzBtCiAgICAgICAgICAgICAgIBtb
Mm0bWzM4OzU7NjNt4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
ICDil4YgIOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkBtbMG0K
CiAgICAgICAgG1szODs1OzY5beKVkuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVlRtb
MG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1
Ozc1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7
Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAg
ICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gVGVuYW5nIFNlYmVsdW0gUGV0aXIgICAgICAgICAg
G1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW0gICggXF9f
Xy8gKSAgICAgG1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIEt1YXQgTWVuZ2hhZGFwaSBBbmdpbiAg
ICAgICAgIBtbMzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVt
X19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQog
ICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAvIC8gLyAgICAgICAgICAgICAgG1szODs1
Ozc1beKYhiBTdG9ybV9SaWRlciDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7Njlt
4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilZjilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZsbWzBtCgoK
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
G1sxbRtbMzg7NTsxODlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pWvIOKVsOKUgOKUgOKUgOKUgOKU
gOKVryDilbDilIDila8gIOKVsOKUgOKUgOKUgOKVr+KVsOKUgOKVryAg4pWw4pSA4pWv4pWw4pSA
4pWvICDilbDilIDila8bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTE3beKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNTNt
4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsx
NTNt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxODlt4p2vG1szODs1
OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gIC4nICBcXCAgICAgICAgG1szODs1OzE4
OW3ina8bWzM4OzU7MjU1bSBMZW1idXQgdGFwaSBQYXN0aSAgICAgICAgICAgICAbWzM4OzU7MTUz
beKUghtbMG0KICAgICAgICAbWzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtICB8ICAgICkgICAgICAg
IBtbMzg7NTsxODlt4p2vG1szODs1OzI1NW0gQmVyc2luYXIgVGFucGEgQmVyaXNpayAgICAgICAg
G1szODs1OzE1M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgJy4g
IC8gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4
OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAb
WzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtICAgICctJyAgICAgICAgICAgICAbWzM4OzU7MTg5beKY
hiBMdW5hcl9HbG93IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtb
MG0KICAgICAgICAbWzM4OzU7MTUzbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKV
rxtbMG0KCgo=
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
G1sxbRtbMzg7NTsyMjZt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKUgOKU
gOKUmCDilJTilIDilIDilIDilIDilIDilIDilJjilJTilIDilJggIOKUlOKUgOKUmOKUlOKUgOKU
mCAg4pSU4pSA4pSYG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3ilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjIwbeKU
jOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgICAbWzM4OzU7MjIw
beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsy
NTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjIwbeKUghtbMG0KICAg
ICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtIC0tIE8gLS0gICAgICAgIBtbMzg7NTsyMjZt
4p2vG1szODs1OzI1NW0gVGVyYml0IGRhbiBCZXJzaW5hciAgICAgICAgICAgG1szODs1OzIyMG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgLyB8IFxcICAgICAgICAb
WzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbmdhdCB1bnR1ayBTZW11YSAgICAgICAgICAgIBtb
Mzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt4pSCG1szODs1OzI1NW0gICAuLi4g
ICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1
OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1OzIyNm3imIYg
U29sYXJfUG93ZXIg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIyMG3ilIIbWzBt
CiAgICAgICAgG1szODs1OzIyMG3ilJTilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilJgb
WzBtCgoK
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
X19fLyApICAgICAbWzFtG1szODs1OzE1NG0gIOKVmuKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWd4pWa
4pWQ4pWdICAgICDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnRtb
MG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Mm3ilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZAgIOKXhiAg4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQG1swbQoKICAgICAgICAbWzM4OzU7MTE4beKVlOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAgICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVt
X19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTU0beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFj
a01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTE4beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTE4
beKVkRtbMzg7NTsyNTVtICAvIG8gXCAgICAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBE
aWFtLCBDZXBhdCwgVGVwYXQgICAgICAgICAgICAbWzM4OzU7MTE4bSDilZEbWzBtCiAgICAgICAg
G1szODs1OzExOG3ilZEbWzM4OzU7MjU1bSAgXF9fXy8gICAgICAgIBtbMzg7NTsxNTRt4p2vG1sz
ODs1OzI1NW0gSmFuZ2FuIEdhbmdndSB5YW5nIFRlbmFuZyAgICAgG1szODs1OzExOG0g4pWRG1sw
bQogICAgICAgIBtbMzg7NTsxMTht4pWRG1szODs1OzI1NW0gICB+fn4gICAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MTE4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZEbWzM4
OzU7MjU1bX5+Xn5+fl5+fiAgICAgIBtbMzg7NTsxNTRt4piGIFZpcGVyX1N0cmlrZSDimIYbWzM4
OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxMThtICAgICDilZEbWzBtCiAgICAgICAgG1szODs1
OzExOG3ilZrilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZ0bWzBtCgoK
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
MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE1Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywg
Q3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1szODs1
OzE0Nm3ilIMbWzM4OzU7MjU1bSAgKG8gbykgICAgICAgICAbWzM4OzU7MTUybeKdrxtbMzg7NTsy
NTVtIFNldGlhIHBhZGEgS2F3YW5hbiAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQogICAg
ICAgIBtbMzg7NTsxNDZt4pSDG1szODs1OzI1NW0gICBcXF8vICAgICAgICAgG1szODs1OzE1Mm3i
na8bWzM4OzU7MjU1bSBCZXJhbmkgQmVyamFsYW4gU2VuZGlyaSAgICAgICAbWzM4OzU7MTQ2beKU
gxtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMzg7NTsyNTVtICAvICAgXFwgICAgICAgIBtb
Mzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQogICAgICAgIBtbMzg7NTsxNDZt4pSD
G1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAgICAgIBtbMzg7NTsxNTJt4piGIFdvbGZfUGFjayDi
mIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQogICAgICAgIBtb
Mzg7NTsxNDZt4pSX4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSbG1swbQoKCg==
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
X19fLyApICAgICAbWzFtG1szODs1OzIxNG0gICDilJfilIHilJsgICDilJfilIHilJsg4pSX4pSB
4pSB4pSB4pSB4pSB4pSbIOKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUm+KUl+KUgeKUmyAg4pSX4pSB
4pSbG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzE3Mm3ilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIEgIOKXhiAg4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSBG1swbQoKICAgICAgICAbWzM4OzU7MjA4beKUj+KUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUkxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUgxtbMzg7
NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEhhbGxv
LCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUgxtbMG0KICAgICAgICAbWzM4
OzU7MjA4beKUgxtbMzg7NTsyNTVtICggby5vICkgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7
MjU1bSBCZWxhbmcgQnVrYW4gU2VrYWRhciBDb3JhayAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAg
ICAgICAgG1szODs1OzIwOG3ilIMbWzM4OzU7MjU1bSAgPSBeID0gICAgICAgIBtbMzg7NTsyMTRt
4p2vG1szODs1OzI1NW0gR2FnYWggVGFucGEgUGFtZXIgICAgICAgICAgICAgG1szODs1OzIwOG0g
4pSDG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1OzI1NW0gL3wgICB8XCAgICAgICAb
WzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAg
ICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAgICAgICAgG1szODs1OzIwOG3i
lIMbWzM4OzU7MjU1bV9fX29vb19fXyAgICAgIBtbMzg7NTsyMTRt4piGIFRpZ2VyX0hlYXJ0IOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMDhtICAgICDilIMbWzBtCiAgICAgICAg
G1szODs1OzIwOG3ilJfilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJsbWzBtCgoK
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
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4MW3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1Ozc1beKUghtbMG0KICAgICAg
ICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gIC8gIFwgICAgICAgICAbWzM4OzU7ODFt4p2vG1sz
ODs1OzI1NW0gVGVydXMgQmVyZ2VyYWsgTWFqdSAgICAgICAgICAgG1szODs1Ozc1bSDilIIbWzBt
CiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtIDwgbyAgKSAgICAgICAgG1szODs1Ozgx
beKdrxtbMzg7NTsyNTVtIEZva3VzIHBhZGEgVHVqdWFuICAgICAgICAgICAgIBtbMzg7NTs3NW0g
4pSCG1swbQogICAgICAgIBtbMzg7NTs3NW3ilIIbWzM4OzU7MjU1bSAgXF9fLyAgICAgICAgIBtb
Mzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAgICAgICAgIBtbMzg7NTs3NW0g4pSCG1swbQogICAgICAgIBtbMzg7NTs3NW3ilIIb
WzM4OzU7MjU1bX5+fl5+fn5efiAgICAgIBtbMzg7NTs4MW3imIYgU2hhcmtfTW9kZSDimIYbWzM4
OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1Ozc1bSAgICAg4pSCG1swbQogICAgICAgIBtbMzg7
NTs3NW3ilJTilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilJgbWzBtCgoK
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
MjE0beKVkRtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjE0beKVkRtbMG0K
ICAgICAgICAbWzM4OzU7MjE0beKVkRtbMzg7NTsyNTVtICAvICBcICAgICAgICAgG1szODs1OzIy
MG3ina8bWzM4OzU7MjU1bSBKYXR1aCBCdWthbiBBa2hpciAgICAgICAgICAgICAbWzM4OzU7MjE0
bSDilZEbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilZEbWzM4OzU7MjU1bSA8IG8gbz4gICAgICAg
IBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gVGVyYmFrYXIgbGFsdSBUZXJiYW5nIExhZ2kgICAg
G1szODs1OzIxNG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW0gIFwv
XC8gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4
OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE0bSDilZEbWzBtCiAgICAgICAg
G1szODs1OzIxNG3ilZEbWzM4OzU7MjU1bX5+fl5+fn5efiAgICAgIBtbMzg7NTsyMjBt4piGIFBo
b2VuaXhfUmlzZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsyMTRtICAgICDilZEb
WzBtCiAgICAgICAgG1szODs1OzIxNG3ilZrilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZ0bWzBtCgoK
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
iOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgG1sxbRtbMzg7NTsyN23ilJTilojilojilojiloji
lojilojilJDilJTilojilojilojilojilojilojilIzilJjilojilojilojilojilojilojiloji
lILilojilojilIIg4pSU4pSA4pSYIOKWiOKWiOKUguKUlOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKU
mOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUghtbMG0gICggXF9fXy8gKSAgICAgICAgICAgG1sxbRtb
Mzg7NTsxNDFtIOKUlOKUgOKUgOKUgOKUgOKUgOKUmCDilJTilIDilIDilIDilIDilIDilJgg4pSU
4pSA4pSA4pSA4pSA4pSA4pSA4pSY4pSU4pSA4pSYICAgICDilJTilIDilJgg4pSU4pSA4pSA4pSA
4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KICAgICAgICAgICAgICAgG1sy
bRtbMzg7NTs2OW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAg
IOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoK
ICAgICAgICAbWzM4OzU7MTA1beKUjOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtb
MG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7
NTsxNDFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7
NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW1fX19vb29fX19v
b29fX18gICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gS2VjaWwgZGkgSGFkYXBhbiBMYW5n
aXQgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7
MjU1bSAuICBAICAuICAgICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEJlc2FyIGRhbGFt
IFJhc2EgSW5naW4gVGFodSAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt
4pSCG1szODs1OzI1NW0gIC4gICAuICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAb
WzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzEw
NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgICAqICAgICAgICAg
ICAgICAgG1szODs1OzE0MW3imIYgQ29zbW9zX1J1biDimIYbWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilJTilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilJgbWzBtCgoK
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
ICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAg
IBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtICAgLyAg
XFwgICAgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBMaWFyIHRhcGkgVGVyYXR1ciAgICAg
ICAgICAgICAbWzM4OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7MjU1
bSAgLyAvXFwgXFwgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gQWxhbSBQdW55YSBBdHVy
YW5ueWEgICAgICAgICAgG1szODs1OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWOG1sz
ODs1OzI1NW0gICAgfHwgICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3Nt
WHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzQ2beKVjhtb
MG0KICAgICAgICAbWzM4OzU7NDZt4pWOG1szODs1OzI1NW0gICBffHxfICAgICAgICAgICAgIBtb
Mzg7NTs4Mm3imIYgSnVuZ2xlX0xpZmUg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1
OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSU4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pSYG1swbQoKCg==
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
lY4bWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjIzbeKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0KICAgICAgICAb
WzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIzbeKd
rxtbMzg7NTsyNTVtIFNlcGkgeWFuZyBNZW5ndWF0a2FuICAgICAgICAgIBtbMzg7NTsyMTdt4pWO
G1swbQogICAgICAgIBtbMzg7NTsyMTdt4pWOG1szODs1OzI1NW0gIHxffF98ICAgICAgICAgG1sz
ODs1OzIyM23ina8bWzM4OzU7MjU1bSBCZXJ0YWhhbiBkaSBTZWdhbGEgTXVzaW0gICAgICAbWzM4
OzU7MjE3beKVjhtbMG0KICAgICAgICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICAgIHwgICAg
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pWOG1swbQogICAgICAgIBtbMzg7
NTsyMTdt4pWOG1szODs1OzI1NW0gICBffF8gICAgICAgICAgICAgIBtbMzg7NTsyMjNt4piGIERl
c2VydF9XYWxrIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pWOG1swbQog
ICAgICAgIBtbMzg7NTsyMTdt4pSU4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pSYG1sw
bQoKCg==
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
NW0gICggXF9fXy8gKSAgICAgG1szODs1OzE5NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tN
ZSAgICAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1szODs1OzE1OW3i
lY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE5NW3ina8bWzM4OzU7MjU1
bSBEaW5naW4geWFuZyBNZW5lbmFuZ2thbiAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAgICAg
ICAbWzM4OzU7MTU5beKVjhtbMzg7NTsyNTVtICA8ICoqID4gICAgICAgIBtbMzg7NTsxOTVt4p2v
G1szODs1OzI1NW0gSmVybmloIHNlcGVydGkgRXMgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4b
WzBtCiAgICAgICAgG1szODs1OzE1OW3ilY4bWzM4OzU7MjU1bSAgIFxcICAvICAgICAgICAbWzM4
OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAg
ICAgICAgICAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAgICAgICAbWzM4OzU7MTU5beKVjhtb
Mzg7NTsyNTVtICAgIFxcLyAgICAgICAgICAgICAbWzM4OzU7MTk1beKYhiBGcm9zdF9CaXRlIOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAgICAgICAbWzM4
OzU7MTU5beKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKUmBtbMG0KCgo=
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
4paI4paI4pWRG1swbSAgKCBcX19fLyApICAgICAbWzFtG1szODs1OzIyN20gICDilZrilZDilZ0g
ICDilZrilZDilZ0gIOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDi
lZrilZDilZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWd4pWa4pWQ4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTU1
beKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCAg4peGICDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAbWzBtCgogICAgICAgIBtb
Mzg7NTsxOTFt4pWU4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWXG1swbQogICAgICAg
IBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjdt
4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxOTFt
4pWRG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW0gICAgL18gICAgICAgICAg
G1szODs1OzIyN23ina8bWzM4OzU7MjU1bSBTdWFyYSBTZXRlbGFoIEtpbGF0ICAgICAgICAgICAb
WzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAgLyAv
ICAgICAgICAgIBtbMzg7NTsyMjdt4p2vG1szODs1OzI1NW0gQ2VwYXQsIFRlcGF0LCBNZW5nZ2Vs
ZWdhciAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAgICAgG1szODs1OzE5MW3ilZEbWzM4OzU7
MjU1bSAgL18vICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMG0K
ICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAgLyAgICAgICAgICAgICAgICAbWzM4
OzU7MjI3beKYhiBUaHVuZGVyX0JvbHQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7
MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVnRtbMG0KCgo=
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
