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
ICAgICAgICAgIBtbMW0bWzM4OzU7NDZtIOKUlOKUhOKUhOKUhOKUhOKUhOKUmCAgIOKUlOKUhOKU
mCAgIOKUlOKUhOKUhOKUhOKUhOKUhOKUmCDilJTilITilITilITilITilITilITilJjilJTilITi
lJggIOKUlOKUhOKUmBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTszOW3ilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilIQgIOKXhiAg4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSEG1swbQoKICAgICAgICAbWzM4OzU7NTFt4pSM
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSQG1swbQogICAgICAgIBtbMzg7NTs1MW3i
lIYbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtb
Mzg7NTs1MW3ilIYbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgG1szODs1Ozgy
beKdrxtbMzg7NTsyNTVtIFN0YXkgQ3VyaW91cywgU3RheSBFdGhpY2FsICAgIBtbMzg7NTs1MW3i
lIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICB8IFs+XSB8ICAgICAgIBtb
Mzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBCcmVhayBMaW1pdHMsIE5vdCBMYXdzICAgICAgICAbWzM4
OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgJy0tLS0tJyAg
ICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1
bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1
MW3ilIYbWzM4OzU7MjU1bSBffF98X3xfICAgICAgICAgICAgG1szODs1OzQ2beKYhiBDeWJlcl9T
ZWN1cml0eSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAg
IBtbMzg7NTs1MW3ilJTilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBtCgo=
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
beKUhhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgICAbWzM4OzU7NDZt4p2vG1szODs1OzI1NW0g
SGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAg
G1szODs1OzgybeKUhhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgICAbWzM4OzU7
NDZt4p2vG1szODs1OzI1NW0gV2l0aCBHcmVhdCBQb3dlciAgICAgICAgICAgICAgG1szODs1Ozgy
beKUhhtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSGG1szODs1OzI1NW0gICBcXF9fXy8gICAgICAg
G1szODs1OzQ2beKdrxtbMzg7NTsyNTVtIENvbWVzIEdyZWF0IFJlc3BvbnNpYmlsaXR5ICAgIBtb
Mzg7NTs4Mm3ilIYbWzBtCiAgICAgICAgG1szODs1OzgybeKUhhtbMzg7NTsyNTVtICAgICB8ICAg
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAgICAgG1szODs1
OzgybeKUhhtbMzg7NTsyNTVtICAgX198X18gICAgICAgICAgICAbWzM4OzU7MjI2beKYhiBSb290
X0FjY2VzcyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1swbQogICAg
ICAgIBtbMzg7NTs4Mm3ilJTilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBtCgo=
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
IBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1
OzIxM23ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1
OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgLyAgKiBcXCAg
ICAgICAbWzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIFRoZSBPd2wgTmV2ZXIgU2xlZXBzICAgICAg
ICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0g
IHwgICAgKSAgICAgICAgG1szODs1OzIxM23ina8bWzM4OzU7MjU1bSBDb2RlLCBDb2ZmZWUgJiBD
dXJpb3NpdHkgICAgICAbWzM4OzU7MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtb
Mzg7NTsyNTVtICBcXF8uLScgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdz
bVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4pSC
G1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAgICAg
IBtbMzg7NTsyMTlt4piGIE5pZ2h0X093bCDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtb
Mzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSW4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSaG1swbQoK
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
OzU7NTFt4pSGG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1OzgybeKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSG
G1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4
OzU7ODJt4p2vG1szODs1OzI1NW0gQmUgRXRoaWNhbCBIYWNraW5nICAgICAgICAgICAgG1szODs1
OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gIFwvIDYgNiBcLyAg
ICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIE5vdCBhIENyaW1pbmFsICYgRW5qb3kgICAgICAg
IBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1sz
ODs1OzUxbeKUhhtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjAxbeKYhiBS
ZXZlcnNlX0VuZ2luZWVyaW5nIOKYhhtbMzg7NTsyNTVtICAgICAbWzM4OzU7NTFt4pSGG1swbQog
ICAgICAgIBtbMzg7NTs1MW3ilJTilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBt
Cgo=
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
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVt
IEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAg
IBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgMCAxIDAgICAgICAgICAbWzM4OzU7ODJt4p2vG1sz
ODs1OzI1NW0gSWt1dGkgS2VsaW5jaSBQdXRpaCAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0K
ICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gIDEgMCAxICAgICAgICAgG1szODs1Ozgy
beKdrxtbMzg7NTsyNTVtIER1bmlhIGRpIEJhbGlrIEtvZGUgICAgICAgICAgIBtbMzg7NTs0Nm3i
lIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAwIDEgMCAgICAgICAgIBtb
Mzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtb
Mzg7NTsyNTVtICB+fn5+fiAgICAgICAgICAgICAbWzM4OzU7ODJt4piGIE1hdHJpeF9Nb2RlIOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1
OzQ2beKUluKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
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
OzI1MG3ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4OzU7MjU1beKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjUwbeKV
jhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtICAobyBvKSAgICAgICAgG1sz
ODs1OzI1NW3ina8bWzM4OzU7MjU1bSBCZXJnZXJhayBkYWxhbSBTZW55YXAgICAgICAgICAbWzM4
OzU7MjUwbSDilY4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilY4bWzM4OzU7MjU1bSAgfCBPIHwg
ICAgICAgIBtbMzg7NTsyNTVt4p2vG1szODs1OzI1NW0gVGFucGEgSmVqYWssIFRhbnBhIFN1YXJh
ICAgICAgG1szODs1OzI1MG0g4pWOG1swbQogICAgICAgIBtbMzg7NTsyNTBt4pWOG1szODs1OzI1
NW0gIHwgICB8ICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtb
MG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjUwbSDilY4bWzBtCiAg
ICAgICAgG1szODs1OzI1MG3ilY4bWzM4OzU7MjU1bX5+Xn5efl5+fiAgICAgIBtbMzg7NTsyNTVt
4piGIEdob3N0X01vZGUg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsyNTBtICAg
ICDilY4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilJTilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilJgbWzBtCgoK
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
ICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4
OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4
OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICBbXVtdW10g
ICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gTWFpbiBTZXJpdXMsIEJlbGFqYXIgU2Vy
aXVzICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1
bSAgW10gIFtdICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIFNrb3IgVGluZ2dpLCBF
dGlrYSBUaW5nZ2kgICAgIBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSC
G1szODs1OzI1NW0gICBbPiBdICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFt
R3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIxNG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgX19fX18gICAgICAgICAg
ICAgG1szODs1OzIyNm3imIYgUGl4ZWxfUGxheSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAg
G1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilJTilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilJgbWzBtCgoK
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
IBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAg
G1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gIFwvIDYg
NiBcLyAgICAgIBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgZGkgUGVybXVrYWFuICAg
ICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1
bSAgKCBcX19fLyApICAgICAgG1szODs1OzUxbeKdrxtbMzg7NTsyNTVtIEt1YXQgZGkgS2VkYWxh
bWFuICAgICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAb
WzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzM5
beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAg
ICAgIBtbMzg7NTs1MW3imIYgRGVlcF9PY2VhbiDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAg
G1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAg
ICAgG1szODs1OzIwOG3ilIYbWzM4OzU7MjU1bSAgIC8gIFxcICAgICAgICAbWzM4OzU7MjI2beKd
rxtbMzg7NTsyNTVtIFBhbmFzIHRhcGkgVGVya2VuZGFsaSAgICAgICAgIBtbMzg7NTsyMDht4pSG
G1swbQogICAgICAgIBtbMzg7NTsyMDht4pSGG1szODs1OzI1NW0gICggL1xcICkgICAgICAgG1sz
ODs1OzIyNm3ina8bWzM4OzU7MjU1bSBCYWthciBSYXNhIE1hbGFzbXUgICAgICAgICAgICAbWzM4
OzU7MjA4beKUhhtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUhhtbMzg7NTsyNTVtICAgXFwgIC8g
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQogICAgICAgIBtbMzg7
NTsyMDht4pSGG1szODs1OzI1NW0gICAgXFwvICAgICAgICAgICAgIBtbMzg7NTsyMjZt4piGIEZp
cmVfU3Bpcml0IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQog
ICAgICAgIBtbMzg7NTsyMDht4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1sw
bQoKCg==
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
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1OzE1OW3ina8bWzM4
OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0K
ICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0gLS0gKiAtLSAgICAgICAgG1szODs1OzE1
OW3ina8bWzM4OzU7MjU1bSBLZXBhbGEgRGluZ2luLCBIYXRpIFRlbmFuZyAgICAbWzM4OzU7ODFt
4pSCG1swbQogICAgICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAgLyB8IFxcICAgICAgICAb
WzM4OzU7MTU5beKdrxtbMzg7NTsyNTVtIEZva3VzIFRhamFtLCBMb2dpa2EgSmVybmloICAgIBtb
Mzg7NTs4MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAgIHwgICAg
ICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAgICAgICAgG1szODs1
OzgxbeKUghtbMzg7NTsyNTVtICAgX3xfICAgICAgICAgICAgICAbWzM4OzU7MTU5beKYhiBJY2Vf
Rm9jdXMg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAg
ICAgIBtbMzg7NTs4MW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK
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
ICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1sz
ODs1OzE3N23ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1sz
ODs1OzEzNW3ilIMbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgLi8gICBc
XC4gICAgICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIERpIEFudGFyYSBCaW50YW5nICAgICAg
ICAgICAgIBtbMzg7NTsxMzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1
NW0gIFxcICBvICAvICAgICAgG1szODs1OzE3N23ina8bWzM4OzU7MjU1bSBQZW5hc2FyYW4gVGFu
cGEgQmF0YXMgICAgICAgICAbWzM4OzU7MTM1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKU
gxtbMzg7NTsyNTVtICAgJy0nICAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sx
bUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMzVt
4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW0gIH5+fn5+ICAgICAgICAg
ICAgIBtbMzg7NTsxNzdt4piGIEdhbGF4eV9SdW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
IBtbMzg7NTsxMzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSX4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSbG1swbQoKCg==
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
LiBcICAgICAgICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAg
ICAgICAgICAgICAgIBtbMzg7NTsxNjht4pSCG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1sz
ODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIxMG3ina8bWzM4OzU7MjU1bSBEaXNpcGxp
biBhZGFsYWggU2VuamF0YSAgICAgICAbWzM4OzU7MTY4bSDilIIbWzBtCiAgICAgICAgG1szODs1
OzE2OG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsy
NTVtIFNhYmFyIGFkYWxhaCBLZWt1YXRhbiAgICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAg
ICAgICAbWzM4OzU7MTY4beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MTY4bSDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4
OzU7MjU1bV9fX29vb19fXyAgICAgIBtbMzg7NTsyMTBt4piGIFNhbXVyYWlfV2F5IOKYhhtbMzg7
NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsxNjhtICAgICDilIIbWzBtCiAgICAgICAgG1szODs1
OzE2OG3ilZjilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
ICAgICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAg
ICAgICAgICAbWzM4OzU7MTc4beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsy
NTVtICAvbyBvXCAgICAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBQZXRhIGRpIFRhbmdh
biwgQW5naW4gZGkgTGF5YXIbWzM4OzU7MTc4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3i
lZEbWzM4OzU7MjU1bSAgXF9eXy8gICAgICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSGFy
dGEgS2FydW4gQmVybmFtYSBJbG11ICAgICAgG1szODs1OzE3OG0g4pWRG1swbQogICAgICAgIBtb
Mzg7NTsxNzht4pWRG1szODs1OzI1NW0gICB8IHwgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7
NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAb
WzM4OzU7MTc4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bV9fX29v
b19fXyAgICAgIBtbMzg7NTsyMjBt4piGIFBpcmF0ZV9MaWZlIOKYhhtbMzg7NTsyNTVtICAgICAg
ICAgICAgIBtbMzg7NTsxNzhtICAgICDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZrilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZ0bWzBtCgoK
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
WzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAgG1szODs1Ozg2beKdrxtbMzg7NTsyNTVtIEhhbGxv
LCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NDRt4pSCG1swbQogICAgICAgIBtbMzg7
NTs0NG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4OzU7ODZt4p2v
G1szODs1OzI1NW0gTG9naWthIGRpIEF0YXMgU2VnYWxhbnlhICAgICAgG1szODs1OzQ0bSDilIIb
WzBtCiAgICAgICAgG1szODs1OzQ0beKUghtbMzg7NTsyNTVtICB8IF8gfCAgICAgICAgG1szODs1
Ozg2beKdrxtbMzg7NTsyNTVtIFByZXNpc2kgVGFucGEgTGVsYWggICAgICAgICAgIBtbMzg7NTs0
NG0g4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgfF9fX3wgICAgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3i
lIIbWzM4OzU7MjU1bV9fX3xffF9fXyAgICAgIBtbMzg7NTs4Nm3imIYgUm9ib3RfTW9kZSDimIYb
WzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzQ0bSAgICAg4pSCG1swbQogICAgICAgIBtb
Mzg7NTs0NG3ilZjilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
ICAvIC49PT0uIFwgICAgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3Jh
Y2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIwMm3ilIIbWzBtCiAgICAgICAgG1szODs1OzIw
Mm3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVt
IEtla3VhdGFuIGRlbmdhbiBLZW5kYWxpICAgICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAg
ICAbWzM4OzU7MjAybeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMTRt4p2v
G1szODs1OzI1NW0gVGVyYmFuZyBMZWJpaCBUaW5nZ2kgICAgICAgICAgG1szODs1OzIwMm0g4pSC
G1swbQogICAgICAgIBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDJtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAy
beKUghtbMzg7NTsyNTVtX19fb29vX19fICAgICAgG1szODs1OzIxNG3imIYgRHJhZ29uX0hlYXJ0
IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgG1szODs1OzIwMm0gICAgIOKUghtbMG0KICAgICAg
ICAbWzM4OzU7MjAybeKUluKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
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
giAg4paI4paI4pSCG1swbSAgLyAuPT09LiBcICAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtb
Mzg7NTszM23ilbDilojilojila4g4paI4paI4pWt4pWv4paI4paI4pSCICAg4paI4paI4pSC4paI
4paI4pSC4paI4paI4pSCICDilojilojilIIbWzBtICBcLyA2IDYgXC8gICAgICAgICAgICAgICAg
ICAgICAgIBtbMW0bWzM4OzU7NTdtIOKVsOKWiOKWiOKWiOKWiOKVreKVryDilbDilojilojiloji
lojilojilojila3ila/ilojilojilILilojilojilojilojilojilojila3ila8bWzBtCiAgICAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbSAg4pWw4pSA4pSA4pSA4pWvICAg4pWw4pSA4pSA
4pSA4pSA4pSA4pWvIOKVsOKUgOKVr+KVsOKUgOKUgOKUgOKUgOKUgOKVryAbWzBtCiAgICAgICAg
ICAgICAgIBtbMm0bWzM4OzU7Njlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgBtbMG0KCiAgICAgICAgG1szODs1OzEwNW3ila3ilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwv
ICAgICAgICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAg
ICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1
OzI1NW0gICggXF9fXy8gKSAgICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gU3VueWkgdGFw
aSBQZW51aCBBcnRpICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEw
NW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgIBtbMzg7NTsxNDFt4p2vG1szODs1
OzI1NW0gS29zb25nIEJ1a2FuIEJlcmFydGkgSGlsYW5nICAgG1szODs1OzEwNW3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgXFwgICAvICAgICAgICAbWzM4OzU7MjI2
beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAg
ICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsy
NTVtICAgJy0nICAgICAgICAgICAgICAbWzM4OzU7MTQxbeKYhiBWb2lkX1NwYWNlIOKYhhtbMzg7
NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1
beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
G1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAgICAgIBtbMzg7NTsyMDFt
4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNjVt
4pSDG1swbQogICAgICAgIBtbMzg7NTsxNjVt4pSDG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAg
IBtbMzg7NTsyMDFt4p2vG1szODs1OzI1NW0gVGVyYW5nIGRpIFRlbmdhaCBNYWxhbSAgICAgICAg
G1szODs1OzE2NW3ilIMbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgKCBc
X19fLyApICAgICAgG1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBXYXJuYSB5YW5nIEJlcmFuaSBI
aWR1cCAgICAgICAbWzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7
NTsyNTVtX19fb29vX19fb29vX19fICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFt
R3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE2NW3i
lIMbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgLS0tLS0tICAgICAgICAg
ICAgG1szODs1OzIwMW3imIYgTmVvbl9MaWdodHMg4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
G1szODs1OzE2NW3ilIMbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilJfilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilJsbWzBtCgoK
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
ICAgICAgICAgG1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAg
ICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1
bSAgXC8gNiA2IFwvICAgICAgG1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIFRlbmFuZyBTZWJlbHVt
IFBldGlyICAgICAgICAgIBtbMzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtb
Mzg7NTsyNTVtICAoIFxfX18vICkgICAgICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gS3VhdCBN
ZW5naGFkYXBpIEFuZ2luICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7
Njlt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAbWzM4OzU7MjI2beKXhhtbMzg7
NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAb
WzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAvIC8gLyAg
ICAgICAgICAgICAgG1szODs1Ozc1beKYhiBTdG9ybV9SaWRlciDimIYbWzM4OzU7MjU1bSAgICAg
ICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilZjilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
ICAgICAgICAgICAgG1sxbRtbMzg7NTsxODlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pWvIOKVsOKU
gOKUgOKUgOKUgOKUgOKVryDilbDilIDila8gIOKVsOKUgOKUgOKUgOKVr+KVsOKUgOKVryAg4pWw
4pSA4pWv4pWw4pSA4pWvICDilbDilIDila8bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7
MTE3beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAg
IBtbMzg7NTsxNTNt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAg
ICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1sz
ODs1OzE4OW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1sz
ODs1OzE1M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgLicgIFxc
ICAgICAgICAbWzM4OzU7MTg5beKdrxtbMzg7NTsyNTVtIExlbWJ1dCB0YXBpIFBhc3RpICAgICAg
ICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1
NW0gIHwgICAgKSAgICAgICAgG1szODs1OzE4OW3ina8bWzM4OzU7MjU1bSBCZXJzaW5hciBUYW5w
YSBCZXJpc2lrICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTUzbeKU
ghtbMzg7NTsyNTVtICAnLiAgLyAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sx
bUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNt
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gICAgJy0nICAgICAgICAg
ICAgIBtbMzg7NTsxODlt4piGIEx1bmFyX0dsb3cg4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
IBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pWw4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjI2beKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUmCDilJTi
lIDilIDilIDilIDilIDilJgg4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSY4pSU4pSA4pSYICDilJTi
lIDilJjilJTilIDilJggIOKUlOKUgOKUmBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsy
MTRt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAg
G1szODs1OzIyMG3ilIzilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilJAbWzBtCiAgICAg
ICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4
OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4
OzU7MjIwbeKUghtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtIC0tIE8gLS0g
ICAgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gVGVyYml0IGRhbiBCZXJzaW5hciAgICAg
ICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1
bSAgLyB8IFxcICAgICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbmdhdCB1bnR1ayBT
ZW11YSAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt4pSC
G1szODs1OzI1NW0gICAuLi4gICAgICAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFt
R3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIyMG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAg
ICAgG1szODs1OzIyNm3imIYgU29sYXJfUG93ZXIg4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
G1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilJTilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilJgbWzBtCgoK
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
X19fLyApICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTRtICDilZrilZDilZDilZDi
lZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAgICAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ
4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7ODJt4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQICDil4YgIOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkBtbMG0KCiAgICAgICAgG1szODs1OzExOG3i
lZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZcbWzBtCiAgICAgICAgG1szODs1OzEx
OG3ilZEbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4OzU7MTU0beKdrxtb
Mzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTE4beKVkRtb
MG0KICAgICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVtICAvIG8gXCAgICAgICAgG1szODs1
OzE1NG3ina8bWzM4OzU7MjU1bSBEaWFtLCBDZXBhdCwgVGVwYXQgICAgICAgICAgICAbWzM4OzU7
MTE4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZEbWzM4OzU7MjU1bSAgXF9fXy8gICAg
ICAgIBtbMzg7NTsxNTRt4p2vG1szODs1OzI1NW0gSmFuZ2FuIEdhbmdndSB5YW5nIFRlbmFuZyAg
ICAgG1szODs1OzExOG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxMTht4pWRG1szODs1OzI1NW0g
ICB+fn4gICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0b
WzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTE4bSDilZEbWzBtCiAgICAg
ICAgG1szODs1OzExOG3ilZEbWzM4OzU7MjU1bX5+Xn5+fl5+fiAgICAgIBtbMzg7NTsxNTRt4piG
IFZpcGVyX1N0cmlrZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxMThtICAgICDi
lZEbWzBtCiAgICAgICAgG1szODs1OzExOG3ilZrilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZ0bWzBtCgoK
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
MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAbWzM4OzU7MTUybeKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAb
WzM4OzU7MTQ2beKUgxtbMzg7NTsyNTVtICAobyBvKSAgICAgICAgIBtbMzg7NTsxNTJt4p2vG1sz
ODs1OzI1NW0gU2V0aWEgcGFkYSBLYXdhbmFuICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBt
CiAgICAgICAgG1szODs1OzE0Nm3ilIMbWzM4OzU7MjU1bSAgIFxcXy8gICAgICAgICAbWzM4OzU7
MTUybeKdrxtbMzg7NTsyNTVtIEJlcmFuaSBCZXJqYWxhbiBTZW5kaXJpICAgICAgIBtbMzg7NTsx
NDZt4pSDG1swbQogICAgICAgIBtbMzg7NTsxNDZt4pSDG1szODs1OzI1NW0gIC8gICBcXCAgICAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0g
ICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1szODs1OzE0
Nm3ilIMbWzM4OzU7MjU1bSAgfn5+fn4gICAgICAgICAgICAgG1szODs1OzE1Mm3imIYgV29sZl9Q
YWNrIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAg
ICAgG1szODs1OzE0Nm3ilJfilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJsbWzBtCgoK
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
X19fLyApICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG0gICDilJfilIHilJsgICDi
lJfilIHilJsg4pSX4pSB4pSB4pSB4pSB4pSB4pSbIOKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUm+KU
l+KUgeKUmyAg4pSX4pSB4pSbG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzE3Mm3ilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIEgIOKXhiAg4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSBG1swbQoKICAgICAgICAbWzM4OzU7
MjA4beKUj+KUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUkxtbMG0KICAgICAgICAbWzM4
OzU7MjA4beKUgxtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgIBtbMzg7NTsyMTRt
4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDht
4pSDG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1OzI1NW0gKCBvLm8gKSAgICAgICAb
WzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEJlbGFuZyBCdWthbiBTZWthZGFyIENvcmFrICAgIBtb
Mzg7NTsyMDhtIOKUgxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUgxtbMzg7NTsyNTVtICA9IF4g
PSAgICAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBHYWdhaCBUYW5wYSBQYW1lciAgICAg
ICAgICAgICAbWzM4OzU7MjA4bSDilIMbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIMbWzM4OzU7
MjU1bSAvfCAgIHxcICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFN
G1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDhtIOKUgxtbMG0K
ICAgICAgICAbWzM4OzU7MjA4beKUgxtbMzg7NTsyNTVtX19fb29vX19fICAgICAgG1szODs1OzIx
NG3imIYgVGlnZXJfSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIwOG0g
ICAgIOKUgxtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUl+KUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUmxtbMG0KCgo=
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
4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgG1szODs1OzgxbeKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NzVt4pSCG1swbQog
ICAgICAgIBtbMzg7NTs3NW3ilIIbWzM4OzU7MjU1bSAgLyAgXCAgICAgICAgIBtbMzg7NTs4MW3i
na8bWzM4OzU7MjU1bSBUZXJ1cyBCZXJnZXJhayBNYWp1ICAgICAgICAgICAbWzM4OzU7NzVtIOKU
ghtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gPCBvICApICAgICAgICAbWzM4
OzU7ODFt4p2vG1szODs1OzI1NW0gRm9rdXMgcGFkYSBUdWp1YW4gICAgICAgICAgICAgG1szODs1
Ozc1bSDilIIbWzBtCiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtICBcX18vICAgICAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0g
ICAgICAgICAgICAgICAgICAgICAgG1szODs1Ozc1bSDilIIbWzBtCiAgICAgICAgG1szODs1Ozc1
beKUghtbMzg7NTsyNTVtfn5+Xn5+fl5+ICAgICAgG1szODs1OzgxbeKYhiBTaGFya19Nb2RlIOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7NzVtICAgICDilIIbWzBtCiAgICAgICAg
G1szODs1Ozc1beKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KCgo=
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
MjE0beKVkRtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgIBtbMzg7NTsyMjBt4p2v
G1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pWR
G1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW0gIC8gIFwgICAgICAgICAbWzM4
OzU7MjIwbeKdrxtbMzg7NTsyNTVtIEphdHVoIEJ1a2FuIEFraGlyICAgICAgICAgICAgIBtbMzg7
NTsyMTRtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVkRtbMzg7NTsyNTVtIDwgbyBvPiAg
ICAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBUZXJiYWthciBsYWx1IFRlcmJhbmcgTGFn
aSAgICAbWzM4OzU7MjE0bSDilZEbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilZEbWzM4OzU7MjU1
bSAgXC9cLyAgICAgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1sw
bRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRtIOKVkRtbMG0KICAg
ICAgICAbWzM4OzU7MjE0beKVkRtbMzg7NTsyNTVtfn5+Xn5+fl5+ICAgICAgG1szODs1OzIyMG3i
mIYgUGhvZW5peF9SaXNlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgG1szODs1OzIxNG0gICAg
IOKVkRtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVnRtbMG0KCgo=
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
iOKWiOKUghtbMG0gIFwvIDYgNiBcLyAgICAgICAgICAgIBtbMW0bWzM4OzU7Mjdt4pSU4paI4paI
4paI4paI4paI4paI4pSQ4pSU4paI4paI4paI4paI4paI4paI4pSM4pSY4paI4paI4paI4paI4paI
4paI4paI4pSC4paI4paI4pSCIOKUlOKUgOKUmCDilojilojilILilJTilojilojilojilojiloji
lojilIzilJjilojilojilojilojilojilojilojilIIbWzBtICAoIFxfX18vICkgICAgICAgICAg
IBtbMW0bWzM4OzU7MTQxbSDilJTilIDilIDilIDilIDilIDilJgg4pSU4pSA4pSA4pSA4pSA4pSA
4pSYIOKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUmOKUlOKUgOKUmCAgICAg4pSU4pSA4pSYIOKUlOKU
gOKUgOKUgOKUgOKUgOKUmCDilJTilIDilIDilIDilIDilIDilIDilJgbWzBtCiAgICAgICAgICAg
ICAgIBtbMm0bWzM4OzU7Njlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gBtbMG0KCiAgICAgICAgG1szODs1OzEwNW3ilIzilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilJAbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAg
ICAgICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAg
ICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1
NW1fX19vb29fX19vb29fX18gICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEtlY2lsIGRp
IEhhZGFwYW4gTGFuZ2l0ICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsx
MDVt4pSCG1szODs1OzI1NW0gLiAgQCAgLiAgICAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1
bSBCZXNhciBkYWxhbSBSYXNhIEluZ2luIFRhaHUgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAuICAgLiAgICAgICAgIBtbMzg7NTsyMjZt4peG
G1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0g
ICAgKiAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4piGIENvc21vc19SdW4g4piGG1szODs1OzI1
NW0gICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSU
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoKCg==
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
ICAgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAg
ICAgICAgG1szODs1OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWOG1szODs1OzI1NW0g
ICAvICBcXCAgICAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIExpYXIgdGFwaSBUZXJhdHVy
ICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7
NTsyNTVtICAvIC9cXCBcXCAgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBBbGFtIFB1bnlh
IEF0dXJhbm55YSAgICAgICAgICAbWzM4OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3i
lY4bWzM4OzU7MjU1bSAgICB8fCAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtb
MW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NDZt
4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7MjU1bSAgIF98fF8gICAgICAgICAg
ICAgG1szODs1OzgybeKYhiBKdW5nbGVfTGlmZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAb
WzM4OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilJTilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilJgbWzBtCgoK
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
lY4bWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAgG1szODs1OzIyM23ina8bWzM4OzU7MjU1bSBI
YWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIxN23ilY4bWzBtCiAgICAgICAg
G1szODs1OzIxN23ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgICAgICAgG1szODs1
OzIyM23ina8bWzM4OzU7MjU1bSBTZXBpIHlhbmcgTWVuZ3VhdGthbiAgICAgICAgICAbWzM4OzU7
MjE3beKVjhtbMG0KICAgICAgICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICB8X3xffCAgICAg
ICAgIBtbMzg7NTsyMjNt4p2vG1szODs1OzI1NW0gQmVydGFoYW4gZGkgU2VnYWxhIE11c2ltICAg
ICAgG1szODs1OzIxN23ilY4bWzBtCiAgICAgICAgG1szODs1OzIxN23ilY4bWzM4OzU7MjU1bSAg
ICB8ICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0b
WzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0KICAgICAg
ICAbWzM4OzU7MjE3beKVjhtbMzg7NTsyNTVtICAgX3xfICAgICAgICAgICAgICAbWzM4OzU7MjIz
beKYhiBEZXNlcnRfV2FsayDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MjE3beKV
jhtbMG0KICAgICAgICAbWzM4OzU7MjE3beKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKUmBtbMG0KCgo=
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
NW0gICggXF9fXy8gKSAgICAgIBtbMzg7NTsxOTVt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNr
TWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTlt4pWOG1swbQogICAgICAgIBtbMzg7NTsxNTlt
4pWOG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgICAgICAgIBtbMzg7NTsxOTVt4p2vG1sz
ODs1OzI1NW0gRGluZ2luIHlhbmcgTWVuZW5hbmdrYW4gICAgICAgG1szODs1OzE1OW3ilY4bWzBt
CiAgICAgICAgG1szODs1OzE1OW3ilY4bWzM4OzU7MjU1bSAgPCAqKiA+ICAgICAgICAbWzM4OzU7
MTk1beKdrxtbMzg7NTsyNTVtIEplcm5paCBzZXBlcnRpIEVzICAgICAgICAgICAgIBtbMzg7NTsx
NTlt4pWOG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pWOG1szODs1OzI1NW0gICBcXCAgLyAgICAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0g
ICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1szODs1OzE1
OW3ilY4bWzM4OzU7MjU1bSAgICBcXC8gICAgICAgICAgICAgG1szODs1OzE5NW3imIYgRnJvc3Rf
Qml0ZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAg
ICAgG1szODs1OzE1OW3ilJTilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJgbWzBtCgoK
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
4paI4paI4pWRG1swbSAgKCBcX19fLyApICAgICAgICAgG1sxbRtbMzg7NTsyMjdtICAg4pWa4pWQ
4pWdICAg4pWa4pWQ4pWdICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKV
nSAg4pWa4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKV
kOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1
OzE1NW3ilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZAgIOKXhiAg
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQG1swbQoKICAgICAg
ICAbWzM4OzU7MTkxbeKVlOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAg
ICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAgICAgIBtb
Mzg7NTsyMjdt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtb
Mzg7NTsxOTFt4pWRG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW0gICAgL18g
ICAgICAgICAgG1szODs1OzIyN23ina8bWzM4OzU7MjU1bSBTdWFyYSBTZXRlbGFoIEtpbGF0ICAg
ICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsy
NTVtICAgLyAvICAgICAgICAgIBtbMzg7NTsyMjdt4p2vG1szODs1OzI1NW0gQ2VwYXQsIFRlcGF0
LCBNZW5nZ2VsZWdhciAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAgICAgG1szODs1OzE5MW3i
lZEbWzM4OzU7MjU1bSAgL18vICAgICAgICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtb
MW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTkx
beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAgLyAgICAgICAgICAg
ICAgICAbWzM4OzU7MjI3beKYhiBUaHVuZGVyX0JvbHQg4piGG1szODs1OzI1NW0gICAgICAgICAg
ICAbWzM4OzU7MTkxbeKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVmuKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KCgo=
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
