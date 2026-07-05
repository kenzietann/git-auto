# gitauto

A personal CLI tool that automates repetitive GitHub workflows — so you spend less time typing git commands and more time actually building things.

## What it does

Instead of running `git checkout -b`, `git add`, `git commit`, `git push`, `gh pr create` one by one every time, `gitauto` wraps them into simple commands you can chain together.

## Installation

### Prerequisites

Make sure the following are installed before continuing:

- [Git](https://git-scm.com/downloads)
- [GitHub CLI](https://cli.github.com/) — run `gh auth login` after installing
- [Node.js](https://nodejs.org/) — required for Commitizen
- Commitizen — installed automatically on first `gitauto push`, or manually with `npm install -g commitizen cz-conventional-changelog`

### Install gitauto

Clone the repository and copy the script to your PATH:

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
gitauto branch          # create a new branch
gitauto push            # commit and push
gitauto pr              # open a PR
gitauto pr review merge # chain multiple commands
gitauto -h              # show help
```

## Dependencies

- [GitHub CLI](https://cli.github.com/) — for PR and repo management
- [Commitizen](https://commitizen-tools.github.io/commitizen/) — for structured commits

## Author

Made by [@kenzietann](https://github.com/kenzietann)