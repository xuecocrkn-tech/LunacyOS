#!/bin/sh
# LunacyOS installer. Usage: sh install.sh
R=${ROOT:-}
logo() { cat <<'ART'

          _..._
        .'   .::.      L U N A C Y   O S
       :    :::::::
       :    :::::::    hack the moon
       `.   '::::'
         `'-..-'
ART
}
ask() { printf '%s [%s]: ' "$1" "$2"; read -r ans || exit 1; [ -n "$ans" ] || ans=$2; }
logo
[ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo 'run as root'; exit 1; }
echo; echo '=== Setup wizard ==='
while :; do ask 'Computer name' lunacy; case $ans in *[!A-Za-z0-9-]*) echo 'only letters, digits, -';; *) NAME=$ans; break;; esac; done
while :; do ask 'IP address (empty = none)' ''; case $ans in *[!0-9.]*) echo 'digits and dots only';; *) IP=$ans; break;; esac; done
ask 'Show logo at login? y/n' y; LOGO=$ans
echo; echo "name=$NAME  ip=${IP:-none}  logo=$LOGO"
ask 'Install? y/n' n; [ "$ans" = y ] || { echo cancelled; exit 0; }
set -e
mkdir -p "$R/usr/bin" "$R/etc/init.d" "$R/etc/profile.d"
cat > "$R/usr/bin/lunacy" <<'LUNACY_EOF'
#!/bin/sh
# LunacyOS shell
DIR=$(dirname "$0")
printf '\n  LunacyOS 0.1\n  help - list of commands\n\n'
while printf 'lunacy:%s# ' "$(pwd)"; read -r cmd args; do
  case "$cmd" in
    '') ;;
    help) echo 'netup IP  - enable eth0 (netup 10.0.0.1)'
          echo 'scan [NET] - find hosts (scan 10.0.0)'
          echo 'cd DIR, exit, or any Linux command' ;;
    netup) if [ -n "$args" ]; then
             ip link set eth0 up && ip addr add "$args/24" dev eth0
           else echo 'usage: netup 10.0.0.1'; fi ;;
    scan) sh "$DIR/lscan" $args ;;
    cd) cd ${args:-$HOME} ;;
    exit) break ;;
    *) sh -c "$cmd $args" ;;
  esac
done
LUNACY_EOF
cat > "$R/usr/bin/lscan" <<'LUNACY_EOF'
#!/bin/sh
# Ping sweep of a /24 network. Usage: lscan [10.0.0]
net=$1
[ -n "$net" ] || net=$(ip -4 addr show eth0 2>/dev/null | sed -n 's/.*inet \([0-9]*\.[0-9]*\.[0-9]*\)\..*/\1/p' | head -n 1)
[ -n "$net" ] || { echo 'no network: run netup first'; exit 1; }
echo "scanning $net.1-254 ..."
i=1
while [ "$i" -le 254 ]; do
  ping -c 1 -W 1 "$net.$i" >/dev/null 2>&1 && echo "  up: $net.$i" &
  [ $((i % 16)) -eq 0 ] && wait
  i=$((i + 1))
done
wait
echo done
LUNACY_EOF
chmod 755 "$R/usr/bin/lunacy" "$R/usr/bin/lscan"
echo "$NAME" > "$R/etc/hostname"
cat > "$R/etc/init.d/S99lunacy" <<CFG
#!/bin/sh
[ "\$1" = stop ] && exit 0
hostname $NAME
${IP:+ip link set eth0 up && ip addr add $IP/24 dev eth0}
exit 0
CFG
chmod 755 "$R/etc/init.d/S99lunacy"
{ [ "$LOGO" != y ] || { echo "cat <<'ART'"; logo; echo ART; }; echo 'echo "type: lunacy"'; } > "$R/etc/profile.d/lunacy.sh"
[ -n "$R" ] || "$R/etc/init.d/S99lunacy" start || echo 'network not set (no network card?)'
echo; echo 'Done! Reboot the computer.'
