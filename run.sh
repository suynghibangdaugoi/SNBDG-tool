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
[ -n "$(grep -l -E 'ERR|FAIL' $T/s* 2>/dev/null)" ] && echo "${Y}⚠ Có file lỗi, chạy lại: bash ~/apk/run.sh${Z}" || echo "${G}🎉 Xong tất cả!${Z}"
EOF
bash ~/apk/run.sh
