# Git and GitHub

Git remembers every version of the folder. GitHub keeps a copy online. Together they are your undo button, your backup and the way changes get to your other machines.

## The daily commands

| Short | Full command | What it does |
| --- | --- | --- |
| `gs` | `git status` | What has changed? |
| | `git diff` | Show the changes |
| `ga` | `git add .` | Include all changes in the next commit |
| `gc "..."` | `git commit -m "..."` | Save them with a message |
| `gp` | `git push` | Send them to GitHub |
| | `git pull` | Get changes from GitHub |

Commit after each change that works, with a message that says why. "Turn off power saving, Wi-Fi kept dropping" helps you in a year. "update" doesn't.

## Work with two machines

Always start with `git pull` and end with `gp`. If you changed things on both and Git complains:

```sh
git pull --rebase
```

If both changed the same line, Git marks the place in the file with `<<<<<<<` and `>>>>>>>`. Edit the file so that it is right, remove the marks, then run `ga` and `git rebase --continue`.

## Try something big

A **branch** is a copy where you can experiment:

```sh
git switch -c try-niri       # make a branch and go there
# change, update, commit...
git switch main              # back to normal
git merge try-niri           # take the experiment over
git branch -D try-niri       # or throw it away
```

## Undo

| Situation | Command |
| --- | --- |
| Throw away changes to a file | `git restore <file>` |
| Undo a commit, but keep the history | `git revert <commit>` |
| See old versions of a file | `git log -p <file>` |
| Look at the whole folder as it was | `git switch --detach <commit>`, then `git switch main` |

## Public repository notes

This repository is public. It currently holds your name, your email address and the hash of your password. A hash can be guessed when the password is short, so move the password hash to sops (chapter 15) and rotate it.

Parts of DoomFramework came from other projects under the MIT license. That license asks you to keep their copyright notices in copies you share. The notices were taken out, so restore them if you redistribute or keep this repository public.
