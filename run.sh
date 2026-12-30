# SNBDG · APK Installer — neon edition (v2 + 6 patches)
# Patches:
#   [1] CRITICAL: base_retrying thiếu `]` → retry bản gốc hoạt động đúng
#   [2] UX: đảo check mạng lên trước check tool (thông báo lỗi chính xác)
#   [3] MINOR: chk_tools không cài thừa openssl/libcurl (fallback curl đơn)
#   [4] UX: reset NEW khi cài APK khác (menu nhánh 3)
#   [5] MINOR: uninstall không ghi file rỗng
#   [6] MINOR: regex chấp nhận byte đơn vị B (không K/M/G)
mkdir -p ~/apk && cat > ~/apk/run.sh <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
D=~/apk; T=$D/.t; X=${X:-6}; J=${J:-4}; DEMO=0; [ "$1" = "--demo" ] && DEMO=1
UA='Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36'
mkdir -p "$D"; cd "$D" || exit 1
exec 2>"$D/err.log"; [ -n "$DBG" ] && { exec 2>"$D/debug.log"; set -x; }
( : </dev/tty ) 2>/dev/null && [ ! -t 0 ] && exec </dev/tty
STTY0=$(stty -g 2>/dev/null </dev/tty) 2>/dev/null
ttyfix(){ if [ -n "$STTY0" ]; then stty "$STTY0" 2>/dev/null </dev/tty; else stty sane 2>/dev/null </dev/tty; fi; }
rm -rf "$T"; mkdir -p "$T"; rm -f a*.apk a*.apk.aria2

# ── Danh sách gói (sửa ở đây) ──
# Phần tử 0 = bản gốc Anya-Clone: LUÔN được tải + cài đầu tiên.
# Phần tử 1..10 = Clone-VIP 01..10 (chọn số lượng khi chạy).
CAT_NAMES=(Anya-Clone Clone-VIP-01 Clone-VIP-02 Clone-VIP-03 Clone-VIP-04 Clone-VIP-05 Clone-VIP-06 Clone-VIP-07 Clone-VIP-08 Clone-VIP-09 Clone-VIP-10)
CAT_U=(
'https://www.mediafire.com/file/ewktwu9btnwuzv3/Anya-Clone-Release.apk/file'
'https://www.mediafire.com/file/9xkchh93aha9h60/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_01-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/sw4yy1h67jrpjrf/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_02-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/ua7ou95jj7wp46g/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_03-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/riyvipz7oidr7rf/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_04-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/w6e751auy18yjtn/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_05-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/xacu8nazuij6xtb/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_06-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/01lq57gd7kp2le9/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_07-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/0ptvmuygpg1xw8l/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_08-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/wtdff0mloqbz1xq/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_09-2.749.1427.apk_clone.apk/file'
'https://www.mediafire.com/file/ftv4l7uih9h7cj9/ArceusX_QT_CloneVip%2528SameHwi%2529By_Anya_10-2.749.1427.apk_clone.apk/file'
)
# (tuỳ chọn) SHA-256 mong đợi cho từng file theo đúng thứ tự trên. Để trống = bỏ qua.
CAT_S=("" "" "" "" "" "" "" "" "" "" "")
RE_MF='^https?://(www\.)?mediafire\.com/(file|file_premium|view|download)/[A-Za-z0-9]+(/[^[:space:]]*)?$'

# Danh sách đang chạy (được dựng sau khi người dùng chọn)
NAMES=(); U=(); SUMS=(); N=11

# ── Bảng màu neon ──
E=$'\e'; Z=$E'[0m'; B=$E'[1m'; EL=$E'[K'
NEON=$E'[38;2;57;255;20m';  MINT=$E'[38;2;170;255;190m'; LIME=$E'[38;2;190;255;60m'
MOSS=$E'[38;2;0;150;60m';   TRK=$E'[38;2;0;85;35m';      FOG=$E'[38;2;110;150;120m'
RED=$E'[38;2;255;70;110m';  AMB=$E'[38;2;255;196;60m'
WAVE=(); for k in 0 1 2 3 4 5 6 7 8 9 10 11; do t=$((k<6?k:11-k))
  WAVE+=("${E}[38;2;$((10+t*36));$((120+t*27));$((40+t*30))m"); done
SP=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
PART=("" ▏ ▎ ▍ ▌ ▋ ▊ ▉)
SPC=$(printf '%90s' '')
F64=$(printf '█%.0s' $(seq 1 64)); E64=$(printf '░%.0s' $(seq 1 64))
RULE=$(printf '─%.0s' $(seq 1 64)); DOTS=$(printf '·%.0s' $(seq 1 64))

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
"Anya-Clone luôn được cài trước tiên"
"máy đang được giữ thức (wake-lock), cứ để đó"
"tải xong file nào là cài file đó, không chờ cả đám"
"mạng chập chờn? tự thử lại tối đa 5 lần"
"nhấp ngụm nước, duỗi lưng một chút nhé"
"gặp lỗi? bấm R để chạy lại đúng mục bị lỗi"
"muốn cài file khác? bấm L rồi dán link MediaFire"
)

declare -a ST PP SZ SPD ETA ERR NM
TICK=0; RESIZE=0; FIN=0; OK=0; BAD=0; TOT=0; ROOT_OK=0; NET_OK=0; RC=0; NEW=; W=46
TINY=0; HASBASE=0; BASE_DONE=0; MODE=std; CNT=10; LIST=(); LINKS=()

# ── Tiện ích ──
st(){ echo "$2" > $T/.s$1 && mv -f $T/.s$1 $T/s$1; }
fail(){ echo "$(date '+%F %T') #$1 ${NAMES[$1-1]} · $2" >> "$D/run.log"; }
padc(){ local n=$(( $1 / 2 )); [ $n -lt 0 ] && n=0; PAD=${SPC:0:n}; }
cleanup(){ kill $(jobs -p) 2>/dev/null; termux-wake-unlock 2>/dev/null; ttyfix; printf '\e[?25h'; }
die(){ printf '\n %s✗ %s%s\n\n' "$RED" "$1" "$Z"; exit 1; }
trap cleanup EXIT
trap 'command -v pkill >/dev/null && pkill -x aria2c 2>/dev/null; printf "\n\n %sđã huỷ · chạy lại bất cứ lúc nào nhé%s\n" "$AMB" "$Z"; exit 130' INT TERM
trap 'RESIZE=1' WINCH

# Tự chọn bố cục theo cỡ màn hình (bật bàn phím thì thu gọn)
layout(){ local r c; set -- $(stty size 2>/dev/null); r=${1:-30}; c=${2:-46}
  W=$((c>58?58:c-1)); [ $W -lt 35 ] && W=35
  if   [ $c -ge 45 ] && [ $r -ge $((N*2+14)) ]; then LOGO=big;   RM=2
  elif [ $r -ge $((N*2+11)) ];                   then LOGO=small; RM=2
  elif [ $r -ge $((N+11)) ];                     then LOGO=small; RM=1
  else LOGO=none; RM=1; fi
  TINY=0; if [ $LOGO = none ]; then [ $r -lt $((N+6)) ] && TINY=1; [ $r -lt $((N+2)) ] && TINY=2; fi
  if [ $W -ge 44 ]; then BW2=$((W-31)); else BW2=$((W-14)); fi
  BW1=$((W-27)); BWT=$((W-24))
}

# Thanh tiến độ mượt (1/8 ô): bar <%> <rộng> <màu>  → $BAR
bar(){ local p=$1 w=$2 n full r e
  [ $p -gt 100 ] && p=100
  n=$((p*w*8/100)); full=$((n/8)); r=$((n%8)); e=$((w-full))
  BAR="$3${F64:0:full}"
  if [ $r -gt 0 ] && [ $e -gt 0 ]; then BAR+="${PART[r]}"; e=$((e-1)); fi
  BAR+="${TRK}${E64:0:e}${Z}"
}

# ── Dựng danh sách tải ──
# prep: khởi tạo lại mảng trạng thái cho lượt chạy mới
prep(){ local i
  N=${#U[@]}; ST=(); PP=(); SZ=(); SPD=(); ETA=(); ERR=(); NM=()
  for ((i=1;i<=N;i++)); do printf -v "NM[$i]" '%-12s' "${NAMES[i-1]:0:12}"; done
  HASBASE=0; [ "${U[0]}" = "${CAT_U[0]}" ] && HASBASE=1
}
# Chọn N bản clone: bản gốc (nếu chưa cài) + Clone-VIP 01..N
build_std(){ local cnt=$1 k s=0
  NAMES=(); U=(); SUMS=()
  [ $BASE_DONE = 1 ] && s=1
  for k in $(seq $s $cnt); do NAMES+=("${CAT_NAMES[k]}"); U+=("${CAT_U[k]}"); SUMS+=("${CAT_S[k]}"); done
  prep
}
# Link MediaFire tuỳ ý: bản gốc luôn đứng đầu (nếu chưa cài xong)
build_custom(){ local u n k=0
  NAMES=(); U=(); SUMS=()
  [ $BASE_DONE = 0 ] && { NAMES+=("${CAT_NAMES[0]}"); U+=("${CAT_U[0]}"); SUMS+=(""); }
  for u in "$@"; do
    k=$((k+1))
    n=${u#*mediafire.com/}; n=${n#*/}; n=${n#*/}; n=${n%%/*}; n=${n//[^A-Za-z0-9._-]/}; n=${n:0:12}
    { [ ${#n} -lt 3 ] || [ "$n" = file ]; } && n=Link-$k
    NAMES+=("$n"); U+=("$u"); SUMS+=("")
  done
  prep
}

# Hỏi người dùng: số 1-10 hoặc link MediaFire (mode: start | link)
ask(){ local mode=$1 ans arr u bad k d
  while :; do
    printf '\n'
    if [ $mode = start ]; then
      printf ' %s◆%s %s%sChọn gói cần tải & cài%s\n' "$NEON" "$Z" "$B" "$MINT" "$Z"
      printf ' %s  • %s luôn được tải + cài ĐẦU TIÊN\n  • nhập số 1-10 = số bản clone (Enter = 10)\n  • hoặc dán link MediaFire khác rồi Enter%s\n' "$FOG" "${CAT_NAMES[0]}" "$Z"
    else
      printf ' %s◆%s %s%sDán link MediaFire cần tải & cài%s %s(Enter = huỷ)%s\n' "$NEON" "$Z" "$B" "$MINT" "$Z" "$FOG" "$Z"
    fi
    printf ' %s▸%s ' "$NEON" "$Z"; printf '\e[?25h'
    IFS= read -r ans || return 1
    ans=${ans//$'\r'/}; read -ra arr <<<"$ans"
    if [ ${#arr[@]} = 0 ]; then
      [ $mode = start ] && { MODE=std; CNT=10; return 0; }
      return 1
    fi
    d=${arr[0]}
    if [ $mode = start ] && [ ${#arr[@]} = 1 ] && [[ $d =~ ^[0-9]+$ ]]; then
      if [ ${#d} -le 3 ] && [ $((10#$d)) -ge 1 ] && [ $((10#$d)) -le 10 ]; then MODE=std; CNT=$((10#$d)); return 0; fi
      printf ' %s✗ chỉ nhập số từ 1 đến 10%s\n' "$RED" "$Z"; continue
    fi
    bad=0; for u in "${arr[@]}"; do [[ $u =~ $RE_MF ]] || bad=1; done
    if [ $bad = 1 ]; then printf ' %s✗ không phải link MediaFire hợp lệ (dạng mediafire.com/file/…)%s\n' "$RED" "$Z"; continue; fi
    printf ' %s▸%s %s link MediaFire:\n' "$NEON" "$FOG" "${#arr[@]}"
    for u in "${arr[@]}"; do printf '   %s%s\n' "$MINT" "${u:0:$((W-4))}"; done
    printf ' %s tải về và cài đặt? [y/N] %s' "$AMB" "$Z"
    read -rsn1 k; printf '\n'
    if [ "${k,,}" = y ]; then MODE=link; LINKS=("${arr[@]}"); return 0; fi
  done
}

# ── Giao diện ──
header(){ local i hb rc rg nc ng plain sh=$((TICK/3))
  HDR=""; hb=$NEON; [ $(( (TICK/5)%2 )) = 1 ] && hb=$TRK
  case $LOGO in
    big)   padc $((W-43))
           for i in 0 1 2 3 4 5; do HDR+="$PAD${WAVE[(i*2+sh)%12]}$B${BIG[i]}$Z$EL"$'\n'; done;;
    small) padc $((W-15))
           for i in 0 1 2; do HDR+="$PAD${WAVE[(i*3+sh)%12]}$B${SML[i]}$Z$EL"$'\n'; done;;
    *)     HDR+="${hb}◆ ${B}${MINT}SNBDG${Z}${FOG} · APK INSTALLER$Z$EL"$'\n'; return;;
  esac
  padc $((W-29))
  HDR+="$PAD${MOSS}· ${B}${MINT}A P K   I N S T A L L E R${Z}${MOSS} ·$Z$EL"$'\n'
  if [ "$1" = 1 ]; then
    rc=$NEON; rg=●; [ $ROOT_OK = 1 ] || { rc=$AMB; rg=○; }
    nc=$NEON; ng=●; [ $NET_OK = 1 ]  || { nc=$RED; ng=○; }
    plain="● root   ● mạng   ◆ $N gói"; padc $((W-${#plain}))
    HDR+="$PAD$rc$rg${FOG} root   $nc$ng${FOG} mạng   ${hb}◆${FOG} $N gói$Z$EL"$'\n'
  else HDR+="$EL"$'\n'; fi
  HDR+="$EL"$'\n'
}

# Bản gốc (mục 1) đang thử tải lại? (chỉ bản gốc được tự thử lại 3 lần)
# [FIX 1] đóng `]` còn thiếu trong test — trước đây gây runtime error `[: missing ']'`
base_retrying(){ local ra
  [ -f "$T/ra" ] || return 1
  case $(<$T/s1) in
    ERR_*) ra=$(<$T/ra); [ "${ra:-3}" -lt 3 ];;
    *)     return 1;;
  esac
}
# Các mục khác chỉ được cài khi bản gốc đã có kết quả cuối cùng
base_go(){ [ $HASBASE = 1 ] || return 0
  case $(<$T/s1) in
    DONE|FAIL) return 0;;
    ERR_*)     base_retrying && return 1; return 0;;
    *)         return 1;;
  esac
}

# Đọc trạng thái + tiến độ (chạy thưa hơn vòng vẽ cho nhẹ máy)
# [FIX 6] cho phép đơn vị `B` không có K/M/G (file < 1KiB vẫn cập nhật progress)
refresh(){ local i s l sum=0; local re='([0-9.]+[KMG]?i?B)/([0-9.]+[KMG]?i?B)\(([0-9]+)%\)'
  OK=0; BAD=0
  for ((i=1;i<=N;i++)); do
    s=$(<$T/s$i); ST[i]=$s
    case $s in
      WAIT|LINK) PP[i]=0; SZ[i]=; SPD[i]=; ETA[i]=;;
      DL)   l=$(tail -c 240 "$T/l$i" 2>/dev/null); l=${l##*\[#}
            if [[ $l =~ $re ]]; then SZ[i]="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"; PP[i]=${BASH_REMATCH[3]}; fi
            if [[ $l =~ DL:([0-9.]+[KMG]?i?B) ]]; then SPD[i]="${BASH_REMATCH[1]}/s"; fi
            if [[ $l =~ ETA:([0-9hms]+) ]]; then ETA[i]=${BASH_REMATCH[1]}; else ETA[i]=; fi;;
      DLOK|INSTALL) PP[i]=100;;
      DONE) PP[i]=100; OK=$((OK+1));;
      ERR_*|FAIL)
            if [ $i = 1 ] && [ $HASBASE = 1 ] && base_retrying; then s=RETRY; ST[i]=RETRY; PP[i]=0
            else BAD=$((BAD+1)); [ -f "$T/e$i" ] && ERR[i]=$(<"$T/e$i"); fi;;
    esac
    case $s in DONE|ERR_*|FAIL) sum=$((sum+100));; *) sum=$((sum+${PP[i]:-0}));; esac
  done
  TOT=$((sum/N)); [ $((OK+BAD)) = $N ] && FIN=1
}

draw(){ local i s p pc ico col txt ex tm tip tc n sc b title="TIẾN TRÌNH"
  TICK=$((TICK+1))
  [ $RESIZE = 1 ] && { RESIZE=0; layout; printf '\e[2J'; }
  [ $((TICK%3)) = 1 ] && refresh
  sc=${SP[TICK%10]}; b=
  if [ $TINY = 0 ]; then
    header 1; b=$HDR
    printf -v tm '%02d:%02d' $((SECONDS/60)) $((SECONDS%60))
    n=$((W-5-${#title}-${#tm}))
    b+="${MOSS}╭─ ${MINT}${title} ${MOSS}${RULE:0:n} ${FOG}${tm}${Z}${EL}"$'\n'
  fi
  for ((i=1;i<=N;i++)); do
    [ $TINY = 2 ] && break
    s=${ST[i]}; p=${PP[i]:-0}; ex=
    case $s in
      WAIT)     ico="·"; col=$FOG;  txt="đang chờ tới lượt";;
      LINK)     ico=$sc; col=$AMB;  txt="đang dò link tải…";;
      RETRY)    ico=$sc; col=$AMB;  txt="lỗi · đang thử lại bản gốc…";;
      DL)       ico=$sc; col=$NEON; txt=${SZ[i]:-đang kết nối…}; ex="${SPD[i]}${ETA[i]:+ · ${ETA[i]}}";;
      DLOK)     ico="◌"; col=$LIME; txt="đã tải xong · chờ tới lượt cài"
                if [ $HASBASE = 1 ] && [ $i -gt 1 ]; then
                  case ${ST[1]} in DONE|ERR_*|FAIL) ;; *) txt="chờ bản gốc cài trước";; esac
                fi;;
      INSTALL)  ico=$sc; col=$LIME; txt="đang cài đặt…";;
      DONE)     ico="✓"; col=$NEON; txt="đã cài xong";;
      ERR_LINK) ico="✗"; col=$RED;  txt="không lấy được link (HTTP ${ERR[i]:-?})";;
      ERR_DL)   ico="✗"; col=$RED;  txt="tải lỗi · mạng yếu?";;
      ERR_APK)  ico="✗"; col=$RED;  txt="file tải về không phải APK";;
      ERR_SUM)  ico="✗"; col=$RED;  txt="sai mã SHA-256";;
      FAIL)     ico="✗"; col=$RED;  txt="cài lỗi: ${ERR[i]}";;
      *)        ico="·"; col=$FOG;  txt="…";;
    esac
    [ $W -lt 44 ] && ex=
    printf -v pc '%3d' "$p"
    if [ $RM = 2 ]; then
      txt=${txt:0:$((W-23))}
      b+="${MOSS}│ ${col}${ico}${Z}  ${FOG}${i}${Z}  ${B}${MINT}${NM[i]}${Z} ${col}${txt}${Z}${EL}"$'\n'
      bar $p $BW2 $col
      b+="${MOSS}│    ${TRK}▕${BAR}${TRK}▏${Z} ${col}${pc}%${Z} ${FOG}${ex}${Z}${EL}"$'\n'
    else
      case $s in
        ERR_*|FAIL) b+="${MOSS}│ ${col}${ico}${Z} ${FOG}${i}${Z} ${B}${MINT}${NM[i]}${Z} ${col}${txt:0:$((W-20))}${Z}${EL}"$'\n';;
        *) bar $p $BW1 $col
           b+="${MOSS}│ ${col}${ico}${Z} ${FOG}${i}${Z} ${B}${MINT}${NM[i]}${Z} ${TRK}▕${BAR}${TRK}▏${Z} ${col}${pc}%${Z}${EL}"$'\n';;
      esac
    fi
  done
  [ $TINY = 0 ] && b+="${MOSS}╰${RULE:0:$((W-1))}${Z}${EL}"$'\n'
  bar $TOT $BWT $NEON; printf -v pc '%3d' "$TOT"
  b+=" ${B}${MINT}TỔNG${Z} ${TRK}▕${BAR}${TRK}▏${Z} ${NEON}${pc}%${Z}  ${NEON}✓${OK}${Z} ${RED}✗${BAD}${Z}${FOG} /${N}${Z}${EL}"$'\n'
  if [ $FIN = 1 ]; then
    if [ $BAD = 0 ]; then tip="xong hết rồi · chill thôi, mọi thứ đã sẵn sàng"; tc=$NEON
    else tip="xong · còn $BAD mục lỗi, bấm R để thử lại"; tc=$AMB; fi
  else tip=${TIPS[(TICK/60)%${#TIPS[@]}]}; tc=$FOG; fi
  [ $TINY = 0 ] && b+=" ${tc}▸ ${tip:0:$((W-4))}${Z}${EL}"$'\n'
  b=${b%$'\n'}; b=${b//$'\n'/$'\r\n'}
  printf '\e[H%s\e[J' "$b"
}

# ── Màn hình khởi động: mỗi bước là một hàm kiểm tra ──
step(){ local lbl=$1 fn=$2 pid k=0 ic col res n
  "$fn" >"$T/res" 2>/dev/null & pid=$!
  while kill -0 $pid 2>/dev/null; do
    printf '\r %s%s%s %s%s%s\e[K' "$AMB" "${SP[k%10]}" "$Z" "$FOG" "$lbl" "$Z"; k=$((k+1)); sleep 0.08
  done
  wait $pid; RC=$?; ttyfix
  res=$(<"$T/res"); res=${res//$'\n'/ }
  case $RC in 0) col=$NEON; ic="✓";; 2) col=$AMB; ic="!";; *) col=$RED; ic="✗";; esac
  n=$((W-5-${#lbl}-${#res})); [ $n -lt 2 ] && n=2
  printf '\r %s%s%s %s%s %s%s %s%s%s\e[K\n' "$col" "$ic" "$Z" "$MINT" "$lbl" "$TRK" "${DOTS:0:n}" "$col" "$res" "$Z"
}
chk_tools(){ local up=0 fx=
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  export DEBIAN_FRONTEND=noninteractive
  # Dùng apt (không dùng pkg: pkg gọi curl nên kẹt khi curl hỏng) và chỉ sửa đúng thứ thiếu/hỏng
  # [FIX 3] chỉ cài combo openssl+libcurl+curl nếu thiếu; fallback curl đơn nếu combo fail
  {
    curl -V >/dev/null 2>&1 || { apt update && up=1 && (apt install -y -o Dpkg::Options::=--force-confold openssl libcurl curl 2>/dev/null || apt install -y curl); fx+=" curl"; }
    command -v aria2c >/dev/null 2>&1 || { [ $up = 1 ] || { apt update && up=1; }; apt install -y -o Dpkg::Options::=--force-confold aria2; fx+=" aria2"; }
    command -v grep >/dev/null 2>&1 || { [ $up = 1 ] || { apt update && up=1; }; apt install -y -o Dpkg::Options::=--force-confold grep; fx+=" grep"; }
  } >"$D/boot.log" 2>&1
  if curl -V >/dev/null 2>&1 && command -v aria2c >/dev/null 2>&1 && command -v grep >/dev/null 2>&1; then
    [ -z "$fx" ] && echo "sẵn sàng" || echo "đã cài/sửa${fx}"
    return 0
  fi
  echo "cài lỗi · xem boot.log"; return 1
}
chk_net(){ local t
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  curl -V >/dev/null 2>&1 || { echo "chưa có curl"; return 2; }
  t=$(curl -sI -o /dev/null --max-time 8 -w '%{time_total}' https://www.mediafire.com) || { echo "mất kết nối"; return 1; }
  echo "${t:0:4}s"
}
chk_root(){
  [ $DEMO = 1 ] && { sleep 0.4; echo "demo"; return 0; }
  timeout 15 su -c id 2>&1 | grep -q 'uid=0' && { echo "đã cấp quyền"; return 0; }
  echo "chưa có root"; return 2
}
chk_disk(){ local k m
  [ $DEMO = 1 ] && { sleep 0.3; echo "demo"; return 0; }
  k=$(df -Pk "$D" 2>/dev/null | tail -1 | tr -s ' ' | cut -d' ' -f4)
  [ -z "$k" ] && { echo "không rõ"; return 2; }
  m=$((k/1024)); [ $m -lt 500 ] && { echo "${m}M · hơi ít"; return 2; }
  [ $m -ge 1024 ] && echo "$((m/1024))G trống" || echo "${m}M trống"
}

# ── Tải: lấy link (không UA trước, hụt thì thử UA) rồi aria2c ──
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
dl(){ local i=$1 d t ua c A
  [ $DEMO = 1 ] && { demo_dl $i; return; }
  for t in 1 2; do
    for ua in "" "$UA"; do
      A=(); [ -n "$ua" ] && A=(-A "$ua")
      c=$(curl -sL --connect-timeout 6 --max-time 15 "${A[@]}" -o $T/h$i -w '%{http_code}' "${U[i-1]}")
      d=$(grep -oE 'https://download[^"]+' "$T/h$i" 2>/dev/null | head -1)
      [ -z "$d" ] && d=$(grep -oE 'data-scrambled-url="[^"]+"' "$T/h$i" 2>/dev/null | head -1 | cut -d'"' -f2 | base64 -d 2>/dev/null)
      [ -n "$d" ] && break 2
      case $c in 404|410) break 2;; esac
    done
    sleep 1
  done
  d=${d//&amp;/&}
  [ -z "$d" ] && { echo "$c" > $T/e$i; fail $i "không lấy được link (HTTP $c)"; st $i ERR_LINK; return; }
  st $i DL
  if timeout 1200 aria2c -c --timeout=20 -x$X -s$X -k1M --file-allocation=none --summary-interval=1 \
      --console-log-level=error --download-result=hide --max-tries=3 --retry-wait=1 \
      --connect-timeout=10 -d "$D" -o a$i.apk "$d" > $T/l$i 2>&1
  then verify $i; else fail $i "aria2c lỗi tải"; st $i ERR_DL; fi
}
# Bọc dl: bản gốc (mục 1) được tự thử lại tối đa 3 lần — bắt buộc phải có
dlx(){ local i=$1 a=1 mx=1
  [ $i = 1 ] && [ $HASBASE = 1 ] && mx=3
  while :; do
    [ $mx = 3 ] && echo $a > "$T/ra"
    st $i LINK
    dl $i
    [ "$(<$T/s$i)" = DLOK ] && return
    [ $a -ge $mx ] && return
    a=$((a+1)); rm -f "$D/a$i.apk" "$D/a$i.apk.aria2"; sleep 2
  done
}
# Xếp lịch: chỉ chạy tối đa $J luồng tải cùng lúc, theo đúng thứ tự (bản gốc đầu tiên)
sched(){ local i s act=0
  for i in "${LIST[@]}"; do
    case $(<$T/s$i) in LINK|DL) act=$((act+1));; esac
  done
  for i in "${LIST[@]}"; do
    [ $act -ge $J ] && break
    if [ "$(<$T/s$i)" = WAIT ]; then st $i LINK; dlx $i & act=$((act+1)); fi
  done
}

# ── Cài: stream thẳng qua stdin, lỗi thì copy sang /data/local/tmp ──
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
# Bản gốc cài trước; các mục còn lại ai tải xong trước thì cài trước (sau bản gốc)
inst(){ local i s busy
  while :; do
    busy=0
    for i in "${LIST[@]}"; do
      s=$(<$T/s$i)
      case $s in
        DLOK) if [ $i = 1 ] || base_go; then install_one $i; else busy=1; fi;;
        WAIT|LINK|DL|INSTALL) busy=1;;
        ERR_*) [ $i = 1 ] && [ $HASBASE = 1 ] && base_retrying && busy=1;;
      esac
    done
    [ $busy = 0 ] && break
    sleep 0.3
  done
}

live(){ local i; LIST=("$@"); FIN=0; RESIZE=1; TICK=0; rm -f "$T/ra"
  for i in "$@"; do st $i WAIT; rm -f "$T/e$i" "$T/l$i" "$D/a$i.apk" "$D/a$i.apk.aria2"; done
  printf '\e[?25l\e[2J'
  inst &
  while :; do sched; draw; [ $FIN = 1 ] && break; [ $((TICK%8)) = 0 ] && ttyfix; sleep 0.25; done
  wait; ttyfix; printf '\e[?25h'
}

# ── Sau khi chạy: gói mới + menu hành động ──
# Danh sách gói (kèm đường dẫn -f: đường dẫn đổi mỗi lần cài, nên cài ĐÈ bản đã có cũng bị phát hiện)
pkgs(){ su -c 'pm list packages -3 -f' </dev/null 2>/dev/null | tr -d '\r' | LC_ALL=C sort; }
snap(){ if [ $DEMO = 1 ]; then : > "$D/.before"; else pkgs > "$D/.before"; fi; ttyfix; }
after(){ local i NB=
  [ $HASBASE = 1 ] && [ "$(<$T/s1)" = DONE ] && BASE_DONE=1
  if [ $DEMO = 1 ]; then
    for i in $(seq 1 $N); do [ "$(<$T/s$i)" = DONE ] && NB+="package:com.demo.clone$i"$'\n'; done
  else NB=$(pkgs | LC_ALL=C comm -13 "$D/.before" - | sed 's/^.*=/package:/' | sort -u); fi
  NEW=$(printf '%s\n%s\n' "$NEW" "$NB" | sed '/^$/d' | sort -u)
  if [ -z "$NEW" ]; then rm -f "$D/installed_new.txt"; else echo "$NEW" > "$D/installed_new.txt"; fi
  ttyfix
}
uninstall(){ local p r k keep=
  printf ' %sgỡ %s gói đã cài trong phiên này? [y/N] %s' "$AMB" "$(grep -c . <<<"$NEW")" "$Z"
  read -rsn1 k; printf '\n'
  [ "${k,,}" = y ] || return
  while IFS= read -r p <&3; do
    p=${p#package:}; p=${p//[[:space:]]/}
    [ -z "$p" ] && continue
    if ! [[ $p =~ ^[A-Za-z0-9._]+$ ]]; then printf ' %s✗%s bỏ qua tên lạ: %s\n' "$RED" "$FOG" "$p"; continue; fi
    if [ $DEMO = 1 ]; then r=Success; else r=$(su -c "pm uninstall $p" </dev/null 2>&1 | tr -d '\r' | tail -1); fi
    case $r in
      *Success*) printf ' %s✓%s %s %s→ đã gỡ%s\n' "$NEON" "$FOG" "$p" "$MOSS" "$Z";;
      *) printf ' %s✗%s %s %s→ %s%s\n' "$RED" "$FOG" "$p" "$RED" "${r:-không rõ lỗi}" "$Z"; keep+="package:$p"$'\n';;
    esac
  done 3<<<"$NEW"
  ttyfix
  # [FIX 5] không ghi file rỗng khi tất cả gỡ thành công
  NEW=${keep%$'\n'}
  if [ -z "$NEW" ]; then rm -f "$D/installed_new.txt"; else echo "$NEW" > "$D/installed_new.txt"; fi
  BASE_DONE=0   # đã gỡ → lần cài sau sẽ cài lại Anya-Clone trước
}
flush(){ local d; while read -rsn1 -t 0.05 d; do :; done; }
showlog(){
  printf '\n %s── nhật ký lỗi ──%s\n' "$AMB" "$Z"
  if [ -s "$D/run.log" ]; then tail -n 12 "$D/run.log" | fold -s -w $((W-2)) | sed 's/^/ /'
  else printf ' %schưa có lỗi nào%s\n' "$NEON" "$Z"; fi
  if [ -s "$D/err.log" ]; then
    printf '\n %s── cảnh báo hệ thống ──%s\n' "$AMB" "$Z"; tail -n 5 "$D/err.log" | fold -s -w $((W-2)) | sed 's/^/ /'
  fi
  printf ' %s(đầy đủ: ~/apk/run.log)%s\n' "$FOG" "$Z"
}
menu(){ local k i f bad=0
  flush
  while :; do
    f=(); for i in $(seq 1 $N); do case $(<"$T/s$i") in ERR_*|FAIL) f+=($i);; esac; done
    printf '\n'
    [ -n "$NEW" ] && printf ' %s▸%s %s gói đã cài trong phiên này%s\n' "$NEON" "$FOG" "$(grep -c . <<<"$NEW")" "$Z"
    [ ${#f[@]} -gt 0 ] && printf ' %s▸ còn %s mục lỗi · bấm 1 xem log%s\n' "$AMB" "${#f[@]}" "$Z"
    printf ' %s[1]%s xem log lỗi    %s[2]%s gỡ APK vừa cài\n' "$NEON" "$FOG" "$NEON" "$FOG"
    printf ' %s[3]%s cài APK khác   %s[4]%s thoát tool%s\n' "$NEON" "$FOG" "$NEON" "$FOG" "$Z"
    [ ${#f[@]} -gt 0 ] && printf ' %s[R]%s thử lại %s mục lỗi%s\n' "$NEON" "$FOG" "${#f[@]}" "$Z"
    # chỉ nhận phím hợp lệ; phím khác (Enter, chạm nhầm…) bị bỏ qua, KHÔNG thoát
    while :; do
      if read -rsn1 k; then bad=0; else bad=$((bad+1)); [ $bad -ge 20 ] && return; ttyfix; sleep 0.2; continue; fi
      case ${k,,} in 1|2|3|4|q) break;; r) [ ${#f[@]} -gt 0 ] && break;; esac
    done
    case ${k,,} in
      1) showlog;;
      2) if [ -n "$NEW" ]; then uninstall; else printf '\n %s▸ chưa có gói nào để gỡ%s\n' "$AMB" "$Z"; fi;;
      # [FIX 4] reset NEW cho phiên mới để "phiên này" hiển thị đúng
      3) if ask link; then snap; NEW=; build_custom "${LINKS[@]}"; live $(seq 1 $N); after; flush; fi;;
      r) live "${f[@]}"; after; flush;;
      4|q) return;;
    esac
  done
}

# ══ MAIN ══
layout
printf '\e[?25l\e[2J\e[H'
header 0; printf '%s' "$HDR"
# [FIX 2] check mạng TRƯỚC check tool → thông báo đúng nguyên nhân (nếu thiếu/lỗi curl thì cài tool xong kiểm tra mạng lại)
step "kiểm tra kết nối mạng" chk_net
NET_RC=$RC
[ $NET_RC = 0 ] && NET_OK=1
[ $NET_RC = 1 ] && die "không có mạng — bật Wi-Fi/4G rồi chạy lại nhé"
step "kiểm tra công cụ"      chk_tools;  [ $RC = 1 ] && die "thiếu curl/aria2 và không cài được — xem ~/apk/boot.log"
if [ $NET_RC = 2 ]; then
  step "kiểm tra kết nối mạng" chk_net;  [ $RC = 0 ] && NET_OK=1 || die "không có mạng — bật Wi-Fi/4G rồi chạy lại nhé"
fi
step "kiểm tra quyền root" chk_root; [ $RC = 0 ] && ROOT_OK=1
step "kiểm tra dung lượng" chk_disk
if [ $ROOT_OK = 0 ]; then
  printf '\n %s! chưa thấy root — mở Magisk/KernelSU và cấp quyền cho Termux.%s\n %sVẫn thử tiếp sau 6s · bấm q để thoát%s\n' "$AMB" "$Z" "$FOG" "$Z"
  read -rsn1 -t 6 k; [ "${k,,}" = q ] && exit 0
fi
ask start || exit 0
if [ $MODE = std ]; then build_std $CNT; else build_custom "${LINKS[@]}"; fi
snap
termux-wake-lock 2>/dev/null

live $(seq 1 $N)
after
menu
printf '\n %s◆ bye · SNBDG chúc bạn chill cả ngày%s\n' "$NEON" "$Z"
[ -s "$D/err.log" ] && printf ' %s▸ có cảnh báo ẩn: ~/apk/err.log%s\n' "$FOG" "$Z"
printf '\n'
EOF
bash ~/apk/run.sh "$@"
