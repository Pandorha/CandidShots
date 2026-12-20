# CandidShots

World of Warcraft addon (Retail and WoW Forever) that takes **one** random screenshot every few hours of play, to capture everyday moments you'd never think to save.

- After each screenshot, the next one comes at a random moment, 1 to 3 hours of play later by default. Both limits can be changed (see "Choosing the gaps"). Play time adds up from one session to the next.
- By default the screenshot can also happen while you are AFK. With the "Pause while AFK" option, time spent AFK does not count and no screenshot is taken while AFK.
- No screenshot on a loading screen, during a cinematic, or while a menu or a full-screen window is open.
- Optional: hide the interface during the shot, or take a double shot (one with the interface, one without). Either way, you briefly see the interface and any open windows disappear, then come back. The shot waits while you are in combat, typing, or using a window that hiding would close (merchant, bank, mail, trade...).
- Settings panel in Options > AddOns > CandidShots, plus `/candid` commands.
- LibDataBroker support (Bazooka, Titan Panel, ChocolateBar...) and a minimap icon: left click opens the settings, right click takes a test screenshot.
- English and French.
- WoW Forever: only very lightly tested, as the author does not play it. If something goes wrong there, please [report it](https://github.com/Pandorha/CandidShots/issues).

## Install

- **CurseForge:** install CandidShots from the CurseForge app, and updates are automatic.
- **By hand:** download `CandidShots-vX.Y.Z.zip` from the [latest release](https://github.com/Pandorha/CandidShots/releases/latest) (not the green "Code" button), unzip it into `World of Warcraft\_retail_\Interface\AddOns` (`_forever_` instead of `_retail_` for WoW Forever), then restart the game.

## Commands

`/candidshots` also works in place of `/candid`.

| Command | Effect |
| --- | --- |
| `/candid` | Show the current settings and the help |
| `/candid help` | Show only the help |
| `/candid options` | Open the settings window (also in Options > AddOns > CandidShots) |
| `/candid test` | Take a screenshot now, to check that it works |
| `/candid on` / `off` | Turn the addon on or off |
| `/candid window 3` | Longest gap: at most 3 hours of play between two screenshots (0.5 to 24, e.g. `1.5`) |
| `/candid min 1` | Shortest gap: at least 1 hour of play between two screenshots (0 up to the longest gap) |
| `/candid ui on` / `off` | Hide the interface during the shot, or not (off by default) |
| `/candid double on` / `off` | Two shots in a row: one with the interface, one without (off by default) |
| `/candid afk on` / `off` | `on`: the shot can happen while AFK (default). `off`: pause while AFK |
| `/candid icon on` / `off` | Show or hide the minimap icon |
| `/candid debug on` / `off` | Show in the chat, the tooltip and the display bar when the next screenshot comes, and why it is delayed. Ends with a `/reload` or a logout |
| `/candid debug next` | Debug mode, with the next screenshot moved to one minute of play from now |

`yes` / `no` work everywhere in place of `on` / `off`. Leaving out `on` / `off` switches the setting to its other value (for example `/candid double`).

### Choosing the gaps

On average, a screenshot comes halfway between the shortest and the longest gap. With a longest gap of 3 hours:

| Shortest gap | On average | Effect |
| --- | --- | --- |
| 0 h | every 1.5 h | Impossible to guess, but two screenshots can come minutes apart |
| 1 h (default) | every 2 h | A good balance |
| 2 h | every 2.5 h | Well spread out, but easier to see coming |

Settings are saved account-wide in `CandidShotsDB`, separately for Retail and WoW Forever.

## License

CandidShots is released under the MIT license (see `LICENSE`). Embedded libraries, by their own authors and under their own terms: LibStub, CallbackHandler-1.0, LibDataBroker-1.1, LibDBIcon-1.0.

---

## En français

Addon pour World of Warcraft (Retail et WoW Forever) qui prend **une seule** capture d'écran à un moment au hasard toutes les quelques heures de jeu, pour garder les moments ordinaires qu'on ne pense jamais à sauvegarder.

- Après chaque capture, la suivante vient à un moment au hasard, entre 1 et 3 heures de jeu plus tard par défaut. Les deux limites se règlent (voir « Choisir les écarts »). Le temps de jeu s'additionne d'une session à l'autre.
- Par défaut, la capture peut aussi se faire quand vous êtes absent (AFK). Avec l'option « Pause pendant l'absence (AFK) », le temps AFK ne compte pas et aucune capture n'est prise en AFK.
- Aucune capture sur un écran de chargement, pendant une cinématique, ou quand un menu ou une fenêtre plein écran est ouvert.
- En option : cacher l'interface pendant la capture, ou faire une double capture (une avec l'interface, une sans). Dans les deux cas, vous voyez l'interface et les fenêtres ouvertes disparaître brièvement, puis revenir. La capture attend si vous êtes en combat, en train d'écrire, ou dans une fenêtre que cela fermerait (marchand, banque, courrier, échange...).
- Fenêtre de réglages dans Options > AddOns > CandidShots, et commandes `/candid`.
- Compatible LibDataBroker (Bazooka, Titan Panel, ChocolateBar...) et icône sur la minimap : clic gauche pour les réglages, clic droit pour une capture test.
- WoW Forever : très peu testé, car je n'y joue pas. En cas de problème, merci de [le signaler](https://github.com/Pandorha/CandidShots/issues).

### Installation

- **CurseForge :** installez CandidShots depuis l'appli CurseForge, les mises à jour arrivent toutes seules.
- **À la main :** téléchargez `CandidShots-vX.Y.Z.zip` dans la [dernière version](https://github.com/Pandorha/CandidShots/releases/latest) (et non avec le bouton vert « Code »), dézippez-le dans `World of Warcraft\_retail_\Interface\AddOns` (`_forever_` au lieu de `_retail_` pour WoW Forever), puis relancez le jeu.

### Commandes

`/candidshots` marche aussi, à la place de `/candid`.

| Commande | Effet |
| --- | --- |
| `/candid` | Afficher les réglages et l'aide |
| `/candid aide` | Afficher seulement l'aide |
| `/candid options` | Ouvrir la fenêtre des réglages (aussi dans Options > AddOns > CandidShots) |
| `/candid test` | Prendre une capture tout de suite, pour vérifier que tout marche |
| `/candid oui` / `non` | Activer ou désactiver l'addon |
| `/candid fenetre 3` | Écart maximum : au plus 3 heures de jeu entre deux captures (de 0.5 à 24, par ex. `1.5`) |
| `/candid min 1` | Écart minimum : au moins 1 heure de jeu entre deux captures (de 0 jusqu'à l'écart maximum) |
| `/candid interface oui` / `non` | Cacher l'interface pendant la capture, ou non (non par défaut) |
| `/candid double oui` / `non` | Deux captures d'affilée : une avec l'interface, une sans (non par défaut) |
| `/candid afk oui` / `non` | `oui` : la capture peut se faire en AFK (par défaut). `non` : pause pendant l'AFK |
| `/candid icone oui` / `non` | Afficher ou cacher l'icône de la minimap |
| `/candid debug oui` / `non` | Voir dans le chat, l'info-bulle et la barre quand vient la prochaine capture, et pourquoi elle est retardée. S'arrête avec un `/reload` ou une déconnexion |
| `/candid debug prochaine` | Mode debug, avec la prochaine capture avancée à une minute de jeu |

Les mots français (`fenetre`, `icone`, `prochaine`, `oui`, `non`) ne marchent qu'avec le jeu en français. Les commandes anglaises (`window`, `icon`, `on`, `off`, `yes`, `no`...) marchent dans toutes les langues. Sans `oui` / `non`, le réglage passe à l'autre valeur (par exemple `/candid double`).

### Choisir les écarts

En moyenne, une capture vient à mi-chemin entre l'écart minimum et l'écart maximum. Avec un écart maximum de 3 heures :

| Écart minimum | En moyenne | Effet |
| --- | --- | --- |
| 0 h | toutes les 1 h 30 | Impossible à deviner, mais deux captures peuvent se suivre à quelques minutes |
| 1 h (par défaut) | toutes les 2 h | Un bon équilibre |
| 2 h | toutes les 2 h 30 | Bien espacées, mais plus faciles à voir venir |
