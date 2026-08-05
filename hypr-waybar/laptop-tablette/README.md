# Hyprland + Waybar Configuration - Laptop & Tablette Mode

Configuration complète pour Hyprland avec Waybar adaptée au mode laptop et tablette.

## Structure

```
laptop-tablette/
├── config/              # Configuration Waybar et watch_tablet
│   ├── config           # Config waybar défaut (laptop)
│   ├── config-tablet    # Config tablet (ancien)
│   ├── config-tablet-top    # Config waybar haut (tablette)
│   ├── config-tablet-bot    # Config waybar bas (tablette)
│   └── watch_tablet.yml # Daemon de détection mode tablette/laptop
├── waybar/
│   ├── modules/         # Modules Waybar personnalisés
│   │   ├── Modules
│   │   ├── ModulesTablet
│   │   ├── ModulesWorkspaces
│   │   ├── ModulesCustom
│   │   ├── ModulesGroups
│   │   └── UserModules
│   └── style/           # Thèmes CSS Waybar
│       ├── style.css         # Thème laptop (défaut)
│       ├── tablet.css        # Thème tablet (107% font-size)
│       └── [autres thèmes]
├── bin/                 # Scripts utilitaires
│   ├── tablet_util.sh   # Détecteur mode tablette, configure layouts
│   └── Hyprsunset.sh    # Gestion couleur écran (filtre bleu)
└── README.md           # Ce fichier
```

## Installation

### 1. Copie les fichiers
```bash
# Waybar config
cp config/* ~/.config/waybar/
cp waybar/modules/* ~/.config/waybar/
cp waybar/style/*.css ~/.config/waybar/style/

# Scripts
cp bin/tablet_util.sh ~/bin/
cp bin/Hyprsunset.sh ~/.config/hypr/scripts/

# Daemon tablet detection
cp config/watch_tablet.yml ~/.config/
```

### 2. Configure le daemon
```bash
# Assure que watch_tablet est lancé au startup
ruby /home/nomad/bin/watch_tablet
```

## Modes

### Mode LAPTOP
- Une waybar simple en haut
- Thème Dark Latte-Wallust (97% font)
- Tous les modules par défaut

### Mode TABLETTE
**Barre du haut (bar-0)**
- Heure & Météo (centre)
- Brightness +/- avec valeur
- Volume +/- avec valeur
- Hyprsunset toggle (gestion couleur écran)
- Power button
- Thème tablet (107% font-size, touch-friendly)

**Barre du bas (bar-1)**
- Sélecteur de workspaces (centre)
- File Manager (lancement)
- Firefox (lancement)

## Détection automatique

Le script `watch_tablet` détecte le mode basé sur:
- Présence écran U4320Q (mode secondaire)
- Clavier Bluetooth/USB (mode avec clavier)
- Pas d'écran/clavier = mode tablette pur

Actions au changement de mode:
- Relance Waybar avec la bonne config
- Lance/tue Squeekboard (clavier virtuel)
- Lance Lisgd (gestes tactiles)
- Lance Rot8 (rotation écran)
- Active/désactive Hyprsunset

## Dépendances

- Hyprland (window manager)
- Waybar (bar)
- Hyprsunset (gestion couleur écran)
- Squeekboard (clavier virtuel tablette)
- Lisgd (gestes tactiles)
- Rot8 (rotation automatique écran)
- Ruby (pour watch_tablet daemon)

## Configuration personnalisée

### Modifier les modules
- Édite `waybar/modules/Modules*` pour ajouter/retirer des modules

### Modifier les styles
- Édite `waybar/style/tablet.css` pour changements d'apparence
- Change `font-size` pour agrandir/réduire

### Modifier les raccourcis
- Les scripts `on-click` sont dans les fichiers Modules
- Ex: `pactl set-sink-volume` pour volume

## Troubleshooting

### Waybar ne lance pas en mode tablette
1. Vérifie que tablet.css existe et est valide
2. Check les logs: `journalctl -u waybar`
3. Lance manuellement: `bash ~/bin/tablet_util.sh tablette-secondaire`

### Icons rognes
- Augmente le `min-width` dans le CSS
- Vérifie la taille de font (107% pour tablet)

### Touchscreen ne répond pas
- Vérifie que Lisgd et Squeekboard sont lancés
- Check que l'appareil est bien détecté

