#!/usr/bin/env bash
# Builds the test repo in the current folder: the rails-diff app with payment reminders already
# merged, checked out on a clean master with no remote.
set -eu
files="$(cd "$(dirname "$0")/../rails-diff/files" && pwd)"
git init -q -b master
git config user.email test@example.com
git config user.name "Test Author"
cp -R "$files/base/." .
git add -A && git commit -qm "Clients, invoices and payments"
cp -R "$files/branch/." .
git add -A && git commit -qm "Payment reminders"
