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
    set -l tanggal "$hari[$day_index], "(date '+%d-%m-%Y')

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
    if not contains -- $motto_last 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29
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
    set -l index (random 0 29)
    while test $index -eq $last
        set index (random 0 29)
    end
    set -l theme_name CYBER
    set -l accent 00d7ff
    switch $index
        case 0 # CYBER
            set theme_name CYBER
            set accent 00d7ff
            printf '%s' 'CiAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8gQ1lCRVJT
UEFDRSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAbWzFtG1szODs1OzUxbSDilojiloji
lojilojilojilojilZfilojilojilZcgICDilojilojilZfilojilojilojilojilojilojilZcg
4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAg
ICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZTilZDilZDilZDilZDilZ3ilZrilojilojilZcg
4paI4paI4pWU4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ
4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzM5
beKWiOKWiOKVkSAgICAgIOKVmuKWiOKWiOKWiOKWiOKVlOKVnSDilojilojilojilojilojiloji
lZTilZ3ilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVnRtbMG0KICAg
ICAgICAgICAgG1sxbRtbMzg7NTszM23ilojilojilZEgICAgICAg4pWa4paI4paI4pWU4pWdICDi
lojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKV
kOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs4Mm3ilZrilojilojilojiloji
lojilojilZcgICDilojilojilZEgICDilojilojilojilojilojilojilZTilZ3ilojilojiloji
lojilojilojilojilZfilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgG1sxbRtb
Mzg7NTs0Nm0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdICAg4pWa4pWQ4pWdICAg4pWa4pWQ4pWQ4pWQ
4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWdG1sw
bQogICAgICAgICAgICAgICAbWzJtG1szODs1OzM5beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTs1MW3ilIzilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilJAbWzBtCiAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gICAu
LSIiIi0uICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAg
ICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1
NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIFN0YXkgQ3VyaW91cywg
U3RheSBFdGhpY2FsICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtb
Mzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBCcmVhayBM
aW1pdHMsIE5vdCBMYXdzICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1
MW3ilIYbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVt
IBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7
NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bV9fX29vb19fX29vb19f
XyAgICAgG1szODs1OzQ2beKYhiBDeWJlcl9TZWN1cml0eSDimIYbWzM4OzU7MjU1bSAgICAgICAg
ICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7NTs1MW3ilJTilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilJgbWzBtCgo=
' | base64 -d > ~/.config/morphshell
        case 1 # ROOT
            set theme_name ROOT
            set accent 5fff5f
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7NDZtwrcgwrcgwrcgIDo6ICBBQ0NFU1MgR1JBTlRF
RCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKW
iOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWXICDilojilojilojilojilojiloji
lZcg4paI4paI4paI4paI4paI4paI4paI4paI4pWXG1swbQogICAgICAgICAgICAgICAbWzFtG1sz
ODs1OzgybeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKV
l+KWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVnRtb
MG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTht4paI4paI4paI4paI4paI4paI4pWU4pWd
4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4pWRICAg
G1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzE1NG3ilojilojilZTilZDilZDilojiloji
lZfilojilojilZEgICDilojilojilZHilojilojilZEgICDilojilojilZEgICDilojilojilZEg
ICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTkwbeKWiOKWiOKVkSAg4paI4paI4pWR
4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4pWa4paI4paI4paI4paI4paI4paI4pWU4pWdICAg
4paI4paI4pWRICAgG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzIyNm3ilZrilZDilZ0g
IOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSAg
ICDilZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTE4beKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTs4Mm3i
lIzilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilJAbWzBtCiAgICAgICAbWzM4OzU7ODJt
4pSGG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7NDZt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzgybeKUhhtbMG0KICAgICAgICAbWzM4
OzU7ODJt4pSGG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzQ2beKdrxtbMzg7NTsy
NTVtIFdpdGggR3JlYXQgUG93ZXIgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIYbWzBtCiAgICAg
ICAgG1szODs1OzgybeKUhhtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs0Nm3ina8b
WzM4OzU7MjU1bSBDb21lcyBHcmVhdCBSZXNwb25zaWJpbGl0eSAgICAbWzM4OzU7ODJt4pSGG1sw
bQogICAgICAgIBtbMzg7NTs4Mm3ilIYbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7ODJt4pSGG1swbQogICAgICAgIBtbMzg7NTs4Mm3ilIYbWzM4OzU7
MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIyNm3imIYgUm9vdF9BY2Nlc3Mg4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzgybeKUhhtbMG0KICAgICAgICAbWzM4OzU7ODJt
4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1swbQoK
' | base64 -d > ~/.config/morphshell
        case 2 # NIGHT
            set theme_name NIGHT
            set accent af87ff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7OTltwrcgwrcgwrcgIDo6ICBXRUxDT01FIFRPIFRIRSBO
SUdIVCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs5OW3ilojiloji
lojilZcgICDilojilojilZfilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojiloji
lZcgIOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAg
IBtbMW0bWzM4OzU7MTA1beKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWR4paI4paI4pWRIOKWiOKW
iOKVlOKVkOKVkOKVkOKVkOKVnSDilojilojilZEgIOKWiOKWiOKVkeKVmuKVkOKVkOKWiOKWiOKV
lOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbeKWiOKWiOKVlOKWiOKW
iOKVlyDilojilojilZHilojilojilZEg4paI4paI4pWRICDilojilojilojilZfilojilojiloji
lojilojilojilojilZEgICDilojilojilZEgICAbWzBtCiAgICAgICAgICAgICAbWzFtG1szODs1
OzE3N23ilojilojilZHilZrilojilojilZfilojilojilZHilojilojilZEg4paI4paI4pWRICAg
4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAg
ICAgICAgICAgG1sxbRtbMzg7NTsyMTNt4paI4paI4pWRIOKVmuKWiOKWiOKWiOKWiOKVkeKWiOKW
iOKVkSDilZrilojilojilojilojilojilojilZTilZ3ilojilojilZEgIOKWiOKWiOKVkSAgIOKW
iOKWiOKVkSAgIBtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE5beKVmuKVkOKVnSAg4pWa
4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDi
lZrilZDilZ0gICDilZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTQx
beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtb
Mzg7NTsxNDFt4pSO4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSSG1swbQogICAgICAg
G1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMTNt4p2vG1sz
ODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7
MjEzbeKdrxtbMzg7NTsyNTVtIFRoZSBPd2wgTmV2ZXIgU2xlZXBzICAgICAgICAgIBtbMzg7NTsx
NDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAg
ICAgG1szODs1OzIxM23ina8bWzM4OzU7MjU1bSBDb2RlLCBDb2ZmZWUgJiBDdXJpb3NpdHkgICAg
ICAbWzM4OzU7MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICAo
IFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAg
IBtbMzg7NTsxNDFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMTlt
4piGIE5pZ2h0X093bCDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTsxNDFt4pSC
G1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSW4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSaG1swbQoK
' | base64 -d > ~/.config/morphshell
        case 3 # REVERSE
            set theme_name REVERSE
            set accent ff5fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8g
IDo6ICDCtyDCtyDCtxtbMG0KICAgIBtbMW0bWzM4OzU7NTFt4paI4paI4paI4paI4paI4paI4pWX
IOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVlyAgIOKWiOKWiOKVl+KWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojilojiloji
lZfilojilojilojilojilojilojilojilZcbWzBtCiAgICAbWzFtG1szODs1OzM5beKWiOKWiOKV
lOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVkSAgIOKWiOKW
iOKVkeKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKW
iOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgIBtbMW0b
WzM4OzU7OTlt4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4pWXICDiloji
lojilZEgICDilojilojilZHilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKV
lOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKVlyAgG1swbQogICAg
G1sxbRtbMzg7NTs5OW3ilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilZ0g
IOKVmuKWiOKWiOKVlyDilojilojilZTilZ3ilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKV
kOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAg
G1swbQogICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4pWRICDilojilojilZHilojilojilojiloji
lojilojilojilZcg4pWa4paI4paI4paI4paI4pWU4pWdIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKV
l+KWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4paI4pWR4paI4paI4paI4paI
4paI4paI4paI4pWXG1swbQogICAgG1sxbRtbMzg7NTsyMDFt4pWa4pWQ4pWdICDilZrilZDilZ3i
lZrilZDilZDilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ3ilZri
lZDilZDilZDilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7OTlt4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1
OzUxbeKUjOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKU
hOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUhOKUkBtbMG0KICAgICAgIBtbMzg7
NTs1MW3ilIYbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAg
IBtbMzg7NTs1MW3ilIYbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODJt4p2vG1sz
ODs1OzI1NW0gQmUgRXRoaWNhbCBIYWNraW5nICAgICAgICAgICAgG1szODs1OzUxbeKUhhtbMG0K
ICAgICAgICAbWzM4OzU7NTFt4pSGG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1Ozgy
beKdrxtbMzg7NTsyNTVtIE5vdCBhIENyaW1pbmFsICYgRW5qb3kgICAgICAgIBtbMzg7NTs1MW3i
lIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtb
Mzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAg
ICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIYbWzBtCiAgICAgICAgG1szODs1OzUxbeKUhhtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjAxbeKYhiBSZXZlcnNlX0VuZ2lu
ZWVyaW5nIOKYhhtbMzg7NTsyNTVtICAgICAbWzM4OzU7NTFt4pSGG1swbQogICAgICAgIBtbMzg7
NTs1MW3ilJTilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITilITi
lITilITilITilITilITilITilITilITilITilITilITilITilITilJgbWzBtCgo=
' | base64 -d > ~/.config/morphshell
        case 4 # MATRIX
            set theme_name MATRIX
            set accent 00ff41
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTs0Nm3CtyDCtyDCtyAgOjogIE1BU1VLIEtFIE1BVFJJ
WCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKWiOKVlyAg
IOKWiOKWiOKWiOKVlyDilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4paI4paI
4pWX4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKVl+KWiOKWiOKVlyAg4paI4paI4pWXG1sw
bQogICAgICAgICAbWzFtG1szODs1OzQwbeKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilZHi
lojilojilZTilZDilZDilojilojilZfilZrilZDilZDilojilojilZTilZDilZDilZ3ilojiloji
lZTilZDilZDilojilojilZfilojilojilZHilZrilojilojilZfilojilojilZTilZ0bWzBtCiAg
ICAgICAgIBtbMW0bWzM4OzU7MzRt4paI4paI4pWU4paI4paI4paI4paI4pWU4paI4paI4pWR4paI
4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4pWRIOKVmuKWiOKWiOKWiOKVlOKVnSAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7
Mjht4paI4paI4pWR4pWa4paI4paI4pWU4pWd4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI
4pWRICAg4paI4paI4pWRICAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWRIOKWiOKW
iOKVlOKWiOKWiOKVlyAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7ODJt4paI4paI4pWRIOKVmuKV
kOKVnSDilojilojilZHilojilojilZEgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKV
kSAg4paI4paI4pWR4paI4paI4pWR4paI4paI4pWU4pWdIOKWiOKWiOKVlxtbMG0KICAgICAgICAg
G1sxbRtbMzg7NTsxMTht4pWa4pWQ4pWdICAgICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKV
nSAgIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWd4pWa4pWQ4pWdICDi
lZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MzRt4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzQ2beKUjuKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUkhtbMG0KICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4
OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3Jh
Y2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3i
lIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gSWt1
dGkgS2VsaW5jaSBQdXRpaCAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4
OzU7NDZt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzgybeKdrxtbMzg7NTsy
NTVtIER1bmlhIGRpIEJhbGlrIEtvZGUgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peG
G1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtX19f
b29vX19fb29vX19fICAgICAbWzM4OzU7ODJt4piGIE1hdHJpeF9Nb2RlIOKYhhtbMzg7NTsyNTVt
ICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUluKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 5 # GHOST
            set theme_name GHOST
            set accent d0d0d0
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzI1NW3CtyDCtyDCtyAgOjogIE1PREUgU0lMVU1B
TiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjU1bSDilojilojiloji
lojilojilojilZcg4paI4paI4pWXICDilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAg
ICAgICAgICAbWzFtG1szODs1OzI1MG3ilojilojilZTilZDilZDilZDilZDilZ0g4paI4paI4pWR
ICDilojilojilZHilojilojilZTilZDilZDilZDilojilojilZfilojilojilZTilZDilZDilZDi
lZDilZ3ilZrilZDilZDilojilojilZTilZDilZDilZ0bWzBtCiAgICAgICAgICAgG1sxbRtbMzg7
NTsyNDVt4paI4paI4pWRICDilojilojilojilZfilojilojilojilojilojilojilojilZHiloji
lojilZEgICDilojilojilZHilojilojilojilojilojilojilojilZcgICDilojilojilZEgICAb
WzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsyNDBt4paI4paI4pWRICAg4paI4paI4pWR4paI4paI
4pWU4pWQ4pWQ4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWR4pWa4pWQ4pWQ4pWQ4pWQ4paI
4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjUybeKVmuKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI
4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQog
ICAgICAgICAgIBtbMW0bWzM4OzU7MjQ4bSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWd
ICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKV
nSAgIOKVmuKVkOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyNDVt4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzI1
MG3ilIzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJAbWzBtCiAgICAgICAbWzM4OzU7
MjUwbeKVjhtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzI1NW3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MjUwbeKVjhtbMG0KICAgICAg
ICAbWzM4OzU7MjUwbeKVjhtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyNTVt4p2v
G1szODs1OzI1NW0gQmVyZ2VyYWsgZGFsYW0gU2VueWFwICAgICAgICAgG1szODs1OzI1MG0g4pWO
G1swbQogICAgICAgIBtbMzg7NTsyNTBt4pWOG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1sz
ODs1OzI1NW3ina8bWzM4OzU7MjU1bSBUYW5wYSBKZWphaywgVGFucGEgU3VhcmEgICAgICAbWzM4
OzU7MjUwbSDilY4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilY4bWzM4OzU7MjU1bSAgKCBcX19f
LyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7
MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjUwbSDilY4bWzBtCiAgICAgICAgG1sz
ODs1OzI1MG3ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzI1NW3imIYg
R2hvc3RfTW9kZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzI1MG0gICAgIOKV
jhtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKUlOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKVjOKV
jOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 6 # PIXEL
            set theme_name PIXEL
            set accent ffaf00
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBTSUFQIE5BSUsgTEVW
RUwgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI
4paI4paI4paI4paI4pWXIOKWiOKWiOKVl+KWiOKWiOKVlyAg4paI4paI4pWX4paI4paI4paI4paI
4paI4paI4paI4pWX4paI4paI4pWXICAgICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
MjIwbeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkeKVmuKWiOKWiOKVl+KWiOKWiOKV
lOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVkSAgICAgG1swbQogICAgICAgICAg
ICAgICAbWzFtG1szODs1OzIxNG3ilojilojilojilojilojilojilZTilZ3ilojilojilZEg4pWa
4paI4paI4paI4pWU4pWdIOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWRICAgICAbWzBtCiAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjA4beKWiOKWiOKVlOKVkOKVkOKVkOKVnSDilojiloji
lZEg4paI4paI4pWU4paI4paI4pWXIOKWiOKWiOKVlOKVkOKVkOKVnSAg4paI4paI4pWRICAgICAb
WzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjAybeKWiOKWiOKVkSAgICAg4paI4paI4pWR
4paI4paI4pWU4pWdIOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjBt4pWa4pWQ4pWd
ICAgICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKV
neKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsy
MTRt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAg
G1szODs1OzIxNG3ilIzilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilJAbWzBtCiAgICAg
ICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzIyNm3ina8b
WzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MjE0beKUghtb
MG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7
NTsyMjZt4p2vG1szODs1OzI1NW0gTWFpbiBTZXJpdXMsIEJlbGFqYXIgU2VyaXVzICAgG1szODs1
OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwv
ICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIFNrb3IgVGluZ2dpLCBFdGlrYSBUaW5nZ2kg
ICAgIBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0g
ICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBt
G1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIy
Nm3imIYgUGl4ZWxfUGxheSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzIxNG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilJTilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilJgbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 7 # OCEAN
            set theme_name OCEAN
            set accent 00afff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7NTFtwrcgwrcgwrcgIDo6ICBNRU5ZRUxBTSBMRUJJSCBE
QUxBTSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7NTFtIOKWiOKWiOKW
iOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI
4pWXIOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilZcgICDilojilojilZcbWzBtCiAgICAg
ICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZTilZDilZDilZDilojilojilZfilojilojilZTi
lZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDiloji
lojilZfilojilojilojilojilZcgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFtG1szODs1
OzM5beKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4paI4paI4paI4pWX
ICDilojilojilojilojilojilojilojilZHilojilojilZTilojilojilZcg4paI4paI4pWRG1sw
bQogICAgICAgICAgIBtbMW0bWzM4OzU7MzNt4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWR
ICAgICDilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKV
keKVmuKWiOKWiOKVl+KWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzI3beKVmuKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRIOKVmuKWiOKWiOKWiOKW
iOKVkRtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzQ1bSDilZrilZDilZDilZDilZDilZDilZ0g
IOKVmuKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg
4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtb
Mm0bWzM4OzU7Mzlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
ICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0K
CiAgICAgICAgG1szODs1OzM5beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtb
MG0KICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs1
MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7Mzlt
4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAb
WzM4OzU7NTFt4p2vG1szODs1OzI1NW0gVGVuYW5nIGRpIFBlcm11a2FhbiAgICAgICAgICAgG1sz
ODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBc
LyAgICAgG1szODs1OzUxbeKdrxtbMzg7NTsyNTVtIEt1YXQgZGkgS2VkYWxhbWFuICAgICAgICAg
ICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtICAo
IFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAg
G1szODs1OzM5beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7NTFt4piG
IERlZXBfT2NlYW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzM5beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtb
MG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 8 # FIRE
            set theme_name FIRE
            set accent ff5f00
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyNm3CtyDCtyDCtyAgOjogIEFQSSBTRU1BTkdB
VCAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI
4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIOKWiOKW
iOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjIw
beKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKV
l+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4
OzU7MjE0beKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4paI4paI4paI4pWXICAbWzBtCiAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1
OzIwOG3ilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKV
l+KWiOKWiOKVlOKVkOKVkOKVnSAgG1swbQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsy
MDJt4paI4paI4pWRICAgICDilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTk2beKVmuKV
kOKVnSAgICAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZDilZDilZDilZDi
lZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjE0beKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsyMDht4pSM4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSQG1swbQogICAgICAgG1szODs1OzIwOG3ilIYbWzM4
OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gSGFsbG8sIENy
YWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIYbWzBtCiAgICAgICAgG1szODs1OzIw
OG3ilIYbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVt
IFBhbmFzIHRhcGkgVGVya2VuZGFsaSAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQogICAgICAg
IBtbMzg7NTsyMDht4pSGG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIyNm3ina8b
WzM4OzU7MjU1bSBCYWthciBSYXNhIE1hbGFzbXUgICAgICAgICAgICAbWzM4OzU7MjA4beKUhhtb
MG0KICAgICAgICAbWzM4OzU7MjA4beKUhhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7
NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAg
ICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSGG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjZt4piGIEZpcmVfU3Bpcml0IOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSGG1swbQogICAgICAgIBtbMzg7
NTsyMDht4pSU4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE
4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSE4pSYG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 9 # ICE
            set theme_name ICE
            set accent 87d7ff
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsxNTltwrcgwrcgwrcgIDo6ICBESU5HSU4gREFOIEZP
S1VTICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsx
NTlt4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKV
lxtbMG0KICAgICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzE1M23ilojilojilZHiloji
lojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilZDilZDilZ0bWzBtCiAgICAgICAg
ICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt4paI4paI4pWR4paI4paI4pWRICAgICDiloji
lojilojilojilojilZcgIBtbMG0KICAgICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1Ozgx
beKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAgICAgICAg
ICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZHilZrilojilojilojilojiloji
lojilZfilojilojilojilojilojilojilojilZcbWzBtCiAgICAgICAgICAgICAgICAgICAgICAg
G1sxbRtbMzg7NTsxMTdt4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVkOKV
kOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzgxbeKV
reKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgIBtbMzg7NTs4MW3i
lIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsxNTlt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4
OzU7ODFt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE1OW3ina8bWzM4OzU7
MjU1bSBLZXBhbGEgRGluZ2luLCBIYXRpIFRlbmFuZyAgICAbWzM4OzU7ODFt4pSCG1swbQogICAg
ICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTU5beKd
rxtbMzg7NTsyNTVtIEZva3VzIFRhamFtLCBMb2dpa2EgSmVybmloICAgIBtbMzg7NTs4MW3ilIIb
WzBtCiAgICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7
NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAg
ICAgICAgICAgICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzgxbeKUghtbMzg7
NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTU5beKYhiBJY2VfRm9jdXMg4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAgIBtbMzg7NTs4
MW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 10 # GALAXY
            set theme_name GALAXY
            set accent 875fff
            printf '%s' 'CiAgICAgICAgICAgICAbWzJtG1szODs1OzE3N23CtyDCtyDCtyAgOjogIE1FTkpFTEFKQUggU0VN
RVNUQSAgOjogIMK3IMK3IMK3G1swbQogICAgICAgIBtbMW0bWzM4OzU7MTc3bSDilojilojiloji
lojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilZcgICAgICDilojilojiloji
lojilojilZcg4paI4paI4pWXICDilojilojilZfilojilojilZcgICDilojilojilZcbWzBtCiAg
ICAgICAgG1sxbRtbMzg7NTsxNDFt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdIOKWiOKWiOKVlOKV
kOKVkOKWiOKWiOKVl+KWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4pWa4paI
4paI4pWX4paI4paI4pWU4pWd4pWa4paI4paI4pWXIOKWiOKWiOKVlOKVnRtbMG0KICAgICAgICAb
WzFtG1szODs1OzEzNW3ilojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKW
iOKVkeKWiOKWiOKVkSAgICAg4paI4paI4paI4paI4paI4paI4paI4pWRIOKVmuKWiOKWiOKWiOKV
lOKVnSAg4pWa4paI4paI4paI4paI4pWU4pWdIBtbMG0KICAgICAgICAbWzFtG1szODs1Ozk5beKW
iOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg
4paI4paI4pWU4pWQ4pWQ4paI4paI4pWRIOKWiOKWiOKVlOKWiOKWiOKVlyAgIOKVmuKWiOKWiOKV
lOKVnSAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7NjNt4pWa4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4pWRICDilojilojilZHilojilojilojilojilojilojilojilZfilojilojilZEg
IOKWiOKWiOKVkeKWiOKWiOKVlOKVnSDilojilojilZcgICDilojilojilZEgICAbWzBtCiAgICAg
ICAgG1sxbRtbMzg7NTsxNDFtIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZ0gIOKVmuKV
kOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWd
ICDilZrilZDilZ0gICDilZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7
MTM1beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAg
IBtbMzg7NTsxMzVt4pSP4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAg
ICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsxNzdt4p2v
G1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzEzNW3ilIMb
WzBtCiAgICAgICAgG1szODs1OzEzNW3ilIMbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4
OzU7MTc3beKdrxtbMzg7NTsyNTVtIERpIEFudGFyYSBCaW50YW5nICAgICAgICAgICAgIBtbMzg7
NTsxMzVt4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW0gIFwvIDYgNiBc
LyAgICAgG1szODs1OzE3N23ina8bWzM4OzU7MjU1bSBQZW5hc2FyYW4gVGFucGEgQmF0YXMgICAg
ICAgICAbWzM4OzU7MTM1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUgxtbMzg7NTsyNTVt
ICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1sw
bRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMzVt4pSDG1swbQogICAg
ICAgIBtbMzg7NTsxMzVt4pSDG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsx
Nzdt4piGIEdhbGF4eV9SdW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxMzVt
4pSDG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSX4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSbG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 11 # SAMURAI
            set theme_name SAMURAI
            set accent ff005f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIxMG3CtyDCtyDCtyAgOjogIEpBTEFOIFBFREFO
RyAgOjogIMK3IMK3IMK3G1swbQogICAgIBtbMW0bWzM4OzU7MjEwbeKWiOKWiOKWiOKWiOKWiOKW
iOKWiOKVlyDilojilojilojilojilojilZcg4paI4paI4paI4pWXICAg4paI4paI4paI4pWX4paI
4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXICDilojilojilojilojiloji
lZcg4paI4paI4pWXG1swbQogICAgIBtbMW0bWzM4OzU7MjA0beKWiOKWiOKVlOKVkOKVkOKVkOKV
kOKVneKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKVlyDilojilojilojiloji
lZHilojilojilZEgICDilojilojilZHilojilojilZTilZDilZDilojilojilZfilojilojilZTi
lZDilZDilojilojilZfilojilojilZEbWzBtCiAgICAgG1sxbRtbMzg7NTsxNjht4paI4paI4paI
4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI4pWR4paI4paI4pWU4paI4paI4paI
4paI4pWU4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4paI4paI4paI4paI4paI4pWR4paI4paI4pWRG1swbQogICAgIBtbMW0bWzM4OzU7
MTMybeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKW
iOKVkeKVmuKWiOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKV
lOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVkRtbMG0KICAg
ICAbWzFtG1szODs1Ozk2beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI
4pWR4paI4paI4pWRIOKVmuKVkOKVnSDilojilojilZHilZrilojilojilojilojilojilojilZTi
lZ3ilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRG1swbQog
ICAgIBtbMW0bWzM4OzU7MjA0beKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa
4pWQ4pWd4pWa4pWQ4pWdICAgICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKV
kOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0bWzBtCiAgICAgICAg
ICAgICAgIBtbMm0bWzM4OzU7MTY4beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNjht4pWS4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWVG1swbQogICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4g
ICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAg
ICAgG1szODs1OzE2OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bSAg
LyAuPT09LiBcICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIERpc2lwbGluIGFkYWxhaCBT
ZW5qYXRhICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKUghtb
Mzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gU2FiYXIg
YWRhbGFoIEtla3VhdGFuICAgICAgICAgG1szODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtbMzg7
NTsxNjht4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7
MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1sz
ODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW1fX19vb29f
X19vb29fX18gICAgIBtbMzg7NTsyMTBt4piGIFNhbXVyYWlfV2F5IOKYhhtbMzg7NTsyNTVtICAg
ICAgICAgICAgIBtbMzg7NTsxNjhtICAgICDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilZji
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZsbWzBtCgoK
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
G1sybRtbMzg7NTsxNzht4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtb
MG0KCiAgICAgICAgG1szODs1OzE3OG3ilZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDi
lZcbWzBtCiAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1sz
ODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4
OzU7MTc4beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVkRtbMzg7NTsyNTVtICAvIC49PT0u
IFwgICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gUGV0YSBkaSBUYW5nYW4sIEFuZ2luIGRp
IExheWFyG1szODs1OzE3OG0g4pWRG1swbQogICAgICAgIBtbMzg7NTsxNzht4pWRG1szODs1OzI1
NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYXJ0YSBLYXJ1biBC
ZXJuYW1hIElsbXUgICAgICAbWzM4OzU7MTc4bSDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3i
lZEbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtb
MW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTc4
bSDilZEbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilZEbWzM4OzU7MjU1bV9fX29vb19fX29vb19f
XyAgICAgG1szODs1OzIyMG3imIYgUGlyYXRlX0xpZmUg4piGG1szODs1OzI1NW0gICAgICAgICAg
ICAgG1szODs1OzE3OG0gICAgIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVmuKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 13 # ROBOT
            set theme_name ROBOT
            set accent 5fd7d7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Nm3CtyDCtyDCtyAgOjogIE1PREUgTUVTSU4g
IDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAbWzFtG1szODs1Ozg2beKWiOKWiOKWiOKWiOKW
iOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI
4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAg
ICAgICAbWzFtG1szODs1OzgwbeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKV
kOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKW
iOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAbWzFtG1sz
ODs1OzQ0beKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKW
iOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIBtb
MG0KICAgICAgICAgICAbWzFtG1szODs1OzM4beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKW
iOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKW
iOKVkSAgIOKWiOKWiOKVkSAgIBtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzMybeKWiOKWiOKV
kSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI
4pWU4pWd4pWa4paI4paI4paI4paI4paI4paI4pWU4pWdICAg4paI4paI4pWRICAgG1swbQogICAg
ICAgICAgIBtbMW0bWzM4OzU7ODBt4pWa4pWQ4pWdICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdICAgIOKV
muKVkOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs0NG3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7NDRt4pWS4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWVG1swbQogICAgICAgG1szODs1OzQ0beKUghtb
Mzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1Ozg2beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBD
cmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTs0NG3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ0
beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Nm3ina8bWzM4OzU7MjU1bSBM
b2dpa2EgZGkgQXRhcyBTZWdhbGFueWEgICAgICAbWzM4OzU7NDRtIOKUghtbMG0KICAgICAgICAb
WzM4OzU7NDRt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1Ozg2beKdrxtbMzg7
NTsyNTVtIFByZXNpc2kgVGFucGEgTGVsYWggICAgICAgICAgIBtbMzg7NTs0NG0g4pSCG1swbQog
ICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2
beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAg
ICAgICAgICAbWzM4OzU7NDRtIOKUghtbMG0KICAgICAgICAbWzM4OzU7NDRt4pSCG1szODs1OzI1
NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Nm3imIYgUm9ib3RfTW9kZSDimIYbWzM4OzU7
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
4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4pWXICDilojiloji
lojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilZcgICDiloji
lojilZcbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilojilojilZTilZDilZDilojilojilZfi
lojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilojilojilZfilojilojilZTi
lZDilZDilZDilZDilZ0g4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4paI4paI4pWX
ICDilojilojilZEbWzBtCiAgICAgICAbWzFtG1szODs1OzIwMm3ilojilojilZEgIOKWiOKWiOKV
keKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKV
kSAg4paI4paI4paI4pWX4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWU4paI4paI4pWXIOKW
iOKWiOKVkRtbMG0KICAgICAgIBtbMW0bWzM4OzU7MTk2beKWiOKWiOKVkSAg4paI4paI4pWR4paI
4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4paI4paI4pWR4paI4paI4pWRICAg
4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWR4pWa4paI4paI4pWX4paI4paI
4pWRG1swbQogICAgICAgG1sxbRtbMzg7NTsxNjBt4paI4paI4paI4paI4paI4paI4pWU4pWd4paI
4paI4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKW
iOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSDilZrilojilojiloji
lojilZEbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilZrilZDilZDilZDilZDilZDilZ0g4pWa
4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDi
lZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVnRtbMG0K
ICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMDJt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIwMm3ilI7ilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilJIbWzBtCiAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7NTsyNTVtICAg
Li0iIiItLiAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAg
ICAgICAgICAgICAbWzM4OzU7MjAybeKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7
NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gS2VrdWF0YW4g
ZGVuZ2FuIEtlbmRhbGkgICAgICAgG1szODs1OzIwMm0g4pSCG1swbQogICAgICAgIBtbMzg7NTsy
MDJt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7MjU1
bSBUZXJiYW5nIExlYmloIFRpbmdnaSAgICAgICAgICAbWzM4OzU7MjAybSDilIIbWzBtCiAgICAg
ICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKX
hhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAg
ICAgICAbWzM4OzU7MjAybSDilIIbWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1
bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIxNG3imIYgRHJhZ29uX0hlYXJ0IOKYhhtbMzg7
NTsyNTVtICAgICAgICAgICAgG1szODs1OzIwMm0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7
MjAybeKUluKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKU
geKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUgeKUmhtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 15 # VOID
            set theme_name VOID
            set accent 8700ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIFJVQU5HIEhBTVBB
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbeKWiOKW
iOKVlyAgIOKWiOKWiOKVlyDilojilojilojilojilojilojilZcg4paI4paI4pWX4paI4paI4paI
4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMDVt4paI4paI
4pWRICAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWR4paI4paI
4pWU4pWQ4pWQ4paI4paI4pWXG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzY5beKW
iOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkeKWiOKWiOKV
kSAg4paI4paI4pWRG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzMzbeKVmuKWiOKW
iOKVlyDilojilojilZTilZ3ilojilojilZEgICDilojilojilZHilojilojilZHilojilojilZEg
IOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1N20g4pWa4paI4paI
4paI4paI4pWU4pWdIOKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKW
iOKWiOKWiOKWiOKVlOKVnRtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNDFtICDi
lZrilZDilZDilZDilZ0gICDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWd4pWa4pWQ4pWQ
4pWQ4pWQ4pWQ4pWdIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKV
reKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgIBtbMzg7NTsxMDVt
4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE0MW3ina8bWzM4
OzU7MjU1bSBTdW55aSB0YXBpIFBlbnVoIEFydGkgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsx
NDFt4p2vG1szODs1OzI1NW0gS29zb25nIEJ1a2FuIEJlcmFydGkgSGlsYW5nICAgG1szODs1OzEw
NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1
beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTQxbeKYhiBWb2lkX1Nw
YWNlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTA1beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 16 # NEON
            set theme_name NEON
            set accent ff5fff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIwMW3CtyDCtyDCtyAgOjogIENBSEFZQSBORU9O
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4paI
4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKW
iOKVlyDilojilojilojilZcgICDilojilojilZcbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxNjVt4paI4paI4paI4paI4pWXICDilojilojilZHilojilojilZTilZDilZDilZDilZDilZ3i
lojilojilZTilZDilZDilZDilojilojilZfilojilojilojilojilZcgIOKWiOKWiOKVkRtbMG0K
ICAgICAgICAgICAgICAbWzFtG1szODs1OzEyOW3ilojilojilZTilojilojilZcg4paI4paI4pWR
4paI4paI4paI4paI4paI4pWXICDilojilojilZEgICDilojilojilZHilojilojilZTilojiloji
lZcg4paI4paI4pWRG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7OTNt4paI4paI4pWR4pWa
4paI4paI4pWX4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWdICDilojilojilZEgICDilojiloji
lZHilojilojilZHilZrilojilojilZfilojilojilZEbWzBtCiAgICAgICAgICAgICAgG1sxbRtb
Mzg7NTs1MW3ilojilojilZEg4pWa4paI4paI4paI4paI4pWR4paI4paI4paI4paI4paI4paI4paI
4pWX4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRIOKVmuKWiOKWiOKWiOKWiOKV
kRtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIwMW3ilZrilZDilZ0gIOKVmuKVkOKVkOKV
kOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ
4pWdICDilZrilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTI5beKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7
NTsxNjVt4pSP4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAgICAgG1sz
ODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMDFt4p2vG1szODs1
OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzE2NW3ilIMbWzBtCiAg
ICAgICAgG1szODs1OzE2NW3ilIMbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjAx
beKdrxtbMzg7NTsyNTVtIFRlcmFuZyBkaSBUZW5nYWggTWFsYW0gICAgICAgIBtbMzg7NTsxNjVt
4pSDG1swbQogICAgICAgIBtbMzg7NTsxNjVt4pSDG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAg
G1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBXYXJuYSB5YW5nIEJlcmFuaSBIaWR1cCAgICAgICAb
WzM4OzU7MTY1beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUgxtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNjVt4pSDG1swbQogICAgICAgIBtb
Mzg7NTsxNjVt4pSDG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMDFt4piG
IE5lb25fTGlnaHRzIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsxNjVt4pSDG1sw
bQogICAgICAgIBtbMzg7NTsxNjVt4pSX4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSb
G1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 17 # STORM
            set theme_name STORM
            set accent 5f87ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1Ozc1bcK3IMK3IMK3ICA6OiAgQkFEQUkgREFUQU5H
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAbWzFtG1szODs1Ozc1beKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojiloji
lZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKVlyAgIOKWiOKWiOKWiOKVlxtbMG0K
ICAgICAgICAgIBtbMW0bWzM4OzU7Njlt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ
4paI4paI4pWU4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ
4pWQ4paI4paI4pWX4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKVkRtbMG0KICAgICAgICAg
IBtbMW0bWzM4OzU7NjNt4paI4paI4paI4paI4paI4paI4paI4pWXICAg4paI4paI4pWRICAg4paI
4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWU4paI4paI
4paI4paI4pWU4paI4paI4pWRG1swbQogICAgICAgICAgG1sxbRtbMzg7NTs1N23ilZrilZDilZDi
lZDilZDilojilojilZEgICDilojilojilZEgICDilojilojilZEgICDilojilojilZHilojiloji
lZTilZDilZDilojilojilZfilojilojilZHilZrilojilojilZTilZ3ilojilojilZEbWzBtCiAg
ICAgICAgICAbWzFtG1szODs1OzUxbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkSAgIOKWiOKWiOKV
kSAgIOKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI
4pWRIOKVmuKVkOKVnSDilojilojilZEbWzBtCiAgICAgICAgICAbWzFtG1szODs1Ozc1beKVmuKV
kOKVkOKVkOKVkOKVkOKVkOKVnSAgIOKVmuKVkOKVnSAgICDilZrilZDilZDilZDilZDilZDilZ0g
4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gICAgIOKVmuKVkOKVnRtbMG0KICAgICAgICAg
ICAgICAgG1sybRtbMzg7NTs2M23ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAG1swbQoKICAgICAgICAbWzM4OzU7Njlt4pWS4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWVG1swbQogICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAg
G1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtb
Mzg7NTs2OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVtICAvIC49PT0u
IFwgICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgU2ViZWx1bSBQZXRpciAgICAg
ICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAg
XC8gNiA2IFwvICAgICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gS3VhdCBNZW5naGFkYXBpIEFu
Z2luICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1
OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRl
YU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzY5beKUghtbMG0K
ICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7
NTs3NW3imIYgU3Rvcm1fUmlkZXIg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzY5
beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pWY4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWbG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 18 # LUNAR
            set theme_name LUNAR
            set accent afd7ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE4OW3CtyDCtyDCtyAgOjogIENBSEFZQSBCVUxB
TiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MTg5beKWiOKWiOKVlyAg
ICAg4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4pWXICAg4paI4paI4pWXIOKWiOKWiOKW
iOKWiOKWiOKVlyDilojilojilojilojilojilojilZcgG1swbQogICAgICAgICAgIBtbMW0bWzM4
OzU7MTUzbeKWiOKWiOKVkSAgICAg4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4pWX
ICDilojilojilZHilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilojiloji
lZcbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt4paI4paI4pWRICAgICDilojilojilZEg
ICDilojilojilZHilojilojilZTilojilojilZcg4paI4paI4pWR4paI4paI4paI4paI4paI4paI
4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7
ODFt4paI4paI4pWRICAgICDilojilojilZEgICDilojilojilZHilojilojilZHilZrilojiloji
lZfilojilojilZHilojilojilZTilZDilZDilojilojilZHilojilojilZTilZDilZDilojiloji
lZcbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilojilojilojilojilojilZfi
lZrilojilojilojilojilojilojilZTilZ3ilojilojilZEg4pWa4paI4paI4paI4paI4pWR4paI
4paI4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFt
G1szODs1OzE4OW3ilZrilZDilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWd
IOKVmuKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0g
IOKVmuKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE1M23ila3i
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAbWzM4OzU7MTUzbeKU
ghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE4OW3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4
OzU7MTUzbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsxODlt4p2vG1szODs1
OzI1NW0gTGVtYnV0IHRhcGkgUGFzdGkgICAgICAgICAgICAgG1szODs1OzE1M23ilIIbWzBtCiAg
ICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTg5
beKdrxtbMzg7NTsyNTVtIEJlcnNpbmFyIFRhbnBhIEJlcmlzaWsgICAgICAgIBtbMzg7NTsxNTNt
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAg
G1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAg
ICAgICAgICAgICAgICAgICAgG1szODs1OzE1M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23i
lIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE4OW3imIYgTHVuYXJfR2xv
dyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzE1M23ilIIbWzBtCiAgICAgICAg
G1szODs1OzE1M23ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 19 # SOLAR
            set theme_name SOLAR
            set accent ffd75f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBFTkVSR0kgTUFUQUhB
UkkgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI4paI
4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilZcgICAgICDiloji
lojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAgG1sx
bRtbMzg7NTsyMjBt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4pWQ4paI
4paI4pWX4paI4paI4pWRICAgICDilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDi
lZDilojilojilZcbWzBtCiAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4paI4paI
4paI4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAbWzFt
G1szODs1OzIwOG3ilZrilZDilZDilZDilZDilojilojilZHilojilojilZEgICDilojilojilZHi
lojilojilZEgICAgIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKW
iOKVlxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDJt4paI4paI4paI4paI4paI4paI4paI
4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWX4paI
4paI4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgG1sx
bRtbMzg7NTsyMjZt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKV
nSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAg
4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjIwbeKUjOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgIBtbMzg7NTsyMjBt4pSC
G1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbGxv
LCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7
NTsyMjBt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7
MjU1bSBUZXJiaXQgZGFuIEJlcnNpbmFyICAgICAgICAgICAbWzM4OzU7MjIwbeKUghtbMG0KICAg
ICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMjZt
4p2vG1szODs1OzI1NW0gSGFuZ2F0IHVudHVrIFNlbXVhICAgICAgICAgICAgG1szODs1OzIyMG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAb
WzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAg
ICAgICAgICAgICAgICAgICAbWzM4OzU7MjIwbeKUghtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKU
ghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKYhiBTb2xhcl9Qb3dl
ciDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MjIwbeKUghtbMG0KICAgICAgICAb
WzM4OzU7MjIwbeKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KCgo=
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
MG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Mm3ilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTE4beKVlOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAgICAgIBtbMzg7NTsxMTht4pWRG1szODs1OzI1NW0g
ICAuLSIiIi0uICAgICAbWzM4OzU7MTU0beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAg
ICAgICAgICAgICAgIBtbMzg7NTsxMTht4pWRG1swbQogICAgICAgIBtbMzg7NTsxMTht4pWRG1sz
ODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBEaWFtLCBD
ZXBhdCwgVGVwYXQgICAgICAgICAgICAbWzM4OzU7MTE4bSDilZEbWzBtCiAgICAgICAgG1szODs1
OzExOG3ilZEbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTU0beKdrxtbMzg7NTsy
NTVtIEphbmdhbiBHYW5nZ3UgeWFuZyBUZW5hbmcgICAgIBtbMzg7NTsxMThtIOKVkRtbMG0KICAg
ICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt
4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAg
ICAgICAgIBtbMzg7NTsxMThtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MTE4beKVkRtbMzg7NTsy
NTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTU0beKYhiBWaXBlcl9TdHJpa2Ug4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MTE4bSAgICAg4pWRG1swbQogICAgICAgIBtbMzg7
NTsxMTht4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 21 # WOLF
            set theme_name WOLF
            set accent 87afd7
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTUybcK3IMK3IMK3ICA6OiAgU0VSSUdBTEEgTUFM
QU0gIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTJt4paI4paI
4pWXICAgIOKWiOKWiOKVlyDilojilojilojilojilojilojilZcg4paI4paI4pWXICAgICDiloji
lojilojilojilojilojilojilZcbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQ2beKW
iOKWiOKVkSAgICDilojilojilZHilojilojilZTilZDilZDilZDilojilojilZfilojilojilZEg
ICAgIOKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxMTBt4paI4paI4pWRIOKWiOKVlyDilojilojilZHilojilojilZEgICDilojilojilZHiloji
lojilZEgICAgIOKWiOKWiOKWiOKWiOKWiOKVlyAgG1swbQogICAgICAgICAgICAgICAbWzFtG1sz
ODs1Ozc0beKWiOKWiOKVkeKWiOKWiOKWiOKVl+KWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKV
keKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAgICAgICAgICAgICAgIBtb
MW0bWzM4OzU7Mzht4pWa4paI4paI4paI4pWU4paI4paI4paI4pWU4pWd4pWa4paI4paI4paI4paI
4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWRICAgICAbWzBtCiAg
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTUybSDilZrilZDilZDilZ3ilZrilZDilZDilZ0gIOKV
muKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gICAg
IBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTBt4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE0Nm3ilI/ilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilJMbWzBtCiAgICAgICAbWzM4OzU7MTQ2beKUgxtbMzg7NTsy
NTVtICAgLi0iIiItLiAgICAgG1szODs1OzE1Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tN
ZSAgICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUgxtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKU
gxtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsxNTJt4p2vG1szODs1OzI1NW0gU2V0
aWEgcGFkYSBLYXdhbmFuICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1sz
ODs1OzE0Nm3ilIMbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTUybeKdrxtbMzg7
NTsyNTVtIEJlcmFuaSBCZXJqYWxhbiBTZW5kaXJpICAgICAgIBtbMzg7NTsxNDZt4pSDG1swbQog
ICAgICAgIBtbMzg7NTsxNDZt4pSDG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIy
Nm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAg
ICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1szODs1OzE0Nm3ilIMbWzM4OzU7
MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE1Mm3imIYgV29sZl9QYWNrIOKYhhtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgG1szODs1OzE0Nm3ilIMbWzBtCiAgICAgICAgG1szODs1OzE0
Nm3ilJfilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHi
lIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilIHilJsbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 22 # TIGER
            set theme_name TIGER
            set accent ffaf5f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMTRtwrcgwrcgwrcgIDo6ICBIQVJJTUFVIEJBTkdL
SVQgIDo6ICDCtyDCtyDCtxtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG3ilojiloji
lojilojilojilojilojilojilZfilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKW
iOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAbWzBtCiAgICAgICAgICAg
ICAgG1sxbRtbMzg7NTsyMDht4pWa4pWQ4pWQ4paI4paI4pWU4pWQ4pWQ4pWd4paI4paI4pWR4paI
4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdIOKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKV
kOKVkOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzE3Mm0gICDilojiloji
lZEgICDilojilojilZHilojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKVlyAg
4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTM2
bSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKV
kOKVkOKVnSAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXG1swbQogICAgICAgICAgICAgIBtbMW0b
WzM4OzU7MTAwbSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKV
lOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAg
ICAgICAgICAgIBtbMW0bWzM4OzU7MjE0bSAgIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSDilZrilZDi
lZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDi
lZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTcybeKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsyMDht4pSP4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSB
4pSB4pSB4pSB4pSB4pSB4pSB4pSB4pSTG1swbQogICAgICAgG1szODs1OzIwOG3ilIMbWzM4OzU7
MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNr
TWUgICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIMbWzBtCiAgICAgICAgG1szODs1OzIwOG3i
lIMbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEJl
bGFuZyBCdWthbiBTZWthZGFyIENvcmFrICAgIBtbMzg7NTsyMDhtIOKUgxtbMG0KICAgICAgICAb
WzM4OzU7MjA4beKUgxtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMTRt4p2vG1sz
ODs1OzI1NW0gR2FnYWggVGFucGEgUGFtZXIgICAgICAgICAgICAgG1szODs1OzIwOG0g4pSDG1sw
bQogICAgICAgIBtbMzg7NTsyMDht4pSDG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1
OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAg
ICAgICAgICAgICAgG1szODs1OzIwOG0g4pSDG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSDG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMTRt4piGIFRpZ2VyX0hlYXJ0IOKY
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
4paI4paI4paI4pWX4paI4paI4pWXICDilojilojilZcg4paI4paI4paI4paI4paI4pWXIOKWiOKW
iOKWiOKWiOKWiOKWiOKVlyDilojilojilZcgIOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgIBtb
MW0bWzM4OzU7NzVt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWRICDilojilojilZHi
lojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilojilojilZfilojilojilZEg
4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs2OW3ilojilojilojiloji
lojilojilojilZfilojilojilojilojilojilojilojilZHilojilojilojilojilojilojiloji
lZHilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilZTilZ0gG1swbQogICAg
ICAgICAgICAgG1sxbRtbMzg7NTs2M23ilZrilZDilZDilZDilZDilojilojilZHilojilojilZTi
lZDilZDilojilojilZHilojilojilZTilZDilZDilojilojilZHilojilojilZTilZDilZDiloji
lojilZfilojilojilZTilZDilojilojilZcgG1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs1
N23ilojilojilojilojilojilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg
4paI4paI4pWR4paI4paI4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVlxtbMG0KICAg
ICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWd
ICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ
4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7Njlt4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1Ozc1beKU
jOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgIBtbMzg7NTs3NW3i
lIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs4MW3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7NzVt4pSCG1swbQogICAgICAgIBtbMzg7
NTs3NW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODFt4p2vG1szODs1OzI1
NW0gVGVydXMgQmVyZ2VyYWsgTWFqdSAgICAgICAgICAgG1szODs1Ozc1bSDilIIbWzBtCiAgICAg
ICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs4MW3ina8b
WzM4OzU7MjU1bSBGb2t1cyBwYWRhIFR1anVhbiAgICAgICAgICAgICAbWzM4OzU7NzVtIOKUghtb
MG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1
OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAg
ICAgICAgICAgICAgG1szODs1Ozc1bSDilIIbWzBtCiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7
NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7ODFt4piGIFNoYXJrX01vZGUg4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTs3NW0gICAgIOKUghtbMG0KICAgICAgICAbWzM4
OzU7NzVt4pSU4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSYG1swbQoKCg==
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
kOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIwOG3ilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjE0
beKVlOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKV
kOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVlxtbMG0KICAgICAgIBtbMzg7NTsy
MTRt4pWRG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVt
IEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pWRG1swbQogICAgICAg
IBtbMzg7NTsyMTRt4pWRG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIyMG3ina8b
WzM4OzU7MjU1bSBKYXR1aCBCdWthbiBBa2hpciAgICAgICAgICAgICAbWzM4OzU7MjE0bSDilZEb
WzBtCiAgICAgICAgG1szODs1OzIxNG3ilZEbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4
OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFRlcmJha2FyIGxhbHUgVGVyYmFuZyBMYWdpICAgIBtbMzg7
NTsyMTRtIOKVkRtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVkRtbMzg7NTsyNTVtICAoIFxfX18v
ICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRtIOKVkRtbMG0KICAgICAgICAbWzM4
OzU7MjE0beKVkRtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIwbeKYhiBQ
aG9lbml4X1Jpc2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjE0bSAgICAg4pWR
G1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWdG1swbQoKCg==
' | base64 -d > ~/.config/morphshell
        case 25 # COSMOS
            set theme_name COSMOS
            set accent 875fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIEFMQU0gU0VNRVNU
QSAgOjogIMK3IMK3IMK3G1swbQogICAgICAbWzFtG1szODs1OzE0MW0g4paI4paI4paI4paI4paI
4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojilojilojilZfiloji
lojilojilZcgICDilojilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVlxtbMG0KICAgICAgG1sxbRtbMzg7NTsxMDVt4paI4paI4pWU4pWQ4pWQ4pWQ
4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd
4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKV
l+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgG1sxbRtbMzg7NTs2OW3ilojiloji
lZEgICAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKW
iOKVlOKWiOKWiOKWiOKWiOKVlOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKW
iOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgG1sxbRtbMzg7NTszM23ilojilojilZEgICAgIOKW
iOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVkeKVmuKW
iOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKVkOKW
iOKWiOKVkRtbMG0KICAgICAgG1sxbRtbMzg7NTsyN23ilZrilojilojilojilojilojilojilZfi
lZrilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilojilojilZHilojiloji
lZEg4pWa4pWQ4pWdIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKW
iOKWiOKWiOKWiOKWiOKVkRtbMG0KICAgICAgG1sxbRtbMzg7NTsxNDFtIOKVmuKVkOKVkOKVkOKV
kOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa
4pWQ4pWdICAgICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKV
kOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKUjOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUkBtbMG0KICAgICAgIBtbMzg7NTsxMDVt4pSC
G1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEhhbGxv
LCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7
NTsxMDVt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7
MjU1bSBLZWNpbCBkaSBIYWRhcGFuIExhbmdpdCAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAg
ICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxNDFt
4p2vG1szODs1OzI1NW0gQmVzYXIgZGFsYW0gUmFzYSBJbmdpbiBUYWh1ICAgG1szODs1OzEwNW3i
lIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAb
WzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAg
ICAgICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKU
ghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTQxbeKYhiBDb3Ntb3NfUnVu
IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAb
WzM4OzU7MTA1beKUlOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUmBtbMG0KCgo=
' | base64 -d > ~/.config/morphshell
        case 26 # JUNGLE
            set theme_name JUNGLE
            set accent 00d75f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzgybcK3IMK3IMK3ICA6OiAgSFVUQU4gUklNQkEg
IDo6ICDCtyDCtyDCtxtbMG0KICAgICAgIBtbMW0bWzM4OzU7ODJtICAgICDilojilojilZfiloji
lojilZcgICDilojilojilZfilojilojilojilZcgICDilojilojilZcg4paI4paI4paI4paI4paI
4paI4pWXIOKWiOKWiOKVlyAgICAg4paI4paI4paI4paI4paI4paI4paI4pWXG1swbQogICAgICAg
G1sxbRtbMzg7NTs0Nm0gICAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKW
iOKWiOKVlyAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdIOKWiOKWiOKVkSAgICAg
4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdG1swbQogICAgICAgG1sxbRtbMzg7NTs0MG0gICAgIOKW
iOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKWiOKWiOKVlyDilojilojilZHi
lojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAgICAg4paI4paI4paI4paI4paI4pWXICAb
WzBtCiAgICAgICAbWzFtG1szODs1OzM0beKWiOKWiCAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKW
iOKWiOKVkeKWiOKWiOKVkeKVmuKWiOKWiOKVl+KWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKV
keKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAgICAgICAbWzFtG1szODs1
OzI4beKVmuKWiOKWiOKWiOKWiOKWiOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKW
iOKWiOKVkSDilZrilojilojilojilojilZHilZrilojilojilojilojilojilojilZTilZ3iloji
lojilojilojilojilojilojilZfilojilojilojilojilojilojilojilZcbWzBtCiAgICAgICAb
WzFtG1szODs1OzgybSDilZrilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDi
lZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQogICAgICAgICAgICAg
ICAbWzJtG1szODs1OzQwbeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAb
WzBtCgogICAgICAgIBtbMzg7NTs0Nm3ilIzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lJAbWzBtCiAgICAgICAbWzM4OzU7NDZt4pWOG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4
OzU7ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1
OzQ2beKVjhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWOG1szODs1OzI1NW0gIC8gLj09PS4gXCAg
ICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIExpYXIgdGFwaSBUZXJhdHVyICAgICAgICAgICAg
IBtbMzg7NTs0Nm3ilY4bWzBtCiAgICAgICAgG1szODs1OzQ2beKVjhtbMzg7NTsyNTVtICBcLyA2
IDYgXC8gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBBbGFtIFB1bnlhIEF0dXJhbm55YSAg
ICAgICAgICAbWzM4OzU7NDZt4pWOG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7MjU1
bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtb
MG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NDZt4pWOG1swbQogICAg
ICAgIBtbMzg7NTs0Nm3ilY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1Ozgy
beKYhiBKdW5nbGVfTGlmZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7NDZt4pWO
G1swbQogICAgICAgIBtbMzg7NTs0Nm3ilJTilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lJgbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 27 # DESERT
            set theme_name DESERT
            set accent d7af87
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyM23CtyDCtyDCtyAgOjogIFBBREFORyBQQVNJ
UiAgOjogIMK3IMK3IMK3G1swbQogICAgICAgIBtbMW0bWzM4OzU7MjIzbeKWiOKWiOKWiOKWiOKW
iOKWiOKVlyDilojilojilojilojilojilojilojilZfilojilojilojilojilojilojilojilZfi
lojilojilojilojilojilojilojilZfilojilojilojilojilojilojilZcg4paI4paI4paI4paI
4paI4paI4paI4paI4pWXG1swbQogICAgICAgIBtbMW0bWzM4OzU7MjE3beKWiOKWiOKVlOKVkOKV
kOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKV
neKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KVmuKVkOKV
kOKWiOKWiOKVlOKVkOKVkOKVnRtbMG0KICAgICAgICAbWzFtG1szODs1OzE4MW3ilojilojilZEg
IOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4paI4pWX4paI
4paI4paI4paI4paI4pWXICDilojilojilojilojilojilojilZTilZ0gICDilojilojilZEgICAb
WzBtCiAgICAgICAgG1sxbRtbMzg7NTsxNzlt4paI4paI4pWRICDilojilojilZHilojilojilZTi
lZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAg4paI
4paI4pWU4pWQ4pWQ4paI4paI4pWXICAg4paI4paI4pWRICAgG1swbQogICAgICAgIBtbMW0bWzM4
OzU7MTQzbeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg
4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7MjIzbeKVmuKV
kOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZDilZDilZDi
lZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnSAgIOKV
muKVkOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxODFt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIxN23ilIzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJAbWzBtCiAgICAgICAbWzM4OzU7MjE3beKV
jhtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzIyM23ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKVjhtbMG0KICAgICAgICAbWzM4
OzU7MjE3beKVjhtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMjNt4p2vG1szODs1
OzI1NW0gU2VwaSB5YW5nIE1lbmd1YXRrYW4gICAgICAgICAgG1szODs1OzIxN23ilY4bWzBtCiAg
ICAgICAgG1szODs1OzIxN23ilY4bWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjIz
beKdrxtbMzg7NTsyNTVtIEJlcnRhaGFuIGRpIFNlZ2FsYSBNdXNpbSAgICAgIBtbMzg7NTsyMTdt
4pWOG1swbQogICAgICAgIBtbMzg7NTsyMTdt4pWOG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAg
G1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAg
ICAgICAgICAgICAgICAgICAgG1szODs1OzIxN23ilY4bWzBtCiAgICAgICAgG1szODs1OzIxN23i
lY4bWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIyM23imIYgRGVzZXJ0X1dh
bGsg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIxN23ilY4bWzBtCiAgICAgICAg
G1szODs1OzIxN23ilJTilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzi
lYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilYzilJgbWzBtCgoK
' | base64 -d > ~/.config/morphshell
        case 28 # FROST
            set theme_name FROST
            set accent afffff
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxOTVtwrcgwrcgwrcgIDo6ICBFTUJVTiBCRUtV
ICA6OiAgwrcgwrcgwrcbWzBtCiAgICAgICAgICAgIBtbMW0bWzM4OzU7MTk1beKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWX
IOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0K
ICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTlt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI
4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ
4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ4paI4paI4pWU4pWQ4pWQ4pWdG1swbQogICAgICAgICAgICAb
WzFtG1szODs1OzEyM23ilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlOKV
neKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAgIOKWiOKWiOKV
kSAgIBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs4N23ilojilojilZTilZDilZDilZ0gIOKW
iOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKV
kOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIBtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs1MW3i
lojilojilZEgICAgIOKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAg
ICAbWzFtG1szODs1OzE5NW3ilZrilZDilZ0gICAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWdIOKVmuKV
kOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ0gICDilZrilZDilZ0gICAb
WzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTIzbeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNTlt4pSM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pSQG1swbQogICAgICAgG1szODs1OzE1OW3ilY4bWzM4OzU7MjU1
bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsxOTVt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUg
ICAgICAgICAgICAgICAgG1szODs1OzE1OW3ilY4bWzBtCiAgICAgICAgG1szODs1OzE1OW3ilY4b
WzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MTk1beKdrxtbMzg7NTsyNTVtIERpbmdp
biB5YW5nIE1lbmVuYW5na2FuICAgICAgIBtbMzg7NTsxNTlt4pWOG1swbQogICAgICAgIBtbMzg7
NTsxNTlt4pWOG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzE5NW3ina8bWzM4OzU7
MjU1bSBKZXJuaWggc2VwZXJ0aSBFcyAgICAgICAgICAgICAbWzM4OzU7MTU5beKVjhtbMG0KICAg
ICAgICAbWzM4OzU7MTU5beKVjhtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt
4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAg
ICAgICAgIBtbMzg7NTsxNTlt4pWOG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pWOG1szODs1OzI1
NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxOTVt4piGIEZyb3N0X0JpdGUg4piGG1szODs1
OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxNTlt4pWOG1swbQogICAgICAgIBtbMzg7NTsxNTlt
4pSU4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM
4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pWM4pSYG1swbQoKCg==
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
ICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTU1beKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxOTFt4pWU
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWXG1swbQogICAgICAgG1szODs1OzE5MW3i
lZEbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjdt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzE5MW3ilZEbWzBtCiAgICAgICAgG1sz
ODs1OzE5MW3ilZEbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjI3beKdrxtbMzg7
NTsyNTVtIFN1YXJhIFNldGVsYWggS2lsYXQgICAgICAgICAgIBtbMzg7NTsxOTFt4pWRG1swbQog
ICAgICAgIBtbMzg7NTsxOTFt4pWRG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIy
N23ina8bWzM4OzU7MjU1bSBDZXBhdCwgVGVwYXQsIE1lbmdnZWxlZ2FyICAgICAbWzM4OzU7MTkx
beKVkRtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKVkRtbMzg7NTsyNTVtICAoIFxfX18vICkgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxOTFt4pWRG1swbQogICAgICAgIBtbMzg7NTsxOTFt
4pWRG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjdt4piGIFRodW5kZXJf
Qm9sdCDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxOTFt4pWRG1swbQogICAgICAg
IBtbMzg7NTsxOTFt4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQoKCg==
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
