#!/usr/bin/env bash
# Builds the test repo in the current folder: files/base committed on master (no remote, as
# in a self-hosted repo), files/branch committed on top of it on the payment-reminders branch.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
git init -q -b master
git config user.email test@example.com
git config user.name "Test Author"
cp -R "$here/files/base/." .
git add -A && git commit -qm "Clients, invoices and payments"
git checkout -qb payment-reminders
cp -R "$here/files/branch/." .
git add -A && git commit -qm "Payment reminders"
