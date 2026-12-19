# CandidShots

World of Warcraft (Retail) addon that takes **one** random screenshot every few hours of play, to capture everyday moments you'd never think to save.

- At least one screenshot for every window of play time (3 hours by default). After each one, the next comes at a random moment between half a window and a full window later.
- By default the screenshot can also happen while you are AFK. With the "Pause while AFK" option, time spent AFK does not count and no screenshot is taken while AFK.
- No screenshot on a loading screen, during a cinematic, or while a menu or a full-screen window is open.
- Optional: hide the interface during the shot, or take a double shot (one with the interface, one without).
- Settings panel in Options > AddOns > CandidShots, plus `/candid` commands.
- LibDataBroker support (Bazooka, Titan Panel, ChocolateBar...) and a minimap icon: left click opens the settings, right click takes a test screenshot.
- English and French.

## Install

- **CurseForge:** install CandidShots from the CurseForge app, and updates come on their own.
- **By hand:** download `CandidShots-vX.Y.Z.zip` from the [latest release](https://github.com/Pandorha/CandidShots/releases/latest) (not the green "Code" button), unzip it into `World of Warcraft\_retail_\Interface\AddOns`, then restart the game.

## Commands

`/candidshots` works too, in place of `/candid`.

| Command | Effect |
| --- | --- |
| `/candid` | Show the current settings and the help |
| `/candid help` | Show only the help |
| `/candid options` | Open the settings window (also in Options > AddOns > CandidShots) |
| `/candid test` | Take a screenshot now, to check that it works |
| `/candid on` / `off` | Turn the addon on or off |
| `/candid window 3` | At least one screenshot for every 3 hours of play (0.5 to 24, e.g. `1.5`). The count starts again |
| `/candid ui on` / `off` | Hide the interface during the shot, or not (off by default) |
| `/candid double on` / `off` | Two shots in a row: one with the interface, one without (off by default) |
| `/candid afk on` / `off` | `on`: the shot can happen while AFK (default). `off`: pause while AFK |
| `/candid icon on` / `off` | Show or hide the minimap icon |

`yes` / `no` work everywhere in place of `on` / `off`. Leaving out `on` / `off` switches the setting to its other value (for example `/candid double`).

Settings are saved account-wide in `CandidShotsDB`.

## License

CandidShots is released under the MIT license (see `LICENSE`). Embedded libraries, by their own authors and under their own terms: LibStub, CallbackHandler-1.0, LibDataBroker-1.1, LibDBIcon-1.0.

---

## En français

Addon pour World of Warcraft (Retail) qui prend **une seule** capture d'écran à un moment au hasard dans chaque fenêtre de quelques heures de jeu, pour garder les moments ordinaires qu'on ne pense jamais à sauvegarder.

- Au moins une capture par fenêtre de temps de jeu (3 heures par défaut). Après chacune, la suivante vient à un moment au hasard, entre une demi-fenêtre et une fenêtre entière plus tard.
- Par défaut, la capture peut aussi se faire quand vous êtes absent (AFK). Avec l'option « Pause pendant l'absence (AFK) », le temps AFK ne compte pas et aucune capture n'est prise en AFK.
- Aucune capture sur un écran de chargement, pendant une cinématique, ou quand un menu ou une fenêtre plein écran est ouvert.
- En option : cacher l'interface pendant la capture, ou faire une double capture (une avec l'interface, une sans).
- Fenêtre de réglages dans Options > AddOns > CandidShots, et commandes `/candid`.
- Compatible LibDataBroker (Bazooka, Titan Panel, ChocolateBar...) et icône sur la minimap : clic gauche pour les réglages, clic droit pour une capture test.

### Installation

- **CurseForge :** installez CandidShots depuis l'appli CurseForge, les mises à jour arrivent toutes seules.
- **À la main :** téléchargez `CandidShots-vX.Y.Z.zip` dans la [dernière version](https://github.com/Pandorha/CandidShots/releases/latest) (et non avec le bouton vert « Code »), dézippez-le dans `World of Warcraft\_retail_\Interface\AddOns`, puis relancez le jeu.

### Commandes

`/candidshots` marche aussi, à la place de `/candid`.

| Commande | Effet |
| --- | --- |
| `/candid` | Afficher les réglages et l'aide |
| `/candid aide` | Afficher seulement l'aide |
| `/candid options` | Ouvrir la fenêtre des réglages (aussi dans Options > AddOns > CandidShots) |
| `/candid test` | Prendre une capture tout de suite, pour vérifier que tout marche |
| `/candid oui` / `non` | Activer ou désactiver l'addon |
| `/candid fenetre 3` | Au moins une capture toutes les 3 heures de jeu (de 0.5 à 24, par ex. `1.5`). Le décompte repart de zéro |
| `/candid interface oui` / `non` | Cacher l'interface pendant la capture, ou non (non par défaut) |
| `/candid double oui` / `non` | Deux captures d'affilée : une avec l'interface, une sans (non par défaut) |
| `/candid afk oui` / `non` | `oui` : la capture peut se faire en AFK (par défaut). `non` : pause pendant l'AFK |
| `/candid icone oui` / `non` | Afficher ou cacher l'icône de la minimap |

Les mots français (`fenetre`, `icone`, `oui`, `non`) ne marchent qu'avec le jeu en français. Les commandes anglaises (`window`, `icon`, `on`, `off`, `yes`, `no`...) marchent dans toutes les langues. Sans `oui` / `non`, le réglage passe à l'autre valeur (par exemple `/candid double`).
