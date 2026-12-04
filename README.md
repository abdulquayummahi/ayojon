# Ayojon

A mobile app for campus events. Clubs and community organizers create events,
manage registrations and check in attendees. Students discover and book them.

Built with **React Native** and **Expo**.

**Group 2 · Nexus Devs** — Mobile Application Development with React Native & Expo, Fall 2026-27

> **Started in November 2026. To be finished in January 2027.**
> See the [update history](CHANGELOG.md).

## Who uses it

| User | What they can do |
| --- | --- |
| **Attendee** | Find events, save them, book a ticket, show the QR code |
| **Organizer** | Create and edit events, see attendees, scan tickets to check people in |

## How it works

```mermaid
flowchart LR
    A[Organizer creates event] --> B[Student finds it]
    B --> C[Student books]
    C --> D[Gets a QR ticket]
    D --> E[Organizer scans<br/>and checks in]
```

## Folders

| Folder | What is inside | Also kept in |
| --- | --- | --- |
| [`frontend`](frontend) | The mobile app (midterm) | [ayojon-frontend](https://github.com/abdulquayummahi/ayojon-frontend) |
| [`backend`](backend) | The API (final term, not started yet) | [ayojon-backend](https://github.com/abdulquayummahi/ayojon-backend) |
| [`docs`](docs) | Screenshots | |
| [`scripts`](scripts) | Keeps this repository and the two above in step | |

## Set it up

You need [Node.js](https://nodejs.org/) and the **Expo Go** app on your phone.

```bash
cd frontend
npm install
npx expo start
```

Scan the QR code with Expo Go, or press `w` to open the web version.
The demo accounts are listed in the [frontend README](frontend/README.md).

## Keeping the repositories in step

The frontend and backend each also live in their own repository. Changes made in
either place are carried across with one command, run from this folder:

```powershell
.\scripts\sync.ps1
```

See [`scripts/README.md`](scripts/README.md) for what it does.
