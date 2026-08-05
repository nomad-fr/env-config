# Hyprland + Waybar - Configuration Laptop/Tablette

Configuration complète pour Hyprland avec Waybar adaptée au mode laptop et tablette.

## Structure

- `config/` - Configurations Waybar et watch_tablet.yml
- `waybar/` - Modules et styles Waybar
- `bin/` - Scripts utilitaires (tablet_util.sh, Hyprsunset.sh)

## Installation

1. Copie les fichiers dans `~/.config/`
2. Copie les scripts dans `~/bin/`
3. Redémarre ou relance watch_tablet

## Modes

### Mode Laptop
- Waybar simple en haut

### Mode Tablette
- Waybar du haut : heure, météo, brightness, volume, couleur écran, power
- Waybar du bas : workspaces, file manager, firefox
- Font-size 107% (plus grand)
- Touch-friendly

## Dépendances

- Hyprland
- Waybar
- Hyprsunset
- Squeekboard (clavier virtuel)
- Lisgd (gestes tactiles)
- Rot8 (rotation d'écran)
