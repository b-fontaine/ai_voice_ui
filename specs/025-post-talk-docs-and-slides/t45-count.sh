#!/usr/bin/env bash
# Recompte des chiffres de p05-12 / 12 bis (025, T45). Usage : t45-count.sh <rev>
set -euo pipefail
rev=${1:-HEAD}
files() { git ls-tree -r --name-only "$rev" -- "$@"; }
show() { git show "$rev:$1"; }
notes=$(files knowledge | grep -E '\.md$' | grep -vE '^knowledge/(decisions/|_)|/_|README' | while read f; do show "$f" | head -3 | grep -q '^id:' && echo "$f"; done)
echo "notes (hors ADR): $(echo "$notes" | grep -c .)"
for st in verified sourced opinion; do echo "  status $st: $(for f in $notes $(files knowledge/decisions | grep -E '/adr-[0-9]{4}-.*\.md$'); do show "$f" | sed -n '1,12p' | grep -m1 '^status:'; done | grep -c "status: $st" || true)"; done
echo "domaines (dossiers de 1er niveau avec index.yaml, hors decisions): $(files knowledge | grep -E '^knowledge/[^/_]+/index\.yaml$' | grep -vc decisions)"
echo "ADR: $(files knowledge/decisions | grep -cE '/adr-[0-9]{4}-.*\.md$')"
pdrs=$(files product/decisions | grep -E '/pdr-[0-9]{4}-.*\.md$')
echo "PDR: $(echo "$pdrs" | grep -c .)"
echo "  remplacées: $(for f in $pdrs; do show "$f" | sed -n '1,15p' | grep -m1 -iE '^status:'; done | grep -ciE 'remplac|superseded' || true)"
oq=$(show product/roadmap/open-questions.md)
echo "Q: $(echo "$oq" | grep -oE '^\| Q-[0-9]+ ' | sort -u | grep -c .)"
echo "  ouvertes: $(echo "$oq" | grep -E '^\| Q-[0-9]+ ' | awk -F'|' '{print $(NF-1)}' | grep -cE '^ *Ouverte' || true)"
req=$(show product/functional/requirements.md); nfr=$(show product/functional/nfr.md 2>/dev/null || true); rg=$(show product/functional/business-rules.md)
echo "FR en vigueur: $(echo "$req" | grep -E '^\| *FR-[0-9]+' | grep -v '~~' | grep -oE 'FR-[0-9]+' | sort -u | grep -c .)"
susp=$(echo "$nfr" | grep -E '^\| *NFR-[0-9]+' | grep -i 'suspendue' | grep -oE 'NFR-[0-9]+' | sort -u)
echo "NFR en vigueur (hors suspendues: ${susp//$'\n'/ }): $(printf '%s\n%s\n' "$req" "$nfr" | grep -E '^\| *NFR-[0-9]+' | grep -v '~~' | grep -oE 'NFR-[0-9]+' | sort -u | grep -vxF "${susp:-NONE}" | grep -c .)"
echo "RG en vigueur: $(echo "$rg" | grep -E '^\| *RG-[0-9]+' | grep -v '~~' | grep -oE 'RG-[0-9]+' | sort -u | grep -c .)"
echo "skills: $(files .claude/skills | grep -c '/SKILL.md$')"
echo "agents: $(files .claude/agents | grep -c '\.md$')"
echo "fonctionnalités publiées (progress.md, ligne « publiée »): $(show specs/progress.md | grep -E '^\| [0-9]{3} \|' | grep -c 'publiée' || true)"
