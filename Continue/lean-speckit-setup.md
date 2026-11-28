# Restore official Spec Kit lean for `jjolo`

This backup targets Specify CLI **1.4.5** and Continue CLI **1.5.47**. It uses the official bundled `lean` preset and the generic integration. The Continue adapter resolves upstream commands. It does not replace them or impose a personal implementation workflow.

## Restore the Continue files

From the root of this backup repository:

```powershell
$continue = Join-Path $env:USERPROFILE '.continue'
New-Item -ItemType Directory -Path (Join-Path $continue 'rules') -Force | Out-Null
Copy-Item -LiteralPath '.\Continue\rules\lean-spec-kit.md', '.\Continue\rules\speckit.md' -Destination (Join-Path $continue 'rules')
```

`lean-spec-kit.md` supplies always-on writing guidance. Continue CLI loads it from the global rules directory. `speckit.md` is the invocation adapter; it is not always applied.

For an existing `%USERPROFILE%\.continue\config.yaml`, merge the `speckit` entry under `prompts:` from [config.yaml.example](config.yaml.example). Keep your models, credentials, and other prompts. If you are restoring the fleet, [fleet.yaml.example](fleet.yaml.example) already contains the same entry. Continue CLI uses the selected YAML's `prompts:` list for slash commands; copying the adapter alone does not register `/speckit` in `jjolo`.

If you also use the Continue **VS Code extension**, copy [speckit.prompt](prompts/speckit.prompt) to `%USERPROFILE%\.continue\prompts` and verify discovery separately. The extension prompt targets the same global adapter. It is not the CLI registration.

## Install Specify

```powershell
winget install --id=astral-sh.uv -e
```

In a new terminal:

```powershell
uv python install 3.11
uv tool install --python 3.11 specify-cli==1.4.5
uv tool update-shell
```

If uv already installed a different version, add `--force` to the install command. Restart VS Code if the integrated terminal cannot find `specify`. Set `$env:PYTHONUTF8 = '1'` if console encoding causes errors.

```powershell
$env:PYTHONUTF8 = '1'
Get-Command specify
specify version --json
specify preset --help
```

## Run from the intended project

Start `jjolo` in the target Git worktree or service root. Use a tool-capable model. Type `/speckit` in the running session and confirm the command appears. Run one stage at a time, for example:

```text
/speckit constitution Establish this project's constitution.
/speckit specify <feature description and explicit feature directory>
/speckit plan <implementation context>
/speckit tasks
/speckit analyze
/speckit implement
/speckit converge
```

Use the [adapter's preflight](rules/speckit.md). It can initialize a new project after checking for conflicts. Before it writes, inspect the project and preserve local work. Do not rerun `specify init` over an established project. If the existing integration or preset conflicts, review it before any migration. Do not force initialization or remove unrelated presets.

For a new project you choose to set up manually, start from its root and use:

```powershell
specify init --here --integration generic --script ps `
  --integration-options "--commands-dir '.specify\commands'"
specify preset add lean
specify integration list
specify preset list --json
specify artifact info command:speckit.specify --json
```

The preset ID is `lean`, not the older custom `lean-speckit`. The artifact result for `speckit.specify` must resolve to the official preset. For commands it does not replace, the adapter uses the generated generic command files. Project `.specify` state, constitutions, and feature artifacts remain with their projects. Do not copy them from this profile backup.

[Spec Kit installation](https://github.github.io/spec-kit/installation.html) · [Generic integration](https://github.github.io/spec-kit/integrations/generic.html) · [Official lean preset](https://github.com/github/spec-kit/tree/v1.4.5/presets/lean)
