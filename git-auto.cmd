@echo off
setlocal enabledelayedexpansion

:main
if "%1"=="" (
    call :show_help
    exit /b
)

for %%a in (%*) do (
    if "%%a"=="branch" call :new_branch
    if "%%a"=="issue" call :create_issue
    if "%%a"=="push" call :push_changes
    if "%%a"=="pr" call :create_pr
    if "%%a"=="review" call :code_review
    if "%%a"=="merge" call :merge_pr
    if "%%a"=="new" call :new_repo
    if "%%a"=="-h" call :show_help
    if "%%a"=="help" call :show_help
)
exit /b

:new_branch
gh issue list --state closed --limit 1
echo This is your last closed issue
set /p branch_name="What is your new branch name? (feature/issue-x): "
if "!branch_name!"=="" (
    echo Branch name cannot be empty
    exit /b 1
)
git checkout -b !branch_name!
echo Successfully created branch and checked out!
echo Your new branch: !branch_name!
exit /b

:create_issue
set /p issue_name="What is your new issue name?: "
set /p description="Enter your issue description: "
if "!issue_name!"=="" (
    echo Issue title cannot be empty
    exit /b 1
)
gh issue create --title "!issue_name!" --body "!description!"
exit /b

:push_changes
call :init_cz
for /f %%i in ('git branch --show-current') do set branch_name=%%i
set /p file_staging="Are you going to stage all files? (Y/n): "
if "!file_staging!"=="" set file_staging=Y
if /i "!file_staging!"=="Y" (
    git add .
) else (
    set /p file_names="Enter your file names (space separated): "
    git add !file_names!
)
git cz
git push origin !branch_name!
for /f %%i in ('git config --get remote.origin.url') do echo Successfully pushed to %%i
exit /b

:create_pr
set /p pr_title="Enter your Pull Request title: "
set /p description="Enter your description of changes for this PR: "
if "!pr_title!"=="" (
    echo Pull Request title cannot be empty
    exit /b 1
)
set /p issue_close="Do you want to close any issues? (Y/n): "
if "!issue_close!"=="" set issue_close=Y
if /i "!issue_close!"=="Y" (
    gh issue list
    set /p issue_number="Enter the issue number: "
    gh pr create --title "!pr_title!" --body "!description! Closes #!issue_number!"
) else (
    gh pr create --title "!pr_title!" --body "!description!"
)
exit /b

:merge_pr
set /p merge_method="Enter your merge method (merge (default)/squash/rebase): "
if "!merge_method!"=="" (
    gh pr merge --merge
) else (
    gh pr merge --!merge_method!
)
set /p branch_del="Merged successfully! Do you want to delete the branch? (Y/n): "
if "!branch_del!"=="" set branch_del=Y
if /i "!branch_del!"=="Y" (
    for /f %%i in ('git branch --show-current') do set current_branch=%%i
    git checkout main
    git branch -D !current_branch!
    git pull origin main
) else (
    git checkout main
    git pull origin main
)
exit /b

:code_review
gh pr list
set /p pr_num="Enter the Pull Request number that you want to review: "
if "!pr_num!"=="" (
    echo Pull Request number cannot be empty
    exit /b 1
)
gh pr checkout !pr_num!
gh pr view
gh pr diff | more
set /p review="What is your review? (approve/request-changes/comment (default)): "
set /p review_comment="Enter your message/comment: "
if "!review!"=="" set review=comment
if "!review!"=="comment" (
    gh pr review --comment -b "!review_comment!"
) else if "!review!"=="approve" (
    gh pr review --approve -b "!review_comment!"
) else (
    gh pr review --request-changes -b "!review_comment!"
)
exit /b

:new_repo
set /p repo_name="Repository name: "
set /p visibility="Visibility (public/private): "
set /p description="Short description: "
set /p existing="Do you have an existing project? (Y/n): "
if "!repo_name!"=="" (
    echo Repository name cannot be empty
    exit /b 1
)
if "!existing!"=="" set existing=Y
if /i "!existing!"=="Y" (
    git init
    git add .
    set /p initial_commit="Enter your initial commit message (empty for 'Initial Commit'): "
    if "!initial_commit!"=="" set initial_commit=Initial Commit
    git commit -m "!initial_commit!"
    gh repo create !repo_name! --!visibility! --description "!description!" --source=. --push
    echo Repository created and pushed successfully!
) else (
    gh repo create !repo_name! --!visibility! --description "!description!" --clone
    xcopy /s /e /h !repo_name!\* . >nul 2>&1
    rmdir /s /q !repo_name!
    for /f %%i in ('gh api user --jq .login') do echo Repository created! https://github.com/%%i/!repo_name!
)
exit /b

:init_cz
where cz >nul 2>&1
if errorlevel 1 (
    echo Commitizen not found. Please install it manually:
    echo npm install -g commitizen cz-conventional-changelog
    exit /b 1
)
if not exist ".czrc" (
    echo { "path": "cz-conventional-changelog" } > .czrc
    echo .czrc >> .gitignore
    echo .czrc created successfully!
)
exit /b

:show_help
echo.
echo Usage: git-auto.cmd ^<command^> [command2] [command3] ...
echo.
echo Commands:
echo   branch  - Create a new GitHub branch
echo   issue   - Create an issue
echo   push    - Stage, commit and push to repository
echo   pr      - Create a Pull Request
echo   review  - Review a Pull Request
echo   merge   - Merge a Pull Request to main
echo   new     - Create a new GitHub repository
echo.
echo Options:
echo   -h, help  - Show this help message
echo.
echo Examples:
echo   git-auto.cmd branch
echo   git-auto.cmd issue
echo   git-auto.cmd push
echo   git-auto.cmd pr review merge
echo   git-auto.cmd branch push pr
echo.
exit /b