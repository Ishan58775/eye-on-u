# Eye on U 👁️

**Eye on U** is an educational demonstration created by **ishan58775** to show how browser camera permission prompts, local web servers, and public tunneling work during security awareness and ethical testing exercises.

> ⚠️ Warning: Use this project strictly for educational demonstrations and authorized testing on devices or environments you own or have explicit permission to test. Unauthorized monitoring or recording violates privacy laws and platform rules. **ishan58775** assumes no liability for misuse.

---

## 📌 Description

**Eye on U** demonstrates a greeting-page flow (`index.html` and `camera.html`) paired with a local PHP capture endpoint (`server.php`) and a launcher script (`start.sh`). When a user visits the page in a browser and grants camera access when prompted, frames are sent to `server.php` and saved under `logs/`.

---

## ⚙️ Installation & Setup

### 1. Termux (Android)

```bash
pkg update && pkg upgrade -y
pkg install -y php openssh wget figlet inotify-tools cloudflared git
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
cd eye-on-u
chmod +x start.sh
bash start.sh
##
 ### 2. Kali Linux
Bash
sudo apt update
sudo apt install -y php openssh-client wget figlet inotify-tools git psmisc curl
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
cd eye-on-u
chmod +x start.sh
bash start.sh
If you use the Cloudflare tunnel option on Kali, install cloudflared from Cloudflare's official repository or release page.

### 3. Windows (PowerShell)
start.sh is built for Unix/Bash environments, so on Windows you install Git, PHP, and cloudflared and start the local PHP server directly (or run inside Git Bash / WSL):

PowerShell
winget install -e --id Git.Git
winget install -e --id Cloudflare.cloudflared
winget install -e --id PHP.PHP.8.4
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
cd eye-on-u
mkdir logs -Force
php -S 127.0.0.1:8080
In a second PowerShell window, run cloudflared tunnel --url http://localhost:8080 if you need a temporary HTTPS tunnel during authorized testing.

🔒 Access Control Note
Keep testing bound to localhost or authorized lab environments whenever possible.

Enforce server-side authentication or an access token in PHP (including on server.php) so unauthenticated requests cannot reach endpoints, and never store real passwords or secret keys inside a public GitHub repository.

⚠️ Disclaimer
Created by ishan58775 for educational and authorized security awareness purposes only.

Unauthorized capture of camera feeds or misuse of tunneling tools is strictly prohibited.

📌 Creator
Creator / Channel: ishan58775

Repository: https://github.com/Ishan58775/eye-on-u.git
