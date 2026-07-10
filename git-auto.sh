#!/bin/bash

init_cz(){
  if ! command -v cz &> /dev/null; then
    echo "Commitizen not found. Installing..."
    npm install -g commitizen cz-conventional-changelog
  fi

  if [ ! -f ".czrc" ]; then
    echo '{ "path": "cz-conventional-changelog" }' > .czrc
    echo '.czrc' >> .gitignore
    echo ".czrc created successfully!"
  fi
}

new_branch(){
  gh issue list --state closed --limit 1
  
  read -rp $'This is your last closed issue\nWhat is your new branch name? (feature/issue-x): ' branch_name

  if [ -z "$branch_name" ]; then
    echo "Branch name cannot be empty"
    exit 1
  fi

  git checkout -b "$branch_name"
  echo -e "Successfully created branch and checked out!\nYour new branch: $branch_name"
}

issue(){
  read -rp "What is your new issue name?: " issue_name
  read -rp "Enter your issue description: " description

  if [ -z "$issue_name" ]; then
    echo "Issue title cannot be empty"
    exit 1
  fi

  gh issue create --title "$issue_name" --body "$description" 
}

push(){
  init_cz

  if [ -z "$branch_name" ]; then
    branch_name=$(git branch --show-current)
  fi

  read -rp "Are you going to stage all files? (Y/n) " file_staging
  if [[ -z "$file_staging" || "$file_staging" == "Y" || "$file_staging" == "y" ]]; then
    git add .
  else
    read -rp "Enter your file names (space separated): " -a file_name
    git add "${file_name[@]}"
  fi

  git cz
  git push origin "$branch_name"
  echo "Successfully pushed to $(git config --get remote.origin.url)"
}

create_pr(){
  read -rp "Enter your Pull Request title: " pr_title
  read -rp "Enter your description of changes for this PR: " description

  read -rp "Do you want to close any issues? (Y/n): " issue_close


  if [ -z "$pr_title" ]; then
    echo "Pull Request title cannot be empty"
    exit 1
  fi

  if [[ -z "$issue_close" || "$issue_close" == "Y" || "$issue_close" == "y" ]]; then
    gh issue list
    read -rp "Enter the issue number: " issue_number
    gh pr create --title "${pr_title}" --body "${description} Closes #${issue_number}"
  else
    gh pr create --title "${pr_title}" --body "${description}"
  fi
 
}

merge_pr(){
  read -rp "Enter your merge method (merge (default)/squash/rebase): " merge_method

  if [ -z "$merge_method" ]; then
    gh pr merge --merge
  else
    gh pr merge --"$merge_method"
  fi

  read -rp "Merged successfully! Do you want to delete the branch? (Y/n): " branch_del
  if [[ -z "$branch_del" || "$branch_del" == "Y" || "$branch_del" == "y" ]]; then
    current_branch=$(git branch --show-current)
    git checkout main
    git branch -D "$current_branch"
    git pull origin main
  else
    git checkout main
    git pull origin main
  fi
}

code_review(){
  gh pr list
  read -rp "Enter the Pull Request number that you want to review: " pr_num

  if [ -z "$pr_num" ]; then
    echo "Pull Request number cannot be empty"
    exit 1
  fi

  gh pr checkout "$pr_num"
  gh pr view
  gh pr diff | less

  read -rp "What is your review? (approve/request-changes/comment (default)): " review
  read -rp "Enter your message/comment: " review_comment

  if [[ -z "$review" || "$review" == "comment" ]]; then
    gh pr review --comment -b "${review_comment}"
  elif [[ "$review" == "approve" ]]; then
    gh pr review --approve -b "${review_comment}"
  else
    gh pr review --request-changes -b "${review_comment}"
  fi
}

new_repo(){
  read -rp "Repository name: " repo_name
  read -rp "Visibility (public/private): " visibility
  read -rp "Short description: " description
  read -rp "Do you have an existing project? (Y/n): " existing

  if [ -z "$repo_name" ]; then
    echo "Repository name cannot be empty"
    exit 1
  fi

  if [[ -z "$existing" || "$existing" == "Y" || "$existing" == "y" ]]; then
    git init
    git add .
    read -rp "Enter your initial commit message (empty for 'Initial Commit'): " initial_commit
    if [ -z "$initial_commit" ]; then
      git commit -m "Initial Commit"
    else
      git commit -m "$initial_commit"
    fi
    gh repo create "$repo_name" --"$visibility" --description "$description" --source=. --push
    echo "Repository created and pushed successfully!"
  else
    gh repo create "$repo_name" --"$visibility" --description "$description" --clone
    mv "$repo_name"/* . 2>/dev/null
    mv "$repo_name"/.* . 2>/dev/null
    rmdir "$repo_name"
    echo -e "Repository created successfully!\nhttps://github.com/$(gh api user --jq .login)/$repo_name"
  fi
}

help(){
  echo "
Usage: gitauto <command> [command2] [command3] ...

Commands:
  branch  - Create a new GitHub branch
  issue   - Create an issue
  push    - Stage, commit and push to repository
  pr      - Create a Pull Request
  review  - Review a Pull Request
  merge   - Merge a Pull Request to main
  new     - Create a new GitHub repository

Options:
  -h, help  - Show this help message

Examples:
  gitauto branch
  gitauto push
  gitauto pr review merge
  gitauto branch push pr
"
}

for arg in "$@"; do
  case $arg in
    branch) new_branch ;;
    issue) issue;;
    push) push ;;
    pr) create_pr ;;
    review) code_review ;;
    merge) merge_pr ;;
    new) new_repo ;;
    -h|help) help ;;
    *) echo "Unknown command: $arg. Run 'gitauto -h' for help." ;;  
  esac
done