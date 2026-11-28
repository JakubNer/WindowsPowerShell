---
name: speckit
description: Run an official Spec Kit command with the bundled lean preset.
invokable: true
alwaysApply: false
---

# Official Spec Kit invocation adapter for Continue

Use the first word of the appended user message as the command name, such as
`constitution`, `specify`, `plan`, `tasks`, `implement`, `analyze`, or `converge`.
Treat the remaining message as the upstream command's user input.
Resolve the command through Spec Kit's inventory rather than a personal command whitelist.

## Setup preflight (explicit `/speckit <command>` only)

1. Identify the intended Git worktree or service project root. Use an existing service-level
   `.specify` instead of adding a second project at the repository root. Ask which root to
   use if more than one could apply. Run all checks and CLI commands from the selected root.
2. In PowerShell, set `$env:PYTHONUTF8 = '1'` for the command session. Check `Get-Command specify`
   and `specify version --json`. Require Specify CLI 1.4.5 with `preset` and `artifact` support.
   Stop on a failed check or CLI command. Report the executable, project path, and error as applicable.
3. Check Git status and inspect `.specify`, including hidden files and service roots, before
   any write. Do not treat an unreadable, linked, partial, ignored, or tracked-but-deleted
   `.specify` as absent. If the selected root has no Spec Kit setup or conflicting paths,
   initialize only when the reviewed CLI writes will not overwrite existing work. For a
   nonempty root, confirm only after that review; the CLI accepts `y` on standard input.
   Do not use `--force` or edit upstream files. Run:

   ```powershell
   'y' | specify init --here --integration generic --script ps --integration-options "--commands-dir '.specify\commands'"
   ```

4. Inspect `specify integration list` and the selected project's `.specify\integration.json`.
   If generic is installed, verify that it is the sole integration, uses PowerShell,
   and writes to `.specify\commands`. Do not reinstall it. If another integration is
   installed, or generic uses incompatible settings, stop and report the actual settings
   and required settings. If an established project has no integration, use
   `specify integration install generic --script ps --integration-options "--commands-dir '.specify\commands'"`
   only after checking that the command directory and integration files are safe to create.
   Stop if the state is ambiguous or managed files are missing. Never reinitialize an
   established project or force an integration migration.
5. Run `specify preset list --json`. If official `lean` is absent, check that no unmanaged
   `.specify\presets\lean` exists, then run `specify preset add lean` without a version or
   source override. If official `lean` is disabled, run `specify preset enable lean`.
   If already enabled, make no changes. Verify the installed copy against the CLI's
   bundled lean sources or stop if its provenance is uncertain. Do not remove unrelated
   presets or overrides. If the obsolete `lean-speckit` preset is enabled, stop and report
   it as a conflict. Verify the final integration and preset state before proceeding.

## Resolve and run the upstream command

1. Run `specify preset info lean --json` and
   `specify artifact info command:speckit.<command> --json`.
   If the command is unknown, report the error and use `specify artifact list --json`
   to show the available command names.
2. Require exactly one active, non-hidden artifact stack entry. For a command listed by
   official lean, require `layer: preset`, `presetId: lean`, and a `sourcePath` under
   `.specify\presets\lean` that matches the preset's command declaration. Convert `/`
   to `\` for Windows file access. Read that file in full with `Get-Content -LiteralPath`
   or Continue's file reader. Report its path. Do not read the generic copy as a substitute.
3. For a built-in command that lean does not replace, the active entry in CLI 1.4.5
   has a null `layer`. Read `.specify\commands\speckit.<command>.md`. If another
   override wins, report its provenance and stop rather than running it as core or lean.
4. Read the selected project's constitution and any context requested by the
   upstream command. For `constitution`, a missing constitution is what the command creates.
   Apply the global ASD-STE100-inspired writing guidance when authoring prose and the constitution.
5. Follow the loaded upstream command as written, including its artifact creation,
   priority ordering, task execution, validation, and defined next steps.
   Do not apply the removed personal lightweight policy or add a task-subset stop rule.
   When it references `/speckit.<command>`, the equivalent Continue invocation is
   `/speckit <command>`.

Generic does not register preset command overrides automatically.
This adapter loads the official preset sources explicitly. It does not rewrite
their content or change the generated upstream command files.

These are instructions for Continue Agent mode, not a shell script or an MCP server.
