# Windows PowerShell profile

## Quick Start

1. Clone or sync this repository. The examples assume:

   `C:\Users\<user>\OneDrive\src\WindowsPowerShell`

2. Open Windows PowerShell and register the repository profile for every host:

   ```powershell
   $repo = Join-Path $env:USERPROFILE 'OneDrive\src\WindowsPowerShell'
   New-Item -ItemType Directory -Path (Split-Path -Parent $PROFILE.CurrentUserAllHosts) -Force | Out-Null
   ". '$repo\Profile.ps1'" | Set-Content -LiteralPath $PROFILE.CurrentUserAllHosts -Encoding UTF8
   . $PROFILE.CurrentUserAllHosts
   ```

3. Confirm that the tracked profile and commands loaded:

   ```powershell
   Get-Command jjolo
   $global:WindowsPowerShellProfileRepositoryLoaded
   ```

4. Follow [Continue/continue.md](Continue/continue.md) to restore Continue CLI configuration and Azure environment variables.

The small file at `$PROFILE.CurrentUserAllHosts` is machine-local. It sources the tracked `Profile.ps1` from this repository. `Profile.ps1` then loads `Microsoft.PowerShell_profile.ps1`, where shared aliases, functions, paths, and environment setup live.

The tracked loader has a guard, so it is safe if both an all-hosts and host-specific PowerShell profile source it.

## Restore your tool profiles

| Backup folder | Restore files into | Instructions |
| --- | --- | --- |
| `Copilot/` | `%USERPROFILE%\.copilot\` | [Copilot profile backup](#copilot-profile-backup) |
| `Continue/` | `%USERPROFILE%\.continue\` | [Continue configuration](Continue/continue.md#restore-the-continue-configuration) and [Spec Kit files](Continue/lean-speckit-setup.md#restore-the-continue-files) |

Restore only the files listed in each guide. Do not copy the enclosing `Copilot/` or `Continue/` folder into the profile directory. If you already have a Continue `config.yaml`, merge the entries you need instead of overwriting it.

Restore these profiles once per machine. For project work, start `jjolo` from the target Git worktree or service root. If that project uses Spec Kit, follow the [lean setup guide](Continue/lean-speckit-setup.md#run-from-the-intended-project) there, not in this backup repository.

## Copilot profile backup

[Copilot/](Copilot/) backs up the eight personal agents, the global Copilot instructions, the shared fleet and writing instructions, and the worktree selector from `%USERPROFILE%\.copilot`. It does not back up credentials, installed plugins, logs, or session state.

To restore, review the files against your local profile first. From the repository root, copy the saved files into the corresponding profile locations:

```powershell
$copilot = Join-Path $env:USERPROFILE '.copilot'
New-Item -ItemType Directory -Path $copilot -Force | Out-Null
Copy-Item -LiteralPath '.\Copilot\copilot-instructions.md' -Destination $copilot
foreach ($folder in 'agents', 'instructions', 'scripts') {
    $destination = Join-Path $copilot $folder
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Get-ChildItem -LiteralPath (Join-Path '.\Copilot' $folder) -File |
        Copy-Item -Destination $destination
}
```

This repository is the source of truth for the saved agents and instructions. Edit them here, review the changes, then copy them to `%USERPROFILE%\.copilot`. The restore commands replace files with the same names. Keep unrelated profile files out of the repository.

The instructions resolve new worktree paths from the active VS Code solution's Git repository. For a primary checkout named `Example`, new worktrees go under the adjacent `Example.worktrees` directory. Existing worktrees stay where they are. Workspace records live under `%USERPROFILE%\.copilot\workspace-records` and are not backed up. Restart existing Copilot sessions to pick up restored instructions.

## Continue.dev

See [Continue/continue.md](Continue/continue.md) for `jjolo`, configuration restoration, and the [LM Studio setup](Continue/continue.md#running-qwen-locally-with-lm-studio). The backup contains the loopback API configuration, Qwen settings, and fleet template. It does not contain LM Studio binaries, model weights, or credentials.

To restore `/speckit` in `jjolo`, follow the [official lean setup guide](Continue/lean-speckit-setup.md). To restore native Continue fleet shortcuts, use the [fleet template](Continue/fleet.yaml.example) and the [Continue restoration guide](Continue/continue.md#restore-the-continue-fleet). Copilot profiles alone do not register Continue subagents.

## Windows startup scripts

On Windows 10 or 11, press **Win+R** and run `shell:startup` to open the Startup folder. Add shortcuts or copies of `startup.bat` and `startup.ps1` there if their legacy drive setup is required, and review their paths before use on a new machine.

## Repository layout

- `Profile.ps1`: portable loader referenced by the machine-local PowerShell profile.
- `Microsoft.PowerShell_profile.ps1`: shared interactive PowerShell configuration.
- `Scripts/`: commands added to `PATH` by the shared profile.
- `Modules/`: source-controlled PowerShell modules.
- `Continue/continue.md`: Continue.dev and Azure restoration guide.
- `Continue/config.yaml.example`: secret-free Continue configuration template.
- `Continue/fleet.yaml.example`: optional Continue fleet with eight subagent profiles.
- `Continue/lean-speckit-setup.md`: restore the official bundled lean workflow for `jjolo`.
- `Copilot/`: portable backup of the personal Copilot agents, instructions, and worktree selector.
