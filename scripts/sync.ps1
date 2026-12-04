# Keeps ayojon (frontend/ + backend/) in step with the two folders on the PC.
#
#   frontend/  <->  ayojon-frontend on GitHub  <->  AyojonFrontend folder
#   backend/   <->  AyojonBackend folder (directly; it has no GitHub repo of its own)
#
# Run from anywhere:  .\scripts\sync.ps1
# Only one part:      .\scripts\sync.ps1 -Only frontend
#
# Only committed work is carried across. A folder with uncommitted changes is
# skipped with a warning; commit there and run the script again.
#
# When ayojon-frontend is deleted, set its Url below to $null. The script then
# links the AyojonFrontend folder directly, like the backend.

param(
    [ValidateSet('all', 'frontend', 'backend')]
    [string]$Only = 'all'
)

$Branch = 'main'
$Parts = @(
    @{
        Name  = 'frontend'
        Url   = 'https://github.com/abdulquayummahi/ayojon-frontend.git'
        Local = 'D:\Bsc CSE Files\Semesters\Semester 13\MOBILE APPLICATION DEVELOPMEN [A]\Mid Term\Project\AyojonFrontend'
    },
    @{
        Name  = 'backend'
        Url   = $null
        Local = 'D:\Bsc CSE Files\Semesters\Semester 13\MOBILE APPLICATION DEVELOPMEN [A]\Final Term\Project\AyojonBackend'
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

# Points ayojon's remote for a part at the right place (GitHub or the local folder).
function Set-PartRemote {
    param([string]$Name, [string]$Target)
    $remotes = & git -C $Mono remote
    if ($remotes -contains $Name) {
        & git -C $Mono remote set-url $Name $Target
    }
    else {
        & git -C $Mono remote add $Name $Target
    }
}

# Merges <part> from its source into ayojon/<part>, sends ayojon/<part> back out,
# then merges what was sent back in. The last merge changes no files, but it
# records the link so the next change coming the other way merges cleanly.
function Sync-Subtree {
    param([string]$Name, [string]$From)
    Write-Step "${Name}: $From -> ayojon/$Name"
    if (-not (Invoke-Git $Mono @('fetch', $Name, $Branch))) {
        Stop-Sync "could not read $From."
    }
    if (-not (Invoke-Git $Mono @('subtree', 'pull', "--prefix=$Name", $Name, $Branch, '-m', "Sync $Name from $From"))) {
        Stop-Sync "could not merge $From into $Name/. Fix the merge in $Mono, commit, and run again."
    }

    Write-Step "${Name}: ayojon/$Name -> $From"
    if (-not (Invoke-Git $Mono @('subtree', 'push', "--prefix=$Name", $Name, $Branch))) {
        Stop-Sync "could not send $Name/ to $From."
    }
    Invoke-Git $Mono @('fetch', $Name, $Branch) | Out-Null
    if (-not (Invoke-Git $Mono @('subtree', 'pull', "--prefix=$Name", $Name, $Branch, '-m', "Link $Name with $From"))) {
        Stop-Sync "could not link $Name/ with $From. Fix the merge in $Mono, commit, and run again."
    }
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
    $local = $p.Local
    $hasRepo = Test-Path -LiteralPath (Join-Path $local '.git')
    $clean = $hasRepo -and (Test-Clean $local)

    if (-not $hasRepo) {
        Write-Host ""
        Write-Host "No git repository at $local. Skipping the local $name folder." -ForegroundColor Yellow
    }
    elseif (-not $clean) {
        Write-Host ""
        Write-Host "The local $name folder has uncommitted changes. Skipping it this time; commit there and run again." -ForegroundColor Yellow
    }

    if ($p.Url) {
        # ---- part with its own GitHub repository ------------------------------
        Set-PartRemote $name $p.Url

        if ($clean) {
            Write-Step "${name}: local folder -> ayojon-$name"
            if (-not (Invoke-Git $local @('pull', '--no-rebase', '--no-edit', 'origin', $Branch))) {
                Stop-Sync "could not pull ayojon-$name into the local folder. Fix the merge in $local, commit, and run again."
            }
            if (-not (Invoke-Git $local @('push', 'origin', $Branch))) {
                Stop-Sync "could not push the local $name folder to ayojon-$name."
            }
        }

        Sync-Subtree $name "ayojon-$name"

        if ($clean) {
            Write-Step "${name}: ayojon-$name -> local folder"
            if (-not (Invoke-Git $local @('pull', '--ff-only', 'origin', $Branch))) {
                Stop-Sync "could not update the local $name folder."
            }
        }
    }
    else {
        # ---- part linked straight to the local folder -------------------------
        if (-not $clean) { continue }

        Set-PartRemote $name $local
        # Let ayojon update the folder's files when it sends commits there.
        & git -C $local config receive.denyCurrentBranch updateInstead
        # The folder's old GitHub repository is gone; stop pointing at it.
        $origin = & git -C $local remote get-url origin 2>$null
        if ($origin -and $origin -like "*ayojon-$name*") {
            & git -C $local remote remove origin
            Write-Host "Removed the old ayojon-$name link from the local $name folder." -ForegroundColor Yellow
        }

        Sync-Subtree $name "the local $name folder"
    }
}

# --- the combined repository -> GitHub ----------------------------------------
Write-Step "ayojon: send to GitHub"
if (-not (Invoke-Git $Mono @('push', 'origin', $Branch))) {
    Stop-Sync "could not push ayojon."
}

Write-Host ""
Write-Host "All in step." -ForegroundColor Green
