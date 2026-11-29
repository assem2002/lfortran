#!/usr/bin/env bash
# Rerun the cancelled GitHub Actions runs of the given upstream PRs' head commits.
# Usage: rerun_pr_runs.sh <PR> [<PR> ...]
# publish_pr.sh calls it after a clean review when the review asked for no new
# commit, so the runs that --pre-review cancelled take their normal course.

R=lfortran/lfortran
for pr in "$@"; do
    sha=$(gh pr view "$pr" -R $R --json headRefOid --jq .headRefOid)
    ids=$(gh run list -R $R --commit "$sha" --limit 50 --json databaseId,conclusion,name \
          --jq '.[] | select(.conclusion == "cancelled") | "\(.databaseId)\t\(.name)"')
    if [ -z "$ids" ]; then
        echo "#$pr: no cancelled runs on ${sha:0:10}"
        continue
    fi
    while IFS=$'\t' read -r id name; do
        if gh run rerun "$id" -R $R > /dev/null 2>&1; then echo "#$pr: reran $id ($name)"; else echo "#$pr: FAILED to rerun $id ($name)"; fi
    done <<< "$ids"
done
