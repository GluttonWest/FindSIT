# FindSIT
FindSIT – An AI-integrated campus Lost &amp; Found Information Retrieval system built with Python, Flask, SQLite, TF-IDF, Weighted Zone Scoring, and all-MiniLM-L6-v2 hybrid semantic search.

## Push an existing local project to GitHub

Put the project files in the local repository folder, then open a terminal there. Create an empty repository on GitHub first (do not initialize it with a README or other files).

If the project folder is not already a Git repository, initialize it and make the first commit:

```bash
git init -b main
git add .
git commit -m "Initial commit"
```

If it is already a Git repository, skip `git init`; stage and commit any uncommitted project files with `git add .` and `git commit`.

Connect the local repository to GitHub and push:

```bash
git remote add origin https://github.com/<YOUR-USERNAME>/<YOUR-REPOSITORY>.git
git push -u origin HEAD
```

If `origin` is already configured, update it to the GitHub URL with `git remote set-url origin https://github.com/<YOUR-USERNAME>/<YOUR-REPOSITORY>.git` instead of adding it. Replace the placeholders with your GitHub username and repository name. Check that `.env` files, credentials, and other private data are not included before committing.
