#!/bin/bash

# Colors
red='\e[91m'
green='\e[92m'
yellow='\e[93m'
cyan='\e[96m'
blue='\e[94m'
magenta='\e[95m'
reset='\e[0m'

# Auto-install required packages
echo -e "${yellow}[+] Checking & Installing required packages...${reset}"
pkgs=(php openssh wget figlet inotify-tools)
for pkg in "${pkgs[@]}"; do
    if ! command -v $pkg >/dev/null 2>&1; then
        echo -e "${cyan}Installing $pkg...${reset}"
        pkg install $pkg -y >/dev/null 2>&1
    fi
done

# Install cloudflared if not installed
if ! command -v cloudflared >/dev/null 2>&1; then
    echo -e "${cyan}Installing cloudflared...${reset}"
    pkg install cloudflared -y >/dev/null 2>&1
fi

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
read opt
opt=${opt:-1}

# Festival Name
echo -ne "${yellow}\nEnter Festival Name: ${reset}"
read fest
fest_slug=$(echo "$fest" | tr '[:upper:]' '[:lower:]' | tr ' ' '_')

# Update festival name in camera.html
sed -i "s|⭐ Happy .* ⭐|⭐ Happy $(echo "$fest" | sed 's/[&/\]/\\&/g') ⭐|g" camera.html

# Start PHP Server on 127.0.0.1:8000 with opcache disabled
echo -e "${yellow}\n[+] Starting PHP server on 127.0.0.1:8000${reset}"
mkdir -p logs
(killall php || pkill -f "php -S") >/dev/null 2>&1
php -d opcache.enable=0 -d opcache.enable_cli=0 -S 127.0.0.1:8000 >/dev/null 2>&1 &
sleep 3

# Tunnel Setup
link=""
if [[ $opt == 2 ]]; then
    echo -e "${yellow}[+] Starting Cloudflared tunnel...${reset}"
    (killall cloudflared || pkill -f cloudflared) >/dev/null 2>&1
    rm -f .clflog
    cloudflared tunnel --url http://127.0.0.1:8000 > .clflog 2>&1 &
    sleep 5

    echo -e "${yellow}[+] Fetching Cloudflared link...${reset}"
    for i in {1..15}; do
        link=$(grep -o "https://[-0-9a-zA-Z.]*\.trycloudflare.com" .clflog | head -n1)
        if [[ $link != "" ]]; then
            break
        fi
        sleep 1
    done

elif [[ $opt == 3 ]]; then
    echo -e "${yellow}[+] Starting Serveo.net (SSH Tunnel)...${reset}"
    (killall ssh || pkill -f "serveo.net") >/dev/null 2>&1
    rm -f .servolog
    ssh -o StrictHostKeyChecking=no -R 80:127.0.0.1:8000 serveo.net > .servolog 2>&1 &
    sleep 7

    echo -e "${yellow}[+] Fetching public link from Serveo...${reset}"
    for i in {1..15}; do
        link=$(grep -o "https://[a-z0-9.-]*\.serveo\.net" .servolog | head -n1)
        if [[ $link != "" ]]; then
            break
        fi
        sleep 1
    done

    if [[ $link == "" ]]; then
        echo -e "${red}[-] Serveo tunnel failed. Try again later.${reset}"
        exit 1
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
    new_file=$(inotifywait -e create --format '%f' logs 2>/dev/null)
    if [[ "$new_file" != "$last_file" ]]; then
        echo -e "${green}[+] Photo Captured:${reset} logs/$new_file"
        last_file="$new_file"
    fi
done
