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
    printf '  "'
    for ch in (string split '' -- $quote)
        printf '%s' $ch
        sleep 0.06
    end
    echo '"' 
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
lojilojilojilojilZfilojilojilZEgIOKWiOKWiCAgICAg4pWRG1swbQogICAgICAgICAgICAb
WzFtG1szODs1OzQ2bSDilZrilZDilZDilZDilZDilZDilZ0gICDilZrilZDilZ0gICDilZrilZDi
lZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZAg
ICAgIOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTszOW3ilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7NTFt4pWt4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTs1MW3ilIIbWzM4
OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3Jh
Y2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7NTFtICDilIIbWzBtCiAgICAgICAgG1szODs1OzUx
beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBT
dGF5IEN1cmlvdXMsIFN0YXkgRXRoaWNhbCAgICAbWzM4OzU7NTFt4pSCG1swbQogICAgICAgIBtb
Mzg7NTs1MW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7ODJt4p2vG1szODs1
OzI1NW0gQnJlYWsgTGltaXRzLCBOb3QgTGF3cyAgICAgICAgG1szODs1OzUxbeKUghtbMG0KICAg
ICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3i
l4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAg
ICAgICAgG1szODs1OzUxbeKUghtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW1f
X19vb29fX19vb29fX18gICAgIBtbMzg7NTs0Nm3imIYgQ3liZXJfU2VjdXJpdHkg4piGG1szODs1
OzI1NW0gICAgICAgICAgG1szODs1OzUxbeKUghtbMG0KICAgICAgICAbWzM4OzU7NTFt4pWw4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoK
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
ICDilZrilZAgICAgICAgIOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTht
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1sz
ODs1OzgybeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAb
WzM4OzU7ODJt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7NDZt4p2vG1szODs1
OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzgybSAg4pSCG1swbQog
ICAgICAgIBtbMzg7NTs4Mm3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7NDZt
4p2vG1szODs1OzI1NW0gV2l0aCBHcmVhdCBQb3dlciAgICAgICAgICAgICAgG1szODs1OzgybeKU
ghtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1sz
ODs1OzQ2beKdrxtbMzg7NTsyNTVtIENvbWVzIEdyZWF0IFJlc3BvbnNpYmlsaXR5ICAgIBtbMzg7
NTs4Mm3ilIIbWzBtCiAgICAgICAgG1szODs1OzgybeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVt
ICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIIbWzBtCiAgICAgICAgG1szODs1Ozgy
beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKYhiBSb290X0Fj
Y2VzcyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7ODJt4pSCG1swbQogICAgICAg
IBtbMzg7NTs4Mm3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgo=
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
lZrilZDilZ0gICDilZrilZAgICAgIOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7
NTsxNDFt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4Yg
IOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAg
ICAgG1szODs1OzE0MW3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAg
ICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMTNt
4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzE0MW0g
IOKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAg
IBtbMzg7NTsyMTNt4p2vG1szODs1OzI1NW0gVGhlIE93bCBOZXZlciBTbGVlcHMgICAgICAgICAg
G1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgXC8g
NiA2IFwvICAgICAbWzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIENvZGUsIENvZmZlZSAmIEN1cmlv
c2l0eSAgICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDFt4pSCG1szODs1
OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRl
YU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBt
CiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1sz
ODs1OzIxOW3imIYgTmlnaHRfT3dsIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAgG1szODs1
OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilbDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDila8bWzBtCgo=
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
OzUxbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4
OzU7NTFt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzUxbSAg4pSCG1swbQogICAg
ICAgIBtbMzg7NTs1MW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODJt4p2v
G1szODs1OzI1NW0gQmUgRXRoaWNhbCBIYWNraW5nICAgICAgICAgICAgG1szODs1OzUxbeKUghtb
MG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1
OzgybeKdrxtbMzg7NTsyNTVtIE5vdCBhIENyaW1pbmFsICYgRW5qb3kgICAgICAgIBtbMzg7NTs1
MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzUxbeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAg
IBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzUxbeKU
ghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjAxbeKYhiBSZXZlcnNlX0Vu
Z2luZWVyaW5nIOKYhhtbMzg7NTsyNTVtICAgICAbWzM4OzU7NTFt4pSCG1swbQogICAgICAgIBtb
Mzg7NTs1MW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgo=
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
lZrilZAgIOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTszNG3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7NDZt4pWt4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIb
WzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBIYWxsbywg
Q3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7NDZtICDilIIbWzBtCiAgICAgICAgG1szODs1
OzQ2beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1
bSBJa3V0aSBLZWxpbmNpIFB1dGloICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAg
IBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7ODJt4p2vG1sz
ODs1OzI1NW0gRHVuaWEgZGkgQmFsaWsgS29kZSAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0K
ICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIy
Nm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAg
ICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1
NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Mm3imIYgTWF0cml4X01vZGUg4piGG1szODs1
OzI1NW0gICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWw
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paIICAgIOKVkSAgIBtb
MG0KICAgICAgICAgICAbWzFtG1szODs1OzI0OG0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKV
kOKVnSAg4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDi
lZDilZ0gICDilZrilZAgICAg4pWdICAgG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzI0
NW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAb
WzM4OzU7MjUwbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAg
ICAbWzM4OzU7MjUwbeKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzI1NW3ina8b
WzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MjUwbSAg4pSC
G1swbQogICAgICAgIBtbMzg7NTsyNTBt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1sz
ODs1OzI1NW3ina8bWzM4OzU7MjU1bSBCZXJnZXJhayBkYWxhbSBTZW55YXAgICAgICAgICAbWzM4
OzU7MjUwbSDilIIbWzBtCiAgICAgICAgG1szODs1OzI1MG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2
IFwvICAgICAbWzM4OzU7MjU1beKdrxtbMzg7NTsyNTVtIFRhbnBhIEplamFrLCBUYW5wYSBTdWFy
YSAgICAgIBtbMzg7NTsyNTBtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKUghtbMzg7NTsy
NTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFN
G1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyNTBtIOKUghtbMG0K
ICAgICAgICAbWzM4OzU7MjUwbeKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4
OzU7MjU1beKYhiBHaG9zdF9Nb2RlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7
MjUwbSAgICAg4pSCG1swbQogICAgICAgIBtbMzg7NTsyNTBt4pWw4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
neKVmuKVkOKVkOKVkOKVkOKVkOKVkCAgICAgICAg4pWdG1swbQogICAgICAgICAgICAgICAbWzJt
G1szODs1OzIxNG3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAg
IOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoK
ICAgICAgICAbWzM4OzU7MjE0beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtb
MG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1
OzIyNm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7
MjE0bSAg4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIC8gLj09PS4g
XCAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBNYWluIFNlcml1cywgQmVsYWphciBTZXJp
dXMgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVt
ICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gU2tvciBUaW5nZ2ksIEV0
aWthIFRpbmdnaSAgICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIb
WzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1H
c21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE0beKU
ghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAg
ICAbWzM4OzU7MjI2beKYhiBQaXhlbF9QbGF5IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAb
WzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVsOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
iCAgICDilZEbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTs0NW0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ
4pWdICDilZrilZDilZDilZDilZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDi
lZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWQ4pWQICAgIOKVnRtbMG0KICAgICAgICAg
ICAgICAgG1sybRtbMzg7NTszOW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAG1swbQoKICAgICAgICAbWzM4OzU7Mzlt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAg
IBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAb
WzM4OzU7MzltICDilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtICAvIC49
PT0uIFwgICAgIBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgZGkgUGVybXVrYWFuICAg
ICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQogICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1
bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7NTFt4p2vG1szODs1OzI1NW0gS3VhdCBkaSBLZWRhbGFt
YW4gICAgICAgICAgICAgG1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1sz
ODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3Nt
WHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzM5beKUghtb
MG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtb
Mzg7NTs1MW3imIYgRGVlcF9PY2VhbiDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1
OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWvG1swbQoKCg==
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
lZAgICAgICAgICAgICDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjE0beKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsy
MDht4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7
NTsyMDht4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsy
NTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsyMDhtICDilIIbWzBtCiAg
ICAgICAgG1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjI2
beKdrxtbMzg7NTsyNTVtIFBhbmFzIHRhcGkgVGVya2VuZGFsaSAgICAgICAgIBtbMzg7NTsyMDht
4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAg
G1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBCYWthciBSYXNhIE1hbGFzbXUgICAgICAgICAgICAb
WzM4OzU7MjA4beKUghtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUghtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSCG1swbQogICAgICAgIBtb
Mzg7NTsyMDht4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjZt4piG
IEZpcmVfU3Bpcml0IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSCG1sw
bQogICAgICAgIBtbMzg7NTsyMDht4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWv
G1swbQoKCg==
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
kOKVkOKVkOKVkCAgICAgICAgICAgICAgICDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4
OzU7MTE3beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peG
ICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAg
ICAgIBtbMzg7NTs4MW3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAg
ICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE1OW3i
na8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7ODFtICDi
lIIbWzBtCiAgICAgICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtb
Mzg7NTsxNTlt4p2vG1szODs1OzI1NW0gS2VwYWxhIERpbmdpbiwgSGF0aSBUZW5hbmcgICAgG1sz
ODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBc
LyAgICAgG1szODs1OzE1OW3ina8bWzM4OzU7MjU1bSBGb2t1cyBUYWphbSwgTG9naWthIEplcm5p
aCAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAg
KCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0b
WzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAg
IBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE1OW3i
mIYgSWNlX0ZvY3VzIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtb
MG0KICAgICAgICAbWzM4OzU7ODFt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWv
G1swbQoKCg==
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
IBtbMzg7NTsxMzVt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAg
ICAgIBtbMzg7NTsxMzVt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTc3beKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxMzVtICDi
lIIbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAb
WzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIERpIEFudGFyYSBCaW50YW5nICAgICAgICAgICAgIBtb
Mzg7NTsxMzVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSCG1szODs1OzI1NW0gIFwvIDYg
NiBcLyAgICAgG1szODs1OzE3N23ina8bWzM4OzU7MjU1bSBQZW5hc2FyYW4gVGFucGEgQmF0YXMg
ICAgICAgICAbWzM4OzU7MTM1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUghtbMzg7NTsy
NTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFN
G1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMzVt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsxMzVt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7
NTsxNzdt4piGIEdhbGF4eV9SdW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsx
MzVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWvG1swbQoKCg==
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
lIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNjht4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW0gICAuLSIiIi0u
ICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAg
ICAgIBtbMzg7NTsxNjhtICDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1
bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIERpc2lwbGluIGFkYWxh
aCBTZW5qYXRhICAgICAgIBtbMzg7NTsxNjhtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTY4beKU
ghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gU2Fi
YXIgYWRhbGFoIEtla3VhdGFuICAgICAgICAgG1szODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxNjht4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4
OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAg
G1szODs1OzE2OG0g4pSCG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW1fX19v
b29fX19vb29fX18gICAgIBtbMzg7NTsyMTBt4piGIFNhbXVyYWlfV2F5IOKYhhtbMzg7NTsyNTVt
ICAgICAgICAgICAgIBtbMzg7NTsxNjhtICAgICDilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3i
lbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK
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
IOKVmuKVkOKVnSAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkCAgIOKVnRtbMG0KICAgICAgICAgICAg
ICAgG1sybRtbMzg7NTsxNzht4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gBtbMG0KCiAgICAgICAgG1szODs1OzE3OG3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDila4bWzBtCiAgICAgICAgG1szODs1OzE3OG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAg
IBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAg
G1szODs1OzE3OG0gIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTc4beKUghtbMzg7NTsyNTVtICAv
IC49PT0uIFwgICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gUGV0YSBkaSBUYW5nYW4sIEFu
Z2luIGRpIExheWFyG1szODs1OzE3OG0g4pSCG1swbQogICAgICAgIBtbMzg7NTsxNzht4pSCG1sz
ODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYXJ0YSBL
YXJ1biBCZXJuYW1hIElsbXUgICAgICAbWzM4OzU7MTc4bSDilIIbWzBtCiAgICAgICAgG1szODs1
OzE3OG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsy
NTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4
OzU7MTc4bSDilIIbWzBtCiAgICAgICAgG1szODs1OzE3OG3ilIIbWzM4OzU7MjU1bV9fX29vb19f
X29vb19fXyAgICAgG1szODs1OzIyMG3imIYgUGlyYXRlX0xpZmUg4piGG1szODs1OzI1NW0gICAg
ICAgICAgICAgG1szODs1OzE3OG0gICAgIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVsOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
muKVkCAgICDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7NDRt4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzQ0beKV
reKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7NDRt
4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7ODZt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzQ0bSAg4pSCG1swbQogICAgICAgIBtb
Mzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODZt4p2vG1szODs1
OzI1NW0gTG9naWthIGRpIEF0YXMgU2VnYWxhbnlhICAgICAgG1szODs1OzQ0bSDilIIbWzBtCiAg
ICAgICAgG1szODs1OzQ0beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs4Nm3i
na8bWzM4OzU7MjU1bSBQcmVzaXNpIFRhbnBhIExlbGFoICAgICAgICAgICAbWzM4OzU7NDRtIOKU
ghtbMG0KICAgICAgICAbWzM4OzU7NDRt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1sz
ODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAgICAgICAgG1szODs1OzQ0bSDilIIbWzBtCiAgICAgICAgG1szODs1OzQ0beKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7ODZt4piGIFJvYm90X01vZGUg4piG
G1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTs0NG0gICAgIOKUghtbMG0KICAgICAgICAb
WzM4OzU7NDRt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
gOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIwMm3ila3ilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAg
IC4tIiIiLS4gICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAg
ICAgICAgICAgICAgG1szODs1OzIwMm0gIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtb
Mzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gS2VrdWF0
YW4gZGVuZ2FuIEtlbmRhbGkgICAgICAgG1szODs1OzIwMm0g4pSCG1swbQogICAgICAgIBtbMzg7
NTsyMDJt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIxNG3ina8bWzM4OzU7
MjU1bSBUZXJiYW5nIExlYmloIFRpbmdnaSAgICAgICAgICAbWzM4OzU7MjAybSDilIIbWzBtCiAg
ICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2
beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAg
ICAgICAgICAbWzM4OzU7MjAybSDilIIbWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7
MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIxNG3imIYgRHJhZ29uX0hlYXJ0IOKYhhtb
Mzg7NTsyNTVtICAgICAgICAgICAgG1szODs1OzIwMm0gICAgIOKUghtbMG0KICAgICAgICAbWzM4
OzU7MjAybeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
IOKWiOKWiCAgICAgICAgICAg4pWRG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzU3
bSDilZrilojilojilojilojilZTilZ0g4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI
4pWR4paI4paI4paI4paI4paI4paI4pWUICAgICAgICAgICDilZ0bWzBtCiAgICAgICAgICAgICAg
ICAgIBtbMW0bWzM4OzU7MTQxbSAg4pWa4pWQ4pWQ4pWQ4pWdICAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ
4pWdIOKVmuKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkCAgICAgICAgICAg4pWdIBtbMG0KICAgICAg
ICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAgLi0iIiIt
LiAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAg
ICAgICAbWzM4OzU7MTA1bSAg4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1
NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBTdW55aSB0YXBpIFBl
bnVoIEFydGkgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKU
ghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxNDFt4p2vG1szODs1OzI1NW0gS29z
b25nIEJ1a2FuIEJlcmFydGkgSGlsYW5nICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7
NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAb
WzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtX19fb29v
X19fb29vX19fICAgICAbWzM4OzU7MTQxbeKYhiBWb2lkX1NwYWNlIOKYhhtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKVsOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
4pWdICDilZrilZDilZDilZAgICAgICAg4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1
OzEyOW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAg
ICAbWzM4OzU7MTY1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAg
ICAgICAbWzM4OzU7MTY1beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzIwMW3i
na8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MTY1bSAg
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNjVt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAg
G1szODs1OzIwMW3ina8bWzM4OzU7MjU1bSBUZXJhbmcgZGkgVGVuZ2FoIE1hbGFtICAgICAgICAb
WzM4OzU7MTY1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUghtbMzg7NTsyNTVtICBcLyA2
IDYgXC8gICAgIBtbMzg7NTsyMDFt4p2vG1szODs1OzI1NW0gV2FybmEgeWFuZyBCZXJhbmkgSGlk
dXAgICAgICAgG1szODs1OzE2NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIIbWzM4OzU7
MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTY1beKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTY1beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4
OzU7MjAxbeKYhiBOZW9uX0xpZ2h0cyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7
MTY1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTY1beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKVrxtbMG0KCgo=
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
lZTilZDilZDilojilojilZfilojilojilZHilZrilojilojilZTilZ3ilojiloggICDilZEbWzBt
CiAgICAgICAgICAbWzFtG1szODs1OzUxbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkSAgIOKWiOKW
iOKVkSAgIOKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAg4paI4paI4pWR4paI
4paI4pWRIOKVmuKVkOKVnSDilojilojilZEbWzBtCiAgICAgICAgICAbWzFtG1szODs1Ozc1beKV
muKVkOKVkOKVkOKVkOKVkOKVkOKVnSAgIOKVmuKVkOKVnSAgICDilZrilZDilZDilZDilZDilZDi
lZ0g4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gICAgIOKVmuKVkCAgIOKVnRtbMG0KICAg
ICAgICAgICAgICAgG1sybRtbMzg7NTs2M23ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7Njlt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIi
LS4gICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAg
ICAgICAbWzM4OzU7NjltICDilIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVt
ICAvIC49PT0uIFwgICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgU2ViZWx1bSBQ
ZXRpciAgICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4
OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7NzVt4p2vG1szODs1OzI1NW0gS3VhdCBNZW5n
aGFkYXBpIEFuZ2luICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt
4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAb
WzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzY5
beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18g
ICAgIBtbMzg7NTs3NW3imIYgU3Rvcm1fUmlkZXIg4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
G1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==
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
IOKVmuKVkCAgICDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTE3beKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNTNt
4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsx
NTNt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTg5beKdrxtbMzg7NTsyNTVt
IEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNtICDilIIbWzBtCiAgICAg
ICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MTg5beKd
rxtbMzg7NTsyNTVtIExlbWJ1dCB0YXBpIFBhc3RpICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSC
G1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1sz
ODs1OzE4OW3ina8bWzM4OzU7MjU1bSBCZXJzaW5hciBUYW5wYSBCZXJpc2lrICAgICAgICAbWzM4
OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtICAoIFxfX18v
ICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQogICAgICAgIBtbMzg7
NTsxNTNt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxODlt4piGIEx1
bmFyX0dsb3cg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxNTNt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsxNTNt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1sw
bQoKCg==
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
iCAgICAg4pWXG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzIwMm3ilojilojilojilojiloji
lojilojilZHilZrilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilojiloji
lZfilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAgICAgICAg
ICAbWzFtG1szODs1OzIyNm3ilZrilZDilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ
4pWdICDilZrilZAgICAgIOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMTRt4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1
OzIyMG3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1sz
ODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjZt4p2vG1szODs1
OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzIyMG0gIOKUghtbMG0K
ICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsy
MjZt4p2vG1szODs1OzI1NW0gVGVyYml0IGRhbiBCZXJzaW5hciAgICAgICAgICAgG1szODs1OzIy
MG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAg
ICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEhhbmdhdCB1bnR1ayBTZW11YSAgICAgICAgICAg
IBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt4pSCG1szODs1OzI1NW0gICgg
XF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1sz
ODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIyMG3ilIIbWzBtCiAgICAgICAg
G1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIyNm3i
mIYgU29sYXJfUG93ZXIg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIyMG3ilIIb
WzBtCiAgICAgICAgG1szODs1OzIyMG3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
la8bWzBtCgoK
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
4pWU4pWQ4pWQ4pWdICDilojilojilZTilZDilZDilojiloggICAgICAg4pWXG1swbQogICAgICAg
ICAgICAgICAbWzFtG1szODs1OzQwbSDilZrilojilojilojilojilZTilZ0g4paI4paI4pWR4paI
4paI4pWRICAgICDilojilojilojilojilojilojilojilZfilojilojilZEgIOKWiOKWiCAgICAg
ICDilZEbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTU0bSAg4pWa4pWQ4pWQ4pWQ4pWd
ICDilZrilZDilZ3ilZrilZDilZ0gICAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKV
nSAg4pWa4pWQICAgICAgIOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Mm3ilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7
MTE4beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4
OzU7MTE4beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7
MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MTE4bSAg4pSCG1swbQog
ICAgICAgIBtbMzg7NTsxMTht4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE1
NG3ina8bWzM4OzU7MjU1bSBEaWFtLCBDZXBhdCwgVGVwYXQgICAgICAgICAgICAbWzM4OzU7MTE4
bSDilIIbWzBtCiAgICAgICAgG1szODs1OzExOG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAg
ICAbWzM4OzU7MTU0beKdrxtbMzg7NTsyNTVtIEphbmdhbiBHYW5nZ3UgeWFuZyBUZW5hbmcgICAg
IBtbMzg7NTsxMThtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MTE4beKUghtbMzg7NTsyNTVtICAo
IFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMThtIOKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTE4beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTU0
beKYhiBWaXBlcl9TdHJpa2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MTE4bSAg
ICAg4pSCG1swbQogICAgICAgIBtbMzg7NTsxMTht4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWvG1swbQoKCg==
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
4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paIICAgICAgICDilZEgICAg
IBtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTJtIOKVmuKVkOKVkOKVneKVmuKVkOKV
kOKVnSAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKV
kCAgICAgICAg4pWdICAgICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTEwbeKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsx
NDZt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7
NTsxNDZt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTUybeKdrxtbMzg7NTsy
NTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZtICDilIIbWzBtCiAg
ICAgICAgG1szODs1OzE0Nm3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MTUy
beKdrxtbMzg7NTsyNTVtIFNldGlhIHBhZGEgS2F3YW5hbiAgICAgICAgICAgIBtbMzg7NTsxNDZt
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDZt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAg
G1szODs1OzE1Mm3ina8bWzM4OzU7MjU1bSBCZXJhbmkgQmVyamFsYW4gU2VuZGlyaSAgICAgICAb
WzM4OzU7MTQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUghtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxNDZt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxNTJt4piG
IFdvbGZfUGFjayDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsxNDZt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWv
G1swbQoKCg==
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
kOKVkOKWiOKWiCAgICAgICDilZcbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNzJtICAg
4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWRICDilojilojilojilZfilojilojilojiloji
lojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVnRtbMG0KICAgICAgICAgICAgICAbWzFtG1sz
ODs1OzEzNm0gICDilojilojilZEgICDilojilojilZHilojilojilZEgICDilojilojilZHiloji
lojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAg
ICAbWzFtG1szODs1OzEwMG0gICDilojilojilZEgICDilojilojilZHilZrilojilojilojiloji
lojilojilZTilZ3ilojilojilojilojilojilojilojilZfilojilojilZEgIOKWiOKWiOKVkRtb
MG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG0gICDilZrilZDilZ0gICDilZrilZDilZ0g
4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg
4pWa4pWQICAgICAgIOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxNzJt4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIw
OG3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1
OzIwOG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1
NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgG1szODs1OzIwOG0gIOKUghtbMG0KICAg
ICAgICAbWzM4OzU7MjA4beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMTRt
4p2vG1szODs1OzI1NW0gQmVsYW5nIEJ1a2FuIFNla2FkYXIgQ29yYWsgICAgG1szODs1OzIwOG0g
4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAg
G1szODs1OzIxNG3ina8bWzM4OzU7MjU1bSBHYWdhaCBUYW5wYSBQYW1lciAgICAgICAgICAgICAb
WzM4OzU7MjA4bSDilIIbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bSAgKCBc
X19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4
OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4bSDilIIbWzBtCiAgICAgICAg
G1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIxNG3i
mIYgVGlnZXJfSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIwOG0gICAg
IOKUghtbMG0KICAgICAgICAbWzM4OzU7MjA4beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKVrxtbMG0KCgo=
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
lojilZfilojilojilZTilZDilojiloggICAgIOKVlyAbWzBtCiAgICAgICAgICAgICAbWzFtG1sz
ODs1OzU3beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI
4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWXG1sw
bQogICAgICAgICAgICAgG1sxbRtbMzg7NTs4MW3ilZrilZDilZDilZDilZDilZDilZDilZ3ilZri
lZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3i
lZrilZDilZ0gIOKVmuKVkCAgICAg4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzY5
beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtb
Mzg7NTs3NW3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAg
G1szODs1Ozc1beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzgxbeKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTs3NW0gIOKUghtbMG0K
ICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1Ozgx
beKdrxtbMzg7NTsyNTVtIFRlcnVzIEJlcmdlcmFrIE1hanUgICAgICAgICAgIBtbMzg7NTs3NW0g
4pSCG1swbQogICAgICAgIBtbMzg7NTs3NW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAb
WzM4OzU7ODFt4p2vG1szODs1OzI1NW0gRm9rdXMgcGFkYSBUdWp1YW4gICAgICAgICAgICAgG1sz
ODs1Ozc1bSDilIIbWzBtCiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtICAoIFxfX18v
ICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs3NW0g4pSCG1swbQogICAgICAgIBtbMzg7
NTs3NW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzgxbeKYhiBTaGFy
a19Nb2RlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7NzVtICAgICDilIIbWzBt
CiAgICAgICAgG1szODs1Ozc1beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtb
MG0KCgo=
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
beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7
MjE0beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1
bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MjE0bSAg4pSCG1swbQogICAg
ICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIyMG3i
na8bWzM4OzU7MjU1bSBKYXR1aCBCdWthbiBBa2hpciAgICAgICAgICAgICAbWzM4OzU7MjE0bSDi
lIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAb
WzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIFRlcmJha2FyIGxhbHUgVGVyYmFuZyBMYWdpICAgIBtb
Mzg7NTsyMTRtIOKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7
NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRtIOKUghtbMG0KICAgICAgICAb
WzM4OzU7MjE0beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIwbeKY
hiBQaG9lbml4X1Jpc2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjE0bSAgICAg
4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pWvG1swbQoKCg==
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
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKVreKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTA1beKU
ghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxs
bywgQ3JhY2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MTA1bSAg4pSCG1swbQogICAgICAgIBtb
Mzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE0MW3ina8bWzM4
OzU7MjU1bSBLZWNpbCBkaSBIYWRhcGFuIExhbmdpdCAgICAgICAbWzM4OzU7MTA1beKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsx
NDFt4p2vG1szODs1OzI1NW0gQmVzYXIgZGFsYW0gUmFzYSBJbmdpbiBUYWh1ICAgG1szODs1OzEw
NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAg
ICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAg
ICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1
beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTQxbeKYhiBDb3Ntb3Nf
UnVuIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTA1beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
WzBtCgogICAgICAgIBtbMzg7NTs0Nm3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
la4bWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1sz
ODs1OzgybeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7
NTs0Nm0gIOKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gIC8gLj09PS4g
XCAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIExpYXIgdGFwaSBUZXJhdHVyICAgICAgICAg
ICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICBc
LyA2IDYgXC8gICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBBbGFtIFB1bnlhIEF0dXJhbm55
YSAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7
MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVh
TRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQog
ICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1
OzgybeKYhiBKdW5nbGVfTGlmZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7NDZt
4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDila8bWzBtCgoK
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
muKVkCDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTgxbeKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsyMTdt4pWt
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsyMTdt
4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjIzbeKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdtICDilIIbWzBtCiAgICAgICAg
G1szODs1OzIxN23ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjIzbeKdrxtb
Mzg7NTsyNTVtIFNlcGkgeWFuZyBNZW5ndWF0a2FuICAgICAgICAgIBtbMzg7NTsyMTdt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsyMTdt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1
OzIyM23ina8bWzM4OzU7MjU1bSBCZXJ0YWhhbiBkaSBTZWdhbGEgTXVzaW0gICAgICAbWzM4OzU7
MjE3beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE3beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVt
ICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pSCG1swbQogICAgICAgIBtbMzg7NTsy
MTdt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjNt4piGIERlc2Vy
dF9XYWxrIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pSCG1swbQogICAg
ICAgIBtbMzg7NTsyMTdt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoK
Cg==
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
kOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ0gICDilZrilZAgICAg4pWd
ICAgG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzEyM23ilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTU5beKVreKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTU5beKUghtbMzg7
NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE5NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3Jh
Y2tNZSAgICAgICAgICAgICAgICAbWzM4OzU7MTU5bSAg4pSCG1swbQogICAgICAgIBtbMzg7NTsx
NTlt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE5NW3ina8bWzM4OzU7MjU1
bSBEaW5naW4geWFuZyBNZW5lbmFuZ2thbiAgICAgICAbWzM4OzU7MTU5beKUghtbMG0KICAgICAg
ICAbWzM4OzU7MTU5beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxOTVt4p2v
G1szODs1OzI1NW0gSmVybmloIHNlcGVydGkgRXMgICAgICAgICAgICAgG1szODs1OzE1OW3ilIIb
WzBtCiAgICAgICAgG1szODs1OzE1OW3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4
OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAg
ICAgICAgICAgICAgICAbWzM4OzU7MTU5beKUghtbMG0KICAgICAgICAbWzM4OzU7MTU5beKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTk1beKYhiBGcm9zdF9CaXRlIOKY
hhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTU5beKUghtbMG0KICAgICAgICAbWzM4
OzU7MTU5beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=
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
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxOTFt4pWt
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxOTFt
4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjI3beKdrxtbMzg7NTsyNTVtIEhh
bGxvLCBDcmFja01lICAgICAgICAgICAgICAgIBtbMzg7NTsxOTFtICDilIIbWzBtCiAgICAgICAg
G1szODs1OzE5MW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjI3beKdrxtb
Mzg7NTsyNTVtIFN1YXJhIFNldGVsYWggS2lsYXQgICAgICAgICAgIBtbMzg7NTsxOTFt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsxOTFt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1
OzIyN23ina8bWzM4OzU7MjU1bSBDZXBhdCwgVGVwYXQsIE1lbmdnZWxlZ2FyICAgICAbWzM4OzU7
MTkxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVt
ICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxOTFt4pSCG1swbQogICAgICAgIBtbMzg7NTsx
OTFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjdt4piGIFRodW5k
ZXJfQm9sdCDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxOTFt4pSCG1swbQogICAg
ICAgIBtbMzg7NTsxOTFt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoK
Cg==
' | base64 -d > ~/.config/morphshell
    end
    printf '%s\n' $index > $index_file
    __morphshell_starship $accent
    if command -q tte
        tte --frame-rate 666 -i ~/.config/morphshell --random-effect; printf "\033[K"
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
