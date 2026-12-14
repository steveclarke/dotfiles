#!/usr/bin/env bash
# Builds the test repo in the current folder: files/base committed on main,
# files/branch committed on top of it on the task-list branch.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
git init -q -b main
git config user.email test@example.com
git config user.name "Test Author"
cp -R "$here/files/base/." .
git add -A && git commit -qm "Projects, search, task filter and member picker"
git checkout -qb task-list
cp -R "$here/files/branch/." .
git add -A && git commit -qm "Task list with done toggle, due dates and delete"
