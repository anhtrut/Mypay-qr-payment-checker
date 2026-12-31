# Installation

## One command (recommended)

Windows (PowerShell):

```powershell
irm https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.ps1 | iex
```

Prefer not to type a command on Windows? Download [Mypay-Setup.cmd](https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/Mypay-Setup.cmd) and double-click it; it runs the same command. Windows may warn about a file from the internet: choose **More info** → **Run anyway**, or **Run**.

macOS, Linux:

```bash
curl -fsSL https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.sh | sh
```

The script asks which version you want:

|                                | App                                                       | Docker |
| ------------------------------ | --------------------------------------------------------- | ------ |
| You need                       | Nothing                                                   | [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows, macOS) or Docker Engine with Compose 2.24 or later (Linux), already running |
| MB Bank, ACB and Techcombank   | Use the Chrome, Chromium or Edge on your computer         | Use the browser in the image |
| Memory when idle               | About 20 MB                                               | About 10 MB, plus Docker itself |

Both are always on: Mypay starts with your computer and again if it stops. On Windows and macOS that means when you log in. A sleeping computer cannot see payments. On Windows and macOS the app version keeps the computer from going to sleep by itself (the screen still turns off; `KEEP_AWAKE=false` undoes this). Closing the lid of a laptop still puts it to sleep, and with Docker or a Linux desktop you have to turn off sleep yourself.

The script puts Mypay in a `mypay` folder in your home directory, starts it, then prints the dashboard address and password. Run the same command again to update; if the new version of the app does not start, the one before it comes back. To install somewhere else, set `MYPAY_DIR` first. To skip the question, set `MYPAY_MODE` to `app` or `docker`. On Linux as root, choose Docker or log in with a normal account: the script does not install the app as root unless you set `MYPAY_MODE=app`, because Chrome has no sandbox there. You can read the scripts before running them: [install.ps1](../scripts/install.ps1), [install.sh](../scripts/install.sh).

On Windows Server 2012 R2 and earlier Windows versions, the installer selects the separate `mypay-win2012r2-x64.exe` release asset. This binary uses Rust's [`x86_64-win7-windows-msvc` target](https://doc.rust-lang.org/rustc/platform-support/win7-windows-msvc.html), which is Tier 3 and does not have the same project-level guarantees as higher-tier targets. The target page notes that its maintainer tests it nightly on private infrastructure. The fork's CI checks that this app compiles, but runtime behavior has not been verified on Server 2012 R2. Windows Server 2012 R2 is out of security support, and Chrome 109 was the last supported Chrome version for it. Prefer a supported server OS for real financial-account access. The Windows app starts at the account's logon and is managed by Task Scheduler, so after a reboot that account must log in before Mypay starts.

It also adds a **Mypay** icon that opens the dashboard in a window of its own, through Chrome or Edge, or in your default browser if you have neither. The icon is on the desktop and in the Start menu (Windows), in the Applications folder of your home directory (macOS), or among your applications (Linux with a screen). Mypay runs in the background, so you can close that window at any time.

Mypay uses port 3001. If another program already uses it during the first installation, the script takes the next free port and writes it to `.env`. To choose another port later, change `PORT` there and run the install command again, which also updates the icon. Remember to change the address in your website too.

![The Mypay login page](images/login.png)

## From source

### With Docker

1. Get the source code (**Code → Download ZIP** on GitHub, or `git clone`) and open a terminal in that folder.
2. Run:

   ```bash
   docker compose up -d --build
   ```

   The first build can take several minutes.

3. Read the dashboard password from the `ADMIN_PASSWORD` line:

   ```bash
   docker compose exec app cat config/mypay.env
   ```

4. Open <http://localhost:3001> and log in.

### Building it yourself

To run Mypay without Docker you need:

- Rust stable
- CMake, a C/C++ compiler and `clang` (`libclang`)
- On Windows, also [NASM](https://www.nasm.us/)
- Chrome, Chromium or Edge, if you use MB Bank, ACB or Techcombank

```bash
cp .env.example .env
cargo run --release
```

Open <http://localhost:3001> and log in. The dashboard password is in `config/mypay.env`. For every setting, see [config.example.yml](../config/config.example.yml).

To keep it running without a terminal, stop it and run `cargo run --release -- install`.

## Data and everyday commands

Your data is in the `mypay` folder: `config/` (`config.yml`, `mypay.env`, `mypay.db`) and `.browser-data/`. Keep both private: they hold passwords, transaction history and bank sessions. Run the commands below in that folder.

If other people also have an account on this computer, use Docker for MB Bank, ACB and Techcombank. Without Docker, their programs can reach the Chrome that Mypay controls while it is open.

### Encrypted passwords

Mypay encrypts the bank logins, tokens and proxy passwords in `config.yml` when it starts and whenever you save on the dashboard. Someone who only gets a copy of that file cannot read them. The key is somewhere else:

| Where Mypay runs | The key |
| ---------------- | ------- |
| App on Windows   | `config/config.key`, which only your Windows account on this computer can open |
| App on macOS     | In your keychain, under the name Mypay |
| App on Linux     | `~/.config/mypay/config.key` |
| Docker           | `.browser-data/config.key` |

- **Docker:** a backup that holds both `config/` and `.browser-data/` also holds the key. Keep the two apart, or set `MYPAY_KEY_FILE` to a file in another folder that you mount into the container. That folder must stay when the container is replaced.
- **Lost key:** Mypay does not start and says which value it cannot read. Put the key back, or write the passwords and tokens in `config.yml` again.
- **Another computer, an earlier version, or a change between app and Docker:** first write the passwords as plain text again. Stop the app with `./mypay uninstall`, then run `./mypay decrypt-config`. With Docker, run `docker compose down`, then `docker compose run --rm app mypay decrypt-config`. The next start encrypts them again. Version 0.2.3 and earlier do not start with an encrypted file.

### App

| Task                                       | Command               |
| ------------------------------------------ | --------------------- |
| Apply changes made in `config/` or `.env`  | `./mypay install`     |
| Turn it off, and no longer start by itself | `./mypay uninstall`   |
| Turn it on again                           | `./mypay install`     |

The log is in `mypay.log`. `uninstall` keeps your data; delete the folder and the Mypay icon to remove everything. Mypay registers itself with systemd (Linux), launchd (macOS) or the Task Scheduler (Windows), without administrator rights. On Linux, run it without `sudo` in a folder of your own account. If it says that it stops when you log out, run the `sudo loginctl enable-linger` command it shows. Linux without systemd is not supported by `install`. It only reads settings from `.env` and `config/`, not from the variables of your terminal.

### Docker

| Task                                          | Command                                       |
| --------------------------------------------- | --------------------------------------------- |
| Read the log                                  | `docker compose logs -f app`                  |
| Apply changes made in `config/`               | `docker compose restart app`                  |
| Apply changes made in `.env`                  | `docker compose up -d`                        |
| Turn it off, and no longer start by itself    | `docker compose down`                         |

After changing the source code, run `docker compose up -d --build` to use it.

In the container Mypay runs as a normal user, not as root: the owner of the `config` folder, or user 10001 if that is root. On Linux, the files in `config/` then belong to that user, so you may need `sudo` to edit them.

On Windows and macOS the script also makes Docker Desktop start when you log in. To undo that, turn off **Docker Desktop for Mypay** in Task Manager > Startup apps, or on macOS delete `~/Library/LaunchAgents/io.github.namhuynh208.mypay.docker.plist`.

## Try it before connecting a bank

On the dashboard, press **Try it** in the **Get started** box, or turn on **Simulator** in **Settings**. Then create a fake transaction on the **Transactions** page.

Turn the simulator off again before selling for real.

## Let another machine reach Mypay

Most websites do not need this. Mypay calls your website when money arrives, so a website anywhere can use [webhooks only](api.md#when-your-website-cannot-reach-mypay). You need it to call the API from another machine, or to open the dashboard away from home.

Mypay only listens on the machine it runs on (`MYPAY_HOST` changes that). If your website is hosted elsewhere, expose Mypay over HTTPS with Cloudflare Tunnel or a reverse proxy such as Caddy or Nginx. Do not open port 3001 to the internet: the password and tokens would travel over unencrypted HTTP. The proxy must pass on the `Host` header or send `X-Forwarded-Host`; Cloudflare Tunnel and Caddy do so by themselves, Nginx needs `proxy_set_header Host $host;`.

For stronger protection, use [Cloudflare Access instead of the password](dashboard.md#cloudflare-access-instead-of-the-password).
