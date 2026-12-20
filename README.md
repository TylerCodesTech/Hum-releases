<img src="docs/readme/hum.svg" width="64" alt="Hum logo">

# Hum

Hum is a desktop editor for Symitar PowerOn. It runs on macOS, Windows and Linux.

It checks specfiles as you type, has the eDocs built in, runs specfiles in a local simulator or on a Symitar host, and keeps your work in Git.

**[Download the latest release](https://github.com/TylerCodesTech/Hum-releases/releases/latest)** or see [Install](#install) for Homebrew and first-launch notes.

<img src="docs/readme/editor.png" alt="A PowerOn specfile open in Hum, with the eDocs entry for SHARE:BALANCE shown on hover" width="100%">

## What it does

### Checks PowerOn as you type

The checker runs on every keystroke and lists what it finds in the Problems panel, for the open file or the whole folder. Each problem is marked as syntax, type, semantic or style, and many have a quick fix. Completion covers keywords, functions and `RECORD:FIELD` names. There is also a formatter.

<img src="docs/readme/checker.png" alt="The Problems panel showing an unclosed parenthesis and an unknown field" width="100%">

### eDocs

About 7,000 Symitar eDocs pages ship with the app. Hover a field or function to read its entry, or press `F1` to open the full page. `Ctrl/Cmd+K` searches commands, files and eDocs pages from one box.

<img src="docs/readme/search.png" alt="Searching for SHARE:BAL lists the matching Share record fields" width="100%">

<img src="docs/readme/edocs.png" alt="The eDocs page for the Share record's Balance field" width="100%">

### Simulator

`F5` runs the open specfile on your computer. Hum builds a set of test accounts, asks the specfile's prompts and shows the output. You can set breakpoints with `F9` and step through with `F10`, `F11` and `Shift+F11`. `.potest.json` files hold test cases that compare a run against expected output.

The simulator is a stand-in for the host. It catches mistakes early, but it is not a copy of a SYM.

<img src="docs/readme/simulator.png" alt="A batch report run in the simulator, with 230 of 250 test accounts selected" width="100%">

### Run on a Symitar host

Add your servers and SYMs under **Settings → Symitar host**, over SSH or Telnet. A **Run on host** button then appears next to the simulator's run button. It uploads the specfile, answers its prompts, runs it in a batch queue and brings back the reports.

Passwords are kept in the computer's keychain. SYMs marked Production are blocked from upload and run unless you allow them.

### Git

Git is part of the app, so there is nothing to install. Hum shows changed lines in the gutter and has diffs, commits, branches, history and a Sync button. You can sign in to GitHub or GitLab from the app to clone and open pull requests. Local history keeps earlier versions of each file you save, with or without Git.

<img src="docs/readme/git-diff.png" alt="A side by side diff of a specfile against the last commit" width="100%">

### Ask Hum

Ask Hum answers questions without an AI model. It looks things up in the eDocs, the checker and the files in your folder, and nothing leaves your computer. It can explain a specfile, find where a field is used, apply fixes that cannot change what the code means, generate simulator test cases and review how much data a batch specfile reads.

<img src="docs/readme/ask-hum.png" alt="Ask Hum answering what CAPITALIZE does, with syntax and an example" width="100%">

### AI agent (optional)

AI is off until you connect a model of your own: Anthropic, OpenAI, Ollama, LM Studio or any OpenAI-compatible endpoint. The agent reads and edits files in your folder, runs the checker and the simulator on its changes, and commits its work to a separate `hum/...` branch for you to review. `Ctrl/Cmd+I` edits the selected code in place.

Local-only mode keeps everything on local models. Member-data redaction replaces account numbers, SSNs, card numbers and contact details with placeholders before anything is sent to a cloud model.

### The rest

- Outline, records and fields browser, breadcrumbs, folding, Go to File and Find References.
- Tabs, split editors, pop-out windows and several projects open at once.
- Find and replace across files, snippets, and side by side file compare.
- Light and dark, following your computer if you want. Every keyboard shortcut can be changed.
- Markdown and HTML files open with a live preview.

<img src="docs/readme/dark.png" alt="Hum in dark mode with the outline of a specfile in the sidebar" width="100%">

## Install

Download the installer for your computer from the [latest release](https://github.com/TylerCodesTech/Hum-releases/releases/latest).

| Computer | File |
| --- | --- |
| Mac, Apple silicon or Intel | `.dmg` |
| Windows 10 or 11 | `-setup.exe`, or `.msi` for managed installs |
| Linux | `.AppImage` for any distribution, `.deb` for Debian and Ubuntu, `.rpm` for Fedora and RHEL |

Hum updates itself after that. To check by hand, open **Settings → About** and choose **Check now**.

### Homebrew on a Mac

```sh
brew tap tylercodestech/hum https://github.com/TylerCodesTech/Hum-releases
brew install --cask hum
```

Installing this way also skips the macOS warning described below. To remove Hum: `brew uninstall --cask hum`.

### First launch

Hum is not signed with an Apple or Microsoft certificate yet, so each system asks you to confirm once.

- **macOS:** open Hum, dismiss the warning, then open **System Settings → Privacy & Security** and choose **Open Anyway**.
- **Windows:** on the "Windows protected your PC" screen, choose **More info**, then **Run anyway**.

## Hum Server

Hum Server is Hum in a browser. It runs in a container on a NAS or server of your own, and you and your coworkers open it at an address you choose. Projects stay on that machine.

Each person signs in with their own account and has their own workspaces, saved keys and settings. Owners invite people and can share folders with everyone. Hum Server updates itself.

The [install guide](docs/server/README.md) covers TrueNAS with a Cloudflare tunnel. The image is `ghcr.io/tylercodestech/hum-server`.

## Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Search commands, files and eDocs | `Ctrl/Cmd+K` |
| eDocs page for the word at the cursor | `F1` |
| Run in the simulator | `F5` |
| Toggle a breakpoint | `F9` |
| Step over, into, out | `F10`, `F11`, `Shift+F11` |
| Inline AI edit | `Ctrl/Cmd+I` |

Change any of these in **Settings → Keyboard shortcuts**.

## Help and feedback

**Help** inside the app has a guide to each feature and short demos of the commands. To report a problem or suggest something, open an [issue](https://github.com/TylerCodesTech/Hum-releases/issues).

Every version and its release notes are on the [Releases](https://github.com/TylerCodesTech/Hum-releases/releases) page. The source code is not public.
