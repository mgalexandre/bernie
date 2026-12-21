<p align="center">
  <img src="assets/bernie.svg" width="300" alt="Bernie: a browser window in sunglasses and a Hawaiian shirt, propped up by a broom, waving because someone is pulling a string">
</p>

<h1 align="center">bernie</h1>

Keeps a copy of Arc running on the up-to-date browser engine that ships with Dia.

Named after *Weekend at Bernie's*, for reasons that will become obvious.

> **Status: experimental.** Tested on 21 December 2026, the day *before* Arc's shutdown. Whether it still works after the shutdown is **not known yet**.

Unofficial, and not affiliated with or endorsed by The Browser Company. Arc and Dia are their trademarks and their proprietary software. This repo contains a script and no browser code. Read their terms and decide for yourself whether modifying your copy is acceptable. Don't redistribute the app it builds.

## Before you start

- **You need your own Arc installer.** This repo does not host or link to one.
- **You probably need to be signed in to Arc already.** Arc asks for an account at launch, new accounts are closed, and existing ones are due to be deactivated on 22 December 2026. This script does not get around that.
- **Export your data anyway.** In Arc: Settings > Advanced > Export Data.
- Apple Silicon Mac, Xcode command line tools (`xcode-select --install`), 5 GB free.

## Use

```sh
./bernie setup ~/Downloads/Arc.dmg
```

This backs up your Arc profile, downloads Dia from its official site (about 840 MB), builds the app and puts it in `/Applications`. If you already have Arc there, rename it first.

| Command | What it does |
|---|---|
| `bernie update` | Fetches the latest Dia and rebuilds on its engine |
| `bernie rollback` | Returns to the previous build |
| `bernie banner off` | Hides the farewell banner (`on` shows it again) |
| `bernie backup` / `restore <name>` | Copies your profile / puts a copy back |
| `bernie status` | Shows versions and backups |
| `bernie uninstall` | Removes the app and leaves your profile alone |

If Arc offers to update itself, decline: that can replace the build.

Everything is stored in `~/.bernie`. **Backups contain your cookies and session, so never share that folder.**

## How it works

Arc and Dia are both built on a framework called ArcCore, which wraps Chromium. The script takes Arc, replaces its ArcCore with Dia's, and changes nothing else.

Arc is deliberately not re-signed. Re-signing removes its iCloud entitlement, and Arc then crashes at launch. Dia's framework carries the same vendor's signature, and macOS accepted it next to Arc's original executable in our tests. The app's outer seal no longer matches, so a future macOS may refuse to open it.

Before building, the script checks that:

- both downloads are signed by the vendor
- your Arc installer and Dia's ArcCore are versions listed in `tested.txt`
- Dia's ArcCore still has every symbol Arc links to

If a check fails, it stops and keeps your current build.

## Limits

- **Security.** Dia's updates can bring Chromium fixes. Arc's own code gets none. Don't treat this as equal to a maintained browser.
- **It will stop working one day.** Once Dia's ArcCore drifts too far from what Arc expects, you can stay on an old build, but that means an old Chromium.
- **Matching symbols don't prove everything works.** A feature can still break or crash.
- **Sync and accounts** depend on servers this project has no control over.

## Testing a new version

When Dia ships a new ArcCore, `bernie update` stops with "has not been tested". To try it:

```sh
./bernie build --untested
```

If it opens, loads pages, plays video and runs an extension, open a pull request adding the version to `tested.txt`.

Run the script's own tests with `tests/run.zsh [Arc.dmg Dia.dmg]`. They use a throwaway profile.

## License

MIT, for the script in this repo only. It does not cover Arc or Dia.
