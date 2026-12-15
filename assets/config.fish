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
lojilojilojilojilJDilojilojilIYgIOKWiOKWiOKUhhtbMG0KICAgICAgICAgICAgG1sxbRtb
Mzg7NTs0Nm0g4pSU4pSE4pSE4pSE4pSE4pSE4pSYICAg4pSU4pSE4pSYICAg4pSU4pSE4pSE4pSE
4pSE4pSE4pSYIOKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUmOKUlOKUhOKUmCAg4pSU4pSE4pSYG1sw
bQogICAgICAgICAgICAgICAbWzJtG1szODs1OzM5beKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhCAg4peGICDilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilIQbWzBtCgogICAgICAgIBtbMzg7NTs1MW3ilIzilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilJAbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICAu
LS0tLS0uICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAg
ICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7
MjU1bSAgfG8gbyBvfCAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gU3RheSBDdXJpb3Vz
LCBTdGF5IEV0aGljYWwgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSG
G1szODs1OzI1NW0gIHwgWz5dIHwgICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEJyZWFr
IExpbWl0cywgTm90IExhd3MgICAgICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1
OzUxbeKUhhtbMzg7NTsyNTVtICAnLS0tLS0nICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1
NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7
NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtIF98X3xffF8gICAg
ICAgICAgICAbWzM4OzU7NDZt4piGIEN5YmVyX1NlY3VyaXR5IOKYhhtbMzg7NTsyNTVtICAgICAg
ICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUlOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUmBtbMG0KCg==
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
beKUhhtbMzg7NTsyNTVtICAgIF9fXyAgICAgICAgG1szODs1OzQ2beKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1swbQogICAgICAgIBtb
Mzg7NTs4Mm3ilIYbWzM4OzU7MjU1bSAgIC8gIyBcXCAgICAgICAbWzM4OzU7NDZt4p2vG1szODs1
OzI1NW0gV2l0aCBHcmVhdCBQb3dlciAgICAgICAgICAgICAgG1szODs1OzgybeKUhhtbMG0KICAg
ICAgICAbWzM4OzU7ODJt4pSGG1szODs1OzI1NW0gICBcXF9fXy8gICAgICAgG1szODs1OzQ2beKd
rxtbMzg7NTsyNTVtIENvbWVzIEdyZWF0IFJlc3BvbnNpYmlsaXR5ICAgIBtbMzg7NTs4Mm3ilIYb
WzBtCiAgICAgICAgG1szODs1OzgybeKUhhtbMzg7NTsyNTVtICAgICB8ICAgICAgICAgIBtbMzg7
NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAg
ICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAgG1szODs1OzgybeKUhhtbMzg7
NTsyNTVtICAgX198X18gICAgICAgICAgICAbWzM4OzU7MjI2beKYhiBSb290X0FjY2VzcyDimIYb
WzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1swbQogICAgICAgIBtbMzg7NTs4
Mm3ilJTilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBtCgo=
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
IBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0gICBfLi5fICAgICAgICAbWzM4OzU7MjEzbeKdrxtb
Mzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTQxbeKUghtb
MG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICAvICAqIFxcICAgICAgIBtbMzg7
NTsyMTNt4p2vG1szODs1OzI1NW0gVGhlIE93bCBOZXZlciBTbGVlcHMgICAgICAgICAgG1szODs1
OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgfCAgICApICAg
ICAgICAbWzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIENvZGUsIENvZmZlZSAmIEN1cmlvc2l0eSAg
ICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0g
IFxcXy4tJyAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBt
G1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1OzIx
OW3imIYgTmlnaHRfT3dsIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAgG1szODs1OzE0MW3i
lIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilJbilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilJobWzBtCgo=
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
OzU7NTFt4pSGG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAg
ICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Mm3ina8b
WzM4OzU7MjU1bSBCZSBFdGhpY2FsIEhhY2tpbmcgICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1sw
bQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7
ODJt4p2vG1szODs1OzI1NW0gTm90IGEgQ3JpbWluYWwgJiBFbmpveSAgICAgICAgG1szODs1OzUx
beKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAg
G1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAg
ICAgICAgICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSG
G1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMDFt4piGIFJldmVyc2VfRW5n
aW5lZXJpbmcg4piGG1szODs1OzI1NW0gICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1sz
ODs1OzUxbeKUlOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUmBtbMG0KCg==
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
ODs1OzI1NW0gIDEgMCAxICAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENy
YWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2
beKUghtbMzg7NTsyNTVtICAwIDEgMCAgICAgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBJ
a3V0aSBLZWxpbmNpIFB1dGloICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtb
Mzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgMSAwIDEgICAgICAgICAbWzM4OzU7ODJt4p2vG1szODs1
OzI1NW0gRHVuaWEgZGkgQmFsaWsgS29kZSAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAg
ICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gIDAgMSAwICAgICAgICAgG1szODs1OzIyNm3i
l4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAg
ICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0g
IH5+fn5+ICAgICAgICAgICAgIBtbMzg7NTs4Mm3imIYgTWF0cml4X01vZGUg4piGG1szODs1OzI1
NW0gICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSW4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSaG1swbQoKCg==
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
OzI1MG3ilY4bWzM4OzU7MjU1bSAgIC4tLiAgICAgICAgIBtbMzg7NTsyNTVt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyNTBt4pWOG1swbQogICAg
ICAgIBtbMzg7NTsyNTBt4pWOG1szODs1OzI1NW0gIChvIG8pICAgICAgICAbWzM4OzU7MjU1beKd
rxtbMzg7NTsyNTVtIEJlcmdlcmFrIGRhbGFtIFNlbnlhcCAgICAgICAgIBtbMzg7NTsyNTBtIOKV
jhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtICB8IE8gfCAgICAgICAgG1sz
ODs1OzI1NW3ina8bWzM4OzU7MjU1bSBUYW5wYSBKZWphaywgVGFucGEgU3VhcmEgICAgICAbWzM4
OzU7MjUwbSDilY4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilY4bWzM4OzU7MjU1bSAgfCAgIHwg
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyNTBtIOKVjhtbMG0KICAgICAgICAbWzM4
OzU7MjUwbeKVjhtbMzg7NTsyNTVtfn5efl5+Xn5+ICAgICAgG1szODs1OzI1NW3imIYgR2hvc3Rf
TW9kZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzI1MG0gICAgIOKVjhtbMG0K
ICAgICAgICAbWzM4OzU7MjUwbeKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKUmBtb
MG0KCgo=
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
ICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgW10gIFtdICAgICAgIBtbMzg7NTsyMjZt4p2v
G1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pSC
G1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIFtdW11bXSAgICAgICAgG1sz
ODs1OzIyNm3ina8bWzM4OzU7MjU1bSBNYWluIFNlcml1cywgQmVsYWphciBTZXJpdXMgICAbWzM4
OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICBbXSAgW10g
ICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gU2tvciBUaW5nZ2ksIEV0aWthIFRpbmdn
aSAgICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1
bSAgIFs+IF0gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtb
MG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE0beKUghtbMG0KICAg
ICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICBfX19fXyAgICAgICAgICAgICAbWzM4OzU7
MjI2beKYhiBQaXhlbF9QbGF5IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MjE0
beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUmBtbMG0KCgo=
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
lojila7ilojilojilojilojila4gIOKWiOKWiOKUghtbMG0KICAgICAgICAgICAbWzFtG1szODs1
OzM5beKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKUgiAgICAg4paI4paI4paI4paI4paI4pWu
ICDilojilojilojilojilojilojilojilILilojilojila3ilojilojila4g4paI4paI4pSCG1sw
bQogICAgICAgICAgIBtbMW0bWzM4OzU7MzNt4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4pSC
ICAgICDilojilojila3ilIDilIDila8gIOKWiOKWiOKVreKUgOKUgOKWiOKWiOKUguKWiOKWiOKU
guKVsOKWiOKWiOKVruKWiOKWiOKUghtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzI3beKVsOKW
iOKWiOKWiOKWiOKWiOKWiOKVreKVr+KVsOKWiOKWiOKWiOKWiOKWiOKWiOKVruKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVruKWiOKWiOKUgiAg4paI4paI4pSC4paI4paI4pSCIOKVsOKWiOKWiOKWiOKW
iOKUghtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzQ1bSDilbDilIDilIDilIDilIDilIDila8g
IOKVsOKUgOKUgOKUgOKUgOKUgOKVr+KVsOKUgOKUgOKUgOKUgOKUgOKUgOKVr+KVsOKUgOKVryAg
4pWw4pSA4pWv4pWw4pSA4pWvICDilbDilIDilIDilIDila8bWzBtCiAgICAgICAgICAgICAgIBtb
Mm0bWzM4OzU7Mzlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
ICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0K
CiAgICAgICAgG1szODs1OzM5beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtb
MG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gICAgL1xcICAgICAgICAbWzM4OzU7
NTFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsz
OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtICB+LyAgXFx+ICAgICAg
IBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgZGkgUGVybXVrYWFuICAgICAgICAgICAb
WzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgfn5+fn5+
ICAgICAgICAbWzM4OzU7NTFt4p2vG1szODs1OzI1NW0gS3VhdCBkaSBLZWRhbGFtYW4gICAgICAg
ICAgICAgG1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0g
ICB+fn4gICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBt
G1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzM5beKUghtbMG0KICAgICAg
ICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAgICAgIBtbMzg7NTs1MW3i
mIYgRGVlcF9PY2VhbiDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzM5beKUghtb
MG0KICAgICAgICAbWzM4OzU7Mzlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWv
G1swbQoKCg==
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
ODs1OzI1NW0gICAgL1xcICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBD
cmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUhhtbMG0KICAgICAgICAbWzM4OzU7
MjA4beKUhhtbMzg7NTsyNTVtICAgLyAgXFwgICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1
NW0gUGFuYXMgdGFwaSBUZXJrZW5kYWxpICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAg
ICAgG1szODs1OzIwOG3ilIYbWzM4OzU7MjU1bSAgKCAvXFwgKSAgICAgICAbWzM4OzU7MjI2beKd
rxtbMzg7NTsyNTVtIEJha2FyIFJhc2EgTWFsYXNtdSAgICAgICAgICAgIBtbMzg7NTsyMDht4pSG
G1swbQogICAgICAgIBtbMzg7NTsyMDht4pSGG1szODs1OzI1NW0gICBcXCAgLyAgICAgICAgG1sz
ODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIYb
WzM4OzU7MjU1bSAgICBcXC8gICAgICAgICAgICAgG1szODs1OzIyNm3imIYgRmlyZV9TcGlyaXQg
4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAgICAgG1sz
ODs1OzIwOG3ilJTilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBtCgoK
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
4pSCG1szODs1OzI1NW0gIFxcIHwgLyAgICAgICAbWzM4OzU7MTU5beKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAgIBtb
Mzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAtLSAqIC0tICAgICAgICAbWzM4OzU7MTU5beKdrxtbMzg7
NTsyNTVtIEtlcGFsYSBEaW5naW4sIEhhdGkgVGVuYW5nICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAvIHwgXFwgICAgICAgIBtbMzg7NTsxNTlt
4p2vG1szODs1OzI1NW0gRm9rdXMgVGFqYW0sIExvZ2lrYSBKZXJuaWggICAgG1szODs1OzgxbeKU
ghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0gICAgfCAgICAgICAgICAgG1sz
ODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1sz
ODs1OzI1NW0gICBffF8gICAgICAgICAgICAgIBtbMzg7NTsxNTlt4piGIEljZV9Gb2N1cyDimIYb
WzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAgICAgICAgG1szODs1
OzgxbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
ICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW0gICAgLi0uICAgICAgICAbWzM4OzU7MTc3beKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTM1beKU
gxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUgxtbMzg7NTsyNTVtICAuLyAgIFxcLiAgICAgIBtb
Mzg7NTsxNzdt4p2vG1szODs1OzI1NW0gRGkgQW50YXJhIEJpbnRhbmcgICAgICAgICAgICAgG1sz
ODs1OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgXFwgIG8g
IC8gICAgICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIFBlbmFzYXJhbiBUYW5wYSBCYXRhcyAg
ICAgICAgIBtbMzg7NTsxMzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1
NW0gICAnLScgICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0b
WzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzEzNW3ilIMbWzBtCiAg
ICAgICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1
OzE3N23imIYgR2FsYXh5X1J1biDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzEz
NW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilJfilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilJsbWzBtCgoK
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
lZDilZDilojilojilZXilojilojilIIbWzBtCiAgICAgG1sxbRtbMzg7NTsxNjht4paI4paI4paI
4paI4paI4paI4paI4pWV4paI4paI4paI4paI4paI4paI4paI4pSC4paI4paI4pWS4paI4paI4paI
4paI4pWS4paI4paI4pSC4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4paI4paI4paI4paI4pWS
4pWb4paI4paI4paI4paI4paI4paI4paI4pSC4paI4paI4pSCG1swbQogICAgIBtbMW0bWzM4OzU7
MTMybeKVmOKVkOKVkOKVkOKVkOKWiOKWiOKUguKWiOKWiOKVkuKVkOKVkOKWiOKWiOKUguKWiOKW
iOKUguKVmOKWiOKWiOKVkuKVm+KWiOKWiOKUguKWiOKWiOKUgiAgIOKWiOKWiOKUguKWiOKWiOKV
kuKVkOKVkOKWiOKWiOKVleKWiOKWiOKVkuKVkOKVkOKWiOKWiOKUguKWiOKWiOKUghtbMG0KICAg
ICAbWzFtG1szODs1Ozk2beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUguKWiOKWiOKUgiAg4paI4paI
4pSC4paI4paI4pSCIOKVmOKVkOKVmyDilojilojilILilZjilojilojilojilojilojilojilZLi
lZvilojilojilIIgIOKWiOKWiOKUguKWiOKWiOKUgiAg4paI4paI4pSC4paI4paI4pSCG1swbQog
ICAgIBtbMW0bWzM4OzU7MjA0beKVmOKVkOKVkOKVkOKVkOKVkOKVkOKVm+KVmOKVkOKVmyAg4pWY
4pWQ4pWb4pWY4pWQ4pWbICAgICDilZjilZDilZsg4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWbIOKVmOKV
kOKVmyAg4pWY4pWQ4pWb4pWY4pWQ4pWbICDilZjilZDilZvilZjilZDilZsbWzBtCiAgICAgICAg
ICAgICAgIBtbMm0bWzM4OzU7MTY4beKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkCAg4peGICDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZAbWzBtCgogICAgICAgIBtbMzg7NTsxNjht4pWS4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWVG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW0gICBfX18gICAg
ICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAg
ICAgICAbWzM4OzU7MTY4beKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKUghtbMzg7NTsyNTVt
ICAvbyBvXCAgICAgICAgG1szODs1OzIxMG3ina8bWzM4OzU7MjU1bSBEaXNpcGxpbiBhZGFsYWgg
U2VuamF0YSAgICAgICAbWzM4OzU7MTY4bSDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIb
WzM4OzU7MjU1bSAgXF89Xy8gICAgICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gU2FiYXIg
YWRhbGFoIEtla3VhdGFuICAgICAgICAgG1szODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtbMzg7
NTsxNjht4pSCG1szODs1OzI1NW0gICB8IHwgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsy
NTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4
OzU7MTY4bSDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bV9fX29vb19f
XyAgICAgIBtbMzg7NTsyMTBt4piGIFNhbXVyYWlfV2F5IOKYhhtbMzg7NTsyNTVtICAgICAgICAg
ICAgIBtbMzg7NTsxNjhtICAgICDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilZjilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
lZcbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bSAgIF9fXyAgICAgICAgIBtb
Mzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtb
Mzg7NTsxNzht4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWRG1szODs1OzI1NW0gIC9vIG9c
ICAgICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFBldGEgZGkgVGFuZ2FuLCBBbmdpbiBk
aSBMYXlhchtbMzg7NTsxNzhtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsy
NTVtICBcX15fLyAgICAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYXJ0YSBLYXJ1biBC
ZXJuYW1hIElsbXUgICAgICAbWzM4OzU7MTc4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3i
lZEbWzM4OzU7MjU1bSAgIHwgfCAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sx
bUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNzht
IOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsyNTVtX19fb29vX19fICAgICAg
G1szODs1OzIyMG3imIYgUGlyYXRlX0xpZmUg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1sz
ODs1OzE3OG0gICAgIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVmuKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KCgo=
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
WzM4OzU7MjU1bSAgW19fX10gICAgICAgIBtbMzg7NTs4Nm3ina8bWzM4OzU7MjU1bSBIYWxsbywg
Q3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzQ0beKUghtbMG0KICAgICAgICAbWzM4OzU7
NDRt4pSCG1szODs1OzI1NW0gIHxvIG98ICAgICAgICAbWzM4OzU7ODZt4p2vG1szODs1OzI1NW0g
TG9naWthIGRpIEF0YXMgU2VnYWxhbnlhICAgICAgG1szODs1OzQ0bSDilIIbWzBtCiAgICAgICAg
G1szODs1OzQ0beKUghtbMzg7NTsyNTVtICB8IF8gfCAgICAgICAgG1szODs1Ozg2beKdrxtbMzg7
NTsyNTVtIFByZXNpc2kgVGFucGEgTGVsYWggICAgICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQog
ICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgfF9fX3wgICAgICAgIBtbMzg7NTsyMjZt
4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAg
ICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1
bV9fX3xffF9fXyAgICAgIBtbMzg7NTs4Nm3imIYgUm9ib3RfTW9kZSDimIYbWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgG1szODs1OzQ0bSAgICAg4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilZji
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
ICDilojilojilIIbWzBtCiAgICAgICAbWzFtG1szODs1OzIwMm3ilojilojilIIgIOKWiOKWiOKU
guKWiOKWiOKWiOKWiOKWiOKWiOKUjuKUmuKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUguKWiOKWiOKU
giAg4paI4paI4paI4pSS4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4pSO4paI4paI4pSSIOKW
iOKWiOKUghtbMG0KICAgICAgIBtbMW0bWzM4OzU7MTk2beKWiOKWiOKUgiAg4paI4paI4pSC4paI
4paI4pSO4pSB4pSB4paI4paI4pSS4paI4paI4pSO4pSB4pSB4paI4paI4pSC4paI4paI4pSCICAg
4paI4paI4pSC4paI4paI4pSCICAg4paI4paI4pSC4paI4paI4pSC4pSW4paI4paI4pSS4paI4paI
4pSCG1swbQogICAgICAgG1sxbRtbMzg7NTsxNjBt4paI4paI4paI4paI4paI4paI4pSO4pSa4paI
4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUguKUluKWiOKWiOKWiOKWiOKWiOKW
iOKUjuKUmuKUluKWiOKWiOKWiOKWiOKWiOKWiOKUjuKUmuKWiOKWiOKUgiDilJbilojilojiloji
lojilIIbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilJbilIHilIHilIHilIHilIHilJog4pSW
4pSB4pSaICDilJbilIHilJrilJbilIHilJogIOKUluKUgeKUmiDilJbilIHilIHilIHilIHilIHi
lJogIOKUluKUgeKUgeKUgeKUgeKUgeKUmiDilJbilIHilJogIOKUluKUgeKUgeKUgeKUmhtbMG0K
ICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMDJt4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSBICDil4YgIOKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgRtbMG0KCiAgICAgICAgG1szODs1OzIwMm3ilI7ilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilJIbWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAg
L1xfL1wgICAgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAg
ICAgICAgICAgICAgIBtbMzg7NTsyMDJt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDJt4pSCG1sz
ODs1OzI1NW0gKCBvLm8gKSAgICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEtla3VhdGFu
IGRlbmdhbiBLZW5kYWxpICAgICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAgICAbWzM4OzU7
MjAybeKUghtbMzg7NTsyNTVtICA+IF4gPCAgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1
bSBUZXJiYW5nIExlYmloIFRpbmdnaSAgICAgICAgICAbWzM4OzU7MjAybSDilIIbWzBtCiAgICAg
ICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAvfCAgIHxcICAgICAgIBtbMzg7NTsyMjZt4peG
G1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7NTsyNTVt
X19fb29vX19fICAgICAgG1szODs1OzIxNG3imIYgRHJhZ29uX0hlYXJ0IOKYhhtbMzg7NTsyNTVt
ICAgICAgICAgICAgG1szODs1OzIwMm0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKU
luKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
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
giAg4paI4paI4pSCG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzMzbeKVsOKWiOKW
iOKVriDilojilojila3ila/ilojilojilIIgICDilojilojilILilojilojilILilojilojilIIg
IOKWiOKWiOKUghtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1N20g4pWw4paI4paI
4paI4paI4pWt4pWvIOKVsOKWiOKWiOKWiOKWiOKWiOKWiOKVreKVr+KWiOKWiOKUguKWiOKWiOKW
iOKWiOKWiOKWiOKVreKVrxtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNDFtICDi
lbDilIDilIDilIDila8gICDilbDilIDilIDilIDilIDilIDila8g4pWw4pSA4pWv4pWw4pSA4pSA
4pSA4pSA4pSA4pWvIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKV
reKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTA1
beKUghtbMzg7NTsyNTVtICAgLi0uICAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBI
YWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAg
G1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgLyAgIFxcICAgICAgICAbWzM4OzU7MTQxbeKdrxtb
Mzg7NTsyNTVtIFN1bnlpIHRhcGkgUGVudWggQXJ0aSAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIHwgQCB8ICAgICAgICAgG1szODs1
OzE0MW3ina8bWzM4OzU7MjU1bSBLb3NvbmcgQnVrYW4gQmVyYXJ0aSBIaWxhbmcgICAbWzM4OzU7
MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcXCAgIC8gICAg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVt
ICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsx
MDVt4pSCG1szODs1OzI1NW0gICAnLScgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4piGIFZvaWRf
U3BhY2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAg
ICAgIBtbMzg7NTsxMDVt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoK
Cg==
' | base64 -d > ~/.config/morphshell
        case 16 # NEON
            set theme_name NEON
            set accent ff5fff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIwMW3CtyDCtyDCtyAgOjogIENBSEFZQSBORU9O
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4paI
4pSTICAg4paI4paI4pST4paI4paI4paI4paI4paI4paI4paI4pSTIOKWiOKWiOKWiOKWiOKWiOKW
iOKUkyDilojilojilojilJMgICDilojilojilJMbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxNjVt4paI4paI4paI4paI4pSTICDilojilojilIPilojilojilI/ilIHilIHilIHilIHilJvi
lojilojilI/ilIHilIHilIHilojilojilJPilojilojilojilojilJMgIOKWiOKWiOKUgxtbMG0K
ICAgICAgICAgICAgICAbWzFtG1szODs1OzEyOW3ilojilojilI/ilojilojilJMg4paI4paI4pSD
4paI4paI4paI4paI4paI4pSTICDilojilojilIMgICDilojilojilIPilojilojilI/ilojiloji
lJMg4paI4paI4pSDG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7OTNt4paI4paI4pSD4pSX
4paI4paI4pST4paI4paI4pSD4paI4paI4pSP4pSB4pSB4pSbICDilojilojilIMgICDilojiloji
lIPilojilojilIPilJfilojilojilJPilojilojilIMbWzBtCiAgICAgICAgICAgICAgG1sxbRtb
Mzg7NTs1MW3ilojilojilIMg4pSX4paI4paI4paI4paI4pSD4paI4paI4paI4paI4paI4paI4paI
4pST4pSX4paI4paI4paI4paI4paI4paI4pSP4pSb4paI4paI4pSDIOKUl+KWiOKWiOKWiOKWiOKU
gxtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIwMW3ilJfilIHilJsgIOKUl+KUgeKUgeKU
geKUm+KUl+KUgeKUgeKUgeKUgeKUgeKUgeKUmyDilJfilIHilIHilIHilIHilIHilJsg4pSX4pSB
4pSbICDilJfilIHilIHilIHilJsbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTI5beKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgSAg4peGICDilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIEbWzBtCgogICAgICAgIBtbMzg7
NTsxNjVt4pSP4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAgICAgIBtb
Mzg7NTsxNjVt4pSDG1szODs1OzI1NW0gIC9cXC9cXC9cXCAgICAbWzM4OzU7MjAxbeKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0K
ICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtICBcXC9cXC9cXC8gICAgIBtbMzg7NTsy
MDFt4p2vG1szODs1OzI1NW0gVGVyYW5nIGRpIFRlbmdhaCBNYWxhbSAgICAgICAgG1szODs1OzE2
NW3ilIMbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgL1xcL1xcL1xcICAg
ICAbWzM4OzU7MjAxbeKdrxtbMzg7NTsyNTVtIFdhcm5hIHlhbmcgQmVyYW5pIEhpZHVwICAgICAg
IBtbMzg7NTsxNjVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxNjVt4pSDG1szODs1OzI1NW0gIFxc
L1xcL1xcLyAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE2NW3ilIMbWzBtCiAgICAgICAg
G1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgLS0tLS0tICAgICAgICAgICAgG1szODs1OzIwMW3i
mIYgTmVvbl9MaWdodHMg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzE2NW3ilIMb
WzBtCiAgICAgICAgG1szODs1OzE2NW3ilJfilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lJsbWzBtCgoK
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
4pWQ4paI4paI4pWV4paI4paI4paI4paI4pWVIOKWiOKWiOKWiOKWiOKUghtbMG0KICAgICAgICAg
IBtbMW0bWzM4OzU7NjNt4paI4paI4paI4paI4paI4paI4paI4pWVICAg4paI4paI4pSCICAg4paI
4paI4pSCICAg4paI4paI4pSC4paI4paI4paI4paI4paI4paI4pWS4pWb4paI4paI4pWS4paI4paI
4paI4paI4pWS4paI4paI4pSCG1swbQogICAgICAgICAgG1sxbRtbMzg7NTs1N23ilZjilZDilZDi
lZDilZDilojilojilIIgICDilojilojilIIgICDilojilojilIIgICDilojilojilILilojiloji
lZLilZDilZDilojilojilZXilojilojilILilZjilojilojilZLilZvilojilojilIIbWzBtCiAg
ICAgICAgICAbWzFtG1szODs1OzUxbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKUgiAgIOKWiOKWiOKU
giAgIOKVmOKWiOKWiOKWiOKWiOKWiOKWiOKVkuKVm+KWiOKWiOKUgiAg4paI4paI4pSC4paI4paI
4pSCIOKVmOKVkOKVmyDilojilojilIIbWzBtCiAgICAgICAgICAbWzFtG1szODs1Ozc1beKVmOKV
kOKVkOKVkOKVkOKVkOKVkOKVmyAgIOKVmOKVkOKVmyAgICDilZjilZDilZDilZDilZDilZDilZsg
4pWY4pWQ4pWbICDilZjilZDilZvilZjilZDilZsgICAgIOKVmOKVkOKVmxtbMG0KICAgICAgICAg
ICAgICAgG1sybRtbMzg7NTs2M23ilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZAgIOKXhiAg4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQG1swbQoKICAgICAgICAbWzM4OzU7Njlt4pWS4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWVG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAgIC4tLiAgICAgICAg
IBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAg
G1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW0gICggICAp
ICAgICAgICAgG1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIFRlbmFuZyBTZWJlbHVtIFBldGlyICAg
ICAgICAgIBtbMzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVt
ICAgJy0nICAgICAgICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBLdWF0IE1lbmdoYWRhcGkg
QW5naW4gICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4
OzU7MjU1bSAgLyAvIC8gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21Y
dGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7Njlt4pSCG1sw
bQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAvIC8gLyAgICAgICAgICAgICAgG1sz
ODs1Ozc1beKYhiBTdG9ybV9SaWRlciDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7
Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilZjilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZsbWzBtCgoK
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
4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUghtbMG0KICAgICAgICAgICAbWzFt
G1szODs1OzE4OW3ilbDilIDilIDilIDilIDilIDilIDila8g4pWw4pSA4pSA4pSA4pSA4pSA4pWv
IOKVsOKUgOKVryAg4pWw4pSA4pSA4pSA4pWv4pWw4pSA4pWvICDilbDilIDila/ilbDilIDila8g
IOKVsOKUgOKVrxtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE1M23ila3i
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzE1M23i
lIIbWzM4OzU7MjU1bSAgICBfLi4gICAgICAgIBtbMzg7NTsxODlt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxNTNt4pSCG1szODs1OzI1NW0gIC4nICBcXCAgICAgICAgG1szODs1OzE4OW3ina8bWzM4
OzU7MjU1bSBMZW1idXQgdGFwaSBQYXN0aSAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtICB8ICAgICkgICAgICAgIBtbMzg7NTsx
ODlt4p2vG1szODs1OzI1NW0gQmVyc2luYXIgVGFucGEgQmVyaXNpayAgICAgICAgG1szODs1OzE1
M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgJy4gIC8gICAgICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTUz
beKUghtbMzg7NTsyNTVtICAgICctJyAgICAgICAgICAgICAbWzM4OzU7MTg5beKYhiBMdW5hcl9H
bG93IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTUzbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
4paI4pSCICDilojilojilILilojilojilIIgIOKWiOKWiOKUghtbMG0KICAgICAgICAgICAgG1sx
bRtbMzg7NTsyMjZt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKUgOKUgOKU
mCDilJTilIDilIDilIDilIDilIDilIDilJjilJTilIDilJggIOKUlOKUgOKUmOKUlOKUgOKUmCAg
4pSU4pSA4pSYG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjIwbeKUjOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKU
ghtbMzg7NTsyNTVtICBcXCB8IC8gICAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAtLSBPIC0tICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7
NTsyNTVtIFRlcmJpdCBkYW4gQmVyc2luYXIgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsyMjBt4pSCG1szODs1OzI1NW0gIC8gfCBcXCAgICAgICAgG1szODs1OzIy
Nm3ina8bWzM4OzU7MjU1bSBIYW5nYXQgdW50dWsgU2VtdWEgICAgICAgICAgICAbWzM4OzU7MjIw
beKUghtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtICAgLi4uICAgICAgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt
4pSCG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAgICAgIBtbMzg7NTsyMjZt4piGIFNvbGFyX1Bv
d2VyIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAg
IBtbMzg7NTsyMjBt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoKCg==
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
ICAgIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAg
ICAgICAgICAgICAbWzFtG1szODs1OzE1NG0gIOKVmuKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWd4pWa
4pWQ4pWdICAgICDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnRtb
MG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Mm3ilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZAgIOKXhiAg4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQG1swbQoKICAgICAgICAbWzM4OzU7MTE4beKVlOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAgICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVt
ICAgX19fICAgICAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAg
ICAgICAgICAgICAgICAgG1szODs1OzExOG3ilZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZEb
WzM4OzU7MjU1bSAgLyBvIFwgICAgICAgIBtbMzg7NTsxNTRt4p2vG1szODs1OzI1NW0gRGlhbSwg
Q2VwYXQsIFRlcGF0ICAgICAgICAgICAgG1szODs1OzExOG0g4pWRG1swbQogICAgICAgIBtbMzg7
NTsxMTht4pWRG1szODs1OzI1NW0gIFxfX18vICAgICAgICAbWzM4OzU7MTU0beKdrxtbMzg7NTsy
NTVtIEphbmdhbiBHYW5nZ3UgeWFuZyBUZW5hbmcgICAgIBtbMzg7NTsxMThtIOKVkRtbMG0KICAg
ICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVtICAgfn5+ICAgICAgICAgG1szODs1OzIyNm3i
l4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAg
ICAgICAgG1szODs1OzExOG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxMTht4pWRG1szODs1OzI1
NW1+fl5+fn5efn4gICAgICAbWzM4OzU7MTU0beKYhiBWaXBlcl9TdHJpa2Ug4piGG1szODs1OzI1
NW0gICAgICAgICAgICAbWzM4OzU7MTE4bSAgICAg4pWRG1swbQogICAgICAgIBtbMzg7NTsxMTht
4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQoKCg==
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
MjU1bSAgL1xcIC9cXCAgICAgIBtbMzg7NTsxNTJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNr
TWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQogICAgICAgIBtbMzg7NTsxNDZt
4pSDG1szODs1OzI1NW0gIChvIG8pICAgICAgICAgG1szODs1OzE1Mm3ina8bWzM4OzU7MjU1bSBT
ZXRpYSBwYWRhIEthd2FuYW4gICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAb
WzM4OzU7MTQ2beKUgxtbMzg7NTsyNTVtICAgXFxfLyAgICAgICAgIBtbMzg7NTsxNTJt4p2vG1sz
ODs1OzI1NW0gQmVyYW5pIEJlcmphbGFuIFNlbmRpcmkgICAgICAgG1szODs1OzE0Nm3ilIMbWzBt
CiAgICAgICAgG1szODs1OzE0Nm3ilIMbWzM4OzU7MjU1bSAgLyAgIFxcICAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMzg7
NTsyNTVtICB+fn5+fiAgICAgICAgICAgICAbWzM4OzU7MTUybeKYhiBXb2xmX1BhY2sg4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAbWzM4OzU7
MTQ2beKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmxtbMG0KCgo=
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
j+KUm+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKUk+KWiOKWiOKUgyAg4paI4paI4pSDG1swbQogICAg
ICAgICAgICAgIBtbMW0bWzM4OzU7MjE0bSAgIOKUl+KUgeKUmyAgIOKUl+KUgeKUmyDilJfilIHi
lIHilIHilIHilIHilJsg4pSX4pSB4pSB4pSB4pSB4pSB4pSB4pSb4pSX4pSB4pSbICDilJfilIHi
lJsbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTcybeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgSAg4peGICDilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIEbWzBtCgogICAgICAgIBtbMzg7NTsyMDht4pSP4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1
OzI1NW0gIC9cXy9cICAgICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFj
a01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUgxtbMG0KICAgICAgICAbWzM4OzU7MjA4
beKUgxtbMzg7NTsyNTVtICggby5vICkgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBC
ZWxhbmcgQnVrYW4gU2VrYWRhciBDb3JhayAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAgICAgICAg
G1szODs1OzIwOG3ilIMbWzM4OzU7MjU1bSAgPSBeID0gICAgICAgIBtbMzg7NTsyMTRt4p2vG1sz
ODs1OzI1NW0gR2FnYWggVGFucGEgUGFtZXIgICAgICAgICAgICAgG1szODs1OzIwOG0g4pSDG1sw
bQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1OzI1NW0gL3wgICB8XCAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIMbWzM4
OzU7MjU1bV9fX29vb19fXyAgICAgIBtbMzg7NTsyMTRt4piGIFRpZ2VyX0hlYXJ0IOKYhhtbMzg7
NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMDhtICAgICDilIMbWzBtCiAgICAgICAgG1szODs1
OzIwOG3ilJfilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJsbWzBtCgoK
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
4pSCG1szODs1OzI1NW0gICAvXCAgICAgICAgICAbWzM4OzU7ODFt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs3NW3ilIIbWzBtCiAgICAgICAgG1sz
ODs1Ozc1beKUghtbMzg7NTsyNTVtICAvICBcICAgICAgICAgG1szODs1OzgxbeKdrxtbMzg7NTsy
NTVtIFRlcnVzIEJlcmdlcmFrIE1hanUgICAgICAgICAgIBtbMzg7NTs3NW0g4pSCG1swbQogICAg
ICAgIBtbMzg7NTs3NW3ilIIbWzM4OzU7MjU1bSA8IG8gICkgICAgICAgIBtbMzg7NTs4MW3ina8b
WzM4OzU7MjU1bSBGb2t1cyBwYWRhIFR1anVhbiAgICAgICAgICAgICAbWzM4OzU7NzVtIOKUghtb
MG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gIFxfXy8gICAgICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7NzVtIOKUghtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1
OzI1NW1+fn5efn5+Xn4gICAgICAbWzM4OzU7ODFt4piGIFNoYXJrX01vZGUg4piGG1szODs1OzI1
NW0gICAgICAgICAgICAgIBtbMzg7NTs3NW0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7NzVt
4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoKCg==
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
MjE0beKVkRtbMzg7NTsyNTVtICAgL1wgICAgICAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIxNG3ilZEbWzBtCiAgICAg
ICAgG1szODs1OzIxNG3ilZEbWzM4OzU7MjU1bSAgLyAgXCAgICAgICAgIBtbMzg7NTsyMjBt4p2v
G1szODs1OzI1NW0gSmF0dWggQnVrYW4gQWtoaXIgICAgICAgICAgICAgG1szODs1OzIxNG0g4pWR
G1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW0gPCBvIG8+ICAgICAgICAbWzM4
OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFRlcmJha2FyIGxhbHUgVGVyYmFuZyBMYWdpICAgIBtbMzg7
NTsyMTRtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVkRtbMzg7NTsyNTVtICBcL1wvICAg
ICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1
NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIxNG0g4pWRG1swbQogICAgICAgIBtbMzg7
NTsyMTRt4pWRG1szODs1OzI1NW1+fn5efn5+Xn4gICAgICAbWzM4OzU7MjIwbeKYhiBQaG9lbml4
X1Jpc2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjE0bSAgICAg4pWRG1swbQog
ICAgICAgIBtbMzg7NTsyMTRt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1sw
bQoKCg==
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
iOKWiOKUghtbMG0KICAgICAgG1sxbRtbMzg7NTsyN23ilJTilojilojilojilojilojilojilJDi
lJTilojilojilojilojilojilojilIzilJjilojilojilojilojilojilojilojilILilojiloji
lIIg4pSU4pSA4pSYIOKWiOKWiOKUguKUlOKWiOKWiOKWiOKWiOKWiOKWiOKUjOKUmOKWiOKWiOKW
iOKWiOKWiOKWiOKWiOKUghtbMG0KICAgICAgG1sxbRtbMzg7NTsxNDFtIOKUlOKUgOKUgOKUgOKU
gOKUgOKUmCDilJTilIDilIDilIDilIDilIDilJgg4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSY4pSU
4pSA4pSYICAgICDilJTilIDilJgg4pSU4pSA4pSA4pSA4pSA4pSA4pSYIOKUlOKUgOKUgOKUgOKU
gOKUgOKUgOKUmBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKUjOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgICAbWzM4OzU7MTA1beKU
ghtbMzg7NTsyNTVtICAgICogICAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgLiAgIC4gICAgICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7
NTsyNTVtIEtlY2lsIGRpIEhhZGFwYW4gTGFuZ2l0ICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gLiAgQCAgLiAgICAgICAgG1szODs1OzE0
MW3ina8bWzM4OzU7MjU1bSBCZXNhciBkYWxhbSBSYXNhIEluZ2luIFRhaHUgICAbWzM4OzU7MTA1
beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAuICAgLiAgICAgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt
4pSCG1szODs1OzI1NW0gICAgKiAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4piGIENvc21vc19S
dW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAg
IBtbMzg7NTsxMDVt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoKCg==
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
lJAbWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtICAgIC9cXCAgICAgICAgG1sz
ODs1OzgybeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4
OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7MjU1bSAgIC8gIFxcICAg
ICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gTGlhciB0YXBpIFRlcmF0dXIgICAgICAgICAg
ICAgG1szODs1OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWOG1szODs1OzI1NW0gIC8g
L1xcIFxcICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEFsYW0gUHVueWEgQXR1cmFubnlh
ICAgICAgICAgIBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsy
NTVtICAgIHx8ICAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFN
G1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilY4bWzBtCiAg
ICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtICAgX3x8XyAgICAgICAgICAgICAbWzM4OzU7
ODJt4piGIEp1bmdsZV9MaWZlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTs0Nm3i
lY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKUmBtbMG0KCgo=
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
lY4bWzM4OzU7MjU1bSAgICB8ICAgICAgICAgIBtbMzg7NTsyMjNt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pWOG1swbQogICAgICAgIBtb
Mzg7NTsyMTdt4pWOG1szODs1OzI1NW0gIHwgfCB8ICAgICAgICAgG1szODs1OzIyM23ina8bWzM4
OzU7MjU1bSBTZXBpIHlhbmcgTWVuZ3VhdGthbiAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0K
ICAgICAgICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICB8X3xffCAgICAgICAgIBtbMzg7NTsy
MjNt4p2vG1szODs1OzI1NW0gQmVydGFoYW4gZGkgU2VnYWxhIE11c2ltICAgICAgG1szODs1OzIx
N23ilY4bWzBtCiAgICAgICAgG1szODs1OzIxN23ilY4bWzM4OzU7MjU1bSAgICB8ICAgICAgICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0KICAgICAgICAbWzM4OzU7MjE3
beKVjhtbMzg7NTsyNTVtICAgX3xfICAgICAgICAgICAgICAbWzM4OzU7MjIzbeKYhiBEZXNlcnRf
V2FsayDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0KICAgICAg
ICAbWzM4OzU7MjE3beKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKUmBtbMG0KCgo=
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
NW0gICAgL1xcICAgICAgICAbWzM4OzU7MTk1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01l
ICAgICAgICAgICAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAgICAgICAbWzM4OzU7MTU5beKV
jhtbMzg7NTsyNTVtICAgLyAgXFwgICAgICAgIBtbMzg7NTsxOTVt4p2vG1szODs1OzI1NW0gRGlu
Z2luIHlhbmcgTWVuZW5hbmdrYW4gICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1sz
ODs1OzE1OW3ilY4bWzM4OzU7MjU1bSAgPCAqKiA+ICAgICAgICAbWzM4OzU7MTk1beKdrxtbMzg7
NTsyNTVtIEplcm5paCBzZXBlcnRpIEVzICAgICAgICAgICAgIBtbMzg7NTsxNTlt4pWOG1swbQog
ICAgICAgIBtbMzg7NTsxNTlt4pWOG1szODs1OzI1NW0gICBcXCAgLyAgICAgICAgG1szODs1OzIy
Nm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAg
ICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1szODs1OzE1OW3ilY4bWzM4OzU7
MjU1bSAgICBcXC8gICAgICAgICAgICAgG1szODs1OzE5NW3imIYgRnJvc3RfQml0ZSDimIYbWzM4
OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1szODs1OzE1
OW3ilJTilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJgbWzBtCgoK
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
4paI4paI4pWRG1swbQogICAbWzFtG1szODs1OzIyN20gICDilZrilZDilZ0gICDilZrilZDilZ0g
IOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZDilZDi
lZ3ilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWd
ICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTU1beKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkCAg4peGICDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZAbWzBtCgogICAgICAgIBtbMzg7NTsxOTFt4pWU
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWXG1swbQogICAgICAgIBtbMzg7NTsxOTFt
4pWRG1szODs1OzI1NW0gICAgIC8gICAgICAgICAbWzM4OzU7MjI3beKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAb
WzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAgIC9fICAgICAgICAgIBtbMzg7NTsyMjdt4p2vG1sz
ODs1OzI1NW0gU3VhcmEgU2V0ZWxhaCBLaWxhdCAgICAgICAgICAgG1szODs1OzE5MW3ilZEbWzBt
CiAgICAgICAgG1szODs1OzE5MW3ilZEbWzM4OzU7MjU1bSAgIC8gLyAgICAgICAgICAbWzM4OzU7
MjI3beKdrxtbMzg7NTsyNTVtIENlcGF0LCBUZXBhdCwgTWVuZ2dlbGVnYXIgICAgIBtbMzg7NTsx
OTFt4pWRG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW0gIC9fLyAgICAgICAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0g
ICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAgICAgG1szODs1OzE5
MW3ilZEbWzM4OzU7MjU1bSAgIC8gICAgICAgICAgICAgICAgG1szODs1OzIyN23imIYgVGh1bmRl
cl9Cb2x0IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAg
ICAgG1szODs1OzE5MW3ilZrilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZ0bWzBtCgoK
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
