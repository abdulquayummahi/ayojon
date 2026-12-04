# Keeping the repositories in step

Ayojon lives in three GitHub repositories and two folders on the PC:

| GitHub repository | Folder on the PC |
| --- | --- |
| `ayojon` (this one) | `D:\WORK\GitHub\ayojon` |
| `ayojon-frontend` = `ayojon/frontend` | `...\Mid Term\Project\AyojonFrontend` |
| `ayojon-backend` = `ayojon/backend` | `...\Final Term\Project\AyojonBackend` |

You can work in any of them. Commit your work, then run from this repository:

```powershell
.\scripts\sync.ps1
```

To sync only one part: `.\scripts\sync.ps1 -Only frontend` (or `backend`).

## What the script does

For the frontend, then the backend:

1. **Local folder → its own repository.** Pulls, then pushes your commits.
2. **Its own repository → `ayojon/<part>`.** Merges the new commits in (`git subtree pull`).
3. **`ayojon/<part>` → its own repository.** Sends commits made here back out (`git subtree push`), then merges them back in so git remembers they are the same work.
4. **Its own repository → local folder.** Pulls, so the folder has everything.

Then it pushes `ayojon` to GitHub.

## Rules

- **Commit before you sync.** A folder with uncommitted changes is skipped with a warning.
- **A commit should touch one part only.** A commit in `ayojon` that changes both
  `frontend/` and `backend/` is fine here, but each side only receives its own half.
- **Root files** (`README.md`, `CHANGELOG.md`, `docs/`, `scripts/`) live only in `ayojon`.
- **If the script stops** with a merge problem, fix the conflict in the folder it names,
  commit, and run it again.
- Teammates who clone only `ayojon-frontend` or `ayojon-backend` need nothing special:
  they work as normal and the next sync carries their commits across.
