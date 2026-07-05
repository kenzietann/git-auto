# gitauto.ps1 - GitHub workflow automation script for Windows
# Author: @kenzietann

param(
    [Parameter(ValueFromRemainingArguments=$true)]
    [string[]]$Commands
)

function Init-Cz {
    if (-not (Get-Command cz -ErrorAction SilentlyContinue)) {
        Write-Host "Commitizen not found. Please install it manually:"
        Write-Host "npm install -g commitizen cz-conventional-changelog"
        exit 1
    }

    if (-not (Test-Path ".czrc")) {
        '{ "path": "cz-conventional-changelog" }' | Out-File -FilePath ".czrc" -Encoding utf8
        '.czrc' | Add-Content -Path ".gitignore"
        Write-Host ".czrc created successfully!"
    }
}

function New-Branch {
    $branch_name = Read-Host "What is your new branch name? (feature/issue-x)"

    if ([string]::IsNullOrEmpty($branch_name)) {
        Write-Host "Branch name cannot be empty"
        exit 1
    }

    git checkout -b $branch_name
    Write-Host "Successfully created branch and checked out!`nYour new branch: $branch_name"
}

function Push-Changes {
    Init-Cz

    $branch_name = git branch --show-current

    $file_staging = Read-Host "Are you going to stage all files? (Y/n)"
    if ([string]::IsNullOrEmpty($file_staging) -or $file_staging -eq "Y" -or $file_staging -eq "y") {
        git add .
    } else {
        $file_names = Read-Host "Enter your file names (space separated)"
        git add $file_names.Split(" ")
    }

    git cz
    git push origin $branch_name
    $remote = git config --get remote.origin.url
    Write-Host "Successfully pushed to $remote"
}

function Create-PR {
    $pr_title = Read-Host "Enter your Pull Request title"
    $description = Read-Host "Enter your description of changes for this PR"

    if ([string]::IsNullOrEmpty($pr_title)) {
        Write-Host "Pull Request title cannot be empty"
        exit 1
    }

    gh pr create --title $pr_title --body $description
}

function Merge-PR {
    $merge_method = Read-Host "Enter your merge method (merge (default)/squash/rebase)"

    if ([string]::IsNullOrEmpty($merge_method)) {
        gh pr merge --merge
    } else {
        gh pr merge --$merge_method
    }

    $branch_del = Read-Host "Merged successfully! Do you want to delete the branch? (Y/n)"
    if ([string]::IsNullOrEmpty($branch_del) -or $branch_del -eq "Y" -or $branch_del -eq "y") {
        $current_branch = git branch --show-current
        git checkout main
        git branch -D $current_branch
        git pull origin main
    } else {
        git checkout main
        git pull origin main
    }
}

function Code-Review {
    gh pr list
    $pr_num = Read-Host "Enter the Pull Request number that you want to review"

    if ([string]::IsNullOrEmpty($pr_num)) {
        Write-Host "Pull Request number cannot be empty"
        exit 1
    }

    gh pr checkout $pr_num
    gh pr view
    gh pr diff | more

    $review = Read-Host "What is your review? (approve/request-changes/comment (default))"
    $review_comment = Read-Host "Enter your message/comment"

    if ([string]::IsNullOrEmpty($review) -or $review -eq "comment") {
        gh pr review --comment -b $review_comment
    } elseif ($review -eq "approve") {
        gh pr review --approve -b $review_comment
    } else {
        gh pr review --request-changes -b $review_comment
    }
}

function New-Repo {
    $repo_name = Read-Host "Repository name"
    $visibility = Read-Host "Visibility (public/private)"
    $description = Read-Host "Short description"
    $existing = Read-Host "Do you have an existing project? (Y/n)"

    if ([string]::IsNullOrEmpty($repo_name)) {
        Write-Host "Repository name cannot be empty"
        exit 1
    }

    if ([string]::IsNullOrEmpty($existing) -or $existing -eq "Y" -or $existing -eq "y") {
        git init
        git add .
        $initial_commit = Read-Host "Enter your initial commit message (empty for 'Initial Commit')"
        if ([string]::IsNullOrEmpty($initial_commit)) {
            git commit -m "Initial Commit"
        } else {
            git commit -m $initial_commit
        }
        gh repo create $repo_name --$visibility --description $description --source=. --push
        Write-Host "Repository created and pushed successfully!"
    } else {
        gh repo create $repo_name --$visibility --description $description --clone
        $items = Get-ChildItem -Path $repo_name -Force
        foreach ($item in $items) {
            Move-Item -Path $item.FullName -Destination . -Force
        }
        Remove-Item -Path $repo_name -Force
        $username = gh api user --jq .login
        Write-Host "Repository created successfully!`nhttps://github.com/$username/$repo_name"
    }
}

function Show-Help {
    Write-Host "
Usage: .\gitauto.ps1 <command> [command2] [command3] ...

Commands:
  branch  - Create a new GitHub branch
  push    - Stage, commit and push to repository
  pr      - Create a Pull Request
  review  - Review a Pull Request
  merge   - Merge a Pull Request to main
  new     - Create a new GitHub repository

Options:
  -h, help  - Show this help message

Examples:
  .\gitauto.ps1 branch
  .\gitauto.ps1 push
  .\gitauto.ps1 pr review merge
  .\gitauto.ps1 branch push pr
"
}

foreach ($cmd in $Commands) {
    switch ($cmd) {
        "branch" { New-Branch }
        "push"   { Push-Changes }
        "pr"     { Create-PR }
        "review" { Code-Review }
        "merge"  { Merge-PR }
        "new"    { New-Repo }
        { $_ -eq "-h" -or $_ -eq "help" } { Show-Help }
        default  { Write-Host "Unknown command: $cmd. Run '.\gitauto.ps1 -h' for help." }
    }
}