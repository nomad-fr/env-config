# Dépendances du Projet

Ce projet dépend fortement du repo parent :

## `/home/nomad/VersionControl/GitHub/Debian-Hyprland`

La configuration Hyprland est basée sur les fichiers de base de Debian-Hyprland :

### Fichiers hérités
- `UserConfigs/` - Configurations personnalisées Hyprland
- `scripts/` - Scripts utilitaires Hyprland
- `animations/` - Fichiers d'animation Hyprland
- `wallust/` - Thème de couleur (wallust-hyprland.conf)
- `Monitor_Profiles/` - Profils écrans
- `hypridle.conf` - Configuration veille Hyprland
- `hyprlock*.conf` - Configurations verrouillage écran

### Fichiers modifiés dans ce repo

#### `laptop-tablette/hypr/wallust/wallust-hyprland.conf`
- Modification couleur bordures inactives : `rgb(DE2A0B)` → `rgb(2D2D2D)` (gris foncé)
- À copier dans `~/.config/hypr/wallust/`

#### `laptop-tablette/config/watch_tablet.yml`
- Configuration détection mode tablette/laptop
- Fichier personnalisé, ne vient pas de Debian-Hyprland

#### `laptop-tablette/waybar/`
- Configs et modules Waybar pour laptop et tablette
- Fichiers spécifiques à cette configuration

## Structure de base

```
~/.config/hypr/
├── hyprland.conf           (de Debian-Hyprland)
├── UserConfigs/            (de Debian-Hyprland + perso)
├── wallust/
│   └── wallust-hyprland.conf  (MODIFIÉ : bordures inactives gris)
├── scripts/                (de Debian-Hyprland + perso)
└── animations/             (de Debian-Hyprland)

~/.config/waybar/
└── [fichiers de ce repo]

~/.config/
└── watch_tablet.yml        (de ce repo)
```

## Installation recommandée

1. Clone/sync Debian-Hyprland en premier
2. Copie les fichiers de ce repo par-dessus
3. La personnalisation sera appliquée

## Maintenance

- Les changements à Debian-Hyprland peuvent affecter cette config
- Surveiller les mises à jour de `UserConfigs/` et `wallust/`
- Les fichiers de ce repo overrident les fichiers de base si homonymes
