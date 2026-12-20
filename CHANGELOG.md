# Changelog

## 1.5.1

- The "Hide the interface" and "Double shot" options now explain that you will briefly see the interface disappear when the shot is taken.
- With these options, the shot now waits while you are typing or using a window that hiding the interface would close (merchant, bank, mail, trade...).
- Debug mode now says when a screenshot is waiting and why, and no longer accepts mistyped words silently.

## 1.5.0

- Now also works in World of Warcraft: Forever. Settings and play time are separate from Retail. It has only been very lightly tested there, so please report any problem.

## 1.4.3

- The countdown now starts again right after each screenshot. Before, up to almost 6 hours of play could pass between two screenshots with the default settings.
- New "Shortest gap" setting (1 hour by default), next to the "Longest gap" (3 hours by default, formerly "Window length"). Also available as `/candid min 1`.
- Changing these settings no longer resets the play time already counted.
- New debug mode: `/candid debug on` shows when the next screenshot comes, and `/candid debug next` moves it to one minute of play from now.
- Fixed the line breaks in some of the help texts.

## 1.4.2

- Fixed the double shot: the screenshot without the interface often overwrote the one with it.
