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
        "Tetap rendah hati, setinggi apa pun aksesmu."
    mkdir -p ~/.config
    set -l motto_file ~/.config/morphshell-motto-index
    set -l motto_last -1
    if test -r $motto_file
        read motto_last < $motto_file
    end
    if not contains -- $motto_last 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29
        set motto_last -1
    end
    set -l motto_index (random 0 29)
    while test $motto_index -eq $motto_last
        set motto_index (random 0 29)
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
            printf '%s' 'CiAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8gQ1lCRVJTUEFDRSAgOjogIMK3IMK3IMK3
G1swbQogICAgICAgICAgICAbWzFtG1szODs1OzUxbSDilojilojilojilojilojilojilZfilojilojilZcgICDilojilojilZfi
lojilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAg
ICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZTilZDilZDilZDilZDilZ3ilZrilojilojilZcg4paI4paI4pWU4pWd4paI
4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXG1swbQog
ICAgICAgICAgICAbWzFtG1szODs1OzM5beKWiOKWiOKVkSAgICAgIOKVmuKWiOKWiOKWiOKWiOKVlOKVnSDilojilojilojiloji
lojilojilZTilZ3ilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVnRtbMG0KICAgICAgICAgICAgG1sx
bRtbMzg7NTszM23ilojilojilZEgICAgICAg4pWa4paI4paI4pWU4pWdICDilojilojilZTilZDilZDilojilojilZfilojiloji
lZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs4Mm3ilZriloji
lojilojilojilojilojilZcgICDilojilojilZEgICDilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojiloji
lojilZfilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTs0Nm0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ
4pWdICAg4pWa4pWQ4pWdICAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg
4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzM5beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAg
ICAgIBtbMzg7NTs1MW3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzUxbeKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1Ozgy
beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7NTFt4pSCG1swbQogICAgICAgIBtb
Mzg7NTs1MW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gU3RheSBDdXJpb3Vz
LCBTdGF5IEV0aGljYWwgICAgG1szODs1OzUxbeKUghtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW0gIFwvIDYg
NiBcLyAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEJyZWFrIExpbWl0cywgTm90IExhd3MgICAgICAgIBtbMzg7NTs1MW3i
lIIbWzBtCiAgICAgICAgG1szODs1OzUxbeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1
OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs1MW3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzUxbeKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7NDZt4piGIEN5YmVyX1NlY3Vy
aXR5IOKYhhtbMzg7NTsyNTVtICAgICAgICAgIBtbMzg7NTs1MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzUxbeKVsOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCg==' | base64 -d > ~/.config/morphshell
        case 1 # ROOT
            set theme_name ROOT
            set accent 5fff5f
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7NDZtwrcgwrcgwrcgIDo6ICBBQ0NFU1MgR1JBTlRFRCAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWX
ICDilojilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4paI4paI4pWXG1swbQogICAgICAgICAgICAgICAbWzFt
G1szODs1OzgybeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKV
kOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTht
4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI
4pWRICAgG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzE1NG3ilojilojilZTilZDilZDilojilojilZfilojilojilZEg
ICDilojilojilZHilojilojilZEgICDilojilojilZEgICDilojilojilZEgICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4
OzU7MTkwbeKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4pWa4paI4paI4paI4paI4paI4paI
4pWU4pWdICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzIyNm3ilZrilZDilZ0gIOKVmuKVkOKV
nSDilZrilZDilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSAgICDilZrilZDilZ0gICAbWzBtCiAgICAgICAg
ICAgICAgIBtbMm0bWzM4OzU7MTE4beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTs4Mm3ila3ilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAg
ICAgICAgG1szODs1OzgybeKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzQ2beKdrxtbMzg7NTsyNTVtIEhhbGxv
LCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7ODJt4pSCG1swbQogICAgICAgIBtbMzg7NTs4Mm3ilIIbWzM4OzU7MjU1
bSAgLyAuPT09LiBcICAgICAbWzM4OzU7NDZt4p2vG1szODs1OzI1NW0gV2l0aCBHcmVhdCBQb3dlciAgICAgICAgICAgICAgG1sz
ODs1OzgybeKUghtbMG0KICAgICAgICAbWzM4OzU7ODJt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzQ2beKd
rxtbMzg7NTsyNTVtIENvbWVzIEdyZWF0IFJlc3BvbnNpYmlsaXR5ICAgIBtbMzg7NTs4Mm3ilIIbWzBtCiAgICAgICAgG1szODs1
OzgybeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1sw
bRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTs4Mm3ilIIbWzBtCiAgICAgICAgG1szODs1OzgybeKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKYhiBSb290X0FjY2VzcyDimIYbWzM4OzU7MjU1bSAgICAg
ICAgICAgICAbWzM4OzU7ODJt4pSCG1swbQogICAgICAgIBtbMzg7NTs4Mm3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgo=' | base64 -d > ~/.config/morphshell
        case 2 # NIGHT
            set theme_name NIGHT
            set accent af87ff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7OTltwrcgwrcgwrcgIDo6ICBXRUxDT01FIFRPIFRIRSBOSUdIVCAgOjogIMK3IMK3IMK3
G1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTs5OW3ilojilojilojilZcgICDilojilojilZfilojilojilZcgIOKWiOKWiOKW
iOKWiOKWiOKWiOKVlyDilojilojilZcgIOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAg
ICAgIBtbMW0bWzM4OzU7MTA1beKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWR4paI4paI4pWRIOKWiOKWiOKVlOKVkOKVkOKVkOKV
kOKVnSDilojilojilZEgIOKWiOKWiOKVkeKVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgIBtbMW0b
WzM4OzU7MTQxbeKWiOKWiOKVlOKWiOKWiOKVlyDilojilojilZHilojilojilZEg4paI4paI4pWRICDilojilojilojilZfiloji
lojilojilojilojilojilojilZEgICDilojilojilZEgICAbWzBtCiAgICAgICAgICAgICAbWzFtG1szODs1OzE3N23ilojiloji
lZHilZrilojilojilZfilojilojilZHilojilojilZEg4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI
4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgICAgG1sxbRtbMzg7NTsyMTNt4paI4paI4pWRIOKVmuKWiOKWiOKWiOKW
iOKVkeKWiOKWiOKVkSDilZrilojilojilojilojilojilojilZTilZ3ilojilojilZEgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAg
IBtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE5beKVmuKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZri
lZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZ0gICDilZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtb
Mm0bWzM4OzU7MTQxbeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNDFt4pWt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtb
Mzg7NTsxNDFt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjEzbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFj
a01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTQxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTQxbeKUghtbMzg7NTsyNTVtICAv
IC49PT0uIFwgICAgIBtbMzg7NTsyMTNt4p2vG1szODs1OzI1NW0gVGhlIE93bCBOZXZlciBTbGVlcHMgICAgICAgICAgG1szODs1
OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjEzbeKd
rxtbMzg7NTsyNTVtIENvZGUsIENvZmZlZSAmIEN1cmlvc2l0eSAgICAgIBtbMzg7NTsxNDFt4pSCG1swbQogICAgICAgIBtbMzg7
NTsxNDFt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0b
WzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3i
lIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIxOW3imIYgTmlnaHRfT3dsIOKYhhtbMzg7NTsyNTVtICAg
ICAgICAgICAgICAgG1szODs1OzE0MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0MW3ilbDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgo=' | base64 -d > ~/.config/morphshell
        case 3 # REVERSE
            set theme_name REVERSE
            set accent ff5fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs1MW3CtyDCtyDCtyAgOjogIFdFTENPTUUgVE8gIDo6ICDCtyDCtyDCtxtbMG0K
ICAgIBtbMW0bWzM4OzU7NTFt4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVlyAg
IOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojiloji
lojilZfilojilojilojilojilojilojilojilZcbWzBtCiAgICAbWzFtG1szODs1OzM5beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKV
l+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKW
iOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAg
IBtbMW0bWzM4OzU7OTlt4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4pWXICDilojilojilZEgICDiloji
lojilZHilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KW
iOKWiOKWiOKWiOKWiOKVlyAgG1swbQogICAgG1sxbRtbMzg7NTs5OW3ilojilojilZTilZDilZDilojilojilZfilojilojilZTi
lZDilZDilZ0gIOKVmuKWiOKWiOKVlyDilojilojilZTilZ3ilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKVkOKWiOKW
iOKVl+KVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAgG1swbQogICAgG1sxbRtbMzg7NTsyMDFt4paI
4paI4pWRICDilojilojilZHilojilojilojilojilojilojilojilZcg4pWa4paI4paI4paI4paI4pWU4pWdIOKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4paI4pWR4paI4paI4paI4paI4paI4paI
4paI4pWXG1swbQogICAgG1sxbRtbMzg7NTsyMDFt4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ0g
IOKVmuKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZDilZDi
lZDilZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7OTlt4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzUxbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1
NW0gICAuLSIiIi0uICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtb
Mzg7NTs1MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzUxbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Mm3i
na8bWzM4OzU7MjU1bSBCZSBFdGhpY2FsIEhhY2tpbmcgICAgICAgICAgICAbWzM4OzU7NTFt4pSCG1swbQogICAgICAgIBtbMzg7
NTs1MW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gTm90IGEgQ3JpbWluYWwg
JiBFbmpveSAgICAgICAgG1szODs1OzUxbeKUghtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW0gICggXF9fXy8g
KSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAg
ICAgICAgG1szODs1OzUxbeKUghtbMG0KICAgICAgICAbWzM4OzU7NTFt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAg
IBtbMzg7NTsyMDFt4piGIFJldmVyc2VfRW5naW5lZXJpbmcg4piGG1szODs1OzI1NW0gICAgIBtbMzg7NTs1MW3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzUxbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKVrxtbMG0KCg==' | base64 -d > ~/.config/morphshell
        case 4 # MATRIX
            set theme_name MATRIX
            set accent 00ff41
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTs0Nm3CtyDCtyDCtyAgOjogIE1BU1VLIEtFIE1BVFJJWCAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAbWzFtG1szODs1OzQ2beKWiOKWiOKWiOKVlyAgIOKWiOKWiOKWiOKVlyDilojilojilojilojilojilZcg4paI
4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKVl+KWiOKWiOKVlyAg4paI4paI4pWX
G1swbQogICAgICAgICAbWzFtG1szODs1OzQwbeKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilZHilojilojilZTilZDilZDi
lojilojilZfilZrilZDilZDilojilojilZTilZDilZDilZ3ilojilojilZTilZDilZDilojilojilZfilojilojilZHilZriloji
lojilZfilojilojilZTilZ0bWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7MzRt4paI4paI4pWU4paI4paI4paI4paI4pWU4paI4paI
4pWR4paI4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWR
IOKVmuKWiOKWiOKWiOKVlOKVnSAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7Mjht4paI4paI4pWR4pWa4paI4paI4pWU4pWd4paI
4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI
4pWRIOKWiOKWiOKVlOKWiOKWiOKVlyAbWzBtCiAgICAgICAgIBtbMW0bWzM4OzU7ODJt4paI4paI4pWRIOKVmuKVkOKVnSDiloji
lojilZHilojilojilZEgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWR4paI4paI
4pWU4pWdIOKWiOKWiOKVlxtbMG0KICAgICAgICAgG1sxbRtbMzg7NTsxMTht4pWa4pWQ4pWdICAgICDilZrilZDilZ3ilZrilZDi
lZ0gIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDi
lZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MzRt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1sz
ODs1OzQ2beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7ODJt4p2vG1sz
ODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2
beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4Mm3ina8bWzM4OzU7MjU1bSBJa3V0aSBLZWxpbmNpIFB1dGlo
ICAgICAgICAgICAbWzM4OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAg
ICAbWzM4OzU7ODJt4p2vG1szODs1OzI1NW0gRHVuaWEgZGkgQmFsaWsgS29kZSAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0K
ICAgICAgICAbWzM4OzU7NDZt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAb
WzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAb
WzM4OzU7NDZt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4Mm3imIYgTWF0cml4X01vZGUg4piGG1sz
ODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7NDZt4pWw4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 5 # GHOST
            set theme_name GHOST
            set accent d0d0d0
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzI1NW3CtyDCtyDCtyAgOjogIE1PREUgU0lMVU1BTiAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAgIBtbMW0bWzM4OzU7MjU1bSDilojilojilojilojilojilojilZcg4paI4paI4pWXICDilojilojilZcg4paI
4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0K
ICAgICAgICAgICAbWzFtG1szODs1OzI1MG3ilojilojilZTilZDilZDilZDilZDilZ0g4paI4paI4pWRICDilojilojilZHiloji
lojilZTilZDilZDilZDilojilojilZfilojilojilZTilZDilZDilZDilZDilZ3ilZrilZDilZDilojilojilZTilZDilZDilZ0b
WzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsyNDVt4paI4paI4pWRICDilojilojilojilZfilojilojilojilojilojilojiloji
lZHilojilojilZEgICDilojilojilZHilojilojilojilojilojilojilojilZcgICDilojilojilZEgICAbWzBtCiAgICAgICAg
ICAgG1sxbRtbMzg7NTsyNDBt4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWR4paI4paI4pWRICAg
4paI4paI4pWR4pWa4pWQ4pWQ4pWQ4pWQ4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7
MjUybeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU
4pWd4paI4paI4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjQ4bSDi
lZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKV
kOKVkOKVkOKVkOKVnSAgIOKVmuKVkOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyNDVt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzI1MG3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzI1MG3ilIIbWzM4OzU7MjU1bSAg
IC4tIiIiLS4gICAgIBtbMzg7NTsyNTVt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7
NTsyNTBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyNTBt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzI1NW3i
na8bWzM4OzU7MjU1bSBCZXJnZXJhayBkYWxhbSBTZW55YXAgICAgICAgICAbWzM4OzU7MjUwbeKUghtbMG0KICAgICAgICAbWzM4
OzU7MjUwbeKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyNTVt4p2vG1szODs1OzI1NW0gVGFucGEgSmVqYWss
IFRhbnBhIFN1YXJhICAgICAgG1szODs1OzI1MG3ilIIbWzBtCiAgICAgICAgG1szODs1OzI1MG3ilIIbWzM4OzU7MjU1bSAgKCBc
X19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MjUwbeKUghtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKUghtbMzg7NTsyNTVtX19fb29vX19fb29v
X19fICAgICAbWzM4OzU7MjU1beKYhiBHaG9zdF9Nb2RlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MjUwbeKU
ghtbMG0KICAgICAgICAbWzM4OzU7MjUwbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 6 # PIXEL
            set theme_name PIXEL
            set accent ffaf00
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBTSUFQIE5BSUsgTEVWRUwgIDo6ICDCtyDCtyDCtxtb
MG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKVl+KWiOKWiOKVlyAg
4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWXICAgICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4
OzU7MjIwbeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkeKVmuKWiOKWiOKVl+KWiOKWiOKVlOKVneKWiOKWiOKVlOKV
kOKVkOKVkOKVkOKVneKWiOKWiOKVkSAgICAgG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG3ilojilojilojiloji
lojilojilZTilZ3ilojilojilZEg4pWa4paI4paI4paI4pWU4pWdIOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4pWRICAgICAb
WzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjA4beKWiOKWiOKVlOKVkOKVkOKVkOKVnSDilojilojilZEg4paI4paI4pWU
4paI4paI4pWXIOKWiOKWiOKVlOKVkOKVkOKVnSAg4paI4paI4pWRICAgICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
MjAybeKWiOKWiOKVkSAgICAg4paI4paI4pWR4paI4paI4pWU4pWdIOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjBt4pWa4pWQ4pWdICAgICDilZri
lZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtb
MG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMTRt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1
OzIxNG3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDila4bWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjZt4p2vG1sz
ODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsy
MTRt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBNYWluIFNlcml1cywgQmVs
YWphciBTZXJpdXMgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtICBcLyA2IDYg
XC8gICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gU2tvciBUaW5nZ2ksIEV0aWthIFRpbmdnaSAgICAgG1szODs1OzIxNG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7
NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE0beKUghtbMG0K
ICAgICAgICAbWzM4OzU7MjE0beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjI2beKYhiBQaXhlbF9Q
bGF5IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0beKVsOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0K
Cgo=' | base64 -d > ~/.config/morphshell
        case 7 # OCEAN
            set theme_name OCEAN
            set accent 00afff
            printf '%s' 'CiAgICAgICAgICAgIBtbMm0bWzM4OzU7NTFtwrcgwrcgwrcgIDo6ICBNRU5ZRUxBTSBMRUJJSCBEQUxBTSAgOjogIMK3IMK3IMK3
G1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7NTFtIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWX
4paI4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilZcgICDilojilojilZcbWzBtCiAg
ICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZTilZDilZDilZDilojilojilZfilojilojilZTilZDilZDilZDilZDilZ3i
lojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilojilojilZfilojilojilojilojilZcgIOKWiOKWiOKVkRtb
MG0KICAgICAgICAgICAbWzFtG1szODs1OzM5beKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4paI4paI
4paI4pWXICDilojilojilojilojilojilojilojilZHilojilojilZTilojilojilZcg4paI4paI4pWRG1swbQogICAgICAgICAg
IBtbMW0bWzM4OzU7MzNt4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWRICAgICDilojilojilZTilZDilZDilZ0gIOKWiOKW
iOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVkeKVmuKWiOKWiOKVl+KWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFtG1szODs1
OzI3beKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKW
iOKVl+KWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRIOKVmuKWiOKWiOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFtG1sz
ODs1OzQ1bSDilZrilZDilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKV
neKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4
OzU7Mzlt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzM5beKVreKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7Mzlt
4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7NTFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAg
ICAgICAgICAgIBtbMzg7NTszOW3ilIIbWzBtCiAgICAgICAgG1szODs1OzM5beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAg
IBtbMzg7NTs1MW3ina8bWzM4OzU7MjU1bSBUZW5hbmcgZGkgUGVybXVrYWFuICAgICAgICAgICAbWzM4OzU7Mzlt4pSCG1swbQog
ICAgICAgIBtbMzg7NTszOW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7NTFt4p2vG1szODs1OzI1NW0gS3Vh
dCBkaSBLZWRhbGFtYW4gICAgICAgICAgICAgG1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1
NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAg
ICAgICAgICAgICAgICAgICAgG1szODs1OzM5beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pSCG1szODs1OzI1NW1fX19vb29f
X19vb29fX18gICAgIBtbMzg7NTs1MW3imIYgRGVlcF9PY2VhbiDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzM5
beKUghtbMG0KICAgICAgICAbWzM4OzU7Mzlt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 8 # FIRE
            set theme_name FIRE
            set accent ff5f00
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyNm3CtyDCtyDCtyAgOjogIEFQSSBTRU1BTkdBVCAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWX4paI4paI
4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
MjIwbeKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKV
kOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI
4pWR4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4pWXICAbWzBtCiAgICAgICAgICAgICAgICAgICAbWzFt
G1szODs1OzIwOG3ilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKV
kOKVkOKVnSAgG1swbQogICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDJt4paI4paI4pWRICAgICDilojilojilZHiloji
lojilZEgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7
MTk2beKVmuKVkOKVnSAgICAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZDilZDilZDilZDilZDilZ0bWzBt
CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjE0beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsy
MDht4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pWuG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjI2beKdrxtbMzg7
NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MjA4beKUghtbMG0KICAgICAgICAbWzM4OzU7MjA4
beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMjZt4p2vG1szODs1OzI1NW0gUGFuYXMgdGFwaSBUZXJrZW5k
YWxpICAgICAgICAgG1szODs1OzIwOG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwv
ICAgICAbWzM4OzU7MjI2beKdrxtbMzg7NTsyNTVtIEJha2FyIFJhc2EgTWFsYXNtdSAgICAgICAgICAgIBtbMzg7NTsyMDht4pSC
G1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7
MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIyNm3imIYgRmlyZV9TcGly
aXQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIwOG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilbDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 9 # ICE
            set theme_name ICE
            set accent 87d7ff
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsxNTltwrcgwrcgwrcgIDo6ICBESU5HSU4gREFOIEZPS1VTICA6OiAgwrcgwrcgwrcb
WzBtCiAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTlt4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KW
iOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzE1M23ilojilojilZHi
lojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgICAgICAgICAg
G1sxbRtbMzg7NTsxMTdt4paI4paI4pWR4paI4paI4pWRICAgICDilojilojilojilojilojilZcgIBtbMG0KICAgICAgICAgICAg
ICAgICAgICAgICAbWzFtG1szODs1OzgxbeKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAg
ICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilZHilZrilojilojilojilojilojilojilZfilojiloji
lojilojilojilojilojilZcbWzBtCiAgICAgICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt4pWa4pWQ4pWdIOKVmuKV
kOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzgxbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1sz
ODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MTU5beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAg
ICAgICAbWzM4OzU7ODFt4pSCG1swbQogICAgICAgIBtbMzg7NTs4MW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4
OzU7MTU5beKdrxtbMzg7NTsyNTVtIEtlcGFsYSBEaW5naW4sIEhhdGkgVGVuYW5nICAgIBtbMzg7NTs4MW3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzgxbeKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxNTlt4p2vG1szODs1OzI1NW0gRm9rdXMg
VGFqYW0sIExvZ2lrYSBKZXJuaWggICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW0g
ICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAgICAgICAgG1szODs1OzgxbeKUghtbMG0KICAgICAgICAbWzM4OzU7ODFt4pSCG1szODs1OzI1NW1fX19vb29fX19v
b29fX18gICAgIBtbMzg7NTsxNTlt4piGIEljZV9Gb2N1cyDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgIBtbMzg7NTs4MW3i
lIIbWzBtCiAgICAgICAgG1szODs1OzgxbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 10 # GALAXY
            set theme_name GALAXY
            set accent 875fff
            printf '%s' 'CiAgICAgICAgICAgICAbWzJtG1szODs1OzE3N23CtyDCtyDCtyAgOjogIE1FTkpFTEFKQUggU0VNRVNUQSAgOjogIMK3IMK3IMK3
G1swbQogICAgICAgIBtbMW0bWzM4OzU7MTc3bSDilojilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKVlyDiloji
lojilZcgICAgICDilojilojilojilojilojilZcg4paI4paI4pWXICDilojilojilZfilojilojilZcgICDilojilojilZcbWzBt
CiAgICAgICAgG1sxbRtbMzg7NTsxNDFt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KW
iOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4pWa4paI4paI4pWX4paI4paI4pWU4pWd4pWa4paI4paI4pWXIOKW
iOKWiOKVlOKVnRtbMG0KICAgICAgICAbWzFtG1szODs1OzEzNW3ilojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4paI4paI4paI4paI4paI4pWRIOKVmuKWiOKWiOKWiOKVlOKVnSAg4pWa4paI
4paI4paI4paI4pWU4pWdIBtbMG0KICAgICAgICAbWzFtG1szODs1Ozk5beKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKV
kOKVkOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWRIOKWiOKWiOKVlOKWiOKWiOKVlyAgIOKV
muKWiOKWiOKVlOKVnSAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7NjNt4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI
4pWRICDilojilojilZHilojilojilojilojilojilojilojilZfilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVlOKVnSDiloji
lojilZcgICDilojilojilZEgICAbWzBtCiAgICAgICAgG1sxbRtbMzg7NTsxNDFtIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZri
lZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZri
lZDilZ0gICDilZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTM1beKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIAbWzBtCgogICAgICAgIBtbMzg7NTsxMzVt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSCG1szODs1OzI1NW0gICAuLSIiIi0u
ICAgICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTM1beKU
ghtbMG0KICAgICAgICAbWzM4OzU7MTM1beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsxNzdt4p2vG1szODs1
OzI1NW0gRGkgQW50YXJhIEJpbnRhbmcgICAgICAgICAgICAgG1szODs1OzEzNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEzNW3i
lIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTc3beKdrxtbMzg7NTsyNTVtIFBlbmFzYXJhbiBUYW5wYSBCYXRh
cyAgICAgICAgIBtbMzg7NTsxMzVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMzVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAg
ICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAg
ICAgG1szODs1OzEzNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEzNW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAg
G1szODs1OzE3N23imIYgR2FsYXh5X1J1biDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzEzNW3ilIIbWzBtCiAg
ICAgICAgG1szODs1OzEzNW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 11 # SAMURAI
            set theme_name SAMURAI
            set accent ff005f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIxMG3CtyDCtyDCtyAgOjogIEpBTEFOIFBFREFORyAgOjogIMK3IMK3IMK3G1sw
bQogICAgIBtbMW0bWzM4OzU7MjEwbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojilZcg4paI4paI4paI
4pWXICAg4paI4paI4paI4pWX4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXICDilojilojilojiloji
lojilZcg4paI4paI4pWXG1swbQogICAgIBtbMW0bWzM4OzU7MjA0beKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKV
kOKVkOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKVlyDilojilojilojilojilZHilojilojilZEgICDilojilojilZHilojilojilZTi
lZDilZDilojilojilZfilojilojilZTilZDilZDilojilojilZfilojilojilZEbWzBtCiAgICAgG1sxbRtbMzg7NTsxNjht4paI
4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI4pWR4paI4paI4pWU4paI4paI4paI4paI4pWU4paI4paI
4pWR4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWR4paI
4paI4pWRG1swbQogICAgIBtbMW0bWzM4OzU7MTMybeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKW
iOKVkeKWiOKWiOKVkeKVmuKWiOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKW
iOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVkRtbMG0KICAgICAbWzFtG1szODs1Ozk2beKWiOKWiOKWiOKW
iOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRIOKVmuKVkOKVnSDilojilojilZHilZrilojilojiloji
lojilojilojilZTilZ3ilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRG1swbQogICAgIBtb
MW0bWzM4OzU7MjA0beKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICAgICDilZri
lZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDi
lZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTY4beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtb
Mzg7NTsxNjht4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjEwbeKd
rxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTY4beKUghtbMG0KICAgICAgICAbWzM4
OzU7MTY4beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMTBt4p2vG1szODs1OzI1NW0gRGlzaXBsaW4gYWRh
bGFoIFNlbmphdGEgICAgICAgG1szODs1OzE2OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bSAgXC8g
NiA2IFwvICAgICAbWzM4OzU7MjEwbeKdrxtbMzg7NTsyNTVtIFNhYmFyIGFkYWxhaCBLZWt1YXRhbiAgICAgICAgIBtbMzg7NTsx
Njht4pSCG1swbQogICAgICAgIBtbMzg7NTsxNjht4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4Yb
WzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE2OG3ilIIb
WzBtCiAgICAgICAgG1szODs1OzE2OG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIxMG3imIYgU2Ft
dXJhaV9XYXkg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzE2OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2OG3i
lbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8b
WzBtCgoK' | base64 -d > ~/.config/morphshell
        case 12 # PIRATE
            set theme_name PIRATE
            set accent d7af5f
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MjIwbcK3IMK3IMK3ICA6OiAgQkVSTEFZQVIgQkVCQVMgIDo6ICDCtyDCtyDCtxtb
MG0KICAgICAgICAgICAbWzFtG1szODs1OzIyMG3ilojilojilojilojilojilojilZcg4paI4paI4pWX4paI4paI4paI4paI4paI
4paI4pWXICDilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI
4pWXG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkeKWiOKWiOKV
lOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVneKWiOKWiOKV
lOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzE3OG3ilojilojilojilojilojilojilZTilZ3iloji
lojilZHilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilojilojilZEgICDilojilojilZEgICDilojiloji
lojilojilojilZcgIBtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzE3Mm3ilojilojilZTilZDilZDilZDilZ0g4paI4paI4pWR
4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4pWU4pWQ
4pWQ4pWdICAbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsxMzZt4paI4paI4pWRICAgICDilojilojilZHilojilojilZEgIOKW
iOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWRICAg4paI4paI4pWRICAg4paI4paI4paI4paI4paI4paI4paI4pWXG1swbQogICAg
ICAgICAgIBtbMW0bWzM4OzU7MjE0beKVmuKVkOKVnSAgICAg4pWa4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0g
IOKVmuKVkOKVnSAgIOKVmuKVkOKVnSAgIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtb
Mzg7NTsxNzht4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE3OG3ila3ilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1
OzE3OG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjBt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUg
ICAgICAgICAgICAgICAgIBtbMzg7NTsxNzht4pSCG1swbQogICAgICAgIBtbMzg7NTsxNzht4pSCG1szODs1OzI1NW0gIC8gLj09
PS4gXCAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBQZXRhIGRpIFRhbmdhbiwgQW5naW4gZGkgTGF5YXIbWzM4OzU7MTc4
beKUghtbMG0KICAgICAgICAbWzM4OzU7MTc4beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMjBt4p2vG1sz
ODs1OzI1NW0gSGFydGEgS2FydW4gQmVybmFtYSBJbG11ICAgICAgG1szODs1OzE3OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzE3
OG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0b
WzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTc4beKUghtbMG0KICAgICAgICAbWzM4OzU7MTc4beKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIwbeKYhiBQaXJhdGVfTGlmZSDimIYbWzM4OzU7MjU1bSAgICAg
ICAgICAgICAbWzM4OzU7MTc4beKUghtbMG0KICAgICAgICAbWzM4OzU7MTc4beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 13 # ROBOT
            set theme_name ROBOT
            set accent 5fd7d7
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Nm3CtyDCtyDCtyAgOjogIE1PREUgTUVTSU4gIDo6ICDCtyDCtyDCtxtbMG0K
ICAgICAgICAgICAbWzFtG1szODs1Ozg2beKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKW
iOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAg
ICAgICAgICAbWzFtG1szODs1OzgwbeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKVl+KW
iOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKV
nRtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzQ0beKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAgIOKWiOKWiOKV
keKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIBtbMG0KICAgICAgICAg
ICAbWzFtG1szODs1OzM4beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKV
kOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIBtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzMy
beKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4pWU4pWd4pWa
4paI4paI4paI4paI4paI4paI4pWU4pWdICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7ODBt4pWa4pWQ
4pWdICDilZrilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWdICAgIOKVmuKVkOKVnSAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs0NG3ilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAG1swbQoKICAgICAgICAbWzM4OzU7NDRt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4g
ICAgIBtbMzg7NTs4Nm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzQ0beKUghtb
MG0KICAgICAgICAbWzM4OzU7NDRt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1Ozg2beKdrxtbMzg7NTsyNTVt
IExvZ2lrYSBkaSBBdGFzIFNlZ2FsYW55YSAgICAgIBtbMzg7NTs0NG3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ0beKUghtbMzg7
NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs4Nm3ina8bWzM4OzU7MjU1bSBQcmVzaXNpIFRhbnBhIExlbGFoICAgICAgICAg
ICAbWzM4OzU7NDRt4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7
MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7
NDRt4pSCG1swbQogICAgICAgIBtbMzg7NTs0NG3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1Ozg2beKY
hiBSb2JvdF9Nb2RlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7NDRt4pSCG1swbQogICAgICAgIBtbMzg7NTs0
NG3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
la8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 14 # DRAGON
            set theme_name DRAGON
            set accent ff8700
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3CtyDCtyDCtyAgOjogIE5BR0EgQkFOR0tJVCAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgG1sxbRtbMzg7NTsyMTRt4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI
4paI4paI4paI4pWXICDilojilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilZcgICDi
lojilojilZcbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDi
lojilojilZfilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilZDilZDilZ0g4paI4paI4pWU4pWQ4pWQ4pWQ
4paI4paI4pWX4paI4paI4paI4paI4pWXICDilojilojilZEbWzBtCiAgICAgICAbWzFtG1szODs1OzIwMm3ilojilojilZEgIOKW
iOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4paI
4pWX4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWU4paI4paI4pWXIOKWiOKWiOKVkRtbMG0KICAgICAgIBtbMW0bWzM4OzU7
MTk2beKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4paI4paI4pWR4paI
4paI4pWRICAg4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWR4pWa4paI4paI4pWX4paI4paI4pWRG1swbQog
ICAgICAgG1sxbRtbMzg7NTsxNjBt4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRICDilojilojilZHilojilojilZEg
IOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSDi
lZrilojilojilojilojilZEbWzBtCiAgICAgICAbWzFtG1szODs1OzIwOG3ilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWd
ICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKVkOKV
nSDilZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMDJt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIwMm3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAg
IC4tIiIiLS4gICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7
NTsyMDJt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDJt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIxNG3i
na8bWzM4OzU7MjU1bSBLZWt1YXRhbiBkZW5nYW4gS2VuZGFsaSAgICAgICAbWzM4OzU7MjAybeKUghtbMG0KICAgICAgICAbWzM4
OzU7MjAybeKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsyMTRt4p2vG1szODs1OzI1NW0gVGVyYmFuZyBMZWJp
aCBUaW5nZ2kgICAgICAgICAgG1szODs1OzIwMm3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwMm3ilIIbWzM4OzU7MjU1bSAgKCBc
X19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAg
ICAgICAgICAgICAbWzM4OzU7MjAybeKUghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKUghtbMzg7NTsyNTVtX19fb29vX19fb29v
X19fICAgICAbWzM4OzU7MjE0beKYhiBEcmFnb25fSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAbWzM4OzU7MjAybeKU
ghtbMG0KICAgICAgICAbWzM4OzU7MjAybeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 15 # VOID
            set theme_name VOID
            set accent 8700ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIFJVQU5HIEhBTVBBICA6OiAgwrcgwrcgwrcbWzBt
CiAgICAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQxbeKWiOKWiOKVlyAgIOKWiOKWiOKVlyDilojilojilojilojilojiloji
lZcg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMDVt4paI
4paI4pWRICAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI
4pWXG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzY5beKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKW
iOKWiOKVkeKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAgICAgICAgICAgICAgICAbWzFtG1szODs1OzMzbeKV
muKWiOKWiOKVlyDilojilojilZTilZ3ilojilojilZEgICDilojilojilZHilojilojilZHilojilojilZEgIOKWiOKWiOKVkRtb
MG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1N20g4pWa4paI4paI4paI4paI4pWU4pWdIOKVmuKWiOKWiOKWiOKWiOKW
iOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVnRtbMG0KICAgICAgICAgICAgICAgICAgG1sxbRtbMzg7
NTsxNDFtICDilZrilZDilZDilZDilZ0gICDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWd4pWa4pWQ4pWQ4pWQ4pWQ4pWQ
4pWdIBtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2OW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAb
WzM4OzU7MTA1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE0MW3i
na8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIFN1bnlpIHRhcGkg
UGVudWggQXJ0aSAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIFwv
IDYgNiBcLyAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBLb3NvbmcgQnVrYW4gQmVyYXJ0aSBIaWxhbmcgICAbWzM4OzU7
MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peG
G1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSC
G1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxNDFt4piGIFZv
aWRfU3BhY2Ug4piGG1szODs1OzI1NW0gICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt
4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWv
G1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 16 # NEON
            set theme_name NEON
            set accent ff5fff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIwMW3CtyDCtyDCtyAgOjogIENBSEFZQSBORU9OICA6OiAgwrcgwrcgwrcbWzBt
CiAgICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDFt4paI4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4paI
4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilZcgICDilojilojilZcbWzBtCiAgICAgICAgICAgICAgG1sxbRtb
Mzg7NTsxNjVt4paI4paI4paI4paI4pWXICDilojilojilZHilojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDi
lZDilojilojilZfilojilojilojilojilZcgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzEyOW3iloji
lojilZTilojilojilZcg4paI4paI4pWR4paI4paI4paI4paI4paI4pWXICDilojilojilZEgICDilojilojilZHilojilojilZTi
lojilojilZcg4paI4paI4pWRG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7OTNt4paI4paI4pWR4pWa4paI4paI4pWX4paI
4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWdICDilojilojilZEgICDilojilojilZHilojilojilZHilZrilojilojilZfilojiloji
lZEbWzBtCiAgICAgICAgICAgICAgG1sxbRtbMzg7NTs1MW3ilojilojilZEg4pWa4paI4paI4paI4paI4pWR4paI4paI4paI4paI
4paI4paI4paI4pWX4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRIOKVmuKWiOKWiOKWiOKWiOKVkRtbMG0KICAg
ICAgICAgICAgICAbWzFtG1szODs1OzIwMW3ilZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVneKVmuKVkOKVkOKVkOKVkOKVkOKVkOKV
nSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZDilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0b
WzM4OzU7MTI5beKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxNjVt4pWt4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7
NTsxNjVt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjAxbeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01l
ICAgICAgICAgICAgICAgICAbWzM4OzU7MTY1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTY1beKUghtbMzg7NTsyNTVtICAvIC49
PT0uIFwgICAgIBtbMzg7NTsyMDFt4p2vG1szODs1OzI1NW0gVGVyYW5nIGRpIFRlbmdhaCBNYWxhbSAgICAgICAgG1szODs1OzE2
NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjAxbeKdrxtb
Mzg7NTsyNTVtIFdhcm5hIHlhbmcgQmVyYW5pIEhpZHVwICAgICAgIBtbMzg7NTsxNjVt4pSCG1swbQogICAgICAgIBtbMzg7NTsx
NjVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBt
G1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1OzE2NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilIIb
WzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzIwMW3imIYgTmVvbl9MaWdodHMg4piGG1szODs1OzI1NW0gICAg
ICAgICAgICAgG1szODs1OzE2NW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE2NW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 17 # STORM
            set theme_name STORM
            set accent 5f87ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1Ozc1bcK3IMK3IMK3ICA6OiAgQkFEQUkgREFUQU5HICA6OiAgwrcgwrcgwrcbWzBt
CiAgICAgICAgICAbWzFtG1szODs1Ozc1beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKV
lyDilojilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKVlyAgIOKWiOKWiOKWiOKVlxtb
MG0KICAgICAgICAgIBtbMW0bWzM4OzU7Njlt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ4paI4paI4pWU4pWQ4pWQ
4pWd4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI4paI4paI4pWXIOKWiOKW
iOKWiOKWiOKVkRtbMG0KICAgICAgICAgIBtbMW0bWzM4OzU7NjNt4paI4paI4paI4paI4paI4paI4paI4pWXICAg4paI4paI4pWR
ICAg4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWU4paI4paI4paI4paI4pWU4paI
4paI4pWRG1swbQogICAgICAgICAgG1sxbRtbMzg7NTs1N23ilZrilZDilZDilZDilZDilojilojilZEgICDilojilojilZEgICDi
lojilojilZEgICDilojilojilZHilojilojilZTilZDilZDilojilojilZfilojilojilZHilZrilojilojilZTilZ3ilojiloji
lZEbWzBtCiAgICAgICAgICAbWzFtG1szODs1OzUxbeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIOKVmuKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRIOKVmuKVkOKVnSDilojilojilZEbWzBt
CiAgICAgICAgICAbWzFtG1szODs1Ozc1beKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnSAgIOKVmuKVkOKVnSAgICDilZrilZDilZDi
lZDilZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gICAgIOKVmuKVkOKVnRtbMG0KICAgICAgICAgICAgICAg
G1sybRtbMzg7NTs2M23ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7Njlt4pWt4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtb
Mzg7NTs2OW3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tN
ZSAgICAgICAgICAgICAgICAgG1szODs1OzY5beKUghtbMG0KICAgICAgICAbWzM4OzU7Njlt4pSCG1szODs1OzI1NW0gIC8gLj09
PS4gXCAgICAgG1szODs1Ozc1beKdrxtbMzg7NTsyNTVtIFRlbmFuZyBTZWJlbHVtIFBldGlyICAgICAgICAgIBtbMzg7NTs2OW3i
lIIbWzBtCiAgICAgICAgG1szODs1OzY5beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTs3NW3ina8bWzM4OzU7
MjU1bSBLdWF0IE1lbmdoYWRhcGkgQW5naW4gICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIb
WzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7
MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilIIbWzM4OzU7MjU1
bV9fX29vb19fX29vb19fXyAgICAgG1szODs1Ozc1beKYhiBTdG9ybV9SaWRlciDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAb
WzM4OzU7Njlt4pSCG1swbQogICAgICAgIBtbMzg7NTs2OW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 18 # LUNAR
            set theme_name LUNAR
            set accent afd7ff
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE4OW3CtyDCtyDCtyAgOjogIENBSEFZQSBCVUxBTiAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAgIBtbMW0bWzM4OzU7MTg5beKWiOKWiOKVlyAgICAg4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4pWX
ICAg4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojilojilZcgG1swbQogICAgICAgICAgIBtbMW0b
WzM4OzU7MTUzbeKWiOKWiOKVkSAgICAg4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4pWXICDilojilojilZHiloji
lojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilojilojilZcbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTsxMTdt
4paI4paI4pWRICAgICDilojilojilZEgICDilojilojilZHilojilojilZTilojilojilZcg4paI4paI4pWR4paI4paI4paI4paI
4paI4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4paI4paI4pWR
ICAgICDilojilojilZEgICDilojilojilZHilojilojilZHilZrilojilojilZfilojilojilZHilojilojilZTilZDilZDiloji
lojilZHilojilojilZTilZDilZDilojilojilZcbWzBtCiAgICAgICAgICAgG1sxbRtbMzg7NTs0NW3ilojilojilojilojiloji
lojilojilZfilZrilojilojilojilojilojilojilZTilZ3ilojilojilZEg4pWa4paI4paI4paI4paI4pWR4paI4paI4pWRICDi
lojilojilZHilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAbWzFtG1szODs1OzE4OW3ilZrilZDilZDilZDilZDi
lZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVnSAg4pWa4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDi
lZ3ilZrilZDilZ0gIOKVmuKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxMTdt4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE1M23ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgIC4tIiIi
LS4gICAgIBtbMzg7NTsxODlt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsxNTNt
4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTNt4pSCG1szODs1OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzE4OW3ina8bWzM4
OzU7MjU1bSBMZW1idXQgdGFwaSBQYXN0aSAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTUz
beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxODlt4p2vG1szODs1OzI1NW0gQmVyc2luYXIgVGFucGEgQmVy
aXNpayAgICAgICAgG1szODs1OzE1M23ilIIbWzBtCiAgICAgICAgG1szODs1OzE1M23ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyAp
ICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAg
ICAgICAbWzM4OzU7MTUzbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTUzbeKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAg
ICAbWzM4OzU7MTg5beKYhiBMdW5hcl9HbG93IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgICAbWzM4OzU7MTUzbeKUghtbMG0K
ICAgICAgICAbWzM4OzU7MTUzbeKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 19 # SOLAR
            set theme_name SOLAR
            set accent ffd75f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjZtwrcgwrcgwrcgIDo6ICBFTkVSR0kgTUFUQUhBUkkgIDo6ICDCtyDCtyDCtxtb
MG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4paI4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKV
lyDilojilojilZcgICAgICDilojilojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAg
G1sxbRtbMzg7NTsyMjBt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWR
ICAgICDilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilojilojilZcbWzBtCiAgICAgICAgICAgIBtbMW0b
WzM4OzU7MjE0beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI
4paI4paI4paI4paI4paI4pWR4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzIwOG3i
lZrilZDilZDilZDilZDilojilojilZHilojilojilZEgICDilojilojilZHilojilojilZEgICAgIOKWiOKWiOKVlOKVkOKVkOKW
iOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMDJt4paI4paI4paI4paI
4paI4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWRICDi
lojilojilZHilojilojilZEgIOKWiOKWiOKVkRtbMG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsyMjZt4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKV
neKVmuKVkOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzIxNG3ilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjIwbeKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtICAgLi0iIiIt
LiAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1OzIyMG3i
lIIbWzBtCiAgICAgICAgG1szODs1OzIyMG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MjI2beKdrxtbMzg7
NTsyNTVtIFRlcmJpdCBkYW4gQmVyc2luYXIgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt
4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIyNm3ina8bWzM4OzU7MjU1bSBIYW5nYXQgdW50dWsgU2VtdWEg
ICAgICAgICAgICAbWzM4OzU7MjIwbeKUghtbMG0KICAgICAgICAbWzM4OzU7MjIwbeKUghtbMzg7NTsyNTVtICAoIFxfX18vICkg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTsyMjBt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMjBt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAg
IBtbMzg7NTsyMjZt4piGIFNvbGFyX1Bvd2VyIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTsyMjBt4pSCG1swbQog
ICAgICAgIBtbMzg7NTsyMjBt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 20 # VIPER
            set theme_name VIPER
            set accent 87ff00
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE1NG3CtyDCtyDCtyAgOjogIFVMQVIgQkVSQklTQSAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgICAgICAgICAbWzFtG1szODs1OzE1NG3ilojilojilZcgICDilojilojilZfilojilojilZfilojilojilojiloji
lojilojilZcg4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIBtbMG0KICAgICAgICAgICAgICAg
G1sxbRtbMzg7NTsxMTht4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4paI4paI4pWX4paI4paI
4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1Ozgy
beKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKVlyAg
4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgICAbWzFtG1szODs1OzQ2beKVmuKWiOKWiOKVlyDiloji
lojilZTilZ3ilojilojilZHilojilojilZTilZDilZDilZDilZ0g4paI4paI4pWU4pWQ4pWQ4pWdICDilojilojilZTilZDilZDi
lojilojilZcbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7NDBtIOKVmuKWiOKWiOKWiOKWiOKVlOKVnSDilojilojilZHi
lojilojilZEgICAgIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAgICAgICAgICAg
ICAbWzFtG1szODs1OzE1NG0gIOKVmuKVkOKVkOKVkOKVnSAg4pWa4pWQ4pWd4pWa4pWQ4pWdICAgICDilZrilZDilZDilZDilZDi
lZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs4Mm3ilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTE4beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTE4beKUghtbMzg7NTsyNTVtICAg
Li0iIiItLiAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAgICAgICAgICAgG1szODs1
OzExOG3ilIIbWzBtCiAgICAgICAgG1szODs1OzExOG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7MTU0beKd
rxtbMzg7NTsyNTVtIERpYW0sIENlcGF0LCBUZXBhdCAgICAgICAgICAgIBtbMzg7NTsxMTht4pSCG1swbQogICAgICAgIBtbMzg7
NTsxMTht4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzE1NG3ina8bWzM4OzU7MjU1bSBKYW5nYW4gR2FuZ2d1
IHlhbmcgVGVuYW5nICAgICAbWzM4OzU7MTE4beKUghtbMG0KICAgICAgICAbWzM4OzU7MTE4beKUghtbMzg7NTsyNTVtICAoIFxf
X18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAg
ICAgICAgICAgIBtbMzg7NTsxMTht4pSCG1swbQogICAgICAgIBtbMzg7NTsxMTht4pSCG1szODs1OzI1NW1fX19vb29fX19vb29f
X18gICAgIBtbMzg7NTsxNTRt4piGIFZpcGVyX1N0cmlrZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgIBtbMzg7NTsxMTht4pSC
G1swbQogICAgICAgIBtbMzg7NTsxMTht4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 21 # WOLF
            set theme_name WOLF
            set accent 87afd7
            printf '%s' 'CiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTUybcK3IMK3IMK3ICA6OiAgU0VSSUdBTEEgTUFMQU0gIDo6ICDCtyDCtyDCtxtb
MG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTJt4paI4paI4pWXICAgIOKWiOKWiOKVlyDilojilojilojilojilojiloji
lZcg4paI4paI4pWXICAgICDilojilojilojilojilojilojilojilZcbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTQ2
beKWiOKWiOKVkSAgICDilojilojilZHilojilojilZTilZDilZDilZDilojilojilZfilojilojilZEgICAgIOKWiOKWiOKVlOKV
kOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sxbRtbMzg7NTsxMTBt4paI4paI4pWRIOKWiOKVlyDilojilojilZHi
lojilojilZEgICDilojilojilZHilojilojilZEgICAgIOKWiOKWiOKWiOKWiOKWiOKVlyAgG1swbQogICAgICAgICAgICAgICAb
WzFtG1szODs1Ozc0beKWiOKWiOKVkeKWiOKWiOKWiOKVl+KWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAg
ICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7Mzht4pWa4paI4paI4paI4pWU4paI
4paI4paI4pWU4pWd4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWRICAg
ICAbWzBtCiAgICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTUybSDilZrilZDilZDilZ3ilZrilZDilZDilZ0gIOKVmuKVkOKVkOKV
kOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gICAgIBtbMG0KICAgICAgICAgICAgICAgG1sybRtb
Mzg7NTsxMTBt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzE0Nm3ila3ilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1
OzE0Nm3ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsxNTJt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUg
ICAgICAgICAgICAgICAgIBtbMzg7NTsxNDZt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNDZt4pSCG1szODs1OzI1NW0gIC8gLj09
PS4gXCAgICAgG1szODs1OzE1Mm3ina8bWzM4OzU7MjU1bSBTZXRpYSBwYWRhIEthd2FuYW4gICAgICAgICAgICAbWzM4OzU7MTQ2
beKUghtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7NTsxNTJt4p2vG1sz
ODs1OzI1NW0gQmVyYW5pIEJlcmphbGFuIFNlbmRpcmkgICAgICAgG1szODs1OzE0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzE0
Nm3ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1Hc21YdGVhTRtbMG0b
WzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MTQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKUghtb
Mzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MTUybeKYhiBXb2xmX1BhY2sg4piGG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAbWzM4OzU7MTQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7MTQ2beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 22 # TIGER
            set theme_name TIGER
            set accent ffaf5f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMTRtwrcgwrcgwrcgIDo6ICBIQVJJTUFVIEJBTkdLSVQgIDo6ICDCtyDCtyDCtxtb
MG0KICAgICAgICAgICAgICAbWzFtG1szODs1OzIxNG3ilojilojilojilojilojilojilojilojilZfilojilojilZcg4paI4paI
4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAbWzBtCiAgICAgICAg
ICAgICAgG1sxbRtbMzg7NTsyMDht4pWa4pWQ4pWQ4paI4paI4pWU4pWQ4pWQ4pWd4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ
4pWQ4pWdIOKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgICAb
WzFtG1szODs1OzE3Mm0gICDilojilojilZEgICDilojilojilZHilojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKW
iOKVlyAg4paI4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTM2bSAgIOKWiOKWiOKV
kSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAg4paI4paI4pWU4pWQ4pWQ4paI4paI
4pWXG1swbQogICAgICAgICAgICAgIBtbMW0bWzM4OzU7MTAwbSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKW
iOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRG1swbQogICAgICAgICAgICAg
IBtbMW0bWzM4OzU7MjE0bSAgIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ
4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTcybeKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsyMDht4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1
NW0gICAuLSIiIi0uICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAb
WzM4OzU7MjA4beKUghtbMG0KICAgICAgICAbWzM4OzU7MjA4beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsy
MTRt4p2vG1szODs1OzI1NW0gQmVsYW5nIEJ1a2FuIFNla2FkYXIgQ29yYWsgICAgG1szODs1OzIwOG3ilIIbWzBtCiAgICAgICAg
G1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjE0beKdrxtbMzg7NTsyNTVtIEdhZ2FoIFRh
bnBhIFBhbWVyICAgICAgICAgICAgIBtbMzg7NTsyMDht4pSCG1swbQogICAgICAgIBtbMzg7NTsyMDht4pSCG1szODs1OzI1NW0g
ICggXF9fXy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAg
ICAgICAgICAgICAgICAgG1szODs1OzIwOG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilIIbWzM4OzU7MjU1bV9fX29vb19f
X29vb19fXyAgICAgG1szODs1OzIxNG3imIYgVGlnZXJfSGVhcnQg4piGG1szODs1OzI1NW0gICAgICAgICAgICAgG1szODs1OzIw
OG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIwOG3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 23 # SHARK
            set theme_name SHARK
            set accent 5f87d7
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzgxbcK3IMK3IMK3ICA6OiAgSElVIFBFTUJVUlUgIDo6ICDCtyDCtyDCtxtbMG0K
ICAgICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4pWXICDilojilojilZcg4paI
4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilZcgIOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAg
IBtbMW0bWzM4OzU7NzVt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWRICDilojilojilZHilojilojilZTilZDilZDi
lojilojilZfilojilojilZTilZDilZDilojilojilZfilojilojilZEg4paI4paI4pWU4pWdG1swbQogICAgICAgICAgICAgG1sx
bRtbMzg7NTs2OW3ilojilojilojilojilojilojilojilZfilojilojilojilojilojilojilojilZHilojilojilojilojiloji
lojilojilZHilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilZTilZ0gG1swbQogICAgICAgICAgICAgG1sx
bRtbMzg7NTs2M23ilZrilZDilZDilZDilZDilojilojilZHilojilojilZTilZDilZDilojilojilZHilojilojilZTilZDilZDi
lojilojilZHilojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilojilojilZcgG1swbQogICAgICAgICAgICAgG1sx
bRtbMzg7NTs1N23ilojilojilojilojilojilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKVkSAg4paI4paI4pWR
4paI4paI4pWRICDilojilojilZHilojilojilZEgIOKWiOKWiOKVlxtbMG0KICAgICAgICAgICAgIBtbMW0bWzM4OzU7ODFt4pWa
4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVneKVmuKVkOKVnSAg4pWa
4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7Njlt4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1Ozc1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gICAuLSIi
Ii0uICAgICAbWzM4OzU7ODFt4p2vG1szODs1OzI1NW0gSGFsbG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTs3NW3i
lIIbWzBtCiAgICAgICAgG1szODs1Ozc1beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTs4MW3ina8bWzM4OzU7
MjU1bSBUZXJ1cyBCZXJnZXJhayBNYWp1ICAgICAgICAgICAbWzM4OzU7NzVt4pSCG1swbQogICAgICAgIBtbMzg7NTs3NW3ilIIb
WzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7ODFt4p2vG1szODs1OzI1NW0gRm9rdXMgcGFkYSBUdWp1YW4gICAgICAg
ICAgICAgG1szODs1Ozc1beKUghtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1sz
ODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1sz
ODs1Ozc1beKUghtbMG0KICAgICAgICAbWzM4OzU7NzVt4pSCG1szODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTs4
MW3imIYgU2hhcmtfTW9kZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1Ozc1beKUghtbMG0KICAgICAgICAbWzM4
OzU7NzVt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 24 # PHOENIX
            set theme_name PHOENIX
            set accent ff5f5f
            printf '%s' 'CiAgICAgICAgICAgICAgG1sybRtbMzg7NTsyMjBtwrcgwrcgwrcgIDo6ICBCQU5HS0lUIERBUkkgQUJVICA6OiAgwrcgwrcgwrcb
WzBtCiAgICAgIBtbMW0bWzM4OzU7MjIwbeKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilZcgIOKWiOKWiOKVlyDilojiloji
lojilojilojilojilZcg4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4pWX4paI
4paI4pWXICDilojilojilZcbWzBtCiAgICAgIBtbMW0bWzM4OzU7MjE0beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKV
kSAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4paI4paI
4pWXICDilojilojilZHilojilojilZHilZrilojilojilZfilojilojilZTilZ0bWzBtCiAgICAgIBtbMW0bWzM4OzU7MjA4beKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKW
iOKWiOKWiOKVlyAg4paI4paI4pWU4paI4paI4pWXIOKWiOKWiOKVkeKWiOKWiOKVkSDilZrilojilojilojilZTilZ0gG1swbQog
ICAgICAbWzFtG1szODs1OzIwMm3ilojilojilZTilZDilZDilZDilZ0g4paI4paI4pWU4pWQ4pWQ4paI4paI4pWR4paI4paI4pWR
ICAg4paI4paI4pWR4paI4paI4pWU4pWQ4pWQ4pWdICDilojilojilZHilZrilojilojilZfilojilojilZHilojilojilZEg4paI
4paI4pWU4paI4paI4pWXIBtbMG0KICAgICAgG1sxbRtbMzg7NTsxOTZt4paI4paI4pWRICAgICDilojilojilZEgIOKWiOKWiOKV
keKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSDilZrilojilojiloji
lojilZHilojilojilZHilojilojilZTilZ0g4paI4paI4pWXG1swbQogICAgICAbWzFtG1szODs1OzIyMG3ilZrilZDilZ0gICAg
IOKVmuKVkOKVnSAg4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDi
lZ0gIOKVmuKVkOKVkOKVkOKVneKVmuKVkOKVneKVmuKVkOKVnSAg4pWa4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1sz
ODs1OzIwOG3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MjE0beKVreKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7
MjE0beKUghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzIyMG3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAg
ICAgICAgICAgICAgICAgG1szODs1OzIxNG3ilIIbWzBtCiAgICAgICAgG1szODs1OzIxNG3ilIIbWzM4OzU7MjU1bSAgLyAuPT09
LiBcICAgICAbWzM4OzU7MjIwbeKdrxtbMzg7NTsyNTVtIEphdHVoIEJ1a2FuIEFraGlyICAgICAgICAgICAgIBtbMzg7NTsyMTRt
4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzIyMG3ina8bWzM4
OzU7MjU1bSBUZXJiYWthciBsYWx1IFRlcmJhbmcgTGFnaSAgICAbWzM4OzU7MjE0beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE0
beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtb
Mzg7NTsyNTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pSCG1sz
ODs1OzI1NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsyMjBt4piGIFBob2VuaXhfUmlzZSDimIYbWzM4OzU7MjU1bSAgICAg
ICAgICAgIBtbMzg7NTsyMTRt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTRt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 25 # COSMOS
            set theme_name COSMOS
            set accent 875fd7
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzE0MW3CtyDCtyDCtyAgOjogIEFMQU0gU0VNRVNUQSAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAbWzFtG1szODs1OzE0MW0g4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojiloji
lojilojilojilojilojilZfilojilojilojilZcgICDilojilojilojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKW
iOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgG1sxbRtbMzg7NTsxMDVt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU
4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKVkeKW
iOKWiOKVlOKVkOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKVlOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgG1sxbRtbMzg7NTs2OW3i
lojilojilZEgICAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVlOKWiOKWiOKW
iOKWiOKVlOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtbMG0KICAgICAgG1sx
bRtbMzg7NTszM23ilojilojilZEgICAgIOKWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKW
iOKVkeKVmuKWiOKWiOKVlOKVneKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkRtb
MG0KICAgICAgG1sxbRtbMzg7NTsyN23ilZrilojilojilojilojilojilojilZfilZrilojilojilojilojilojilojilZTilZ3i
lojilojilojilojilojilojilojilZHilojilojilZEg4pWa4pWQ4pWdIOKWiOKWiOKVkeKVmuKWiOKWiOKWiOKWiOKWiOKWiOKV
lOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkRtbMG0KICAgICAgG1sxbRtbMzg7NTsxNDFtIOKVmuKVkOKVkOKVkOKVkOKVkOKV
nSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWdICAgICDilZrilZDilZ0g4pWa
4pWQ4pWQ4pWQ4pWQ4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVnRtbMG0KICAgICAgICAgICAgICAgG1sybRtbMzg7NTs2
OW3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAgIOKXhiAg4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAG1swbQoKICAgICAgICAbWzM4OzU7MTA1beKVreKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrhtbMG0KICAgICAgICAbWzM4OzU7MTA1beKU
ghtbMzg7NTsyNTVtICAgLi0iIiItLiAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1bSBIYWxsbywgQ3JhY2tNZSAgICAgICAg
ICAgICAgICAgG1szODs1OzEwNW3ilIIbWzBtCiAgICAgICAgG1szODs1OzEwNW3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAg
ICAbWzM4OzU7MTQxbeKdrxtbMzg7NTsyNTVtIEtlY2lsIGRpIEhhZGFwYW4gTGFuZ2l0ICAgICAgIBtbMzg7NTsxMDVt4pSCG1sw
bQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzE0MW3ina8bWzM4OzU7MjU1
bSBCZXNhciBkYWxhbSBSYXNhIEluZ2luIFRhaHUgICAbWzM4OzU7MTA1beKUghtbMG0KICAgICAgICAbWzM4OzU7MTA1beKUghtb
Mzg7NTsyNTVtICAoIFxfX18vICkgICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsy
NTVtICAgICAgICAgICAgICAgICAgICAgIBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pSCG1szODs1OzI1
NW1fX19vb29fX19vb29fX18gICAgIBtbMzg7NTsxNDFt4piGIENvc21vc19SdW4g4piGG1szODs1OzI1NW0gICAgICAgICAgICAg
IBtbMzg7NTsxMDVt4pSCG1swbQogICAgICAgIBtbMzg7NTsxMDVt4pWw4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWvG1swbQoKCg==' | base64 -d > ~/.config/morphshell
        case 26 # JUNGLE
            set theme_name JUNGLE
            set accent 00d75f
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzgybcK3IMK3IMK3ICA6OiAgSFVUQU4gUklNQkEgIDo6ICDCtyDCtyDCtxtbMG0K
ICAgICAgIBtbMW0bWzM4OzU7ODJtICAgICDilojilojilZfilojilojilZcgICDilojilojilZfilojilojilojilZcgICDiloji
lojilZcg4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKVlyAgICAg4paI4paI4paI4paI4paI4paI4paI4pWXG1swbQogICAg
ICAgG1sxbRtbMzg7NTs0Nm0gICAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKVlyAg4paI4paI
4pWR4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdIOKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWdG1swbQogICAg
ICAgG1sxbRtbMzg7NTs0MG0gICAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVlOKWiOKWiOKVlyDiloji
lojilZHilojilojilZEgIOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAgICAg4paI4paI4paI4paI4paI4pWXICAbWzBtCiAgICAgICAb
WzFtG1szODs1OzM0beKWiOKWiCAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkeKVmuKWiOKWiOKVl+KW
iOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKVkSAgICAg4paI4paI4pWU4pWQ4pWQ4pWdICAbWzBtCiAgICAgICAb
WzFtG1szODs1OzI4beKVmuKWiOKWiOKWiOKWiOKWiOKVlOKVneKVmuKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKVkSDi
lZrilojilojilojilojilZHilZrilojilojilojilojilojilojilZTilZ3ilojilojilojilojilojilojilojilZfilojiloji
lojilojilojilojilojilZcbWzBtCiAgICAgICAbWzFtG1szODs1OzgybSDilZrilZDilZDilZDilZDilZ0gIOKVmuKVkOKVkOKV
kOKVkOKVkOKVnSDilZrilZDilZ0gIOKVmuKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ
4pWQ4pWQ4pWd4pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdG1swbQogICAgICAgICAgICAgICAbWzJtG1szODs1OzQwbeKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTs0Nm3ila3ilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVt
ICAgLi0iIiItLiAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4
OzU7NDZt4pSCG1swbQogICAgICAgIBtbMzg7NTs0Nm3ilIIbWzM4OzU7MjU1bSAgLyAuPT09LiBcICAgICAbWzM4OzU7ODJt4p2v
G1szODs1OzI1NW0gTGlhciB0YXBpIFRlcmF0dXIgICAgICAgICAgICAgG1szODs1OzQ2beKUghtbMG0KICAgICAgICAbWzM4OzU7
NDZt4pSCG1szODs1OzI1NW0gIFwvIDYgNiBcLyAgICAgG1szODs1OzgybeKdrxtbMzg7NTsyNTVtIEFsYW0gUHVueWEgQXR1cmFu
bnlhICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtICAoIFxfX18vICkg
ICAgIBtbMzg7NTsyMjZt4peGG1szODs1OzI1NW0gG1sxbUdzbVh0ZWFNG1swbRtbMzg7NTsyNTVtICAgICAgICAgICAgICAgICAg
ICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAgICAgG1szODs1OzQ2beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAb
WzM4OzU7ODJt4piGIEp1bmdsZV9MaWZlIOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgIBtbMzg7NTs0Nm3ilIIbWzBtCiAgICAg
ICAgG1szODs1OzQ2beKVsOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 27 # DESERT
            set theme_name DESERT
            set accent d7af87
            printf '%s' 'CiAgICAgICAgICAgICAgICAbWzJtG1szODs1OzIyM23CtyDCtyDCtyAgOjogIFBBREFORyBQQVNJUiAgOjogIMK3IMK3IMK3G1sw
bQogICAgICAgIBtbMW0bWzM4OzU7MjIzbeKWiOKWiOKWiOKWiOKWiOKWiOKVlyDilojilojilojilojilojilojilojilZfiloji
lojilojilojilojilojilojilZfilojilojilojilojilojilojilojilZfilojilojilojilojilojilojilZcg4paI4paI4paI
4paI4paI4paI4paI4paI4pWXG1swbQogICAgICAgIBtbMW0bWzM4OzU7MjE3beKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKW
iOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKVlOKVkOKVkOKVkOKVkOKVneKWiOKWiOKV
lOKVkOKVkOKWiOKWiOKVl+KVmuKVkOKVkOKWiOKWiOKVlOKVkOKVkOKVnRtbMG0KICAgICAgICAbWzFtG1szODs1OzE4MW3iloji
lojilZEgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKVlyAg4paI4paI4paI4paI4paI4paI4paI4pWX4paI4paI4paI4paI4paI
4pWXICDilojilojilojilojilojilojilZTilZ0gICDilojilojilZEgICAbWzBtCiAgICAgICAgG1sxbRtbMzg7NTsxNzlt4paI
4paI4pWRICDilojilojilZHilojilojilZTilZDilZDilZ0gIOKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkeKWiOKWiOKVlOKVkOKV
kOKVnSAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXICAg4paI4paI4pWRICAgG1swbQogICAgICAgIBtbMW0bWzM4OzU7MTQzbeKW
iOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKW
iOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgIBtbMW0bWzM4
OzU7MjIzbeKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZDi
lZ3ilZrilZDilZDilZDilZDilZDilZDilZ3ilZrilZDilZ0gIOKVmuKVkOKVnSAgIOKVmuKVkOKVnSAgIBtbMG0KICAgICAgICAg
ICAgICAgG1sybRtbMzg7NTsxODFt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAICDil4YgIOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgBtbMG0KCiAgICAgICAgG1szODs1OzIxN23ila3ilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDila4bWzBtCiAg
ICAgICAgG1szODs1OzIxN23ilIIbWzM4OzU7MjU1bSAgIC4tIiIiLS4gICAgIBtbMzg7NTsyMjNt4p2vG1szODs1OzI1NW0gSGFs
bG8sIENyYWNrTWUgICAgICAgICAgICAgICAgIBtbMzg7NTsyMTdt4pSCG1swbQogICAgICAgIBtbMzg7NTsyMTdt4pSCG1szODs1
OzI1NW0gIC8gLj09PS4gXCAgICAgG1szODs1OzIyM23ina8bWzM4OzU7MjU1bSBTZXBpIHlhbmcgTWVuZ3VhdGthbiAgICAgICAg
ICAbWzM4OzU7MjE3beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE3beKUghtbMzg7NTsyNTVtICBcLyA2IDYgXC8gICAgIBtbMzg7
NTsyMjNt4p2vG1szODs1OzI1NW0gQmVydGFoYW4gZGkgU2VnYWxhIE11c2ltICAgICAgG1szODs1OzIxN23ilIIbWzBtCiAgICAg
ICAgG1szODs1OzIxN23ilIIbWzM4OzU7MjU1bSAgKCBcX19fLyApICAgICAbWzM4OzU7MjI2beKXhhtbMzg7NTsyNTVtIBtbMW1H
c21YdGVhTRtbMG0bWzM4OzU7MjU1bSAgICAgICAgICAgICAgICAgICAgICAbWzM4OzU7MjE3beKUghtbMG0KICAgICAgICAbWzM4
OzU7MjE3beKUghtbMzg7NTsyNTVtX19fb29vX19fb29vX19fICAgICAbWzM4OzU7MjIzbeKYhiBEZXNlcnRfV2FsayDimIYbWzM4
OzU7MjU1bSAgICAgICAgICAgICAbWzM4OzU7MjE3beKUghtbMG0KICAgICAgICAbWzM4OzU7MjE3beKVsOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKVrxtbMG0KCgo=' | base64 -d > ~/.config/morphshell
        case 28 # FROST
            set theme_name FROST
            set accent afffff
            printf '%s' 'CiAgICAgICAgICAgICAgICAgG1sybRtbMzg7NTsxOTVtwrcgwrcgwrcgIDo6ICBFTUJVTiBCRUtVICA6OiAgwrcgwrcgwrcbWzBt
CiAgICAgICAgICAgIBtbMW0bWzM4OzU7MTk1beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAg
4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlxtb
MG0KICAgICAgICAgICAgG1sxbRtbMzg7NTsxNTlt4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4paI4paI4pWU4pWQ4pWQ4paI4paI
4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4paI4paI4pWX4paI4paI4pWU4pWQ4pWQ4pWQ4pWQ4pWd4pWa4pWQ4pWQ4paI4paI4pWU4pWQ
4pWQ4pWdG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzEyM23ilojilojilojilojilojilZcgIOKWiOKWiOKWiOKWiOKWiOKW
iOKVlOKVneKWiOKWiOKVkSAgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVlyAgIOKWiOKWiOKVkSAgIBtbMG0KICAg
ICAgICAgICAgG1sxbRtbMzg7NTs4N23ilojilojilZTilZDilZDilZ0gIOKWiOKWiOKVlOKVkOKVkOKWiOKWiOKVl+KWiOKWiOKV
kSAgIOKWiOKWiOKVkeKVmuKVkOKVkOKVkOKVkOKWiOKWiOKVkSAgIOKWiOKWiOKVkSAgIBtbMG0KICAgICAgICAgICAgG1sxbRtb
Mzg7NTs1MW3ilojilojilZEgICAgIOKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI
4paI4paI4paI4paI4paI4pWRICAg4paI4paI4pWRICAgG1swbQogICAgICAgICAgICAbWzFtG1szODs1OzE5NW3ilZrilZDilZ0g
ICAgIOKVmuKVkOKVnSAg4pWa4pWQ4pWdIOKVmuKVkOKVkOKVkOKVkOKVkOKVnSDilZrilZDilZDilZDilZDilZDilZDilZ0gICDi
lZrilZDilZ0gICAbWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTIzbeKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIAbWzBtCgog
ICAgICAgIBtbMzg7NTsxNTlt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pSCG1szODs1OzI1NW0gICAuLSIiIi0uICAgICAbWzM4
OzU7MTk1beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7MTU5beKUghtbMG0KICAg
ICAgICAbWzM4OzU7MTU5beKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsxOTVt4p2vG1szODs1OzI1NW0gRGlu
Z2luIHlhbmcgTWVuZW5hbmdrYW4gICAgICAgG1szODs1OzE1OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE1OW3ilIIbWzM4OzU7
MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MTk1beKdrxtbMzg7NTsyNTVtIEplcm5paCBzZXBlcnRpIEVzICAgICAgICAgICAg
IBtbMzg7NTsxNTlt4pSCG1swbQogICAgICAgIBtbMzg7NTsxNTlt4pSCG1szODs1OzI1NW0gICggXF9fXy8gKSAgICAgG1szODs1
OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAgICAgICAgICAgG1szODs1
OzE1OW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE1OW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19fXyAgICAgG1szODs1OzE5
NW3imIYgRnJvc3RfQml0ZSDimIYbWzM4OzU7MjU1bSAgICAgICAgICAgICAgG1szODs1OzE1OW3ilIIbWzBtCiAgICAgICAgG1sz
ODs1OzE1OW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
        case 29 # THUNDER
            set theme_name THUNDER
            set accent ffff87
            printf '%s' 'CiAgICAgICAgICAgICAbWzJtG1szODs1OzIyN23CtyDCtyDCtyAgOjogIEdVTlRVUiBCRVJHRU1VUlVIICA6OiAgwrcgwrcgwrcb
WzBtCiAgIBtbMW0bWzM4OzU7MjI3beKWiOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVlyAg4paI4paI4pWX4paI4paI
4pWXICAg4paI4paI4pWX4paI4paI4paI4pWXICAg4paI4paI4pWX4paI4paI4paI4paI4paI4paI4pWXIOKWiOKWiOKWiOKWiOKW
iOKWiOKWiOKVl+KWiOKWiOKWiOKWiOKWiOKWiOKVlyAbWzBtCiAgIBtbMW0bWzM4OzU7MTkxbeKVmuKVkOKVkOKWiOKWiOKVlOKV
kOKVkOKVneKWiOKWiOKVkSAg4paI4paI4pWR4paI4paI4pWRICAg4paI4paI4pWR4paI4paI4paI4paI4pWXICDilojilojilZHi
lojilojilZTilZDilZDilojilojilZfilojilojilZTilZDilZDilZDilZDilZ3ilojilojilZTilZDilZDilojilojilZcbWzBt
CiAgIBtbMW0bWzM4OzU7MTU1bSAgIOKWiOKWiOKVkSAgIOKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVkeKWiOKWiOKVkSAgIOKWiOKW
iOKVkeKWiOKWiOKVlOKWiOKWiOKVlyDilojilojilZHilojilojilZEgIOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKVlyAg4paI
4paI4paI4paI4paI4paI4pWU4pWdG1swbQogICAbWzFtG1szODs1OzExOW0gICDilojilojilZEgICDilojilojilZTilZDilZDi
lojilojilZHilojilojilZEgICDilojilojilZHilojilojilZHilZrilojilojilZfilojilojilZHilojilojilZEgIOKWiOKW
iOKVkeKWiOKWiOKVlOKVkOKVkOKVnSAg4paI4paI4pWU4pWQ4pWQ4paI4paI4pWXG1swbQogICAbWzFtG1szODs1OzgzbSAgIOKW
iOKWiOKVkSAgIOKWiOKWiOKVkSAg4paI4paI4pWR4pWa4paI4paI4paI4paI4paI4paI4pWU4pWd4paI4paI4pWRIOKVmuKWiOKW
iOKWiOKWiOKVkeKWiOKWiOKWiOKWiOKWiOKWiOKVlOKVneKWiOKWiOKWiOKWiOKWiOKWiOKWiOKVl+KWiOKWiOKVkSAg4paI4paI
4pWRG1swbQogICAbWzFtG1szODs1OzIyN20gICDilZrilZDilZ0gICDilZrilZDilZ0gIOKVmuKVkOKVnSDilZrilZDilZDilZDi
lZDilZDilZ0g4pWa4pWQ4pWdICDilZrilZDilZDilZDilZ3ilZrilZDilZDilZDilZDilZDilZ0g4pWa4pWQ4pWQ4pWQ4pWQ4pWQ
4pWQ4pWd4pWa4pWQ4pWdICDilZrilZDilZ0bWzBtCiAgICAgICAgICAgICAgIBtbMm0bWzM4OzU7MTU1beKUgOKUgOKUgOKUgOKU
gOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgOKUgCAg4peGICDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIAbWzBtCgogICAgICAgIBtbMzg7NTsxOTFt4pWt4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA
4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pWuG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pSCG1szODs1OzI1NW0gICAu
LSIiIi0uICAgICAbWzM4OzU7MjI3beKdrxtbMzg7NTsyNTVtIEhhbGxvLCBDcmFja01lICAgICAgICAgICAgICAgICAbWzM4OzU7
MTkxbeKUghtbMG0KICAgICAgICAbWzM4OzU7MTkxbeKUghtbMzg7NTsyNTVtICAvIC49PT0uIFwgICAgIBtbMzg7NTsyMjdt4p2v
G1szODs1OzI1NW0gU3VhcmEgU2V0ZWxhaCBLaWxhdCAgICAgICAgICAgG1szODs1OzE5MW3ilIIbWzBtCiAgICAgICAgG1szODs1
OzE5MW3ilIIbWzM4OzU7MjU1bSAgXC8gNiA2IFwvICAgICAbWzM4OzU7MjI3beKdrxtbMzg7NTsyNTVtIENlcGF0LCBUZXBhdCwg
TWVuZ2dlbGVnYXIgICAgIBtbMzg7NTsxOTFt4pSCG1swbQogICAgICAgIBtbMzg7NTsxOTFt4pSCG1szODs1OzI1NW0gICggXF9f
Xy8gKSAgICAgG1szODs1OzIyNm3il4YbWzM4OzU7MjU1bSAbWzFtR3NtWHRlYU0bWzBtG1szODs1OzI1NW0gICAgICAgICAgICAg
ICAgICAgICAgG1szODs1OzE5MW3ilIIbWzBtCiAgICAgICAgG1szODs1OzE5MW3ilIIbWzM4OzU7MjU1bV9fX29vb19fX29vb19f
XyAgICAgG1szODs1OzIyN23imIYgVGh1bmRlcl9Cb2x0IOKYhhtbMzg7NTsyNTVtICAgICAgICAgICAgG1szODs1OzE5MW3ilIIb
WzBtCiAgICAgICAgG1szODs1OzE5MW3ilbDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDilIDi
lIDilIDilIDilIDilIDilIDilIDila8bWzBtCgoK' | base64 -d > ~/.config/morphshell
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
