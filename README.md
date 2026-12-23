<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/logo-dark.svg">
    <img src="docs/img/logo-light.svg" width="520" alt="CyberCriseGame">
  </picture>
</h1>

<p align="center">
  <a href="#français"><b>Français</b></a> &nbsp;|&nbsp; <a href="#english"><b>English</b></a>
</p>

---

# Français

Simulations visuelles et interactives d'exercices de crise cyber pour la formation sur site. Chaque scénario est une page HTML autonome en plein écran verrouillé, pensée pour être projetée ou affichée sur un écran dédié pendant un exercice de gestion de crise.

> **Usage formation uniquement.** Tout est simulé dans le navigateur : aucun fichier n'est chiffré, aucune donnée n'est collectée ni envoyée, aucun vrai malware n'est inclus. À n'utiliser que sur des écrans et avec des participants couverts par un exercice approuvé par votre organisation. Dites aux participants de ne jamais saisir de vrai mot de passe ni contacter une adresse affichée à l'écran.

## Installation rapide

Sur un serveur Debian ou Ubuntu :

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/Frozenka/CyberCriseGame.git
cd CyberCriseGame
sudo ./install.sh
```

Le script installe ce qui manque (nginx, PHP-FPM, certbot), demande un nom de domaine, un mot de passe admin et s'il faut activer le HTTPS, puis vérifie que tout répond.

- **Panneau admin** : `https://admin.VOTRE_DOMAINE/` (identifiant : `admin`)
- **Scénarios** : `https://VOTRE_DOMAINE/<code>` (codes aléatoires, visibles et modifiables dans le panneau admin)

**Pour essayer sans nom de domaine**, répondez `localhost` : le panneau s'ouvre sur `http://admin.localhost/`, depuis un navigateur Chrome ou Edge de la même machine.

## Prérequis

- Un serveur Debian ou Ubuntu avec systemd et un accès root (testé sur Ubuntu 24.04, Debian 12 et Debian 13)
- Les ports 80 et 443 libres et accessibles depuis Internet (pour Let's Encrypt)
- Un nom de domaine, avec des enregistrements DNS pour `VOTRE_DOMAINE` **et** `admin.VOTRE_DOMAINE` pointant vers le serveur

Le HTTPS est fortement recommandé : en HTTP simple, les navigateurs désactivent le verrouillage clavier (sauf sur `localhost`).

## Scénarios

### Ransomware LockBit 3.0
Chaîne d'attaque complète : fausse mise à jour Windows, écran « COMPROMISED », animation de chiffrement, note de rançon avec compte à rebours, chat de négociation, panneau IOC et arborescence des données exfiltrées.

![Scénario ransomware](docs/img/ransomware.png)

### Fuite de données sur le dark web
Place de marché façon BreachForums affichant les données volées mises en vente, avec alertes de threat intelligence, détails IOC, identifiants fuités et aperçus d'échantillons.

![Scénario dark web](docs/img/darkweb.png)

### Reverse shell - PC victime
Vue en direct d'une session d'attaquant sur un poste compromis : exécution de commandes, extraction d'identifiants, déplacement latéral et exfiltration.

![Scénario reverse shell](docs/img/reverseshell.png)

### Panne Active Directory
Écran de verrouillage Windows Server, tentatives de connexion échouées, BSOD, cascade de pannes de services (DNS, GPO, Exchange, SQL) et journal d'événements.

![Scénario panne AD](docs/img/adfailure.png)

### Panneau d'administration
Configuration web de l'entreprise, des utilisateurs, des serveurs, des codes d'URL et de chaque scénario.

![Panneau d'administration](docs/img/admin.png)

## Fonctionnalités

- **Plein écran verrouillé** : la Keyboard Lock API capture Échap, F11, la touche Windows et Alt. Tout clic ou appui restaure le plein écran s'il est perdu
- **Protection anti-sortie** : bloque les touches de fonction, les raccourcis Ctrl/Alt/Windows et le clic droit. Ctrl+Alt+Suppr ne peut pas être bloqué par une page web
- **Sortie animateur** : `Ctrl+Shift+Q` quitte proprement le plein écran
- **Wake Lock** : empêche la mise en veille de l'écran pendant l'exercice
- **URL dynamiques** : chaque scénario a un code court, personnalisé ou aléatoire. Un ancien code renvoie une erreur 404 dès qu'il change
- **Non indexable** : balises et en-têtes noindex/nofollow sur toutes les pages
- **Autonome** : un seul fichier HTML par scénario. Seules les polices viennent de Google Fonts, avec repli sur une police système hors ligne

## Configuration

Tout se règle depuis le panneau admin. Les changements s'appliquent au prochain chargement de page.

| Section | Paramètres |
|---------|------------|
| **Global** | Entreprise, secteur, domaine AD, plage réseau, nom de l'EDR |
| **Utilisateurs** | Nom, login, email, rôle, service, salaire |
| **Serveurs** | Hostname, IP, rôle, OS |
| **Ransomware** | Groupe, rançon, délai, nombre de fichiers, extension, minuteur d'exercice |
| **Dark web** | Groupe, volume, nombre d'enregistrements, prix, CVE, date limite, catégories |
| **Reverse shell** | IP et pays de l'attaquant, CVE, utilisateur et poste victimes, fichiers du bureau |
| **Panne AD** | Utilisateur, nom du DC, services en panne |
| **Codes d'URL** | Un code par scénario, plus un code qui sert un scénario au hasard |

## Conseils d'utilisation

- Ouvrez l'URL du scénario dans Chrome ou Edge, seuls navigateurs à capturer complètement la touche Échap
- Cliquez sur un bouton de la fenêtre Windows pour lancer la simulation en plein écran
- Pour un exercice court, réglez le « Timer exercice (minutes) » : il remplace le délai en heures du compte à rebours

## Mise à jour et désinstallation

Mettre à jour (la configuration et les codes d'URL sont conservés) :

```bash
git pull && sudo ./install.sh
```

Désinstaller (supprime aussi la configuration de l'exercice) :

```bash
sudo rm -rf /var/www/ccg /var/www/ccg-acme /etc/nginx/.ccg_htpasswd
sudo rm -f /etc/nginx/sites-enabled/ccg /etc/nginx/sites-available/ccg
sudo systemctl reload nginx
sudo certbot delete --cert-name VOTRE_DOMAINE   # si le HTTPS était activé
```

## Installation avancée

**Sans interaction** (Ansible, cloud-init...) :

```bash
sudo CCG_DOMAIN=exercices.example.com CCG_ADMIN_PASSWORD='...' CCG_SSL=y CCG_EMAIL=vous@example.com ./install.sh
```

**Manuelle** (autre distribution ou serveur web) :

1. Copiez les fichiers hors de toute racine web publique, avec la structure décrite dans `paths.php`
2. Créez `paths.local.php` à côté de `save.php` et de `router.php` avec vos chemins (format dans `paths.php`)
3. Dans `admin.html`, remplacez la constante `DOMAIN` par votre domaine
4. Copiez `config.example.json` vers `config.json`, rendez-le modifiable par PHP et changez les codes d'URL d'exemple
5. Créez deux sites : l'un pour l'admin (basic auth partout, `/api/config` traité par `save.php`, autres `.php` interdits), l'autre pour les scénarios (toutes les requêtes vers `router.php`)

## Structure du projet

```
index.html           - Scénario ransomware
cyber1.html          - Scénario dark web
cyber2.html          - Scénario reverse shell
cyber3.html          - Scénario panne Active Directory
admin.html           - Panneau d'administration
save.php             - Lecture et sauvegarde de la configuration
router.php           - Routage des codes d'URL vers les scénarios
paths.php            - Chemins par défaut
config.example.json  - Exemple de configuration
install.sh           - Script d'installation
logo.svg             - Symbole du projet
```

## Notes de sécurité

- Le panneau admin n'est protégé que par basic auth : utilisez un mot de passe fort et le HTTPS
- `config.json` n'est servi qu'aux navigateurs ayant ouvert une URL de scénario valide, et sans les codes d'URL
- Les codes d'URL sont courts pour être tapés vite, ce ne sont pas des mots de passe : changez-les après chaque exercice et préférez des noms fictifs aux vraies données RH
- `config.json` et `paths.local.php` sont ignorés par git. Ne les commitez jamais

## Licence

MIT, voir [LICENSE](LICENSE).

---

# English

Interactive, visual cyber crisis exercise simulations for on-site training. Each scenario is a self-contained HTML page with a fullscreen lock, designed to be projected or displayed on a dedicated screen during a crisis management exercise.

> **Training use only.** Everything is simulated in the browser: no file is encrypted, no data is collected or sent, no real malware is included. Only use it on screens and with participants covered by an exercise your organization has approved. Tell participants never to type a real password or contact an address shown on screen.

## Quick install

On a Debian or Ubuntu server:

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/Frozenka/CyberCriseGame.git
cd CyberCriseGame
sudo ./install.sh
```

The script installs whatever is missing (nginx, PHP-FPM, certbot), asks for a domain name, an admin password and whether to enable HTTPS, then checks that everything answers.

- **Admin panel**: `https://admin.YOUR_DOMAIN/` (login: `admin`)
- **Scenarios**: `https://YOUR_DOMAIN/<code>` (random codes, shown and editable in the admin panel)

**To try it without a domain name**, answer `localhost`: the panel opens at `http://admin.localhost/`, from Chrome or Edge on the same machine.

## Requirements

- A Debian or Ubuntu server with systemd and root access (tested on Ubuntu 24.04, Debian 12 and Debian 13)
- Ports 80 and 443 free and reachable from the Internet (for Let's Encrypt)
- A domain name, with DNS records for `YOUR_DOMAIN` **and** `admin.YOUR_DOMAIN` pointing to the server

HTTPS is strongly recommended: on plain HTTP, browsers disable the keyboard lock (except on `localhost`).

## Scenarios

### LockBit 3.0 ransomware
Full attack chain: fake Windows update, "COMPROMISED" screen, encryption animation, ransom note with countdown, negotiation chat, IOC panel and file tree of exfiltrated data.

![Ransomware scenario](docs/img/ransomware.png)

### Dark web data leak
BreachForums-style marketplace showing the stolen data for sale, with threat intelligence alerts, IOC details, leaked credentials and sample previews.

![Dark web scenario](docs/img/darkweb.png)

### Reverse shell - victim PC
Live view of an attacker session on a compromised workstation: command execution, credential dumping, lateral movement and exfiltration.

![Reverse shell scenario](docs/img/reverseshell.png)

### Active Directory failure
Windows Server lock screen, failed login attempts, BSOD, cascading service failures (DNS, GPO, Exchange, SQL) and event log.

![AD failure scenario](docs/img/adfailure.png)

### Admin panel
Web configuration of the company, users, servers, URL codes and every scenario. The panel itself is in French.

![Admin panel](docs/img/admin.png)

## Features

- **Fullscreen lock**: the Keyboard Lock API captures Escape, F11, the Windows key and Alt. Any click or key press restores fullscreen if it is lost
- **Anti-exit protection**: blocks function keys, Ctrl/Alt/Windows shortcuts and right-click. Ctrl+Alt+Del cannot be blocked by a web page
- **Facilitator exit**: `Ctrl+Shift+Q` cleanly leaves fullscreen
- **Wake Lock**: keeps the screen from going to sleep during the exercise
- **Dynamic URLs**: each scenario has a short code, custom or random. An old code returns a 404 error as soon as it changes
- **Non-indexable**: noindex/nofollow tags and headers on every page
- **Self-contained**: a single HTML file per scenario. Only the fonts come from Google Fonts, with a system font fallback when offline

## Configuration

Everything is set from the admin panel. Changes apply on the next page load.

| Section | Settings |
|---------|----------|
| **Global** | Company, industry, AD domain, network range, EDR name |
| **Users** | Name, login, email, role, department, salary |
| **Servers** | Hostname, IP, role, OS |
| **Ransomware** | Group, ransom, deadline, file count, extension, exercise timer |
| **Dark web** | Group, data size, record count, price, CVE, deadline, categories |
| **Reverse shell** | Attacker IP and country, CVE, victim user and PC, desktop files |
| **AD failure** | User, DC name, failing services |
| **URL codes** | One code per scenario, plus one that serves a random scenario |

## Usage tips

- Open the scenario URL in Chrome or Edge, the only browsers that fully capture the Escape key
- Click a button in the Windows popup to start the simulation in fullscreen
- For a short exercise, set "Timer exercice (minutes)": it replaces the countdown deadline in hours

## Update and uninstall

Update (the configuration and URL codes are kept):

```bash
git pull && sudo ./install.sh
```

Uninstall (also deletes the exercise configuration):

```bash
sudo rm -rf /var/www/ccg /var/www/ccg-acme /etc/nginx/.ccg_htpasswd
sudo rm -f /etc/nginx/sites-enabled/ccg /etc/nginx/sites-available/ccg
sudo systemctl reload nginx
sudo certbot delete --cert-name YOUR_DOMAIN   # if HTTPS was enabled
```

## Advanced install

**Unattended** (Ansible, cloud-init...):

```bash
sudo CCG_DOMAIN=exercises.example.com CCG_ADMIN_PASSWORD='...' CCG_SSL=y CCG_EMAIL=you@example.com ./install.sh
```

**Manual** (other distribution or web server):

1. Copy the files outside any public web root, using the layout described in `paths.php`
2. Create `paths.local.php` next to `save.php` and `router.php` with your paths (format in `paths.php`)
3. In `admin.html`, replace the `DOMAIN` constant with your domain
4. Copy `config.example.json` to `config.json`, make it writable by PHP and change the example URL codes
5. Create two sites: one for the admin panel (basic auth on everything, `/api/config` handled by `save.php`, other `.php` files denied), one for the scenarios (all requests to `router.php`)

## Project structure

```
index.html           - Ransomware scenario
cyber1.html          - Dark web scenario
cyber2.html          - Reverse shell scenario
cyber3.html          - Active Directory failure scenario
admin.html           - Admin panel
save.php             - Configuration load and save
router.php           - Routes URL codes to scenarios
paths.php            - Default paths
config.example.json  - Example configuration
install.sh           - Installation script
logo.svg             - Project symbol
```

## Security notes

- The admin panel is only protected by basic auth: use a strong password and HTTPS
- `config.json` is only served to browsers that opened a valid scenario URL, and without the URL codes
- URL codes are short so they can be typed quickly, they are not passwords: change them after each exercise, and prefer fictional names over real HR data
- `config.json` and `paths.local.php` are ignored by git. Never commit them

## License

MIT, see [LICENSE](LICENSE).
