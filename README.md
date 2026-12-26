# Eye on U 👁️

**Eye on U** is an educational demonstration created by **ishan58775** to illustrate how browser camera permission prompts, client-side capture scripts, local PHP endpoints, and tunneling tools work during security awareness and authorized testing exercises.

> ⚠️ Warning: Use this project strictly on devices or environments you own or have explicit permission to test. Unauthorized monitoring or recording violates privacy laws and platform rules. **ishan58775** assumes no liability for misuse.

---

## 📌 Description

**Eye on U** pairs a customizable greeting page flow with a local PHP capture endpoint and a terminal launcher script:

- **`index.html`:** Prompts for a visitor name and redirects to `camera.html?name=...`.
- **`camera.html`:** Displays a customizable greeting page, reads the `name` query parameter, requests browser camera permission via `navigator.mediaDevices.getUserMedia`, and posts frames to `server.php` when allowed.
- **`server.php`:** Receives JSON image payloads via `POST`, decodes base64 PNG data, and saves files under `logs/`.
- **`start.sh`:** Checks dependencies, displays the project banner, lets you select a tunnel mode (`localhost`, `cloudflared`, or `serveo.net`), updates the festival line in `camera.html`, starts the PHP server on `127.0.0.1:8080`, and watches `logs/` for new files.

---

## ⚙️ Installation & Setup

### 1. Termux (Android)

**Step 1:** Update packages and upgrade existing tools.

```bash
pkg update && pkg upgrade -y
```

**Step 2:** Install required packages.

```bash
pkg install -y php openssh wget figlet inotify-tools cloudflared git
```

**Step 3:** Clone the repository.

```bash
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
```

**Step 4:** Enter the project folder.

```bash
cd eye-on-u
```

**Step 5:** Make `start.sh` executable.

```bash
chmod +x start.sh
```

**Step 6:** Run the script.

```bash
bash start.sh
```

---

### 2. Kali Linux

**Step 1:** Update the APT package list.

```bash
sudo apt update
```

**Step 2:** Install required packages.

```bash
sudo apt install -y php openssh-client wget figlet inotify-tools git psmisc curl
```

**Step 3:** Clone the repository.

```bash
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
```

**Step 4:** Enter the project folder.

```bash
cd eye-on-u
```

**Step 5:** Make `start.sh` executable.

```bash
chmod +x start.sh
```

**Step 6:** Run the script.

```bash
bash start.sh
```

*(Note: For the Cloudflare tunnel option on Kali, install `cloudflared` from Cloudflare's official repository or release page.)*

---

### 3. Windows (PowerShell)

**Step 1:** Install Git using `winget`.

```powershell
winget install -e --id Git.Git
```

**Step 2:** Install `cloudflared` using `winget`.

```powershell
winget install -e --id Cloudflare.cloudflared
```

**Step 3:** Install PHP using `winget`.

```powershell
winget install -e --id PHP.PHP.8.4
```

**Step 4:** Clone the repository.

```powershell
git clone [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
```

**Step 5:** Enter the project folder.

```powershell
cd eye-on-u
```

**Step 6:** Create the `logs` directory.

```powershell
mkdir logs -Force
```

**Step 7:** Start the local PHP server.

```powershell
php -S 127.0.0.1:8080
```

*(Note: Open a second PowerShell window and run `cloudflared tunnel --url http://localhost:8080` if you need a temporary HTTPS tunnel during authorized testing.)*

---

## 🔒 Access Control Note

- Keep testing restricted to `localhost` or authorized lab environments.
- Enforce server-side authentication or an access token in PHP (including inside `server.php`) so unauthenticated requests cannot reach endpoints, and never commit real passwords or secret keys to a public GitHub repository.

---

## ⚠️ Disclaimer

- Created by **ishan58775** for **educational and authorized security awareness** purposes only.
- Unauthorized capture of camera feeds or misuse of tunneling tools is strictly prohibited.

---

## 📬 Connect & Creator

- **Creator / Channel:** `ishan58775`
- **Instagram:** [@ishan58775](https://instagram.com/ishan58775)
- **Email:** [ishanking58775@gmail.com](mailto:ishanking58775@gmail.com)
- **GitHub:** [https://github.com/Ishan58775](https://github.com/Ishan58775)
- **Repository:** [https://github.com/Ishan58775/eye-on-u.git](https://github.com/Ishan58775/eye-on-u.git)
