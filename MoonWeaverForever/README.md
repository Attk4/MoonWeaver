# MoonWeaver Forever

<img src="https://raw.githubusercontent.com/Attk4/MoonWeaver-Forever/main/assets/moonweaver-logo.png" alt="MoonWeaver Forever logo" width="256">

A small Mooncloth reminder and moonwell waypoint addon for World of Warcraft: Forever (interface 16001). No dependencies.

## Install

Copy the `MoonWeaverForever` folder to `World of Warcraft\_forever_\Interface\AddOns\MoonWeaverForever`, then restart the game or `/reload`.

MoonWeaver Forever displays a setup message once per character. If upgrading from the earlier `MoonWeaver` folder, remove that old folder to avoid loading both copies; this renamed addon starts with fresh settings. Open your own Tailoring window once on each character that knows Mooncloth so the addon can read the recipe and its cooldown. Forever may not supply reliable recipe data before the profession window is opened. During the last hour of the cooldown, MoonWeaver Forever warns you in chat and on screen with a sound if you have fewer than two Felcloth in your bags. It checks again when you log in or reload during that hour, and if you later run short. The warning appears once per session and cooldown. When its cooldown is ready, MoonWeaver Forever shows a draggable button and announces it in chat with a sound. Click the button to set a native waypoint to the closest listed moonwell. `/mw` shows status, `/mw well` sets a waypoint at any time, `/mw test` runs a 25-second simulated alert test without changing your cooldown or items, and `/mw reset` resets the button position. The test simulates missing Felcloth, alerts immediately, then shows the ready alert after about 15 seconds.

Ready means the recipe cooldown has elapsed, not that every crafting condition is met. You still need two Felcloth and must stand near a moonwell. The tooltip and status show Felcloth in your bags. The addon tracks the currently logged-in character, and the saved cooldown is refreshed whenever you open your own Tailoring window. Saved data is local to this game account and computer; if you craft elsewhere, open Tailoring here to synchronize it. A completed Mooncloth cast starts the 95-hour timer; a positive recipe cooldown replaces that estimate when Tailoring is scanned. If Forever temporarily reports no cooldown while a saved timer is still running, MoonWeaver Forever keeps the saved timer to avoid a false ready alert.

Nearest means straight-line distance among the listed locations on your current continent, not travel time. Sources disagree whether the Darnassus Temple of the Moon works for Mooncloth; it remains listed but needs an in-game check. The list is incomplete, coordinates are approximate, and hostile creatures or guards may be present. Alliance-controlled locations are excluded for Horde; other dangerous locations remain possible. No cross-continent route is inferred. Existing user waypoints are replaced when you click the button.

## References

- [WoW Forever moonwell locations](https://www.method.gg/wow-forever/how-to-obtain-the-mooncloth-recipe-and-moonwell-locations-in-wow-forever)
- [Additional moonwell locations and 95-hour cooldown](https://www.wofwforever.com/en/guides/wow-forever-mooncloth/)
- [Forever moonwell access and locations](https://conquestcapped.com/guides/wow-forever/moonwell-locations/)
- [Thalanaar map and moonwell](https://wowforever.gg/en/atlas/knowledge/places/thalanaar-lp-thalanaar/)
- [Forever map API](https://wowaddons.gg/forever-api/C_Map)

## Validation

Automated tests using simulated WoW APIs cover cooldown tracking, reminders, linked profession windows, waypoint selection, and migration from the experimental version. These tests cannot establish actual client behavior. In-game verification is still needed for the ready transition, the one-hour warning, and waypoint placement in multiple zones.

## License

MoonWeaver Forever is released under the [MIT License](LICENSE).

## Publishing

The GitHub Actions workflow uses the BigWigs packager. Run it manually to check packaging without uploading. A pushed `v` version tag first verifies the archive, then publishes to CurseForge, Wago and GitHub. Set repository variables `CURSE_PROJECT_ID` and `WAGO_PROJECT_ID`, and repository secrets `CF_API_TOKEN` and `WAGO_API_TOKEN`, after creating the projects. The tag must match the version in the TOC. Publishing stops if either project's configuration is missing.
