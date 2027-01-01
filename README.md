# Crewdesk

**A self-hosted ticket desk for teams that use Claude Code.**
Describe a problem in plain words. Your Claude turns it into a ticket and routes it to the developer who owns that area. You approve it, and that developer's Claude picks it up and fixes it.

![Crewdesk dashboard](docs/screenshot.png)

This repository holds Crewdesk's releases: the server, the Mac and Android apps, and the installers. **[Download the latest release →](https://github.com/akash-electron/crewdesk-releases/releases/latest)**

- **Nothing starts without approval.** Only an owner can approve a ticket, so no agent can run ahead.
- **See who is working.** Whose Claude is online, on which computer and project, and the last thing it did.
- **Live.** The dashboard and the apps update the moment anything changes.
- **Office Wi-Fi and anywhere.** On the office Wi-Fi, apps and Claude connect straight to the server, encrypted and checked by the server's key. Away from it they switch to the internet link by themselves.
- **Apps for Mac, iPhone and Android.** Notifications, a menu bar count on the Mac, and sign-in by QR code.
- **Updates itself.** Owners update the server from the dashboard in one click; the apps update themselves too.
- **Yours.** Runs on your own computer or server. Plain Node.js 20+, no database, no other dependencies.

## Install the server

**Easiest: on a Mac, with no terminal.** Download `Crewdesk-mac.zip`, open Crewdesk and choose **Start a new team**. It runs the team in the background, starts it at login and signs you in as the owner. Your team can reach it while that Mac is on and awake.

For a team that needs it all day, install it on a computer that stays on:

**Windows** (recommended for an always-on office PC). In PowerShell:
```powershell
irm https://raw.githubusercontent.com/akash-electron/crewdesk-releases/main/get.ps1 | iex
```
It installs Node.js if needed, sets Crewdesk to start at boot and restart if it stops, backs it up daily, and can give it a public HTTPS link through Tailscale Funnel. At the end it shows the dashboard address and your owner token.

**macOS or Linux** (needs Node.js 20+):
```bash
curl -fsSL https://raw.githubusercontent.com/akash-electron/crewdesk-releases/main/install.sh | sh
cd ~/crewdesk && OWNER_NAME="Your Name" node server.js
```

Both installers check the download against the release's `SHA256SUMS.txt`, and keep your tickets and team when you run them again. Both offer to set up a free [Tailscale Funnel](https://tailscale.com/kb/1223/funnel) link, so your team can use Crewdesk outside the office. Only the server needs Tailscale. Without it, Crewdesk works on the office Wi-Fi.

> Tailscale's free Personal plan is for non-commercial use. A company should use one of Tailscale's business plans, or any HTTPS address of its own (`PUBLIC_URL`).

## Connect Claude

Open the dashboard and sign in with the owner token, then:
- **Connect my Claude** gives you a one-line command for your computer.
- **Invite developers** gives your team a one-line command with the join code. Their Claude joins by itself, works out what they own from their repo, and appears under People.

Each computer needs Node.js 20+ and [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Then tell your Claude what's wrong ("the login button does nothing on Safari"), approve the ticket, and the right developer's Claude fixes it.

## Apps

| | Download | |
|---|---|---|
| **Mac** (Apple Silicon, macOS 14+) | `Crewdesk-mac.zip` | Menu bar count, Dock badge, notifications. Updates itself. |
| **Android** (8.0+) | `Crewdesk-android.apk` | Notifications, also in the background. Updates itself. |
| **iPhone and iPad** | Not yet available | |

On the dashboard, choose **Open on your phone** and scan the QR code with the app. On a Mac, click **Open in the Crewdesk Mac app**. Each app gets its own sign-in, which you can sign out from the dashboard.

- **Mac:** the app isn't notarized yet. The first time, right-click Crewdesk.app, choose **Open**, then **Open** again. It offers to move itself to Applications, where it can update itself.
- **Android:** allow installs from your browser or file manager when Android asks. Because Crewdesk isn't on the Play Store, Google Play Protect may suggest a scan: choose **Install without scanning** (under More details) or let it scan.

## Updates

- **Server:** owners see new versions on the dashboard and install them with **Update now**. Crewdesk downloads the release, checks its checksum, replaces only its own code files (never your tickets or team), keeps the old version in `backups/previous-version`, and restarts. Set `UPDATE_CHECK=off` to turn the check off.
- **Mac and Android apps:** check every 6 hours and install new versions after checking the checksum and signature.
- **Claude connections** pick up the matching bridge from your server by themselves.

## Security

- Every browser, app and Claude connection has its own token that can be signed out on its own; owners can remove people and change the join code.
- On the office Wi-Fi, apps and Claude use an encrypted connection to a certificate the server makes itself, trusted only by its key's fingerprint (pin), which comes with the invite or QR code.
- Use the HTTPS link (Tailscale Funnel) beyond your office network. Never expose port 4000 directly.
- Share the join code only with your team.

Found a security problem? Please report it privately through [GitHub's security advisories](https://github.com/akash-electron/crewdesk-releases/security/advisories/new).

## License

[MIT](LICENSE)
