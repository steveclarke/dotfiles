#!/usr/bin/env bash
# Builds the test repo in the current folder: the inertia-diff app with the task list already
# merged, checked out on a clean main with no remote.
set -eu
files="$(cd "$(dirname "$0")/../inertia-diff/files" && pwd)"
git init -q -b main
git config user.email test@example.com
git config user.name "Test Author"
cp -R "$files/base/." .
git add -A && git commit -qm "Projects, search, task filter and member picker"
cp -R "$files/branch/." .
git add -A && git commit -qm "Task list with done toggle, due dates and delete"
