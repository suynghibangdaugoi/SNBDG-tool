echo "⏳ Đang cập nhật & chuẩn bị..." && { yes | pkg update -y && yes | pkg upgrade -y && pkg install -y curl aria2 grep; } >/dev/null 2>&1 && mkdir -p ~/apk && cat > ~/apk/run.sh <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
D=~/apk; T=$D/.t; X=8
UA='Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36'
cd "$D" || exit 1
rm -rf "$T"; mkdir -p "$T"; rm -f a*.apk a*.apk.aria2

NAMES=(Anya-Clone Clone-VIP-03 Clone-VIP-02 Clone-VIP-01 Clone-VIP-04)
U=('https://www.mediafire.com/file/ewktwu9btnwuzv3/Anya-Clone-Release.apk/file' 'https://www.mediafire.com/file/ua7ou95jj7wp46g/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_03-2.749.1427.apk_clone.apk/file' 'https://www.mediafire.com/file/sw4yy1h67jrpjrf/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_02-2.749.1427.apk_clone.apk/file' 'https://www.mediafire.com/file/9xkchh93aha9h60/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_01-2.749.1427.apk_clone.apk/file' 'https://www.mediafire.com/file/riyvipz7oidr7rf/ArceusX_QT_CloneVip(SameHwi)By_Anya+04-2.749.1427.apk_clone.apk/file')
N=${#U[@]}

E=$'\e'; G=$E'[32m'; R=$E'[31m'; Y=$E'[33m'; C=$E'[36m'; B=$E'[1m'; Z=$E'[0m'
FULL='████████████'; EMPTY='░░░░░░░░░░░░'; LINE='━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━'

# ghi trạng thái nguyên tử (tránh đọc file rỗng)
st(){ echo "$2" > $T/.s$1 && mv -f $T/.s$1 $T/s$1; }

# ── Kiểm tra root (chỉ cảnh báo, không thoát) ──
if ! su -c id 2>&1 | grep -q 'uid=0'; then
  echo "${Y}⚠ Không xác nhận được root, vẫn thử cài tiếp...${Z}"; sleep 2
fi
# lưu danh sách app trước khi cài (phục vụ rollback)
su -c 'pm list packages -3' 2>/dev/null | sort > "$D/.before"
termux-wake-lock 2>/dev/null

cleanup(){ kill $(jobs -p) 2>/dev/null; termux-wake-unlock 2>/dev/null; printf '\e[?25h'; }
trap 'cleanup; echo; echo "Đã huỷ."; exit 130' INT TERM

for i in $(seq 1 $N); do st $i LINK; done

# ── Tải: lấy link (không UA trước, hụt thì thử UA) rồi aria2c ──
dl(){ local i=$1 d t ua c A
  for t in 1 2 3; do
    for ua in "" "$UA"; do
      A=(); [ -n "$ua" ] && A=(-A "$ua")
      c=$(curl -sL --max-time 20 "${A[@]}" -o $T/h$i -w '%{http_code}' "${U[i-1]}")
      d=$(grep -oP 'https://download[^"]+' $T/h$i 2>/dev/null | head -1)
      [ -z "$d" ] && d=$(grep -oP 'data-scrambled-url="\K[^"]+' $T/h$i 2>/dev/null | head -1 | base64 -d 2>/dev/null)
      [ -n "$d" ] && break 2
    done
    sleep 1
  done
  d=${d//&amp;/&}
  [ -z "$d" ] && { echo "$c" > $T/e$i; st $i ERR_LINK; return; }
  st $i DL
  aria2c -c -x$X -s$X -k1M --file-allocation=none --summary-interval=1 \
    --console-log-level=error --download-result=hide --max-tries=5 --retry-wait=1 \
    --connect-timeout=10 -d "$D" -o a$i.apk "$d" > $T/l$i 2>&1 \
    && st $i DLOK || st $i ERR_DL
}

# ── Cài: stream thẳng qua stdin, lỗi thì copy sang /data/local/tmp ──
install_one(){ local i=$1 f=$D/a$i.apk o
  st $i INSTALL
  o=$(su -c "pm install -r -S $(stat -c %s "$f")" < "$f" 2>&1)
  if ! grep -q Success <<<"$o"; then
    o=$(su -c "cp '$f' /data/local/tmp/a$i.apk && chmod 644 /data/local/tmp/a$i.apk && pm install -r /data/local/tmp/a$i.apk; rm -f /data/local/tmp/a$i.apk" 2>&1)
  fi
  if grep -q Success <<<"$o"; then st $i DONE; rm -f "$f"
  else tail -1 <<<"$o" > $T/e$i; st $i FAIL; fi
}

# Ai tải xong trước thì cài trước
inst(){ local i s busy
  while :; do
    busy=0
    for i in $(seq 1 $N); do
      s=$(<$T/s$i)
      case $s in DLOK) install_one $i;; LINK|DL|INSTALL) busy=1;; esac
    done
    [ $busy = 0 ] && break
    sleep 0.3
  done
}

# ── Giao diện ──
FIN=0
draw(){
  local i s p sz sp l e ok=0 bad=0 sum=0 o="" ico col txt f
  local re='([0-9.]+[KMG]?i?B)/([0-9.]+[KMG]i?B)\(([0-9]+)%\)'
  for i in $(seq 1 $N); do
    s=$(<$T/s$i); p=0; sz=; sp=
    if [ "$s" = DL ]; then
      l=$(tail -c 400 $T/l$i 2>/dev/null | tr '\r' '\n' | grep '\[#' | tail -1)
      [[ $l =~ $re ]] && { sz="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"; p=${BASH_REMATCH[3]}; }
      [[ $l =~ DL:([0-9.]+[KMG]?i?B) ]] && sp="${BASH_REMATCH[1]}/s"
    fi
    case $s in
      LINK)     ico="🔍"; col=$Y; txt="Đang lấy link...";;
      DL)       ico="⬇ "; col=$C; txt="$sz";;
      DLOK)     ico="⏳"; col=$Y; p=100; txt="Chờ đến lượt cài";;
      INSTALL)  ico="⚙ "; col=$Y; p=100; txt="Đang cài đặt...";;
      DONE)     ico="✅"; col=$G; p=100; txt="Đã cài xong"; ok=$((ok+1));;
      ERR_LINK) ico="❌"; col=$R; e=$(cat $T/e$i 2>/dev/null); txt="Lỗi lấy link (HTTP $e)"; bad=$((bad+1));;
      ERR_DL)   ico="❌"; col=$R; txt="Lỗi tải file"; bad=$((bad+1));;
      FAIL)     ico="❌"; col=$R; e=$(cat $T/e$i 2>/dev/null); txt="Cài thất bại: ${e:0:22}"; bad=$((bad+1));;
      *)        ico="…"; col=$Y; txt="Đang xử lý...";;
    esac
    sum=$((sum+p)); f=$((p*12/100))
    o+=" $ico ${B}$i. ${NAMES[i-1]}${Z} ${col}${txt}${Z}${E}[K"$'\n'
    o+="    ${col}${FULL:0:f}${EMPTY:0:12-f}${Z} ${p}% ${sp}${E}[K"$'\n'
  done
  [ $((ok+bad)) = $N ] && FIN=1
  f=$((sum/N*12/100))
  printf '\e[H'
  printf '%s' " ${B}📦 APK INSTALLER${Z}  ⏱ $(printf '%02d:%02d' $((SECONDS/60)) $((SECONDS%60)))${E}[K"$'\n'
  printf '%s' "${C}${LINE}${Z}${E}[K"$'\n'
  printf '%s' "$o"
  printf '%s' "${C}${LINE}${Z}${E}[K"$'\n'
  printf '%s' " Tổng: ${G}${FULL:0:f}${Z}${EMPTY:0:12-f} $((sum/N))%  ✅$ok ❌$bad /$N${E}[K"$'\n'
  printf '%s' "${E}[J"
}

printf '\e[?25l\e[2J\e[H'
for i in $(seq 1 $N); do dl $i & done
inst &
while :; do draw; [ $FIN = 1 ] && break; sleep 0.4; done
wait; cleanup
echo

# danh sách app mới cài (để rollback)
NEW=$(su -c 'pm list packages -3' 2>/dev/null | sort | comm -13 "$D/.before" -)
[ -n "$NEW" ] && echo "$NEW" >> "$D/installed_new.txt"

[ -n "$(grep -l -E 'ERR|FAIL' $T/s* 2>/dev/null)" ] && echo "${Y}⚠ Có file lỗi, chạy lại: bash ~/apk/run.sh${Z}" || echo "${G}🎉 Xong tất cả!${Z}"
[ -n "$NEW" ] && echo "${C}Gói mới cài: xem ~/apk/installed_new.txt${Z}"
EOF
bash ~/apk/run.sh
