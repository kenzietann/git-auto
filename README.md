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

### Windows

```cmd
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
copy git-auto.cmd %LOCALAPPDATA%\Microsoft\WindowsApps\gitauto.cmd
```

Verify it works:

```cmd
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

## 日本語

## ⚠️ セキュリティに関する注意

このスクリプトはGitHub CLIを通じてあなたのGitHubアカウントにアクセスします。インターネット上のスクリプトを実行する前に、必ずソースコードを確認してください。[@kenzietann](https://github.com/kenzietann/git-auto) から直接入手したものでない場合は、実行前にソースを確認してください。

### 必要なツール

以下のツールを先にインストールしてください：

- [Git](https://git-scm.com/downloads)
- [GitHub CLI](https://cli.github.com/) — インストール後に `gh auth login` を実行
- [Node.js](https://nodejs.org/) — Commitizen に必要
- Commitizen — 初回 `gitauto push` 時に自動インストール、または手動で `npm install -g commitizen cz-conventional-changelog`

### インストール方法

#### Mac / Linux

```bash
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
sudo cp git-auto.sh /usr/local/bin/gitauto
sudo chmod +x /usr/local/bin/gitauto
```

動作確認：

```bash
gitauto -h
```

#### Windows

```cmd
git clone https://github.com/kenzietann/git-auto.git
cd git-auto
copy git-auto.cmd %LOCALAPPDATA%\Microsoft\WindowsApps\gitauto.cmd
```

動作確認：

```cmd
gitauto -h
```

### コマンド一覧

| コマンド | 説明 |
|---------|------|
| `branch` | 新しいブランチを作成してチェックアウト |
| `push` | ファイルをステージ、コミット、プッシュ |
| `pr` | プルリクエストを作成 |
| `review` | プルリクエストをレビュー |
| `merge` | プルリクエストをmainにマージ |
| `new` | 新しいGitHubリポジトリを作成 |

## プロンプトの翻訳

スクリプト実行中に表示されるプロンプトの日本語訳です。

### branch
- `What is your new branch name? (feature/issue-x)` — 新しいブランチ名を入力してください（例：feature/issue-1）

### push
- `Are you going to stage all files? (Y/n)` — 全てのファイルをステージしますか？
- `Enter your file names (space separated)` — ファイル名をスペース区切りで入力してください

### pr
- `Enter your Pull Request title` — プルリクエストのタイトルを入力してください
- `Enter your description of changes for this PR` — 変更内容の説明を入力してください

### review
- `Enter the Pull Request number that you want to review` — レビューするプルリクエスト番号を入力してください
- `What is your review? (approve/request-changes/comment (default))` — レビュー内容を選択してください
- `Enter your message/comment` — コメントを入力してください

### merge
- `Enter your merge method (merge (default)/squash/rebase)` — マージ方法を選択してください
- `Merged successfully! Do you want to delete the branch? (Y/n)` — マージ完了！ブランチを削除しますか？

### new
- `Repository name` — リポジトリ名を入力してください
- `Visibility (public/private)` — 公開設定を選択してください
- `Short description` — 簡単な説明を入力してください
- `Do you have an existing project? (Y/n)` — 既存のプロジェクトがありますか？
- `Enter your initial commit message (empty for 'Initial Commit')` — 最初のコミットメッセージを入力してください（空白の場合は「Initial Commit」）