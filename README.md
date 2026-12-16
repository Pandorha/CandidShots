# CandidShots

World of Warcraft (Retail) addon that takes **one** random screenshot every few hours of play, to capture everyday moments you'd never think to save.

- One screenshot per window of play time (3 hours by default), at a random moment inside the window.
- By default the screenshot can also happen while you are AFK. With the "Pause while AFK" option (`/candid afk off`), time spent AFK does not count and no screenshot is taken while AFK.
- No screenshot on a loading screen, during a cinematic, or while a menu or a full-screen window is open.
- Can hide the interface for the shot (off by default: `/candid ui on`).

## Install

1. Download `CandidShots-vX.Y.Z.zip` from the [latest release](https://github.com/Pandorha/CandidShots/releases/latest) (not the green "Code" button).
2. Unzip it into `World of Warcraft\_retail_\Interface\AddOns`. You get a `CandidShots` folder, ready to use.
3. Restart the game.

## Commands

| Command | Effect |
| --- | --- |
| `/candid` | Show the settings and the help |
| `/candid help` | Show only the help (`/candid aide` in French) |
| `/candid window 3` | One screenshot every 3 hours of play (0.5 to 24) |
| `/candid ui on` / `off` | Hide the interface during the shot, or not |
| `/candid double on` / `off` | Two shots in a row: one with the interface, one without (off by default) |
| `/candid afk on` / `off` | Allow the shot while AFK (on by default), or pause while AFK (`/candid afk oui` / `non` in French) |
| `/candid on` / `off` | Turn the addon on or off |
| `/candid test` | Take a screenshot now, to check that it works |
| `/candid options` | Open the settings window (also in Options > AddOns > CandidShots) |
| `/candid icon on` / `off` | Show or hide the minimap icon (`/candid icone` in French) |

French commands also work: `/candid fenetre 3`, `/candid interface oui`.

Settings are saved account-wide in `CandidShotsDB`.

CandidShots also shows in display bars that read LibDataBroker (Bazooka, Titan Panel, ChocolateBar...) and as a minimap icon: left click opens the settings, right click takes a test screenshot.

CandidShots is released under the MIT license (see `LICENSE`). Embedded libraries, by their own authors and under their own terms: LibStub, CallbackHandler-1.0, LibDataBroker-1.1, LibDBIcon-1.0.

---

## En français

Addon qui prend **une seule** capture d'écran à un moment au hasard dans chaque fenêtre de quelques heures de jeu (3 heures par défaut), pour garder les moments ordinaires qu'on ne pense jamais à sauvegarder. Par défaut la capture peut aussi se faire quand vous êtes absent (AFK) ; l'option « Pause pendant l'absence (AFK) » (ou `/candid afk non`) arrête le décompte et les captures pendant l'AFK. Rien n'est pris sur un écran de chargement, pendant une cinématique ou quand un menu ou une fenêtre plein écran est ouvert. L'interface reste visible par défaut, et peut être cachée avec `/candid interface oui`.

**Installation :** téléchargez `CandidShots-vX.Y.Z.zip` dans la [dernière version](https://github.com/Pandorha/CandidShots/releases/latest) (et non avec le bouton vert « Code »), dézippez-le dans `World of Warcraft\_retail_\Interface\AddOns`, puis relancez le jeu.

Tapez `/candid` en jeu pour voir les réglages.
