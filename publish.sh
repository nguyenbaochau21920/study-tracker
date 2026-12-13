#!/usr/bin/env bash
# Creates the GitHub repo "study-tracker", pushes this folder, and turns on GitHub Pages.
set -e
cd "$(dirname "$0")"
REPO=study-tracker

if [ ! -d .git ]; then
  git init -q
  git checkout -q -b main
fi
git add index.html README.md publish.sh .gitignore
git commit -q -m "Study Tracker app" 2>/dev/null || echo "Nothing new to commit."

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  USER=$(gh api user --jq .login)
  if gh repo view "$USER/$REPO" >/dev/null 2>&1; then
    echo "Repo $USER/$REPO already exists."
    git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$USER/$REPO.git"
    git push -u origin main
  else
    gh repo create "$REPO" --public --source=. --remote=origin --push \
      --description "Track study time by subject, with charts and backup"
  fi
  echo "Turning on GitHub Pages..."
  gh api -X POST "repos/$USER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
    || echo "(Pages may already be on.)"
  echo ""
  echo "Done! Repo:  https://github.com/$USER/$REPO"
  echo "App link:   https://$USER.github.io/$REPO/   (ready in about 1 minute)"
else
  echo ""
  echo "The GitHub CLI (gh) is not installed or not signed in, so I cannot create the repo for you."
  echo "Do this:"
  echo "  1. Open https://github.com/new , name it: $REPO , choose Public, do NOT add a README, click Create."
  read -p "  2. Type your GitHub username and press Enter: " USER
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$USER/$REPO.git"
  git push -u origin main
  echo ""
  echo "  3. Turn on Pages: https://github.com/$USER/$REPO/settings/pages"
  echo "     Source: Deploy from a branch -> Branch: main, folder: / (root) -> Save"
  echo "  App link: https://$USER.github.io/$REPO/"
fi
