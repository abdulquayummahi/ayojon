# Ayojon

A mobile app for campus events. Clubs and community organizers create events,
manage registrations and check in attendees. Students discover and book them.

Built with **React Native**, **Expo** and **Expo Router**.

**Group 2 · Nexus Devs** — Mobile Application Development with React Native & Expo, Fall 2026-27

> **Started in November 2026. To be finished in January 2027.**
> See the [project timeline](#project-timeline), or the [update history](CHANGELOG.md).

![Ayojon: Explore, Event details, QR ticket and Manage event](docs/preview.png)

## Contents

- [Team](#team)
- [Project timeline](#project-timeline)
- [Who uses it](#who-uses-it)
- [How it works](#how-it-works)
- [Screenshots](#screenshots)
- [Set it up](#set-it-up)
- [Demo logins](#demo-logins)
- [Folders](#folders)
- [Keeping the folders in step](#keeping-the-folders-in-step)
- [Ideas for later](#ideas-for-later)

## Team

| Member | GitHub | Work package |
| --- | --- | --- |
| **Abdul Quayum Mahi** | [@abdulquayummahi](https://github.com/abdulquayummahi) | Authentication, roles and profiles; QR check-in |
| **Md. Musfikuzzaman** | [@Md-Musfikuzzaman](https://github.com/Md-Musfikuzzaman) | Discovery and saved events; booking and tickets |
| **Md Shohag Shahjahan** | [@SSshohag](https://github.com/SSshohag) | Shared setup; organizer events and attendees |

## Project timeline

```mermaid
flowchart LR
    A["Midterm<br/>November 2026<br/>Mobile app on demo data"] --> B["Final term<br/>Dec 2026 - Jan 2027<br/>Backend and real data"]
```

| Part | When | What | How |
| --- | --- | --- | --- |
| **Midterm** | November 2026 | Every screen for attendees and organizers, running on demo data | React Native, Expo Router, `useReducer` + `useContext` |
| **Final term** | December 2026 to January 2027 | A backend, real data, saved logins and camera scanning | Not started yet |

## Who uses it

| User | What they can do |
| --- | --- |
| **Attendee** | Find events, save them, book a seat, show the QR ticket, cancel a booking |
| **Organizer** | Create and edit events, see attendees, scan tickets to check people in, close registration |

## How it works

```mermaid
flowchart LR
    A[Organizer creates event] --> B[Student finds it]
    B --> C[Student books a seat]
    C --> D[Gets a QR ticket]
    D --> E[Organizer scans<br/>and checks in]
```

## Screenshots

These show the midterm app. All people, events and tickets are made up.

### Attendee

| Login | Explore | Event details |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01-login.png" width="250" alt="Login"> | <img src="docs/screenshots/02-explore.png" width="250" alt="Explore"> | <img src="docs/screenshots/03-event-details.png" width="250" alt="Event details"> |

| Confirm booking | QR ticket | My tickets |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04-confirm-booking.png" width="250" alt="Confirm booking"> | <img src="docs/screenshots/05-ticket.png" width="250" alt="QR ticket"> | <img src="docs/screenshots/06-my-tickets.png" width="250" alt="My tickets"> |

| Saved events | Profile |
| :---: | :---: |
| <img src="docs/screenshots/07-saved.png" width="250" alt="Saved events"> | <img src="docs/screenshots/08-profile.png" width="250" alt="Profile"> |

### Organizer

| My events | Manage event | Attendees |
| :---: | :---: | :---: |
| <img src="docs/screenshots/09-organizer-events.png" width="250" alt="My events"> | <img src="docs/screenshots/10-manage-event.png" width="250" alt="Manage event"> | <img src="docs/screenshots/11-attendees.png" width="250" alt="Attendees"> |

| Check-in result | Create event |
| :---: | :---: |
| <img src="docs/screenshots/12-check-in.png" width="250" alt="Check-in result"> | <img src="docs/screenshots/13-create-event.png" width="250" alt="Create event"> |

## Set it up

You need [Node.js](https://nodejs.org/) and the **Expo Go** app on your phone.

```bash
cd frontend
npm install
npx expo start
```

Scan the QR code with Expo Go, or press `w` to open the web version.

## Demo logins

The Login screen has buttons that fill these in.

| User | Email | Password |
| --- | --- | --- |
| Attendee | `student@university.edu` | `password123` |
| Organizer | `organizer@university.edu` | `password123` |

To try check-in, log in as the organizer, open **Design Thinking Workshop**, tap
**Scan QR ticket** and type `AYO-1024`. More test tickets are listed in the
[frontend README](frontend/README.md).

Everything is kept in memory, so reloading the app resets the demo data.

## Folders

| Folder | What is inside | Also kept in |
| --- | --- | --- |
| [`frontend`](frontend) | The mobile app (midterm) | [ayojon-frontend](https://github.com/abdulquayummahi/ayojon-frontend) |
| [`backend`](backend) | The API (final term, not started yet) | |
| [`docs`](docs) | Screenshots | |
| [`scripts`](scripts) | Keeps this repository and the folders on the PC in step | |

## Keeping the folders in step

The frontend and backend each also have a folder of their own on the PC. Changes made in
any of them are carried across with one command, run from this folder:

```powershell
.\scripts\sync.ps1
```

See [`scripts/README.md`](scripts/README.md) for what it does.

## Ideas for later

- A backend with real accounts and events
- Logins that stay after the app is closed
- Scanning tickets with the phone camera
- Reminders before an event starts
