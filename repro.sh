#!/usr/bin/env bash
# usage: ./repro.sh <bug|control|fix> [MSBuild arguments]
set -uo pipefail
cd "$(dirname "$0")" || exit
job=$1
shift
mkdir -p logs
log="logs/$job.log"
unexpected=0

run() {
	dotnet test "$@" > "$log" 2>&1
	code=$?
	echo "dotnet test $* => exit code $code"
	grep -aE '(\[PASSED\]|\[FAILED\]|Results:|Test run summary|^  (error|total|failed|succeeded):)' "$log" | sed -E 's/^.*(\[PASSED\]|\[FAILED\]|Results:)/\1/'
}

# expect <description> <command>...
expect() {
	local description=$1
	shift
	if "$@"; then
		echo "  ok: $description"
	else
		echo "  NOT AS EXPECTED: $description"
		tail -n 60 "$log"
		unexpected=1
	fi
}

exited_with() { [ "$code" -eq "$1" ]; }
printed() { grep -aqE -- "$1" "$log"; }

case $job in
	bug)
		run "$@"
		expect "the run returns 0 although two exceptions were not handled" exited_with 0
		expect "the run says Passed" printed "Test run summary: Passed"
		expect "both tests passed" printed "^  succeeded: 2"
		;;
	control)
		run -p:ThrowOnNewThread=true "$@"
		expect "the same exception on a new thread fails the run" exited_with 134
		expect "the run says Failed" printed "Test run summary: Failed"
		;;
	fix)
		patch -p1 < fix.patch || exit 1
		run "$@"
		expect "the exception on the UI thread fails the run" exited_with 134
		expect "the run says Failed" printed "Test run summary: Failed"
		patch -R -p1 < fix.patch
		;;
	*)
		echo "unknown job: $job"
		exit 64
		;;
esac

exit $unexpected
