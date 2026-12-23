<p align="center"><img src="logo.svg" width="200" alt="CyberCriseGame logo"></p>

# CyberCriseGame (CCG)

Interactive, visual cyber crisis exercise simulations for on-site training. Each scenario runs as a single self-contained HTML page with fullscreen lock, designed to be projected or displayed on a dedicated screen during tabletop exercises.

> **Training use only.** Everything is simulated in the browser: no file is encrypted, no data is collected or sent, no real malware is included. Only run it on screens and with participants covered by an exercise your organization has approved, and tell participants never to type real passwords or contact any address shown on screen.

## Scenarios

| # | Scenario | Description |
|---|----------|-------------|
| 1 | **Ransomware LockBit 3.0** | Full ransomware attack chain: Windows update popup, "COMPROMISED" splash, encryption animation, ransom note with countdown timer, negotiation chat, IOC panel, file tree of exfiltrated data |
| 2 | **Dark Web Data Leak** | BreachForums-style marketplace showing stolen company data for sale, with threat intelligence alerts, IOC details, leaked credentials, and sample data previews |
| 3 | **Reverse Shell - Victim PC** | Live view of an attacker's reverse shell session on a compromised workstation, showing command execution, credential dumping, lateral movement, and data exfiltration |
| 4 | **Active Directory Failure** | Windows Server lock screen with failed login attempts, BSOD, cascading service failures (DNS, Group Policy, Exchange, SQL), and event log viewer |

## Features

- **Fullscreen lock** - Keyboard Lock API captures Escape, F11, Windows key, Alt. Any click or key press restores fullscreen if it is lost
- **Anti-exit protection** - Blocks function keys and Ctrl/Alt/Windows shortcuts while in fullscreen, plus the right-click menu. Ctrl+Alt+Del cannot be blocked by a web page
- **Facilitator exit** - Press `Ctrl+Shift+Q` to cleanly exit fullscreen
- **Wake Lock** - Prevents screen from going to sleep during exercises
- **Admin panel** - Web-based configuration for company name, users, servers, EDR name, URL codes, and all scenario parameters
- **Dynamic URLs** - Each scenario gets a short URL code (e.g. `/abc1`), configurable or randomly generated. Old codes become 404 when changed
- **Non-indexable** - All pages include noindex/nofollow meta tags and HTTP headers
- **Self-contained** - Each scenario is one HTML file. Only the fonts come from Google Fonts, with a system font fallback when offline

## Requirements

- Linux server (Ubuntu/Debian recommended)
- nginx
- PHP 8.x with php-fpm
- certbot (for Let's Encrypt SSL). HTTPS is strongly recommended: browsers disable the keyboard lock on plain HTTP
- A domain name, with DNS records for both `YOUR_DOMAIN` and `admin.YOUR_DOMAIN` pointing to your server

## Quick Install

```bash
git clone https://github.com/YOUR_USERNAME/CyberCriseGame.git
cd CyberCriseGame
sudo ./install.sh
```

The install script will ask for:
- Your domain name (e.g. `exercises.example.com`)
- Admin panel password
- PHP-FPM socket path (auto-detected)
- Whether to set up SSL with Let's Encrypt

After installation:
- **Admin panel** - `https://admin.YOUR_DOMAIN/` (login: `admin`)
- **Scenarios** - `https://YOUR_DOMAIN/<code>` (random codes are generated, change them in the admin panel)

## Manual Install

If you prefer to install manually:

1. Copy the files to your server, outside any public web root:
   - `index.html` - Ransomware scenario
   - `cyber1.html` - Dark web scenario
   - `cyber2.html` - Reverse shell scenario
   - `cyber3.html` - AD failure scenario
   - `admin.html` - Admin panel
   - `save.php` - Admin API backend
   - `router.php` - URL router
   - `paths.php` - Path configuration

2. Create `paths.local.php` next to `save.php` and `router.php` with your actual server paths (see `paths.php` for the format)

3. Edit `admin.html` and change the `DOMAIN` constant at the top of the `<script>` section to your domain

4. Set up nginx with:
   - One server block for the admin panel (basic auth on everything, `/api/config` handled by `save.php`, other `.php` files denied)
   - One server block for the router (all requests go to `router.php`)

5. Copy `config.example.json` to your config directory as `config.json`, make it writable by PHP, and change the example URL codes

## Configuration

All exercise parameters are configurable through the admin panel:

**Global settings**
- Company name, industry, AD domain, network range
- EDR name (appears in ransomware IOC panel, reverse shell alerts, and ransom note)

**Per-scenario settings**
- Ransomware: group name, ransom amount, deadline, file count, exercise timer
- Dark web: threat actor, data size, price, CVE, deadline
- Reverse shell: attacker IP, CVE, victim user/PC, desktop files
- AD failure: login user, DC name, failing services

**Users and servers**
- Add/remove users with name, login, email, role, department, salary
- Add/remove servers with hostname, IP, role, OS
- These appear dynamically across all scenarios

**URL codes**
- Set custom codes (e.g. `salle1`, `demo`) or generate random ones
- Each scenario has its own code, plus a "random" code that serves a random scenario
- Changing codes instantly invalidates old ones

## Project Structure

```
index.html           - Ransomware LockBit 3.0 scenario
cyber1.html          - Dark Web Data Leak scenario
cyber2.html          - Reverse Shell scenario
cyber3.html          - Active Directory Failure scenario
admin.html           - Admin configuration panel
save.php             - PHP backend for config save/load
router.php           - URL router for scenario access
paths.php            - Default server paths configuration
paths.local.php      - Local paths override (not in repo)
config.example.json  - Example configuration file
install.sh           - Automated installation script
logo.svg             - Project logo
```

## Usage Tips

- Open the scenario URL on the target machine's browser in Chrome or Edge (Keyboard Lock API required for full ESC capture)
- Click anywhere on the Windows popup to start the simulation and enter fullscreen
- The facilitator can exit at any time with `Ctrl+Shift+Q`
- Set the "Exercise timer (minutes)" in the admin panel to control the ransomware countdown duration for shorter exercises
- Changes made in the admin panel apply on the next page load

## Security Notes

- The admin panel is protected by basic auth only: use a strong password and HTTPS
- `config.json` is only served to browsers that opened a valid scenario URL, and never includes the URL codes
- URL codes are short so they can be typed quickly. They keep scenarios out of sight but are not passwords: change them after each exercise, and prefer fictional names over real employee data
- `config.json` and `paths.local.php` are ignored by git. Never commit them

## License

MIT - see [LICENSE](LICENSE)
