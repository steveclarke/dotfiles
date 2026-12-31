#!/usr/bin/env bats
# tools/gh-by-owner: each command reaches the sign-in folder of the owner it is about.
# The real gh is a stand-in that prints the folder it was given, so no token or network is used.

setup() {
  GH_LAUNCHER="${GH_LAUNCHER:-${BATS_TEST_DIRNAME}/../tools/gh-by-owner/gh}"
  HOME="$BATS_TEST_TMPDIR"
  export HOME GIT_CONFIG_NOSYSTEM=1
  unset GH_TOKEN GITHUB_TOKEN GH_CONFIG_DIR GH_REPO GH_OWNERS_DIR XDG_CONFIG_HOME
  export GH_BY_OWNER_REAL="$HOME/real-gh"
  cat > "$GH_BY_OWNER_REAL" <<'GH'
#!/bin/sh
echo "$(basename "${GH_CONFIG_DIR:-default}")"
[ "$1 $2" = "auth git-credential" ] && cat
[ -z "$FAIL" ] || exit 1
exit 0
GH
  chmod +x "$GH_BY_OWNER_REAL"
  mkdir -p "$HOME/.config/gh-owners/acme" "$HOME/.config/gh-owners/church"
  touch "$HOME/.config/gh-owners/acme/hosts.yml" "$HOME/.config/gh-owners/church/hosts.yml"
  cd "$HOME"
}

# picks <folder> <gh arguments...>
picks() {
  local want=$1 got; shift
  got=$("$GH_LAUNCHER" "$@" </dev/null 2>/dev/null | head -1)
  [ "$got" = "$want" ] || { echo "gh $* used $got, not $want"; return 1; }
}

repo_at() { git init -q "$1"; git -C "$1" remote add "${3:-origin}" "$2"; }

@test "-R names the owner in every form, before the folder" {
  repo_at here https://github.com/church/app.git; cd here
  picks acme pr view 1 -R acme/app
  picks acme pr view 1 --repo acme/app
  picks acme pr view 1 --repo=acme/app
  picks acme pr view 1 -Racme/app
  picks acme pr view 1 -R github.com/acme/app
  picks acme pr view 1 -R https://github.com/acme/app
  picks acme pr view 1 -R ACME/app
}

@test "the current folder's repository, over HTTPS and SSH" {
  repo_at https https://github.com/acme/app.git
  repo_at ssh git@github.com:church/app.git
  repo_at port ssh://git@github.com:22/acme/app
  repo_at other git@docker.home:steve/app.git
  cd "$HOME/https"; picks acme pr list
  cd "$HOME/ssh"; picks church pr list; picks church run list; picks church auth token
  cd "$HOME/port"; picks acme pr list
  cd "$HOME/other"; picks default pr list
  cd "$HOME"; picks default pr list
}

@test "several remotes: gh's own order, and the repository gh was told to use" {
  repo_at fork git@github.com:church/app.git; cd fork
  git remote add upstream git@github.com:acme/app.git
  picks acme pr list
  git config remote.origin.gh-resolved base
  picks church pr list
  git config remote.origin.gh-resolved acme/app
  picks acme pr list
}

@test "GH_REPO names the owner for auth token and other commands" {
  GH_REPO=acme/app picks acme auth token
  GH_REPO=acme/app picks acme pr list
  picks default auth token
}

@test "an address given as an argument" {
  picks acme pr view https://github.com/acme/app/pull/4
  picks church issue view https://github.com/church/app/issues/9
}

@test "text that holds an address or a flag never picks the owner" {
  repo_at here https://github.com/church/app.git; cd here
  picks church pr comment 1 --body "https://github.com/acme/app/pull/4"
  picks church pr comment 1 -b "https://github.com/acme/app/pull/4"
  picks church pr create --title "https://github.com/acme/app" --body "-R acme/app"
  picks church api repos/church/app/issues/1/comments -f body="see repo:acme/app"
}

@test "api: the path, a full address, the folder's placeholder, search and GraphQL" {
  repo_at here https://github.com/church/app.git
  picks acme api repos/acme/app/pulls/1
  picks acme api /repos/acme/app
  picks acme api -X POST repos/acme/app/statuses/abc -f state=success
  picks acme api --paginate --slurp "https://api.github.com/repos/acme/app/pulls"
  picks acme api -H "Accept: x" orgs/acme/teams
  picks acme api "search/issues?q=repo:acme/app+is:pr"
  picks acme api -X GET search/issues -f q="org:acme is:pr"
  picks acme api graphql -f query='query($o:String!){repository(owner:$o){id}}' -f owner=acme
  picks acme api graphql -f query='{repository(owner: "acme", name: "app"){id}}'
  picks acme api graphql -f query='{organization(login:"acme"){id}}'
  picks default api user
  picks default api rate_limit
  cd here
  picks church api 'repos/{owner}/{repo}/pulls'
  picks default api user
}

@test "search and repo commands" {
  repo_at here https://github.com/church/app.git; cd here
  picks acme search prs --owner acme --state open
  picks acme search code "foo repo:acme/app"
  picks acme search prs --repo acme/app
  picks acme repo view acme/app
  picks acme repo clone acme/app
  picks acme repo list acme --limit 5
  picks acme secret list --org acme
  picks church repo view
  picks default repo list
}

@test "an owner with no folder, and one that only starts the same, use the normal sign-in" {
  picks default pr view 1 -R stranger/app
  picks default pr view 1 -R acme-two/app
}

@test "a sign-in the caller chose is left alone" {
  GH_TOKEN=x picks default pr view 1 -R acme/app
  GITHUB_TOKEN=x picks default pr view 1 -R acme/app
  GH_CONFIG_DIR=/x/mine picks mine pr view 1 -R acme/app
}

@test "with no owner folders it is the real gh, pr checks included" {
  mv "$HOME/.config/gh-owners" "$HOME/off"
  picks default pr view 1 -R acme/app
  picks default pr checks 1 -R acme/app
}

@test "git gets the owner's sign-in from the repository's path, in any case" {
  ask() { printf 'protocol=https\nhost=%s\npath=%s\n\n' "$1" "$2" | "$GH_LAUNCHER" auth git-credential get; }
  [ "$(ask github.com acme/app.git | head -1)" = acme ]
  [ "$(ask github.com Church/app.git | head -1)" = church ]
  [ "$(ask github.com stranger/app.git | head -1)" = default ]
  [ "$(ask gist.github.com acme/1 | head -1)" = default ]
  ask github.com acme/app.git | grep -qx host=github.com
  ask github.com stranger/app.git | grep -qx host=github.com
}

@test "git itself passes the path once credential.useHttpPath is on" {
  git config --global credential.https://github.com.helper "!$GH_LAUNCHER auth git-credential"
  cat > "$GH_BY_OWNER_REAL" <<'GH'
#!/bin/sh
echo username=x; echo "password=$(basename "${GH_CONFIG_DIR:-default}")"
GH
  fill() { printf 'url=%s\n\n' "$1" | git credential fill | sed -n 's/^password=//p'; }
  [ "$(fill https://github.com/acme/app.git)" = default ]
  git config --global credential.https://github.com.useHttpPath true
  [ "$(fill https://github.com/acme/app.git)" = acme ]
  [ "$(fill https://github.com/church/app)" = church ]
  [ "$(fill https://github.com/stranger/app)" = default ]
}

@test "arguments and the exit code reach the real gh unchanged" {
  printf '#!/bin/sh\nprintf "[%%s]" "$@"\nexit 7\n' > "$GH_BY_OWNER_REAL"
  run "$GH_LAUNCHER" pr comment 1 -R acme/app --body 'two  words "quoted" $x'
  [ "$status" = 7 ]
  [ "$output" = '[pr][comment][1][-R][acme/app][--body][two  words "quoted" $x]' ]
}

@test "a failed statusCheckRollup says what to use instead" {
  FAIL=1 run "$GH_LAUNCHER" pr view 1 -R acme/app --json statusCheckRollup
  [ "$status" = 1 ]
  echo "$output" | grep -q "gh pr checks"
  run "$GH_LAUNCHER" pr view 1 -R acme/app --json statusCheckRollup
  [ "$output" = acme ]
}

# pr checks: GitHub's answers, as a stand-in gh prints them.
checks_from() {
  cat > "$GH_BY_OWNER_REAL" <<GH
#!/bin/sh
case "\$*" in
  *"pr view"*) echo '{"headRefOid":"abc","headRefName":"b","baseRefName":"main","url":"https://github.com/acme/app/pull/1"}' ;;
  *statuses*) echo '$1' ;;
  *jobs*) echo '$2' ;;
  *runs*) echo '[{"workflow_runs":[{"id":5,"name":"CI","event":"push"}]}]' ;;
  *rules*) echo '[[{"type":"required_status_checks","parameters":{"required_status_checks":[{"context":"Local CI"}]}}]]' ;;
esac
GH
}
status_row() { printf '{"context":"%s","state":"%s","target_url":"u","description":"d","created_at":"2026-01-01T00:00:00Z"}' "$1" "$2"; }
job_row() { printf '{"name":"%s","status":"%s","conclusion":%s,"html_url":"j","started_at":"2026-01-01T00:00:00Z","completed_at":"2026-01-01T00:01:05Z"}' "$1" "$2" "$3"; }

@test "pr checks: the newest status, the job's time, and gh's exit codes" {
  checks_from "[[$(status_row 'Local CI' success),$(status_row 'Local CI' failure)]]" "[{\"jobs\":[$(job_row test completed '"success"')]}]"
  run "$GH_LAUNCHER" pr checks 1 -R acme/app
  [ "$status" = 0 ]
  [ "$output" = "$(printf 'Local CI\tpass\t0\tu\td\ntest\tpass\t1m5s\tj\t')" ]
  checks_from "[[$(status_row 'Local CI' success)]]" "[{\"jobs\":[$(job_row test in_progress null)]}]"
  run "$GH_LAUNCHER" pr checks 1 -R acme/app; [ "$status" = 8 ]
  run "$GH_LAUNCHER" pr checks 1 -R acme/app --required; [ "$status" = 0 ]
  checks_from "[[$(status_row 'Local CI' failure)]]" "[{\"jobs\":[$(job_row test in_progress null)]}]"
  run "$GH_LAUNCHER" pr checks 1 -R acme/app; [ "$status" = 1 ]
  run "$GH_LAUNCHER" pr checks 1 -R acme/app --json name,bucket; [ "$status" = 0 ]
  checks_from "[[]]" '[{"jobs":[]}]'
  run "$GH_LAUNCHER" pr checks 1 -R acme/app; [ "$status" = 1 ]
  [ "$output" = "no checks reported on the 'b' branch" ]
}
