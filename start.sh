#!/bin/bash

# Colors
red='\e[91m'
green='\e[92m'
yellow='\e[93m'
cyan='\e[96m'
blue='\e[94m'
magenta='\e[95m'
reset='\e[0m'

# Detect environment (Termux vs. Linux laptop/desktop)
is_termux=false
if [[ -n "${TERMUX_VERSION:-}" ]] || [[ -d "/data/data/com.termux/files/usr" ]]; then
    is_termux=true
fi

install_pkg() {
    local pkg_name="$1"
    if [[ "$is_termux" == true ]]; then
        pkg install "$pkg_name" -y >/dev/null 2>&1
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update -y >/dev/null 2>&1 && sudo apt-get install -y "$pkg_name" >/dev/null 2>&1
    fi
}

install_cloudflared() {
    if command -v cloudflared >/dev/null 2>&1; then
        return 0
    fi
    echo -e "${cyan}Installing cloudflared...${reset}"
    if [[ "$is_termux" == true ]]; then
        pkg install cloudflared -y >/dev/null 2>&1
        return $?
    fi
    if command -v apt-get >/dev/null 2>&1 && command -v curl >/dev/null 2>&1; then
        arch=$(uname -m)
        case "$arch" in
            x86_64|amd64) deb_arch="amd64" ;;
            aarch64|arm64) deb_arch="arm64" ;;
            armv7l|armhf) deb_arch="armhf" ;;
            *) deb_arch="" ;;
        esac
        if [[ -n "$deb_arch" ]]; then
            tmp_deb="/tmp/cloudflared-${deb_arch}.deb"
            if curl -fsSL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${deb_arch}.deb" -o "$tmp_deb"; then
                sudo dpkg -i "$tmp_deb" >/dev/null 2>&1 || sudo apt-get install -f -y >/dev/null 2>&1
                rm -f "$tmp_deb"
            fi
        fi
    fi
}

cleanup() {
    echo -e "\n${yellow}[!] Stopping local processes...${reset}"
    (killall php 2>/dev/null || pkill -f "php -S" 2>/dev/null)
    (killall cloudflared 2>/dev/null || pkill -f cloudflared 2>/dev/null)
    (killall ssh 2>/dev/null || pkill -f "serveo.net" 2>/dev/null)
    exit 0
}
trap cleanup INT TERM

# Auto-install required packages
echo -e "${yellow}[+] Checking & Installing required packages...${reset}"
pkgs=(php openssh wget curl figlet inotify-tools)
for pkg in "${pkgs[@]}"; do
    if ! command -v "$pkg" >/dev/null 2>&1; then
        echo -e "${cyan}Installing $pkg...${reset}"
        install_pkg "$pkg"
    fi
done

install_cloudflared

# Banner
clear
figlet -f slant "Eye on U" 2>/dev/null || echo -e "${cyan}=== Eye on U ===${reset}"
echo -e "${cyan}--------------------------------------------${reset}"
echo -e "${green}  Created by: ishan58775${reset}"
echo -e "${cyan}--------------------------------------------${reset}"
echo -e "${green}  Channel: ishan58775${reset}"
echo -e "${cyan}--------------------------------------------${reset}"
echo ""

# Tunnel Menu
echo -e "${yellow}[+] Choose Tunnel Option:${reset}"
echo -e "${green}1) Localhost (default)${reset}"
echo -e "${cyan}2) Cloudflared${reset}"
echo -e "${red}3) Serveo.net (SSH Tunnel)${reset}"
echo -ne "${yellow}Enter your choice [1-3]: ${reset}"
read -r opt
opt=${opt:-1}

# Festival Name
echo -ne "${yellow}\nEnter Festival Name: ${reset}"
read -r fest
fest_slug=$(echo "$fest" | tr '[:upper:]' '[:lower:]' | tr ' ' '_')

# Update festival name in camera.html
if [[ -f "camera.html" ]]; then
    sed -i "s|⭐ Happy .* ⭐|⭐ Happy $(echo "$fest" | sed 's/[&/\]/\\&/g') ⭐|g" camera.html
fi

# Start PHP Server on 127.0.0.1:8000 with opcache disabled
echo -e "${yellow}\n[+] Starting PHP server on 127.0.0.1:8000${reset}"
mkdir -p logs
(killall php 2>/dev/null || pkill -f "php -S" 2>/dev/null)
php -d opcache.enable=0 -d opcache.enable_cli=0 -S 127.0.0.1:8000 >/dev/null 2>&1 &
sleep 3

# Tunnel Setup
link=""
if [[ "$opt" == "2" ]]; then
    echo -e "${yellow}[+] Starting Cloudflared tunnel...${reset}"
    (killall cloudflared 2>/dev/null || pkill -f cloudflared 2>/dev/null)
    rm -f .clflog
    cloudflared tunnel --url http://127.0.0.1:8000 > .clflog 2>&1 &
    sleep 5

    echo -e "${yellow}[+] Fetching Cloudflared link...${reset}"
    for i in {1..15}; do
        link=$(grep -o "https://[-0-9a-zA-Z.]*\.trycloudflare.com" .clflog | head -n1)
        if [[ -n "$link" ]]; then
            break
        fi
        sleep 1
    done

elif [[ "$opt" == "3" ]]; then
    echo -e "${yellow}[+] Starting Serveo.net (SSH Tunnel)...${reset}"
    (killall ssh 2>/dev/null || pkill -f "serveo.net" 2>/dev/null)
    rm -f .servolog
    ssh -o StrictHostKeyChecking=no -R 80:127.0.0.1:8000 serveo.net > .servolog 2>&1 &
    sleep 7

    echo -e "${yellow}[+] Fetching public link from Serveo...${reset}"
    for i in {1..15}; do
        link=$(grep -o "https://[a-z0-9.-]*\.serveo\.net" .servolog | head -n1)
        if [[ -n "$link" ]]; then
            break
        fi
        sleep 1
    done

    if [[ -z "$link" ]]; then
        echo -e "${red}[-] Serveo tunnel failed. Try again later.${reset}"
        cleanup
    fi
else
    link="http://127.0.0.1:8000"
fi

# Show Link
echo -e "\n${cyan}[+] Share this link with test user:${reset} ${green}$link${reset}"

# Monitor Captured Images
echo -e "\n${yellow}[+] Waiting for test session to open link...${reset}"
mkdir -p logs
last_file=""
while true; do
    if command -v inotifywait >/dev/null 2>&1; then
        new_file=$(inotifywait -e create --format '%f' logs 2>/dev/null)
        if [[ -n "$new_file" && "$new_file" != "$last_file" ]]; then
            echo -e "${green}[+] Photo Captured:${reset} logs/$new_file"
            last_file="$new_file"
        fi
    else
        latest=$(ls -1t logs 2>/dev/null | head -n1)
        if [[ -n "$latest" && "$latest" != "$last_file" ]]; then
            echo -e "${green}[+] Photo Captured:${reset} logs/$latest"
            last_file="$latest"
        fi
        sleep 2
    fi
done
