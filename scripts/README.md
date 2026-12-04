# Keeping the folders in step

`ayojon` is the main repository. Each part also has a folder of its own on the PC:

| Part of `ayojon` | Folder on the PC | Linked through |
| --- | --- | --- |
| everything | `D:\WORK\GitHub\ayojon` | GitHub (`ayojon`) |
| `frontend/` | `...\Mid Term\Project\AyojonFrontend` | GitHub (`ayojon-frontend`), until that repository is deleted |
| `backend/` | `...\Final Term\Project\AyojonBackend` | Directly, folder to folder |

You can work in any of them. Commit your work, then run from this repository:

```powershell
.\scripts\sync.ps1
```

To sync only one part: `.\scripts\sync.ps1 -Only frontend` (or `backend`).

## What the script does

**Backend** (linked directly):

1. Merges new commits from the `AyojonBackend` folder into `ayojon/backend`.
2. Sends commits made in `ayojon/backend` to the folder and updates its files.

**Frontend** (while `ayojon-frontend` exists):

1. **Local folder → `ayojon-frontend`.** Pulls, then pushes your commits.
2. **`ayojon-frontend` → `ayojon/frontend`.** Merges the new commits in (`git subtree pull`).
3. **`ayojon/frontend` → `ayojon-frontend`.** Sends commits made here back out (`git subtree push`).
4. **`ayojon-frontend` → local folder.** Pulls, so the folder has everything.

After each push the script merges the same commits back in. This changes no files,
but git then remembers they are the same work, so later syncs merge cleanly.

Then it pushes `ayojon` to GitHub.

## When you delete `ayojon-frontend`

1. Run `.\scripts\sync.ps1` once more, so nothing is left only on `ayojon-frontend`.
2. In [`sync.ps1`](sync.ps1), change the frontend's `Url` line to `Url   = $null`.
3. Commit that change, then run `.\scripts\sync.ps1` again. It links the
   `AyojonFrontend` folder directly and removes its old GitHub link.
4. Delete `ayojon-frontend` on GitHub.

## Rules

- **Commit before you sync.** A folder with uncommitted changes is skipped with a warning.
- **A commit should touch one part only.** A commit in `ayojon` that changes both
  `frontend/` and `backend/` is fine here, but each folder only receives its own half.
- **Root files** (`README.md`, `CHANGELOG.md`, `docs/`, `scripts/`) live only in `ayojon`.
- **If the script stops** with a merge problem, fix the conflict in the folder it names,
  commit, and run it again.
- **Teammates** should clone `ayojon` and work in it. The two PC folders are linked
  only on this computer.
