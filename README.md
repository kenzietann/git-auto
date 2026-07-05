# gitauto

A personal CLI tool that automates repetitive GitHub workflows — so you spend less time typing git commands and more time actually building things.

## ⚠️ Security Notice

This script requires elevated privileges to install and interacts with your GitHub account via GitHub CLI. Always read the source code before running any script from the internet. If you did not get this directly from [@kenzietann](https://github.com/kenzietann/git-auto), verify the source before running it.

## What it does

Instead of running `git checkout -b`, `git add`, `git commit`, `git push`, `gh pr create` one by one every time, `gitauto` wraps them into simple commands you can chain together.

## Prerequisites

Make sure the following are installed before continuing:

- [Git](https://git-scm.com/downloads)
- [GitHub CLI](https://cli.github.com/) — run `gh auth login` after installing
- [Node.js](https://nodejs.org/) — required for Commitizen
- Commitizen — installed automatically on first `gitauto push`, or manually with `npm install -g commitizen cz-conventional-changelog`

## Installation

### Mac / Linux

```bash
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
sudo cp git-auto.sh /usr/local/bin/gitauto
sudo chmod +x /usr/local/bin/gitauto
```

Verify it works:

```bash
gitauto -h
```

### Windows (PowerShell)

```powershell
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
New-Item -ItemType Directory -Path "$HOME\scripts" -Force
Copy-Item git-auto.ps1 "$HOME\scripts\git-auto.ps1"
```

Then add the alias to your PowerShell profile so you can run `gitauto` from anywhere:

```powershell
notepad $PROFILE
```

Add this line and save:

```powershell
Set-Alias gitauto "$HOME\scripts\git-auto.ps1"
```

Restart PowerShell, then verify:

```powershell
gitauto -h
```

### Windows (CMD)

```cmd
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
copy git-auto.cmd C:\Windows\System32\gitauto.cmd
```

Verify it works:

```cmd
gitauto -h
```

> **Note:** Copying to `C:\Windows\System32` requires administrator privileges. Right-click Command Prompt and select "Run as administrator" first.

## Usage

```bash
gitauto <command> [command2] [command3] ...
```

## Commands

| Command | Description |
|---------|-------------|
| `branch` | Create and checkout a new branch |
| `push` | Stage, commit and push to remote |
| `pr` | Create a Pull Request |
| `review` | Review an open Pull Request |
| `merge` | Merge a Pull Request into main |
| `new` | Create a new GitHub repository |

## Examples

```bash
gitauto branch
gitauto push
gitauto pr
gitauto pr review merge
gitauto branch push pr
gitauto -h
```

## Dependencies

- [GitHub CLI](https://cli.github.com/) — for PR and repo management
- [Commitizen](https://commitizen-tools.github.io/commitizen/) — for structured commits

## Author

Made by [@kenzietann](https://github.com/kenzietann)