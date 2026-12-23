<p align="center"><img src="logo.svg" width="200" alt="CyberCriseGame logo"></p>

<h1 align="center">CyberCriseGame (CCG)</h1>

<p align="center">
  <b>Francais</b> &nbsp;|&nbsp; <a href="#english">English</a>
</p>

---

# Francais

Simulations visuelles et interactives d'exercices de crise cyber pour la formation sur site. Chaque scenario est une page HTML autonome qui passe en plein ecran verrouille, pensee pour etre projetee ou affichee sur un ecran dedie pendant un exercice de gestion de crise.

> **Usage formation uniquement.** Tout est simule dans le navigateur : aucun fichier n'est chiffre, aucune donnee n'est collectee ni envoyee, aucun vrai malware n'est inclus. A n'utiliser que sur des ecrans et avec des participants couverts par un exercice approuve par votre organisation. Dites aux participants de ne jamais saisir de vrai mot de passe ni de contacter une adresse affichee a l'ecran.

## Apercu

### Ransomware LockBit 3.0
Chaine d'attaque complete : fausse mise a jour Windows, splash "COMPROMISED", animation de chiffrement, note de rancon avec compte a rebours, chat de negociation, panneau IOC et arborescence des donnees exfiltrees.

![Scenario ransomware](docs/img/ransomware.png)

### Fuite de donnees sur le dark web
Place de marche facon BreachForums affichant les donnees volees mises en vente, avec alertes de threat intelligence, details IOC, identifiants fuites et apercus d'echantillons.

![Scenario dark web](docs/img/darkweb.png)

### Reverse shell - PC victime
Vue en direct d'une session reverse shell d'attaquant sur un poste compromis : execution de commandes, extraction d'identifiants (mimikatz), deplacement lateral et exfiltration.

![Scenario reverse shell](docs/img/reverseshell.png)

### Panne Active Directory
Ecran de verrouillage Windows Server, tentatives de connexion echouees, BSOD, cascade de pannes de services (DNS, GPO, Exchange, SQL) et journal d'evenements.

![Scenario panne AD](docs/img/adfailure.png)

### Panneau d'administration
Configuration web complete : nom de l'entreprise, utilisateurs, serveurs, nom de l'EDR, codes d'URL et tous les parametres de chaque scenario.

![Panneau d'administration](docs/img/admin.png)

## Fonctionnalites

- **Plein ecran verrouille** - La Keyboard Lock API capture Echap, F11, la touche Windows et Alt. Tout clic ou appui restaure le plein ecran s'il est perdu
- **Protection anti-sortie** - Bloque les touches de fonction, les raccourcis Ctrl/Alt/Windows et le clic droit en plein ecran. Ctrl+Alt+Suppr ne peut pas etre bloque par une page web
- **Sortie animateur** - `Ctrl+Shift+Q` pour sortir proprement du plein ecran
- **Wake Lock** - Empeche la mise en veille de l'ecran pendant l'exercice
- **Panneau admin** - Configuration web du nom de l'entreprise, des utilisateurs, serveurs, EDR, codes d'URL et parametres de scenario
- **URLs dynamiques** - Chaque scenario recoit un code court (ex. `/abc1`), configurable ou genere aleatoirement. Les anciens codes renvoient 404 des qu'ils changent
- **Non indexable** - Toutes les pages portent les balises et en-tetes noindex/nofollow
- **Autonome** - Chaque scenario est un seul fichier HTML. Seules les polices viennent de Google Fonts, avec repli sur une police systeme hors ligne

## Prerequis

- Serveur Linux (Ubuntu/Debian recommande)
- nginx
- PHP 8.x avec php-fpm
- certbot (SSL Let's Encrypt). Le HTTPS est fortement recommande : les navigateurs desactivent le verrouillage clavier en HTTP simple
- Un nom de domaine, avec des enregistrements DNS pour `VOTRE_DOMAINE` et `admin.VOTRE_DOMAINE` pointant vers votre serveur

## Installation rapide

```bash
git clone https://github.com/VOTRE_COMPTE/CyberCriseGame.git
cd CyberCriseGame
sudo ./install.sh
```

Le script demande :
- Votre nom de domaine (ex. `exercices.example.com`)
- Le mot de passe du panneau admin
- Le chemin du socket PHP-FPM (detecte automatiquement)
- S'il faut configurer le SSL avec Let's Encrypt

Apres installation :
- **Panneau admin** - `https://admin.VOTRE_DOMAINE/` (login : `admin`)
- **Scenarios** - `https://VOTRE_DOMAINE/<code>` (des codes aleatoires sont generes, modifiables dans le panneau admin)

## Configuration

Tous les parametres se reglent depuis le panneau admin :

**Parametres globaux** - nom de l'entreprise, secteur, domaine AD, plage reseau, nom de l'EDR (apparait dans le panneau IOC du ransomware, les alertes reverse shell et la note de rancon).

**Par scenario** - rancon : groupe, montant, delai, nombre de fichiers, minuteur d'exercice ; dark web : acteur, volume, prix, CVE, delai ; reverse shell : IP attaquant, CVE, utilisateur/poste victime, fichiers ; panne AD : utilisateur, nom du DC, services en panne.

**Utilisateurs et serveurs** - ajout/suppression avec nom, login, email, role, service, salaire (utilisateurs) et hostname, IP, role, OS (serveurs). Ils apparaissent dynamiquement dans tous les scenarios.

**Codes d'URL** - codes personnalises (ex. `salle1`, `demo`) ou aleatoires. Chaque scenario a son code, plus un code "aleatoire" qui sert un scenario au hasard. Changer un code invalide immediatement l'ancien.

## Notes de securite

- Le panneau admin n'est protege que par basic auth : utilisez un mot de passe fort et le HTTPS
- `config.json` n'est servi qu'aux navigateurs ayant ouvert une URL de scenario valide, et ne contient jamais les codes d'URL
- Les codes d'URL sont courts pour etre tapes vite. Ils gardent les scenarios hors de vue mais ne sont pas des mots de passe : changez-les apres chaque exercice et preferez des noms fictifs aux vraies donnees RH
- `config.json` et `paths.local.php` sont ignores par git. Ne les commitez jamais

## Licence

MIT - voir [LICENSE](LICENSE)

---

# English

Interactive, visual cyber crisis exercise simulations for on-site training. Each scenario runs as a single self-contained HTML page with fullscreen lock, designed to be projected or displayed on a dedicated screen during tabletop exercises.

> **Training use only.** Everything is simulated in the browser: no file is encrypted, no data is collected or sent, no real malware is included. Only run it on screens and with participants covered by an exercise your organization has approved, and tell participants never to type real passwords or contact any address shown on screen.

## Scenarios

| # | Scenario | Description |
|---|----------|-------------|
| 1 | **Ransomware LockBit 3.0** | Full ransomware attack chain: Windows update popup, "COMPROMISED" splash, encryption animation, ransom note with countdown timer, negotiation chat, IOC panel, file tree of exfiltrated data |
| 2 | **Dark Web Data Leak** | BreachForums-style marketplace showing stolen company data for sale, with threat intelligence alerts, IOC details, leaked credentials, and sample data previews |
| 3 | **Reverse Shell - Victim PC** | Live view of an attacker's reverse shell session on a compromised workstation, showing command execution, credential dumping, lateral movement, and data exfiltration |
| 4 | **Active Directory Failure** | Windows Server lock screen with failed login attempts, BSOD, cascading service failures (DNS, Group Policy, Exchange, SQL), and event log viewer |

<p align="center">
  <img src="docs/img/ransomware.png" width="49%" alt="Ransomware scenario">
  <img src="docs/img/darkweb.png" width="49%" alt="Dark web scenario"><br>
  <img src="docs/img/reverseshell.png" width="49%" alt="Reverse shell scenario">
  <img src="docs/img/adfailure.png" width="49%" alt="AD failure scenario">
</p>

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
