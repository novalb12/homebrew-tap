# novalb12's Homebrew tap

## SnipToolsMac

A snipping tool for the Mac, inspired by the one on Windows:
[novalb12/SnipToolsMac](https://github.com/novalb12/SnipToolsMac).

```sh
brew install novalb12/tap/sniptoolsmac && sniptoolsmac
```

Homebrew builds the app from source on your Mac, so there's no download for macOS to block and no
Apple account involved. `sniptoolsmac` opens it, and the first time it adds itself to Applications.
It needs macOS 15 or later.

If you installed SnipToolsMac with `./install.sh` before, run `./uninstall.sh` in that folder first.

| To | Run |
|---|---|
| Open it | `sniptoolsmac` |
| Update | `brew upgrade sniptoolsmac`, then quit SnipToolsMac and run `sniptoolsmac` |
| Remove it, with its login item, permissions and settings | `sniptoolsmac-uninstall` |
