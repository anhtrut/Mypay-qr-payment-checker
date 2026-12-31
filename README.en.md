<div align="center">

[Tiếng Việt](README.md) | **English**

<img src="public/logo.svg" width="88" height="88" alt="">

# Mypay

**Accept Vietnamese bank transfers on your website, with no payment intermediary.**

[![CI](https://github.com/anhtrut/Mypay-qr-payment-checker/actions/workflows/ci.yml/badge.svg)](https://github.com/anhtrut/Mypay-qr-payment-checker/actions/workflows/ci.yml)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache_2.0-2563c4)](LICENSE)
[![Built with Rust](https://img.shields.io/badge/built_with-Rust-2563c4?logo=rust)](https://www.rust-lang.org)
[![Docker: amd64 and arm64](https://img.shields.io/badge/docker-amd64_%7C_arm64-2563c4?logo=docker&logoColor=white)](docs/installation.md)

[Install](#install) · [Connect your website](#connect-your-website) · [Banks](#supported-banks) · [Documentation](#documentation) · [Contributing](CONTRIBUTING.md)

</div>

Mypay is a self-hosted tool that confirms [VietQR](https://vietqr.net) transfers to your own bank account. It shows your customer a QR code, reads your own bank history to find the transfer, and tells your website through a webhook. The money goes straight to your bank account; Mypay never holds or moves it.

![Mypay dashboard in English, with sample data](docs/images/overview.png)

> [!WARNING]
> **Read this before you use it**
>
> - Mypay does not use an official bank API. A bank can change its website and break Mypay, or lock your login.
> - Using it may break your bank's terms of service. Vietcombank, for example, does not let customers enter their login details in unofficial apps. Read your bank's terms first.
> - Use it only with your own accounts. Do not run it as a service for other people: that may need a payment license. See the [disclaimer](#disclaimer).
> - Bank passwords are stored on your machine, [encrypted](docs/installation.md#encrypted-passwords) in `config/config.yml`. That protects a leaked copy of the file, not a machine that someone else controls: Mypay must be able to read the passwords, and so can they.
> - Use a secondary account that holds little money and only receives payments.

## Features

- **Ten Vietnamese banks**, each with its own [status](#supported-banks).
- **One small program.** Written in Rust with a built-in SQLite database. No Redis, no message queue, no extra services.
- **Webhooks with retries.** Deliveries are stored, tried again for about a day if they fail, and can be sent again from the dashboard.
- **Dashboard** for banks, transactions and webhooks, protected by a password created during installation (Cloudflare Access is optional). In Vietnamese by default, with English and dark mode in **Settings**.
- **Simulator** with a fake bank, so you can build and test everything before connecting a real one.
- **Telegram, Discord and email** notifications for payments and bank errors, with a daily report, set up on the dashboard.
- **MCP server**, so Claude and other AI tools can read transactions and create payment requests. By default they cannot change webhooks or turn banks on or off; [allow it on the MCP page](docs/dashboard.md#mcp-server) if you need it.
- **Embeddable** in a Node.js app, without running a server.

## Screenshots

The dashboard with sample data. Click a picture to enlarge it. Try it in your browser on the [demo page](https://namhuynh208.github.io/Mypay-qr-payment-checker/demo/), no installation needed.

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/images/banks.png"><img src="docs/images/banks.png" alt="Banks"></a>
      <p><b>Banks</b><br>Turn on, turn off, edit and check each receiving account.</p>
    </td>
    <td width="50%" valign="top">
      <a href="docs/images/transactions.png"><img src="docs/images/transactions.png" alt="Transactions"></a>
      <p><b>Transactions</b><br>Search and filter by bank and period, with the total.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/images/webhooks.png"><img src="docs/images/webhooks.png" alt="Webhooks &amp; API"></a>
      <p><b>Webhooks &amp; API</b><br>Add and test webhooks, with ready-made API commands.</p>
    </td>
    <td width="50%" valign="top">
      <a href="docs/images/notifications.png"><img src="docs/images/notifications.png" alt="Notifications"></a>
      <p><b>Notifications</b><br>Telegram, Discord and email, with a daily report.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/images/settings.png"><img src="docs/images/settings.png" alt="Settings"></a>
      <p><b>Settings</b><br>Language, light or dark, and how often banks are scanned.</p>
    </td>
    <td width="50%" valign="top">
      <a href="docs/images/mcp.png"><img src="docs/images/mcp.png" alt="MCP"></a>
      <p><b>MCP</b><br>Let Claude and other AI tools read transactions and create QR codes.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/images/dark.png"><img src="docs/images/dark.png" alt="Dark mode"></a>
      <p><b>Dark mode</b><br>Choose it in Settings or follow the device.</p>
    </td>
    <td width="50%" valign="top">
      <a href="docs/images/login.png"><img src="docs/images/login.png" alt="Login"></a>
      <p><b>Login</b><br>With the password created during installation. Cloudflare Access is optional.</p>
    </td>
  </tr>
</table>

## How it works

```mermaid
sequenceDiagram
    participant C as Customer
    participant W as Your website
    participant M as Mypay
    participant B as Your bank
    C->>W: Places an order
    W->>M: Create a payment request
    M-->>W: QR code and transfer code
    W-->>C: Shows the QR code
    C->>B: Transfers the money
    loop While the request is unpaid
        M->>B: Reads the transaction history
    end
    M->>W: Webhook with the matching transfer
    W-->>C: Order paid
```

## Install

Run one command. It asks whether you want the app (light, nothing else to install) or [Docker](https://www.docker.com/products/docker-desktop/). Both start with your computer and stay on.

Windows (PowerShell):

```powershell
irm https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.ps1 | iex
```

Or download [Mypay-Setup.cmd](https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/Mypay-Setup.cmd) and double-click it.

macOS, Linux:

```bash
curl -fsSL https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.sh | sh
```

The terminal then shows the dashboard address and password. Click the new **Mypay** icon or open that address (usually <http://localhost:3001>), log in and follow the **Get started** box. Your data is in the `mypay` folder of your home directory. Run the same command again to update.

![The Add bank dialog](docs/images/add-bank.png)

You can also [build from source](docs/installation.md#from-source).

**Not ready to connect a bank?** Open <http://localhost:3001/demo> to look around with sample data, or [turn on the simulator](docs/installation.md#try-it-before-connecting-a-bank) to try the whole flow with fake transfers.

## Connect your website

Create a payment request from your backend and show the returned `qrUrl` and `description` to the customer:

```bash
curl -X POST http://localhost:3001/api/payment-requests \
  -H "Authorization: Bearer $GATEWAY_API_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"amount":50000,"gatewayName":"test_bank"}'
```

When the money arrives, Mypay calls your webhook.

| You are                       | Start with                                                                                                                      |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Building your site with AI    | [Ready-made prompts for Claude, Cursor and others](docs/ai-integration.md)                                                      |
| A developer                   | [API and webhooks](docs/api.md), sample shops for [Express](examples/express), [Next.js](examples/nextjs), [PHP](examples/php) |
| Not planning to run a server  | [Embedding in a Node.js app](docs/embedding-nodejs.md)                                                                          |

## Supported banks

Vietcombank and Techcombank have been tested all the way: a real transfer reached the webhook within seconds. The other banks have only run on sample data. Whichever bank you use, send yourself a small transfer before you start selling.

| Bank                  | Tested so far                                 | Needs                                                  |
| --------------------- | --------------------------------------------- | ------------------------------------------------------ |
| Vietcombank           | A real transfer reached the webhook           | Device ID, which the dashboard can get for you         |
| TPBank                | Sample data only                              | Device ID, which the dashboard can get for you         |
| ACB                   | Sample data only                              | You type the captcha, or your own captcha service      |
| MB Bank               | Sample data only                              | You type the captcha, or your own captcha service      |
| Techcombank           | A real transfer reached the webhook           | Approval in the app, again every 30 minutes            |
| VPBank                | Sample data only                              | Balance-change share code, no bank password            |
| VietinBank, BIDV, OCB | Sample data only                              | Press **Connect**, then enter a captcha or OTP         |
| Timo                  | Sample data only                              | OTP the first time; blocks some foreign server IPs     |

Did a bank work for you, or fail? Please send a [bank report](https://github.com/anhtrut/Mypay-qr-payment-checker/issues/new?template=bank_report.yml) so this table stays accurate. Details for each bank are in [Banks](docs/banks.md).

## Documentation

Read it on the [documentation site](https://namhuynh208.github.io/Mypay-qr-payment-checker/en/), or open a guide here:

| Guide                                            | About                                                |
| ------------------------------------------------ | ---------------------------------------------------- |
| [Installation](docs/installation.md)             | Install, build from source, everyday commands        |
| [Upgrading](docs/upgrading.md)                   | Move to a new version, including 0.1 to 0.2          |
| [Configuration](docs/configuration.md)           | Environment variables                                |
| [Banks](docs/banks.md)                           | Settings for each bank and proxies                   |
| [API and webhooks](docs/api.md)                  | Payment requests, webhooks, "I have paid" button     |
| [Dashboard and MCP](docs/dashboard.md)           | Login, Cloudflare Access, simulator, delivery queue  |
| [Notifications](docs/bots.md)                    | Telegram, Discord, Gmail or your own mail server     |
| [Embedding in Node.js](docs/embedding-nodejs.md) | `createMypay()`                                      |
| [AI integration](docs/ai-integration.md)         | Prompts for AI coding tools                          |
| [Troubleshooting](docs/troubleshooting.md)       | Common problems                                      |

## Project history

| Date             | Milestone                                                                                                                                |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| 12 December 2026 | The project, then written in NestJS, became Mypay and started running on its author's own server, logged in to a real Vietcombank account. |
| 24 December 2026 | Added VPBank, VietinBank, BIDV, OCB and Timo, tested on sample data only, and the demo page.                                             |
| 25 December 2026 | Rewritten in Rust. The author's server moved to the Rust version, which read the same real Vietcombank history.                          |

The commits of 12 and 24 December were restored from server backups of those days, without private settings. See the [changelog](CHANGELOG.md) for details.

## Contributing

Bug reports, bank reports and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md). Please report security problems [privately](SECURITY.md).

## Disclaimer

Mypay is an independent project. It is not affiliated with, approved by or supported by any bank, and bank names are only used to say which banks it can read.

- **Your own accounts only.** Mypay is made for one owner who reads their own transaction history with their own login. Do not use it to access someone else's account or to collect other people's bank logins.
- **Not a payment service.** Mypay is software you run yourself. It does not hold, collect or transfer money. In Vietnam, providing payment intermediary services to others requires a license from the State Bank of Vietnam.
- **Your responsibility.** Automated access may break your bank's terms of service. The bank may suspend your access, and may not cover losses if your login details leak. You are responsible for your accounts and for following the law and your bank's terms.

This is not legal advice. If you plan to use Mypay in a business and are unsure, ask a lawyer. The software comes without warranty, as described in the [license](LICENSE).

## License

[Apache License 2.0](LICENSE)
