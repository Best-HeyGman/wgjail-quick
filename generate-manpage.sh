#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# © 2024-2026 Stephan Hegemann
#
# Generates man/wgjail-quick.8 from README.md. Needs pandoc.
# Run it from anywhere, e.g.: ./generate-manpage.sh

set -e

# Work in the directory this script is in, so it can be started from anywhere.
cd "$(dirname "$0")"

if ! command -v pandoc > /dev/null 2>&1
then
	echo "Error: pandoc is needed to generate the manpage, but it is not installed." >&2
	exit 1
fi

tmp_md=$(mktemp)
trap 'rm -f "$tmp_md"' EXIT

# The manpage gets a raw NAME block (pandoc does not generate one itself, and without
# it whatis/apropos would not find the page), then the intro of the README as the
# description, then the Dependencies, Usage, Commands and Usage Examples sections.
{
	cat <<'EOF'
```{=man}
.SH NAME
wgjail\-quick \- create a "WireGuard jail" (a network namespace that can only use one WireGuard connection)
```

# Description

EOF
	awk '
		NR == 1 { mode = "intro"; next }   # skip the "# wgjail-quick" title line
		/^# Dependencies$/ { mode = "dep"; dep = 1 }
		/^# Installing$/   { mode = "" }
		/^# Usage$/        { mode = "use"; use = 1 }
		/^# Todo$/         { mode = "" }
		mode != "" { print }
		END {
			if (!dep || !use) {
				print "Error: could not find all expected sections (# Dependencies, # Usage) in README.md" > "/dev/stderr"
				exit 1
			}
		}
	' README.md
} > "$tmp_md"

pandoc -f markdown -s -t man --metadata title=wgjail-quick --metadata section=8 "$tmp_md" -o man/wgjail-quick.8

# Sanity check: the generated page must have a NAME section.
grep -q '^\.SH NAME' man/wgjail-quick.8

echo "Generated man/wgjail-quick.8 from README.md"
