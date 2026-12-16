# SNBDG · APK Installer — neon edition v2
# Dán toàn bộ vào Termux. Tuỳ chọn: --demo  --ascii  --update
mkdir -p ~/apk && cat > ~/apk/run.sh <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
D=~/apk; T=$D/.t; X=${X:-6}; DEMO=0; ASCII=${ASCII:-0}; UPD=0
ARGS=("$@")
for a in "$@"; do case $a in --demo) DEMO=1;; --ascii) ASCII=1;; --update) UPD=1;; esac; done
UA='Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36'
mkdir -p "$D"; cd "$D" || exit 1
rm -rf "$T"; mkdir -p "$T"; rm -f a*.apk a*.apk.aria2

# ── Danh sách gói mặc định (sửa ở đây hoặc dùng list.txt qua update) ──
NAMES=(Anya-Clone Clone-VIP-03 Clone-VIP-02 Clone-VIP-01 Clone-VIP-04)
U=(
'https://www.mediafire.com/file/ewktwu9btnwuzv3/Anya-Clone-Release.apk/file'
'https://www.mediafire.com/file/ua7ou95jj7wp46g/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_03-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/sw4yy1h67jrpjrf/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_02-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/9xkchh93aha9h60/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_01-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/riyvipz7oidr7rf/ArceusX_QT_CloneVip(SameHwi)By_Anya+04-2.749.1427.apk_clone.apk/file'
)
SUMS=("" "" "" "" "")

# ── Update: danh sách từ xa (mỗi dòng: Tên|link|sha256) ──
LIST=$D/list.txt
UPDATE_URL=${UPDATE_URL:-$(head -1 "$D/update_url" 2>/dev/null)}
load_list(){ local n u s nn=() uu=() ss=()
  [ -s "$LIST" ] || return
  while IFS='|' read -r n u s; do
    [[ -z $n || $n == \#* || $u != http* ]] && continue
    nn+=("$n"); uu+=("$u"); ss+=("$s")
  done < "$LIST"
  [ ${#uu[@]} -gt 0 ] && { NAMES=("${nn[@]}"); U=("${uu[@]}"); SUMS=("${ss[@]}"); }
}
update_list(){ # in kết quả ra stdout, return 0 ok / 1 lỗi / 2 chưa cấu hình
  [ -z "$UPDATE_URL" ] && { echo "chưa có UPDATE_URL"; return 2; }
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  curl -fsSL --max-time 20 -A "$UA" "$UPDATE_URL" -o "$LIST.new" 2>/dev/null || { echo "không tải được list"; return 1; }
  grep -q '|http' "$LIST.new" || { rm -f "$LIST.new"; echo "list sai định dạng"; return 1; }
  mv -f "$LIST.new" "$LIST"; echo "$(grep -c '|http' "$LIST") gói"
}
upd_tools(){
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  { pkg update -y; DEBIAN_FRONTEND=noninteractive pkg install -y --only-upgrade curl aria2 grep; } >"$D/boot.log" 2>&1 \
    && echo "đã cập nhật" || { echo "lỗi · xem boot.log"; return 1; }
}
load_list
N=${#U[@]}

# ── Glyph (UTF-8 hoặc ASCII) ──
rep(){ printf -- "$1%.0s" $(seq 1 $2); }
if [ $ASCII = 1 ]; then
  SP=('-' '\' '|' '/'); PART=("" "" "" "" "" "" "" "")
  gV='|'; gTL='+'; gBL='+'; gH='-'; gLB='['; gRB=']'; gDia='*'; gOn='o'; gOff='.'
  gOk='v'; gNo='x'; gArr='>'; gDot='.'; gQ='~'; FC='#'; EC='.'
else
  SP=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏); PART=("" ▏ ▎ ▍ ▌ ▋ ▊ ▉)
  gV='│'; gTL='╭'; gBL='╰'; gH='─'; gLB='▕'; gRB='▏'; gDia='◆'; gOn='●'; gOff='○'
  gOk='✓'; gNo='✗'; gArr='▸'; gDot='·'; gQ='◌'; FC='█'; EC='░'
fi
SPN=${#SP[@]}

# ── Bảng màu neon ──
E=$'\e'; Z=$E'[0m'; B=$E'[1m'; EL=$E'[K'
NEON=$E'[38;2;57;255;20m';  MINT=$E'[38;2;170;255;190m'; LIME=$E'[38;2;190;255;60m'
MOSS=$E'[38;2;0;150;60m';   TRK=$E'[38;2;0;85;35m';      FOG=$E'[38;2;110;150;120m'
RED=$E'[38;2;255;70;110m';  AMB=$E'[38;2;255;196;60m'
WAVE=(); for k in 0 1 2 3 4 5 6 7 8 9 10 11; do t=$((k<6?k:11-k))
  WAVE+=("${E}[38;2;$((10+t*36));$((120+t*27));$((40+t*30))m"); done
SPC=$(printf '%90s' '')
F64=$(rep "$FC" 64); E64=$(rep "$EC" 64); RULE=$(rep "$gH" 64); DOTS=$(rep "$gDot" 64)

BIG=(
'███████╗███╗   ██╗██████╗ ██████╗  ██████╗ '
'██╔════╝████╗  ██║██╔══██╗██╔══██╗██╔════╝ '
'███████╗██╔██╗ ██║██████╔╝██║  ██║██║  ███╗'
'╚════██║██║╚██╗██║██╔══██╗██║  ██║██║   ██║'
'███████║██║ ╚████║██████╔╝██████╔╝╚██████╔╝'
'╚══════╝╚═╝  ╚═══╝╚═════╝ ╚═════╝  ╚═════╝ '
)
SML=(
'╔═╗╔╗╔╔╗ ╔╦╗╔═╗'
'╚═╗║║║╠╩╗ ║║║ ╦'
'╚═╝╝╚╝╚═╝═╩╝╚═╝'
)
TIPS=(
"cứ thư giãn, SNBDG lo phần còn lại"
"máy đang được giữ thức (wake-lock), cứ để đó"
"tải xong file nào là cài file đó, không chờ cả đám"
"mạng chập chờn? tự thử lại, hụt thì đổi sang curl"
"nhấp ngụm nước, duỗi lưng một chút nhé"
"gặp lỗi? bấm R để chạy lại đúng mục bị lỗi"
)

declare -a ST PP SZ SPD ETA ERR NM
for i in $(seq 1 $N); do printf -v "NM[$i]" '%-12s' "${NAMES[i-1]:0:12}"; done
TICK=0; RESIZE=0; FIN=0; OK=0; BAD=0; TOT=0; ROOT_OK=0; NET_OK=0; RC=0; NEW=; W=44

# ── Tiện ích ──
st(){ echo "$2" > $T/.s$1 && mv -f $T/.s$1 $T/s$1; }
fail(){ echo "$(date '+%F %T') #$1 ${NAMES[$1-1]} · $2" >> "$D/run.log"; }
padc(){ local n=$(( $1 / 2 )); [ $n -lt 0 ] && n=0; PAD=${SPC:0:n}; }
cleanup(){ kill $(jobs -p) 2>/dev/null; termux-wake-unlock 2>/dev/null; printf '\e[?7h\e[?25h'; }
die(){ printf '\n %s%s %s%s\n\n' "$RED" "$gNo" "$1" "$Z"; exit 1; }
trap cleanup EXIT
trap 'command -v pkill >/dev/null && pkill -x aria2c 2>/dev/null; printf "\e[?7h\n\n %sđã huỷ · chạy lại bất cứ lúc nào nhé%s\n" "$AMB" "$Z"; exit 130' INT TERM
trap 'RESIZE=1' WINCH

layout(){ local r c; set -- $(stty size 2>/dev/null); r=${1:-30}; c=${2:-44}
  [ "$c" -lt 20 ] 2>/dev/null && c=44
  W=$((c>58?58:c-2)); [ $W -lt 33 ] && W=33
  if [ $ASCII = 1 ]; then LOGO=none; RM=1; [ $r -ge $((N*2+9)) ] && RM=2
  elif [ $c -ge 45 ] && [ $r -ge $((N*2+14)) ]; then LOGO=big;   RM=2
  elif [ $r -ge $((N*2+11)) ];                   then LOGO=small; RM=2
  elif [ $r -ge $((N+11)) ];                     then LOGO=small; RM=1
  else LOGO=none; RM=1; fi
  [ $LOGO = none ] && [ $r -ge $((N*2+9)) ] && RM=2
  if [ $W -ge 44 ]; then BW2=$((W-31)); else BW2=$((W-14)); fi
  BW1=$((W-27)); BWT=$((W-24))
  [ $BW1 -lt 4 ] && BW1=4; [ $BW2 -lt 4 ] && BW2=4; [ $BWT -lt 4 ] && BWT=4
}

bar(){ local p=$1 w=$2 n full r e
  [ $p -gt 100 ] && p=100
  n=$((p*w*8/100)); full=$((n/8)); r=$((n%8)); e=$((w-full))
  BAR="$3${F64:0:full}"
  if [ $ASCII = 0 ] && [ $r -gt 0 ] && [ $e -gt 0 ]; then BAR+="${PART[r]}"; e=$((e-1)); fi
  BAR+="${TRK}${E64:0:e}${Z}"
}

# ── Giao diện ──
header(){ local i hb rc rg nc ng plain sh=$((TICK/3))
  HDR=""; hb=$NEON; [ $(( (TICK/5)%2 )) = 1 ] && hb=$TRK
  case $LOGO in
    big)   padc $((W-43))
           for i in 0 1 2 3 4 5; do HDR+="$PAD${WAVE[(i*2+sh)%12]}$B${BIG[i]}$Z$EL"$'\n'; done;;
    small) padc $((W-15))
           for i in 0 1 2; do HDR+="$PAD${WAVE[(i*3+sh)%12]}$B${SML[i]}$Z$EL"$'\n'; done;;
    *)     HDR+="${hb}${gDia} ${B}${MINT}SNBDG${Z}${FOG} ${gDot} APK INSTALLER$Z$EL"$'\n'; return;;
  esac
  padc $((W-29))
  HDR+="$PAD${MOSS}${gDot} ${B}${MINT}A P K   I N S T A L L E R${Z}${MOSS} ${gDot}$Z$EL"$'\n'
  if [ "$1" = 1 ]; then
    rc=$NEON; rg=$gOn; [ $ROOT_OK = 1 ] || { rc=$AMB; rg=$gOff; }
    nc=$NEON; ng=$gOn; [ $NET_OK = 1 ]  || { nc=$RED; ng=$gOff; }
    plain="$gOn root   $gOn mạng   $gDia $N gói"; padc $((W-${#plain}))
    HDR+="$PAD$rc$rg${FOG} root   $nc$ng${FOG} mạng   ${hb}${gDia}${FOG} $N gói$Z$EL"$'\n'
  else HDR+="$EL"$'\n'; fi
  HDR+="$EL"$'\n'
}

refresh(){ local i s l sum=0; local re='([0-9.]+[KMG]?i?B)/([0-9.]+[KMG]i?B)\(([0-9]+)%\)'
  OK=0; BAD=0
  for i in $(seq 1 $N); do
    s=$(<$T/s$i); ST[i]=$s
    case $s in
      LINK) PP[i]=0; SZ[i]=; SPD[i]=; ETA[i]=;;
      DL)   l=$(tail -c 240 "$T/l$i" 2>/dev/null); l=${l##*\[#}
            if [[ $l =~ $re ]]; then SZ[i]="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"; PP[i]=${BASH_REMATCH[3]}; fi
            if [[ $l =~ DL:([0-9.]+[KMG]?i?B) ]]; then SPD[i]="${BASH_REMATCH[1]}/s"; fi
            if [[ $l =~ ETA:([0-9hms]+) ]]; then ETA[i]=${BASH_REMATCH[1]}; else ETA[i]=; fi;;
      DLOK|INSTALL) PP[i]=100;;
      DONE) PP[i]=100; OK=$((OK+1));;
      ERR_*|FAIL) BAD=$((BAD+1)); [ -f "$T/e$i" ] && ERR[i]=$(<"$T/e$i");;
    esac
    case $s in DONE|ERR_*|FAIL) sum=$((sum+100));; *) sum=$((sum+${PP[i]:-0}));; esac
  done
  TOT=$((sum/N)); [ $((OK+BAD)) = $N ] && FIN=1
}

draw(){ local i s p pc ico col txt ex tm tip tc n sc b title="TIẾN TRÌNH"
  TICK=$((TICK+1))
  [ $RESIZE = 1 ] && { RESIZE=0; layout; printf '\e[2J'; }
  [ $((TICK%3)) = 1 ] && refresh
  sc=${SP[TICK%SPN]}
  header 1; b=$HDR
  printf -v tm '%02d:%02d' $((SECONDS/60)) $((SECONDS%60))
  n=$((W-5-${#title}-${#tm}))
  b+="${MOSS}${gTL}${gH} ${MINT}${title} ${MOSS}${RULE:0:n} ${FOG}${tm}${Z}${EL}"$'\n'
  for i in $(seq 1 $N); do
    s=${ST[i]}; p=${PP[i]:-0}; ex=
    case $s in
      LINK)     ico=$sc; col=$AMB;  txt="đang dò link tải…";;
      DL)       ico=$sc; col=$NEON; txt=${SZ[i]:-đang tải…}; ex="${SPD[i]}${ETA[i]:+ ${gDot} ${ETA[i]}}";;
      DLOK)     ico=$gQ; col=$LIME; txt="đã tải xong ${gDot} chờ tới lượt cài";;
      INSTALL)  ico=$sc; col=$LIME; txt="đang cài đặt…";;
      DONE)     ico=$gOk; col=$NEON; txt="đã cài xong";;
      ERR_LINK) ico=$gNo; col=$RED;  txt="không lấy được link (HTTP ${ERR[i]:-?})";;
      ERR_DL)   ico=$gNo; col=$RED;  txt="tải lỗi (${ERR[i]:-?})";;
      ERR_APK)  ico=$gNo; col=$RED;  txt="file tải về không phải APK";;
      ERR_SUM)  ico=$gNo; col=$RED;  txt="sai mã SHA-256";;
      FAIL)     ico=$gNo; col=$RED;  txt="cài lỗi: ${ERR[i]}";;
      *)        ico=$gDot; col=$FOG;  txt="…";;
    esac
    [ $W -lt 44 ] && ex=
    printf -v pc '%3d' "$p"
    if [ $RM = 2 ]; then
      txt=${txt:0:$((W-23))}
      b+="${MOSS}${gV} ${col}${ico}${Z}  ${FOG}${i}${Z}  ${B}${MINT}${NM[i]}${Z} ${col}${txt}${Z}${EL}"$'\n'
      bar $p $BW2 $col
      b+="${MOSS}${gV}    ${TRK}${gLB}${BAR}${TRK}${gRB}${Z} ${col}${pc}%${Z} ${FOG}${ex}${Z}${EL}"$'\n'
    else
      case $s in
        ERR_*|FAIL) b+="${MOSS}${gV} ${col}${ico}${Z} ${FOG}${i}${Z} ${B}${MINT}${NM[i]}${Z} ${col}${txt:0:$((W-20))}${Z}${EL}"$'\n';;
        *) bar $p $BW1 $col
           b+="${MOSS}${gV} ${col}${ico}${Z} ${FOG}${i}${Z} ${B}${MINT}${NM[i]}${Z} ${TRK}${gLB}${BAR}${TRK}${gRB}${Z} ${col}${pc}%${Z}${EL}"$'\n';;
      esac
    fi
  done
  b+="${MOSS}${gBL}${RULE:0:$((W-1))}${Z}${EL}"$'\n'
  bar $TOT $BWT $NEON; printf -v pc '%3d' "$TOT"
  b+=" ${B}${MINT}TỔNG${Z} ${TRK}${gLB}${BAR}${TRK}${gRB}${Z} ${NEON}${pc}%${Z}  ${NEON}${gOk}${OK}${Z} ${RED}${gNo}${BAD}${Z}${FOG} /${N}${Z}${EL}"$'\n'
  if [ $FIN = 1 ]; then
    if [ $BAD = 0 ]; then tip="xong hết rồi ${gDot} chill thôi"; tc=$NEON
    else tip="xong ${gDot} còn $BAD mục lỗi, bấm R để thử lại"; tc=$AMB; fi
  else tip=${TIPS[(TICK/60)%${#TIPS[@]}]}; tc=$FOG; fi
  b+=" ${tc}${gArr} ${tip:0:$((W-4))}${Z}${EL}"$'\n'
  printf '\e[H%s\e[J' "$b"
}

# ── Màn hình khởi động ──
step(){ local lbl=$1 fn=$2 pid k=0 ic col res n
  "$fn" >"$T/res" 2>/dev/null & pid=$!
  while kill -0 $pid 2>/dev/null; do
    printf '\r %s%s%s %s%s%s\e[K' "$AMB" "${SP[k%SPN]}" "$Z" "$FOG" "$lbl" "$Z"; k=$((k+1)); sleep 0.08
  done
  wait $pid; RC=$?
  res=$(<"$T/res"); res=${res//$'\n'/ }
  case $RC in 0) col=$NEON; ic=$gOk;; 2) col=$AMB; ic="!";; *) col=$RED; ic=$gNo;; esac
  n=$((W-5-${#lbl}-${#res})); [ $n -lt 2 ] && n=2
  printf '\r %s%s%s %s%s %s%s %s%s%s\e[K\n' "$col" "$ic" "$Z" "$MINT" "$lbl" "$TRK" "${DOTS:0:n}" "$col" "$res" "$Z"
}
chk_tools(){ local need=() pk=() c
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  for c in curl aria2c grep; do command -v $c >/dev/null 2>&1 || need+=($c); done
  [ ${#need[@]} = 0 ] && { echo "sẵn sàng"; return 0; }
  for c in "${need[@]}"; do [ $c = aria2c ] && pk+=(aria2) || pk+=($c); done
  { pkg update -y; DEBIAN_FRONTEND=noninteractive pkg install -y "${pk[@]}"; } >"$D/boot.log" 2>&1 \
    && { echo "đã cài ${pk[*]}"; return 0; } || { echo "cài lỗi ${gDot} xem boot.log"; return 1; }
}
chk_net(){ local t
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  t=$(curl -sI -o /dev/null --max-time 8 -w '%{time_total}' https://www.mediafire.com) || { echo "mất kết nối"; return 1; }
  echo "${t:0:4}s"
}
chk_root(){
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  timeout 25 su -c id 2>&1 | grep -q 'uid=0' && { echo "đã cấp quyền"; return 0; }
  echo "chưa có root"; return 2
}
chk_disk(){ local k m
  [ $DEMO = 1 ] && { sleep 0.3; echo "demo"; return 0; }
  k=$(df -Pk "$D" 2>/dev/null | tail -1 | tr -s ' ' | cut -d' ' -f4)
  [ -z "$k" ] && { echo "không rõ"; return 2; }
  m=$((k/1024)); [ $m -lt 500 ] && { echo "${m}M ${gDot} hơi ít"; return 2; }
  [ $m -ge 1024 ] && echo "$((m/1024))G trống" || echo "${m}M trống"
}

# ── Tải ──
verify(){ local i=$1 f=$D/a$1.apk h
  if [ "$(head -c2 "$f" 2>/dev/null)" != PK ]; then fail $i "file không phải APK"; st $i ERR_APK; return; fi
  if [ -n "${SUMS[i-1]}" ]; then
    h=$(sha256sum "$f" | cut -d' ' -f1)
    [ "$h" = "${SUMS[i-1]}" ] || { fail $i "sai SHA-256 ($h)"; st $i ERR_SUM; return; }
  fi
  st $i DLOK
}
demo_dl(){ local i=$1 k tot sp
  sleep 0.$((RANDOM%7+2))
  if [ $i = 4 ] && [ ! -e "$T/d4" ]; then : > "$T/d4"; echo 503 > "$T/e4"; fail 4 "demo: HTTP 503"; st 4 ERR_LINK; return; fi
  st $i DL; tot=$((24+RANDOM%70))
  for k in $(seq 1 25); do
    sp=$((1+RANDOM%4))
    printf '[#a1b2c3 %dMiB/%dMiB(%d%%) CN:6 DL:%d.%dMiB ETA:%ds]\n' $((tot*k/25)) $tot $((k*4)) $sp $((RANDOM%10)) $(( (25-k)*tot/25/sp )) >> "$T/l$i"
    sleep 0.$((RANDOM%3+2))
  done
  st $i DLOK
}
dl(){ local i=$1 d t ua c A ra rc
  [ $DEMO = 1 ] && { demo_dl $i; return; }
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
  [ -z "$d" ] && { echo "$c" > $T/e$i; fail $i "không lấy được link (HTTP $c)"; st $i ERR_LINK; return; }
  st $i DL
  aria2c -c -x$X -s$X -k1M --file-allocation=none --async-dns=false -U "$UA" \
      --summary-interval=1 --console-log-level=error --download-result=hide \
      --max-tries=5 --retry-wait=1 --connect-timeout=10 \
      -d "$D" -o a$i.apk "$d" > $T/l$i 2>&1
  ra=$?
  if [ $ra != 0 ]; then
    fail $i "aria2c lỗi mã $ra: $(tail -n 2 $T/l$i 2>/dev/null | tr '\n' ' ')"
    rm -f "$D/a$i.apk" "$D/a$i.apk.aria2"
    curl -fL --retry 5 --retry-delay 2 --connect-timeout 10 -A "$UA" -o "$D/a$i.apk" "$d" >> $T/l$i 2>&1
    rc=$?
    if [ $rc != 0 ]; then
      echo "aria2:$ra curl:$rc" > $T/e$i; fail $i "curl cũng lỗi mã $rc"; st $i ERR_DL; return
    fi
  fi
  verify $i
}

# ── Cài ──
install_one(){ local i=$1 f=$D/a$1.apk o e
  st $i INSTALL
  if [ $DEMO = 1 ]; then
    sleep 1.$((RANDOM%5))
    if [ $i = 5 ] && [ ! -e "$T/d5" ]; then : > "$T/d5"; echo "INSTALL_FAILED_VERSION_DOWNGRADE" > "$T/e$i"; fail $i "demo: cài lỗi"; st $i FAIL
    else st $i DONE; fi
    return
  fi
  o=$(su -c "pm install -r -S $(stat -c %s "$f")" < "$f" 2>&1)
  if ! grep -q Success <<<"$o"; then
    o=$(su -c "cp '$f' /data/local/tmp/a$i.apk && chmod 644 /data/local/tmp/a$i.apk && pm install -r /data/local/tmp/a$i.apk; rm -f /data/local/tmp/a$i.apk" 2>&1)
  fi
  if grep -q Success <<<"$o"; then st $i DONE; rm -f "$f"
  else
    e=$(sed -n 's/.*\[\(.*\)\].*/\1/p' <<<"$o" | tail -1); [ -z "$e" ] && e=$(tail -1 <<<"$o")
    echo "${e:-không rõ lỗi}" > $T/e$i; fail $i "cài lỗi: $e"; st $i FAIL
  fi
}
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

live(){ local i; FIN=0; RESIZE=1; TICK=0
  for i in "$@"; do st $i LINK; rm -f "$T/e$i" "$T/l$i" "$D/a$i.apk" "$D/a$i.apk.aria2"; done
  printf '\e[?25l\e[?7l\e[2J'
  for i in "$@"; do dl $i & done
  inst &
  while :; do draw; [ $FIN = 1 ] && break; sleep 0.15; done
  wait; printf '\e[?7h\e[?25h'
}

# ── Sau khi chạy ──
after(){ local i
  if [ $DEMO = 1 ]; then NEW=
    for i in $(seq 1 $N); do [ "$(<$T/s$i)" = DONE ] && NEW+="package:com.demo.clone$i"$'\n'; done
    NEW=${NEW%$'\n'}
  else NEW=$(su -c 'pm list packages -3' 2>/dev/null | sort | comm -13 "$D/.before" -); fi
  [ -n "$NEW" ] && echo "$NEW" > "$D/installed_new.txt"
}
uninstall(){ local p r k
  printf ' %sgỡ %s gói vừa cài? [y/N] %s' "$AMB" "$(grep -c . <<<"$NEW")" "$Z"
  read -rsn1 k; printf '\n'
  [ "${k,,}" = y ] || return
  while read -r p; do
    p=${p#package:}; [[ $p =~ ^[A-Za-z0-9._]+$ ]] || continue
    if [ $DEMO = 1 ]; then r=Success; else r=$(su -c "pm uninstall $p" 2>&1 | tail -1); fi
    printf ' %s%s%s %s %s-> %s%s\n' "$NEON" "$gArr" "$FOG" "$p" "$MOSS" "$r" "$Z"
  done <<<"$NEW"
  NEW=; : > "$D/installed_new.txt"
}
menu(){ local k i f opts r
  while :; do
    f=(); for i in $(seq 1 $N); do case $(<"$T/s$i") in ERR_*|FAIL) f+=($i);; esac; done
    printf '\n'
    [ -n "$NEW" ] && printf ' %s%s%s %s gói mới đã vào máy%s\n' "$NEON" "$gArr" "$FOG" "$(grep -c . <<<"$NEW")" "$Z"
    [ -f "$D/run.log" ] && [ ${#f[@]} -gt 0 ] && printf ' %s%s nhật ký lỗi: ~/apk/run.log%s\n' "$FOG" "$gArr" "$Z"
    opts=""
    [ ${#f[@]} -gt 0 ] && opts+="${NEON}[R]${FOG} thử lại ${#f[@]} mục   "
    [ -n "$NEW" ]      && opts+="${NEON}[U]${FOG} gỡ bản vừa cài   "
    opts+="${NEON}[L]${FOG} cập nhật list   ${NEON}[Q]${FOG} thoát"
    printf ' %s%s\n' "$opts" "$Z"
    read -rsn1 k || break
    case ${k,,} in
      r) [ ${#f[@]} -gt 0 ] && { live "${f[@]}"; after; };;
      u) [ -n "$NEW" ] && uninstall;;
      l) r=$(update_list); printf ' %s%s %s%s\n' "$AMB" "$gArr" "$r" "$Z"
         if [ -s "$LIST" ] && [[ $r != chưa* && $r != không* && $r != list* ]]; then
           printf ' %sđang chạy lại với list mới…%s\n' "$NEON" "$Z"; sleep 1
           exec bash "$D/run.sh" "${ARGS[@]}"
         fi;;
      *) break;;
    esac
  done
}

# ══ MAIN ══
layout
printf '\e[?25l\e[?7l\e[2J\e[H'
header 0; printf '%s' "$HDR"
step "kiểm tra công cụ"      chk_tools; [ $RC = 1 ] && die "thiếu curl/aria2 và không cài được — xem ~/apk/boot.log"
if [ $UPD = 1 ]; then
  step "cập nhật công cụ"    upd_tools
  step "cập nhật danh sách"  update_list
  [ -s "$LIST" ] && load_list && N=${#U[@]}
fi
step "kiểm tra kết nối mạng" chk_net;   [ $RC = 0 ] && NET_OK=1 || die "không có mạng — bật Wi-Fi/4G rồi chạy lại nhé"
step "kiểm tra quyền root"   chk_root;  [ $RC = 0 ] && ROOT_OK=1
step "kiểm tra dung lượng"   chk_disk
printf '\e[?7h'
if [ $ROOT_OK = 0 ]; then
  printf '\n %s! chưa thấy root — mở Magisk/KernelSU và cấp quyền cho Termux.%s\n %sVẫn thử tiếp sau 6s · bấm q để thoát%s\n' "$AMB" "$Z" "$FOG" "$Z"
  read -rsn1 -t 6 k; [ "${k,,}" = q ] && exit 0
fi
sleep 0.5
if [ $DEMO = 1 ]; then : > "$D/.before"; else su -c 'pm list packages -3' 2>/dev/null | sort > "$D/.before"; fi
termux-wake-lock 2>/dev/null

# (nếu --update đổi số gói thì nạp lại tên cột)
for i in $(seq 1 $N); do printf -v "NM[$i]" '%-12s' "${NAMES[i-1]:0:12}"; done
layout
live $(seq 1 $N)
after
menu
printf '\n %s%s bye · SNBDG chúc bạn chill cả ngày%s\n\n' "$NEON" "$gDia" "$Z"
EOF
bash ~/apk/run.sh "$@"
