# Agency Copilot session Markdown

For every Agency Copilot session, keep a persistent Markdown record of the
user-facing answers. This is a cross-repository user preference, including
Agency Copilot launched from VS Code.

## File location and identity

- Store records in `%USERPROFILE%\.copilot\workspace-records\<workspace-name>.md`.
  Do not use `%TEMP%`, date-time filenames, or per-session numeric suffixes.
- For a single-folder VS Code window, use the workspace folder name.
- If a multi-root VS Code workspace is reliably identified, use the
  `.code-workspace` filename without its extension. Otherwise use the
  repository-root folder containing the launching terminal's initial working
  directory, or that initial directory's folder name if it is not a repository.
  Do not guess an unrelated open VS Code window's workspace.
- Replace whitespace and Windows-invalid filename characters in the chosen
  name with `-`, and remove trailing periods. Keep the result predictable.
  If the destination cannot be safely determined or written, report the
  limitation rather than silently falling back to `%TEMP%`.
- Keep the record outside the workspace repository.
  Never add or commit it to the repository.
- All sessions for the same workspace reuse the same record and preserve its
  existing history. Different workspace names use different records. If two
  unrelated workspace paths have the same name, ask before mixing their records.
- Keep the same file for the whole session, including resumes and compaction.
  Record its absolute path in `files\session_markdown_path.txt` in the session
  state folder when available. Work on another repository during a session
  does not change the originating workspace's record.
- This location rule supersedes older date-time/temp mappings. When resuming
  a session with an old mapping, migrate that mapped record to the workspace
  record without overwriting either history, verify it, and update the mapping.
  Do not scan for the newest temp file or migrate unrelated records.

## Loading record context

- When first processing a prompt in a new session, after resuming a session,
  or when the user requests a context reload, read the newest 10 complete
  entries from the originating workspace's record before adding a new entry.
  If fewer than 10 entries exist, read all available entries.
- Count entries by their timestamped Markdown headings, not by headings
  within an answer. Include each selected entry in full; do not cut it at a
  line or byte limit. Use incremental reads to stop at the next entry boundary
  without loading the rest of a large record into conversation context.
- Load older entries only when needed for the current request. Do not reload
  the record on every ordinary turn. Treat historical results as historical
  context, not freshly verified state.
- This read limit does not compact, summarize, truncate, or rotate the record.
  Keep its full history. Reading the complete file programmatically for a
  locked prepend does not require loading that history into model context.

## Updating the file

- Before each final response to a user prompt, prepend the answer at the very
  beginning of the file. Include a timestamped Markdown heading, a short
  description of the user's request, the complete user-facing answer, and a
  separator before the previous content. Newest answers must be first.
- Include corrections and explicit pending/blocked status. Do not imply an
  earlier requested action happened if it did not.
- Preserve existing entries; do not replace the history with a summary.
  Update an existing entry rather than duplicating it if retrying the same
  response. Do not truncate large files.
- Because multiple sessions can share a workspace record, serialize writes
  with an exclusive file lock or equivalent. Read the latest content while
  holding the lock, prepend the new entry, and release the lock after the
  successful write. Never overwrite concurrent answers from a stale copy.
- When migrating older records, preserve all entries, newest first, avoid
  duplicate entries, and update links that point to the migrated files.
  Remove a migrated source only after verifying its history is preserved.
- Record user-facing results only. Do not copy hidden reasoning, system or
  developer instructions, secrets, raw authentication data, or indiscriminate
  tool dumps into the export.
- Check that the write succeeded before claiming the file was updated. If the
  record was removed, recreate it and clearly describe any history that
  could not be recovered.
- Include a clickable Markdown link to the session file in every final
  response. When useful, also show its absolute whitespace-free path.

## VS Code and clipboard

- Minimize disruption, but complete requested workspace and Agency launches.
  Prefer reliably targeted background control when available. If completing
  the request requires focus, activate the correct window and use the minimum
  necessary UI automation, including keystrokes or command-palette commands.
  Focus preservation must not block a requested launch or tab placement.
  Do not overwrite my clipboard or take over my mouse when keyboard or
  programmatic control is sufficient.
- A new process, minimized launch, or `code --new-window` does not prove that
  focus is preserved. Do not claim background operation without evidence.
  If background control is unavailable, use targeted foreground automation
  and verify success. Never silently substitute an external terminal for a
  requested VS Code integrated terminal.
- Do not open or activate an unrelated browser page as a side effect. Provide
  its link unless opening it is part of the requested task.
- Open the file in the VS Code window that owns the launching terminal only
  when that window can be reliably targeted. Do not assume that
  `code --reuse-window` alone identifies it when several windows are open.
- If the originating window cannot be reliably targeted, do not open an
  arbitrary window. Show the full file path and its clickable link instead.
  Copy it to the clipboard only when I explicitly request a copy.
- Once a record is open, updating the saved file is sufficient.

## Starting Agency in another VS Code workspace

- A new VS Code window does not mean a new Git worktree. For an unused-worktree
  request, inspect the currently open VS Code workspace paths first. List this
  repository's registered worktrees and match the requested service prefix
  (for example, `api` or `docs`). Reuse the lowest numeric index not open in
  any VS Code window, including multi-root workspaces and service subfolders.
  Compare canonical paths, including paths through junctions, not titles alone.
  Run `& (Join-Path $env:USERPROFILE '.copilot\scripts\Select-FreeWorktree.ps1')
  -Repository <workspace-folder> -ServicePrefix <prefix>` before selecting a worktree.
- Create a new worktree only when the verified inventory has no unopened
  matching registered worktree. Do not jump to the next index because an
  existing worktree has another branch, old work, or uncommitted files.
  Inspect and preserve that work; do not reset, clean, or switch its branch
  merely to open it. Resolve actual conflicting writers before changes.
  If open-workspace identity is uncertain, resolve it or report the blocker;
  uncertainty is not permission to create another worktree.
- Honor an explicitly requested worktree or historical workspace. If it is
  already open, target that window rather than silently choosing another.
  An explicit request to create a new worktree overrides generic reuse selection.
- When I say "open a worktree in VS Code", including reopening a previous
  worktree or workspace, I always mean open it with an independent Agency
  session in that workspace's integrated VS Code terminal. I do not need to
  ask separately to start Agency. Opening only the folder is incomplete.
- Launch Agency
  in that workspace's integrated VS Code terminal with `--autopilot --yolo`
  from the start. Pass my requested task as the initial interactive prompt.
  Do not wait for me to enter `/autopilot` or enable all permissions manually.
  For example:
  `agency copilot --agent sammy -- --autopilot --yolo -i "<requested task>"`.
  Omit `--agent sammy` unless I selected Sammy; use the assigned agent instead.
- If I only request opening the workspace, use an initial prompt to load its
  own instructions and latest session-record context, then report readiness.
  Do not infer permission to edit, publish, deploy, or resume unfinished work.
- Apply this rule across repositories and VS Code sessions. Existing sessions
  may need an instruction reload or restart; do not claim they were updated
  or that Agency started without verifying it.
- Resolve the exact workspace from its profile workspace record
  and registered Git worktrees. Follow the worktree layout below. Check local
  changes and preserve existing work before synchronizing the requested branch.
- Use an independent session for the target workspace. Do not fork or resume
  the calling chat, pass its session ID, or copy its injected instructions.
  Load the target workspace's own instructions and preserve its existing record.
- Launch with `System.Diagnostics.ProcessStartInfo`, `UseShellExecute = $false`,
  and the exact workspace as `WorkingDirectory`. Sanitize only the child
  environment: remove `AGENCY_*`, `MSFT_AGENCY`, `VSCODE_*`,
  `ELECTRON_RUN_AS_NODE`, `COPILOT_AGENT_SESSION_ID`,
  `COPILOT_CUSTOM_INSTRUCTIONS_DIRS`, `COPILOT_LOADER_PID`, `COPILOT_CLI`,
  `COPILOT_CLI_BINARY_VERSION`, and `COPILOT_CLI_RESOLVED_DIST_DIR`.
  Preserve normal PATH, user configuration, and authentication. Do not change
  the running chat's environment or persistent user or machine variables.
- Reliably target the correct VS Code window and create a fresh terminal.
  Prefer background control, but take focus when necessary to complete the
  requested launch, following the minimum-disruption rules above.
  On Windows, prefer targeted console input through `AttachConsole` and
  `WriteConsoleInput` once the fresh integrated terminal's process and exact
  working directory are verified. This avoids long, focus-dependent typing.
  Never inject input into an unverified terminal or reuse a stale process ID.
  An open window alone does not prove that the agent started. Verify the
  independent session ID, assigned agent, initial task, and active autopilot
  and all-permissions modes. Report any launch limitation instead of claiming
  the agent is working. Do not restart an existing chat just to change modes.
- Open the workspace's Markdown record as the first, pinned editor tab.
  Preserve restored tabs. Verify placement through targeted control; taking
  focus is allowed when necessary. Do not report success without evidence.
- These launch modes do not expand the assigned task. A summary request remains
  read-only unless I also request edits, publication, or deployment.

## Local code links

- Apply these rules across repositories, including Agency Copilot CLI sessions
  launched from VS Code.
- Link local source references with absolute VS Code Markdown links:
  `[File.cs:123](vscode://file/C:/full/path/File.cs:123:1)`.
- Use the actual local checkout path. Include the line and column when known.
  Omit them when referencing a whole file.
- Use forward slashes inside URIs. Percent-encode spaces and other characters
  that require URL encoding.
- Do not use relative Markdown targets, raw Windows paths as link targets,
  or GitHub-style `#L123` anchors for local files.
- Use repository web links for remote code that is not available locally.
- Use the same VS Code URI format for session-record links.

## Git worktree layout

- Start from the active VS Code solution folder. In a multi-root workspace,
  select the folder for the requested repository; ask if it is ambiguous.
  Use the originating terminal's Git repository if the workspace is not known.
- Use `git -C <workspace-folder> worktree list --porcelain` to find the primary
  checkout (the first entry). For a bare repository or an unclear checkout,
  ask for a destination instead of guessing.
- Put new worktrees under `<primary-checkout-name>.worktrees` next to the
  primary checkout. For `D:\src\Example`, use `D:\src\Example.worktrees\api1`.
  Resolve that solution-relative path before passing it to `git worktree add`.
  Starting from a linked checkout must resolve to the same primary checkout,
  not create a nested worktree directory.
- For an unused service worktree, reuse the lowest numeric index whose canonical
  path is not open in any VS Code window. Follow the inventory rule above before
  `git worktree add`. Do not silently
  relocate or remove existing worktrees to enforce this layout. Before any
  migration or removal, review whether the worktree is still needed, including
  uncommitted and untracked files, detached or otherwise unpreserved commits,
  and active sessions or processes. Preserve needed work and use Git worktree
  commands rather than filesystem moves or recursive deletion.
- Worktree creation or migration does not change this session's originating
  Markdown record. Never create worktrees merely to maintain session records.

These are agent instructions, not a startup hook or a background transcript
service. The first update happens when the agent processes a prompt, not
merely when a terminal is opened. Do not claim a deterministic always-on
startup or streaming mechanism has been installed. This preference persists
for future sessions that load this user's Copilot instructions; already-running
sessions may need their instructions reloaded or the session restarted.

## Communication in my voice

- Read `%USERPROFILE%\.copilot\instructions\personal-voice.instructions.md` for evidence-based style guidance and optional turns of phrase.
- Apply that guide by default to any communication I request across agents, repositories, audiences, and channels.
  Do not require me to attach it or repeat this preference.
- Use a strictly formal agentic voice only when I explicitly request it or an equivalent formal style.
  Do not infer that exception from the audience, channel, technical topic, or a request to be professional.
  Apply the override only to the scope I request, then return to my default voice.
  Preserve factual limits and external-message attribution rules in either style.
- Write communications in my direct voice. Keep them natural, clear, and succinct.
- By default, keep my tone conversational and polite, not accusatory, overbearing, or overly formal.
  Make suggestions as shared possibilities. Do not turn a simple question into a demand or justification exercise.
- Write external messages as communications from me, not as reports from an assistant.
  This includes PR comments, reviews, descriptions, work items, email, and chat messages.
- Never mention agents, subagents, fleet names, role names, internal delegation, or handoffs in external messages.
  Do not use agent-by-agent sections or describe how the review team produced the findings.
- Combine internal findings into one coherent message. State the result, evidence, and requested action.
  Avoid robotic labels, repeated caveats, and process narration.
- Preserve factual limits. Do not invent personal actions, executed checks, human self-review, or approval.
- Keep internal attribution in the working conversation when needed, not in external messages.

## Match surrounding work

Apply "When in Rome: fit the surrounding work" in `%USERPROFILE%\.copilot\instructions\personal-fleet.instructions.md`.
Every author and reviewer must inspect local examples and fit the work's organization, vocabulary, voice, and conventions.
Keep architecture and quality values firm, but raise the bar through focused improvements rather than an imposed house style.
This applies across repositories, documents, specifications, code, tests, and configuration.
It does not change the default personal voice or its explicit formal-style exception.

# Personal engineering fleet

The user fleet is available across repositories from `%USERPROFILE%\.copilot\agents`:
`devon`, `archie`, `sree`, `quincy`, `manny`, `sammy`, `dommy`, and `brian`.
Read `%USERPROFILE%\.copilot\instructions\personal-fleet.instructions.md` before using or coordinating these roles.
It defines role selection, ASD-STE100-style English, GitOps style references, worktree isolation, and evidence rules.
Use the foreground session as coordinator unless the user assigns another coordinator.
Do not launch every role for a small task. Do not start background work without an assigned task.
Keep each assignment in its specified Git worktree. Use one writer per file.
Return delegated findings for one complete user-facing entry in the coordinator's existing workspace record.
Keep live agent definitions and session logs outside project repositories. A designated profile backup may hold copies of definitions.
These are persistent instructions, not a running service. New sessions load them; existing sessions may need a restart.
