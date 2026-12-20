# MVP SENSI — Android / Termux local panel

## What this build contains
- Red / black UI styled to match the supplied MVP Sensi banner.
- Activate Sensi panel action (activates the panel session only; it does not alter game sensitivity or Android system settings).
- Optimize Phone, Game Boost, Make My Game Sharp, Network Info, and Clean Tool Cache actions.
- Phone information where Android/Termux permits access: model, manufacturer, Android/SDK, architecture, RAM, storage, local IP, display size and density, and kernel. Battery percentage is intentionally omitted.
- Local server on port 444 and password prompt.

## Owner setup
1. In Termux: `pkg update && pkg install -y python curl unzip coreutils`
2. In the extracted project folder: `bash configure-password.sh`
3. Upload the complete project contents to the configured GitHub repository's `main` branch, including generated `access.sha256`. Never upload the plain-text password.
4. Install on a phone using the command below.

## Install
`curl -fsSL https://raw.githubusercontent.com/mvpx444-ops/Mvp-Sensi-Tool/main/install.sh | bash`

Then run `mvp-sensi` in Termux whenever you want to start it. The launcher prints the current Wi-Fi IP and opens the panel when possible.

## Address
On the same phone: `http://127.0.0.1:444`
On another device on the same trusted Wi-Fi: `http://PHONE_WIFI_IP:444` (example `http://192.168.1.5:444`). The `:444` is a port, not a dot-separated IP octet. The phone and other device must be on the same LAN; the IP can change when reconnecting.

## Security
This is HTTP on a local network, not encrypted. Use only on a trusted private Wi-Fi network. Do not expose port 444 to the public internet. The shared password gate is basic access control, not strong per-user licensing; a public GitHub repository is not a secure place to host private user credentials or a real licensing secret.

## Limits
The panel can display only information readable by Termux/Android. The actions are safe diagnostics, guidance, and cleanup of the tool's own temporary cache. They do not modify protected Android settings, another app's private data, touch sampling, CPU/GPU clocks, or game files. The `Activate Sensi` button activates the panel session only; it does not apply an in-game sensitivity configuration. Add actual file processing only after reviewing the supplied processing files and confirming what each operation does.
