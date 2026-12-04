# Keeps three repositories in step:
#   ayojon            (this one: frontend/ + backend/)
#   ayojon-frontend   (and the local AyojonFrontend folder)
#   ayojon-backend    (and the local AyojonBackend folder)
#
# Run from anywhere:  .\scripts\sync.ps1
# Only one part:      .\scripts\sync.ps1 -Only frontend
#
# Only committed work is carried across. A folder with uncommitted changes is
# skipped with a warning; commit there and run the script again.

param(
    [ValidateSet('all', 'frontend', 'backend')]
    [string]$Only = 'all'
)

$Branch = 'main'
$Parts = @(
    @{
        Name   = 'frontend'
        Remote = 'frontend'
        Url    = 'https://github.com/abdulquayummahi/ayojon-frontend.git'
        Local  = 'D:\Bsc CSE Files\Semesters\Semester 13\MOBILE APPLICATION DEVELOPMEN [A]\Mid Term\Project\AyojonFrontend'
    },
    @{
        Name   = 'backend'
        Remote = 'backend'
        Url    = 'https://github.com/abdulquayummahi/ayojon-backend.git'
        Local  = 'D:\Bsc CSE Files\Semesters\Semester 13\MOBILE APPLICATION DEVELOPMEN [A]\Final Term\Project\AyojonBackend'
    }
)

$Mono = Split-Path -Parent $PSScriptRoot

function Invoke-Git {
    param([string]$Dir, [string[]]$GitArgs)
    & git -C $Dir @GitArgs | Out-Host
    return ($LASTEXITCODE -eq 0)
}

function Test-Clean {
    param([string]$Dir)
    $changes = & git -C $Dir status --porcelain
    return [string]::IsNullOrWhiteSpace(($changes -join ''))
}

function Stop-Sync {
    param([string]$Message)
    Write-Host ""
    Write-Host "STOPPED: $Message" -ForegroundColor Red
    exit 1
}

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host "== $Message" -ForegroundColor Cyan
}

# --- the combined repository --------------------------------------------------
Write-Step "ayojon: get the latest from GitHub"
if (-not (Test-Clean $Mono)) {
    Stop-Sync "ayojon has uncommitted changes. Commit them in $Mono first."
}
if (-not (Invoke-Git $Mono @('pull', '--no-rebase', '--no-edit', 'origin', $Branch))) {
    Stop-Sync "could not pull ayojon. Fix the merge in $Mono, commit, and run again."
}

$selected = $Parts | Where-Object { $Only -eq 'all' -or $_.Name -eq $Only }

foreach ($p in $selected) {
    $name = $p.Name
    $localOk = $false

    # Make sure the remote exists (for a fresh clone of ayojon).
    $remotes = & git -C $Mono remote
    if ($remotes -notcontains $p.Remote) {
        Invoke-Git $Mono @('remote', 'add', $p.Remote, $p.Url) | Out-Null
    }

    # --- 1. local folder -> its own GitHub repository --------------------------
    Write-Step "${name}: local folder -> ayojon-$name"
    if (-not (Test-Path -LiteralPath (Join-Path $p.Local '.git'))) {
        Write-Host "No git repository at $($p.Local). Skipping the local folder." -ForegroundColor Yellow
    }
    elseif (-not (Test-Clean $p.Local)) {
        Write-Host "The local $name folder has uncommitted changes. Skipping it this time; commit there and run again." -ForegroundColor Yellow
    }
    else {
        if (-not (Invoke-Git $p.Local @('pull', '--no-rebase', '--no-edit', 'origin', $Branch))) {
            Stop-Sync "could not pull ayojon-$name into the local folder. Fix the merge in $($p.Local), commit, and run again."
        }
        if (-not (Invoke-Git $p.Local @('push', 'origin', $Branch))) {
            Stop-Sync "could not push the local $name folder to ayojon-$name."
        }
        $localOk = $true
    }

    # --- 2. its own GitHub repository -> ayojon/<name> -------------------------
    Write-Step "${name}: ayojon-$name -> ayojon/$name"
    if (-not (Invoke-Git $Mono @('fetch', $p.Remote, $Branch))) {
        Stop-Sync "could not fetch ayojon-$name."
    }
    if (-not (Invoke-Git $Mono @('subtree', 'pull', "--prefix=$name", $p.Remote, $Branch, '-m', "Sync $name from ayojon-$name"))) {
        Stop-Sync "could not merge ayojon-$name into $name/. Fix the merge in $Mono, commit, and run again."
    }

    # --- 3. ayojon/<name> -> its own GitHub repository -------------------------
    Write-Step "${name}: ayojon/$name -> ayojon-$name"
    if (-not (Invoke-Git $Mono @('subtree', 'push', "--prefix=$name", $p.Remote, $Branch))) {
        Stop-Sync "could not push $name/ to ayojon-$name."
    }
    # Merge what was just pushed back in. The files are already the same, but it
    # records the link, so the next change coming in from ayojon-$name merges cleanly.
    Invoke-Git $Mono @('fetch', $p.Remote, $Branch) | Out-Null
    if (-not (Invoke-Git $Mono @('subtree', 'pull', "--prefix=$name", $p.Remote, $Branch, '-m', "Link $name with ayojon-$name"))) {
        Stop-Sync "could not link $name/ with ayojon-$name. Fix the merge in $Mono, commit, and run again."
    }

    # --- 4. its own GitHub repository -> local folder --------------------------
    if ($localOk) {
        Write-Step "${name}: ayojon-$name -> local folder"
        if (-not (Invoke-Git $p.Local @('pull', '--ff-only', 'origin', $Branch))) {
            Stop-Sync "could not update the local $name folder."
        }
    }
}

# --- the combined repository -> GitHub ----------------------------------------
Write-Step "ayojon: send to GitHub"
if (-not (Invoke-Git $Mono @('push', 'origin', $Branch))) {
    Stop-Sync "could not push ayojon."
}

Write-Host ""
Write-Host "All in step." -ForegroundColor Green
