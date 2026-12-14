#!/bin/sh
# ============================================================================
# Every Mermaid diagram on the site has alt text.
#
# _plugins/mermaid.rb renders each ```mermaid block to an SVG image at build
# time. An image needs alt text, and Mermaid source has no place for it that
# reaches an <img>, so the convention is a kramdown attribute line directly
# after the closing fence:
#
#     ```mermaid
#     flowchart LR
#       a --> b
#     ```
#     {: alt="Flowchart: a leads to b"}
#
# The plugin fails the build on a diagram without one. This script tests the
# same rule without a build, so `make check` catches it first. It also reports
# a block that is never closed.
#
# Fences inside other fenced blocks are skipped, so documentation that shows a
# Mermaid example as code is not mistaken for a diagram. _originals/ is not
# published and is not checked.
#
# Exit codes: 0 every diagram has alt text, 1 at least one does not.
# ============================================================================
set -eu

status=0
files=$(find _systems _pages index.md -name '*.md' -not -path '*/_originals/*' 2>/dev/null | sort)
count=0

for f in $files; do
  out=$(awk -v file="$f" '
    function report(msg) { print file ":" msg; bad = 1 }
    BEGIN { state = "text" }
    { sub(/\r$/, "") }
    {
      if (state == "after") {
        if ($0 !~ /^ ? ? ?\{:[ \t]*alt="[^"]*[^" \t][^"]*"[ \t]*\}[ \t]*$/)
          report(start ": Mermaid diagram has no alt text; put {: alt=\"...\"} on the line after the closing fence")
        state = "text"
      }
      if (state == "text") {
        if (match($0, /^ ? ? ?(```+|~~~+)/)) {
          fence = substr($0, RSTART, RLENGTH); sub(/^ +/, "", fence)
          rest = substr($0, RSTART + RLENGTH)
          start = NR
          # As in CommonMark, a backtick fence has no backtick after it, so
          # "``` code ``` in a sentence" opens nothing.
          if (substr(fence, 1, 1) == "`" && index(rest, "`") > 0) next
          state = (rest ~ /^[ \t]*mermaid[ \t]*$/) ? "mermaid" : "code"
          if (state == "mermaid") n++
        }
      } else if (state == "mermaid" || state == "code") {
        # A closing fence: up to three spaces, at least as many fence
        # characters as the opening one, nothing else. Counted by hand, as
        # awk implementations disagree on {n,} in regular expressions.
        line = $0; sub(/^ ? ? ?/, "", line)
        c = substr(fence, 1, 1); k = 0
        while (substr(line, k + 1, 1) == c) k++
        if (k >= length(fence) && substr(line, k + 1) ~ /^[ \t]*$/)
          state = (state == "mermaid") ? "after" : "text"
      }
    }
    END {
      if (state == "after")   report(start ": Mermaid diagram has no alt text; put {: alt=\"...\"} on the line after the closing fence")
      if (state == "mermaid") report(start ": Mermaid block is never closed")
      print "#count " n + 0
      exit bad
    }' "$f")  || status=1
  printf '%s\n' "$out" | grep -v '^#count ' || true
  count=$((count + $(printf '%s\n' "$out" | sed -n 's/^#count //p')))
done

if [ "$status" -eq 0 ]; then
  echo "check-mermaid: $count diagram(s), every one with alt text."
fi
exit "$status"
