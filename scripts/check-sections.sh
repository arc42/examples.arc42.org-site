#!/bin/sh
# ============================================================================
# The cross-system section views (/sections/NN-slug/) and the files they index.
#
# 1. THE ROUTES MUST MATCH THE TEMPLATE. Every system's twelve section files
#    are named by _systems/_TEMPLATE/, which is what makes every system's
#    section 5 live at the same filename. The twelve stubs in _pages/sections/
#    carry a `slug:` that must be exactly those filenames, in order.
#
#    This is the check that makes the outbound links from docs.arc42.org safe.
#    That site hard-codes twelve URLs into _data/sections.yml and renders
#    nothing else from here — deliberately, so no data crosses the boundary.
#    The price of that decision is that a rename here 404s there silently. This
#    is where the noise gets made instead.
#
# 2. HIGHLIGHTS MUST NAME SECTIONS THEIR SYSTEM HAS. `highlights:` in a
#    system's index.md declares the curated band on those pages. An entry
#    naming a section that system has not written renders NOTHING at all --
#    _layouts/section-index.html resolves the section file first and skips the
#    pick when it is missing. A dead link would at least be visible; a pick
#    that silently is not there is not. So it is caught here.
#
# Parsed with grep and sed rather than a YAML library so it has no dependency
# beyond a POSIX shell, matching scripts/check-system-fields.sh.
#
# Exit codes: 0 everything lines up, 1 something does not.
# ============================================================================
set -eu

TEMPLATE_DIR="${1:-_systems/_TEMPLATE}"
STUB_DIR="${2:-_pages/sections}"

[ -d "$TEMPLATE_DIR" ] || { echo "check-sections: $TEMPLATE_DIR not found" >&2; exit 1; }
[ -d "$STUB_DIR" ]     || { echo "check-sections: $STUB_DIR not found" >&2; exit 1; }

FAILED=0

# ---- 1. Route slugs vs the template ----------------------------------------
#
# The template's section files are every .md in it except index.md. Sorted by
# filename, which for NN-name.md is the arc42 order.
expected=$(ls "$TEMPLATE_DIR"/*.md \
           | sed 's|.*/||; s|\.md$||' \
           | grep -v '^index$' \
           | sort)

# The stubs' declared slugs, from front matter only. `sort` on both sides means
# the comparison is about the SET and each member's spelling; the numeric
# prefix is what carries the order, and it is part of the string.
actual=$(grep -h '^slug:' "$STUB_DIR"/*.md 2>/dev/null \
         | sed 's/^slug:[[:space:]]*//' \
         | sort)

if [ "$expected" != "$actual" ]; then
  echo "check-sections: the /sections/ routes do not match _systems/_TEMPLATE/" >&2
  echo "" >&2
  exp_f=$(mktemp); act_f=$(mktemp)
  printf '%s\n' "$expected" > "$exp_f"
  printf '%s\n' "$actual"   > "$act_f"
  echo "  Only in $TEMPLATE_DIR (a section with no route):" >&2
  comm -23 "$exp_f" "$act_f" | sed 's/^/    /' >&2
  echo "  Only in $STUB_DIR (a route with no section):" >&2
  comm -13 "$exp_f" "$act_f" | sed 's/^/    /' >&2
  rm -f "$exp_f" "$act_f"
  echo "" >&2
  echo "Every system's section files are named by the template, and the twelve" >&2
  echo "stubs' slug: values must be exactly those names. docs.arc42.org points" >&2
  echo "twelve hard-coded URLs at these routes (its _data/sections.yml," >&2
  echo "examples_slug:), so a slug that drifts here is a 404 there that nothing" >&2
  echo "else would report." >&2
  FAILED=1
fi


# ---- 2. Highlights name sections their system actually has ------------------
#
# The front matter block only: a `section:` in body prose is not front matter,
# and the awk below stops at the closing ---.
SYS_DIR="${3:-_systems}"

highlight_problems=$(
  for f in "$SYS_DIR"/*/index.md; do
    [ -f "$f" ] || continue
    name=$(basename "$(dirname "$f")")
    [ "$name" = "_TEMPLATE" ] && continue

    # Every section number this system declares a highlight for.
    nums=$(awk '
      NR == 1 && /^---[[:space:]]*$/ { infm = 1; next }
      !infm { next }
      /^---[[:space:]]*$/ { infm = 0; next }
      /^highlights:[[:space:]]*$/ { inh = 1; next }
      inh && /^[a-z_]+:/ { inh = 0 }
      inh && /^[[:space:]]+-[[:space:]]*section:[[:space:]]*[0-9]+/ {
        line = $0
        sub(/^.*section:[[:space:]]*/, "", line)
        sub(/[^0-9].*$/, "", line)
        print line
      }
    ' "$f")

    for n in $nums; do
      # Zero-padded, because the files are 01-... through 12-....
      pad=$(printf '%02d' "$n")
      if ! ls "$SYS_DIR/$name/$pad"-*.md >/dev/null 2>&1; then
        echo "$name|highlights names section $n, but $SYS_DIR/$name/ has no $pad-*.md"
      fi
    done
  done
)

if [ -n "$highlight_problems" ]; then
  echo "check-sections: a highlight names a section its system does not have" >&2
  printf '%s\n' "$highlight_problems" | sed -E 's/^([^|]*)\|(.*)$/  \1:\n    \2/' >&2
  echo "" >&2
  echo "A highlight for a section a system has not written renders nothing at" >&2
  echo "all on /sections/NN-slug/ -- the layout resolves the section file first" >&2
  echo "and skips the pick when it is missing. Fix the number, or write the" >&2
  echo "section." >&2
  FAILED=1
fi


# ---- 3. `not_in_original:` says what the file says ---------------------------
#
# A section file whose authors wrote nothing for it holds one line saying so,
# and carries `not_in_original: true` (2026-12-14). The flag drops it from
# "This section in every documentation" on /sections/NN-slug/ and draws its
# cell on the overview as an absence. Both directions fail silently:
#
#   - A placeholder WITHOUT the flag is listed as a documented section again,
#     which is the finding this flag was introduced to fix.
#   - The flag on a file WITH content hides real documentation from the
#     cross-section view, and nothing on the site would show it was missing.
#
# "Placeholder" is recognised by the wording the template asks for ("Not
# documented in the original", "Not part of the original", "the original
# documentation covers sections 1 to 11", "(tbd)") in a body
# of at most 60 words. "Content" is a body over 80 words. Between the two is
# left to judgement.
#
# Highlights are checked against the flag too: a pick that points at a
# placeholder is skipped by the layout, which is the silent kind of wrong.

body_words() {
  awk 'NR == 1 && /^---[[:space:]]*$/ { infm = 1; next }
       infm && /^---[[:space:]]*$/ { infm = 0; next }
       !infm' "$1" | wc -w | tr -d ' '
}

flag_value() {
  # The value of `not_in_original:` in the front matter, or nothing.
  awk 'NR == 1 && /^---[[:space:]]*$/ { infm = 1; next }
       infm && /^---[[:space:]]*$/ { exit }
       infm && /^not_in_original:/ { sub(/^not_in_original:[[:space:]]*/, ""); print; exit }' "$1"
}

absent_problems=$(
  for f in "$SYS_DIR"/*/[01][0-9]-*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$(dirname "$f")")
    [ "$name" = "_TEMPLATE" ] && continue
    flag=$(flag_value "$f")
    words=$(body_words "$f")
    case "$flag" in
      ("") if [ "$words" -le 60 ] && awk 'NR > 1' "$f" | grep -qiE 'not (part of|documented in|in) the original|original (documentation )?(covers|has) |has no glossary|\(tbd\)'; then
            echo "$f|reads as a placeholder ($words words) but has no not_in_original: true"
          fi ;;
      (true) if [ "$words" -gt 80 ]; then
              echo "$f|has not_in_original: true but $words words of content; the flag hides it from /sections/"
            fi ;;
      (*) echo "$f|not_in_original: must be true or absent, found '$flag'" ;;
    esac
  done

  for f in "$SYS_DIR"/*/index.md; do
    [ -f "$f" ] || continue
    name=$(basename "$(dirname "$f")")
    [ "$name" = "_TEMPLATE" ] && continue
    for n in $(awk '
      NR == 1 && /^---[[:space:]]*$/ { infm = 1; next }
      !infm { next }
      /^---[[:space:]]*$/ { infm = 0; next }
      /^highlights:[[:space:]]*$/ { inh = 1; next }
      inh && /^[a-z_]+:/ { inh = 0 }
      inh && /^[[:space:]]+-[[:space:]]*section:[[:space:]]*[0-9]+/ {
        line = $0; sub(/^.*section:[[:space:]]*/, "", line); sub(/[^0-9].*$/, "", line); print line
      }' "$f"); do
      for s in "$SYS_DIR/$name/$(printf '%02d' "$n")"-*.md; do
        if [ -f "$s" ] && [ "$(flag_value "$s")" = "true" ]; then
          echo "$f|highlights names section $n, which is marked not_in_original"
        fi
      done
    done
  done
)

if [ -n "$absent_problems" ]; then
  echo "check-sections: not_in_original does not match a section file" >&2
  printf '%s\n' "$absent_problems" | sed -E 's/^([^|]*)\|(.*)$/  \1:\n    \2/' >&2
  echo "" >&2
  echo "A section whose original has nothing for it says so in one line and" >&2
  echo "carries not_in_original: true. Add the flag to a placeholder, or take" >&2
  echo "it off a section that has real content." >&2
  FAILED=1
fi

if [ "$FAILED" -eq 0 ]; then
  count=$(printf '%s\n' "$expected" | wc -l | tr -d ' ')
  picked=$(grep -l '^highlights:' "$SYS_DIR"/*/index.md 2>/dev/null | wc -l | tr -d ' ')
  absent=$(grep -l '^not_in_original:[[:space:]]*true' "$SYS_DIR"/*/[01][0-9]-*.md 2>/dev/null | wc -l | tr -d ' ')
  echo "check-sections: $count routes matching $TEMPLATE_DIR, every highlight on $picked systems names a written section, and $absent sections are marked not_in_original."
fi

exit "$FAILED"
