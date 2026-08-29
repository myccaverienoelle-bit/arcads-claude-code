#!/usr/bin/env bash
# verify.sh — install check for the base repo + the Le'Aleot optical offer
# skill pack (optical-offer-ad).
#
# Run from anywhere:  bash verify.sh
#
# Offline by default: checks files, sync state, and .env structure without
# calling the Arcads API and without printing secrets. For a live auth check,
# run ./scripts/check-arcads-env.sh afterwards.
#
# Exit code: 0 when every check passes (warnings allowed), 1 on any failure.

set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
PASS=0
FAIL=0
WARN=0

if [ -t 1 ]; then
  C_GREEN="$(printf '\033[32m')"
  C_RED="$(printf '\033[31m')"
  C_YELLOW="$(printf '\033[33m')"
  C_DIM="$(printf '\033[2m')"
  C_OFF="$(printf '\033[0m')"
else
  C_GREEN=""; C_RED=""; C_YELLOW=""; C_DIM=""; C_OFF=""
fi

section() { printf '\n%s\n' "$1"; }
pass()    { PASS=$((PASS + 1)); printf '  %s✓%s %s\n' "$C_GREEN" "$C_OFF" "$1"; }
fail()    { FAIL=$((FAIL + 1)); printf '  %s✗%s %s\n' "$C_RED" "$C_OFF" "$1"; }
warn()    { WARN=$((WARN + 1)); printf '  %s!%s %s\n' "$C_YELLOW" "$C_OFF" "$1"; }
note()    { printf '  %s· %s%s\n' "$C_DIM" "$1" "$C_OFF"; }

printf 'Le'\''Aleot optical offer pack — install verification\n'
printf 'Repo: %s\n' "$ROOT"

# ── Base repo ────────────────────────────────────────────────────────────────
section "Base repo"

if command -v python3 >/dev/null 2>&1; then
  if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' 2>/dev/null; then
    pass "python3 >= 3.10 ($(python3 -V 2>&1))"
  else
    fail "python3 found but too old ($(python3 -V 2>&1)) — base repo requires 3.10+"
  fi
else
  fail "python3 not found on PATH — base repo requires Python 3.10+"
fi

if command -v ffmpeg >/dev/null 2>&1; then
  pass "ffmpeg on PATH (needed to stitch clips past the 15s ceiling)"
else
  warn "ffmpeg not found — generation works, but multi-clip stitching will not"
fi

if [ -f "$ROOT/scripts/sync-skill.sh" ] && [ -f "$ROOT/scripts/check-arcads-env.sh" ]; then
  pass "base repo scripts present (sync-skill.sh, check-arcads-env.sh)"
else
  fail "base repo scripts missing under scripts/ — install https://github.com/krusemediallc/arcads-claude-code first"
fi

if [ -f "$ROOT/skills/arcads-external-api/SKILL.md" ]; then
  pass "base engine present (skills/arcads-external-api)"
else
  fail "skills/arcads-external-api/SKILL.md missing — this pack layers on the base repo, not a standalone install"
fi

if [ -f "$ROOT/.env" ]; then
  pass ".env exists"
  basic_val="$(sed -n 's/^ARCADS_BASIC_AUTH=//p' "$ROOT/.env" | head -1 | tr -d "'\"")"
  key_val="$(sed -n 's/^ARCADS_API_KEY=//p' "$ROOT/.env" | head -1 | tr -d "'\"")"
  creds_ok="no"
  if [ -n "$basic_val" ]; then
    case "$basic_val" in
      *your_base64_encoded_credentials_here*) : ;;
      *) creds_ok="yes" ;;
    esac
  fi
  if [ -n "$key_val" ] && [ "$key_val" != "your_key_here" ]; then
    creds_ok="yes"
  fi
  if [ "$creds_ok" = "yes" ]; then
    pass "Arcads credentials set in .env (value not checked — run ./scripts/check-arcads-env.sh for a live test)"
  else
    warn "Arcads credentials in .env look like placeholders — paste your key, then run ./scripts/check-arcads-env.sh"
  fi
else
  fail ".env missing — run ./scripts/setup.sh (the API key belongs in .env, never in a chat window)"
fi

# ── Pack files (canonical sources) ───────────────────────────────────────────
section "Pack files"

SKILL="$ROOT/skills/optical-offer-ad/SKILL.md"
if [ -f "$SKILL" ]; then
  pass "skills/optical-offer-ad/SKILL.md (canonical source)"
  if head -5 "$SKILL" | grep -q '^name: optical-offer-ad$'; then
    pass "SKILL.md frontmatter names the skill"
  else
    fail "SKILL.md frontmatter is missing 'name: optical-offer-ad'"
  fi
else
  fail "skills/optical-offer-ad/SKILL.md missing — copy optical-offer-ad/ from the pack into skills/"
fi

for ref in offer-defaults.md offer-architecture.md compliance-gates.md house-voice.md seedance-grammar.md; do
  if [ -f "$ROOT/shared/references/$ref" ]; then
    if command -v git >/dev/null 2>&1 && [ -d "$ROOT/.git" ] \
      && git -C "$ROOT" check-ignore -q "shared/references/$ref" 2>/dev/null; then
      warn "shared/references/$ref exists but is gitignored — it will never be committed; add '!shared/references/' to .gitignore.tail"
    else
      pass "shared/references/$ref"
    fi
  else
    fail "shared/references/$ref missing — copy the pack's shared/ into the repo root"
  fi
done

# Every shared/references path the skill mentions must resolve, so edits to
# SKILL.md can't silently point at files that are not installed.
if [ -f "$SKILL" ]; then
  refs_ok="yes"
  for ref_path in $(grep -o 'shared/references/[A-Za-z0-9._-]*\.md' "$SKILL" | sort -u); do
    if [ ! -f "$ROOT/$ref_path" ]; then
      fail "SKILL.md references $ref_path, which does not exist"
      refs_ok="no"
    fi
  done
  if [ "$refs_ok" = "yes" ]; then
    pass "every reference path in SKILL.md resolves"
  fi
fi

# ── Sync state ───────────────────────────────────────────────────────────────
section "Sync into agent skill dirs"

for dest in .claude/skills .cursor/skills; do
  if [ -d "$ROOT/$dest/optical-offer-ad" ]; then
    if diff -r -q "$ROOT/skills/optical-offer-ad" "$ROOT/$dest/optical-offer-ad" >/dev/null 2>&1; then
      pass "$dest/optical-offer-ad matches the canonical source"
    else
      fail "$dest/optical-offer-ad is stale — run ./scripts/sync-skill.sh"
    fi
  else
    fail "$dest/optical-offer-ad missing — run ./scripts/sync-skill.sh"
  fi
done

# ── Session context ──────────────────────────────────────────────────────────
section "Session context (MASTER_CONTEXT)"

if [ -f "$ROOT/MASTER_CONTEXT.md" ]; then
  pass "MASTER_CONTEXT.md exists"
  if grep -q 'Locked offer parameters' "$ROOT/MASTER_CONTEXT.md"; then
    pass "locked offer parameters are pasted in (constraints hold without the skill loaded)"
  else
    fail "MASTER_CONTEXT.md has no 'Locked offer parameters' section — paste it from shared/references/offer-defaults.md"
  fi
else
  fail "MASTER_CONTEXT.md missing — run ./scripts/setup.sh or copy MASTER_CONTEXT.template.md to MASTER_CONTEXT.md"
fi

if grep -q 'Locked offer parameters' "$ROOT/MASTER_CONTEXT.template.md" 2>/dev/null; then
  pass "template carries the locked parameters, so fresh setups inherit them"
else
  warn "MASTER_CONTEXT.template.md lacks the locked-parameters section — a fresh clone's setup will not inherit it"
fi

# ── Agent instructions ───────────────────────────────────────────────────────
section "Agent instructions"

if grep -q 'skool.com/mrpaidsocial' "$ROOT/AGENTS.md" 2>/dev/null; then
  fail "AGENTS.md still contains the community-promotion block — pack install step 6 removes it"
else
  pass "AGENTS.md community-promotion block removed"
fi
if grep -q 'skool.com/mrpaidsocial' "$ROOT/shared/CLAUDE.md" 2>/dev/null; then
  note "the same block still ships in shared/CLAUDE.md (base-repo file read by Claude Code);"
  note "left in place because the pack README names only AGENTS.md — remove it there too if unwanted"
fi

# ── Client assets ────────────────────────────────────────────────────────────
section "Client assets"

if [ -d "$ROOT/references/products" ]; then
  pass "references/products/ exists (drop practice product photos here)"
  if command -v git >/dev/null 2>&1 && [ -d "$ROOT/.git" ]; then
    if git -C "$ROOT" check-ignore -q "references/products/_probe.jpg" 2>/dev/null; then
      pass "new files under references/products/ are gitignored — client assets stay local"
    else
      warn "references/products/ is NOT gitignored — client photos would be committed; check .gitignore"
    fi
  fi
else
  fail "references/products/ missing — create it: mkdir -p references/products"
fi

# ── Summary ──────────────────────────────────────────────────────────────────
printf '\n────────────────────────────────────────────────\n'
printf '%d passed, %d failed, %d warning(s)\n' "$PASS" "$FAIL" "$WARN"
if [ "$FAIL" -gt 0 ]; then
  printf '%sInstall incomplete — fix the ✗ items above and re-run bash verify.sh%s\n' "$C_RED" "$C_OFF"
  exit 1
fi
if [ "$WARN" -gt 0 ]; then
  printf '%sInstalled, with warnings — see ! items above.%s\n' "$C_YELLOW" "$C_OFF"
else
  printf '%sAll checks passed.%s\n' "$C_GREEN" "$C_OFF"
fi
printf 'Next: run ./scripts/check-arcads-env.sh for a live API auth check,\n'
printf 'then smoke test on a fake offer before touching the live account.\n'
exit 0
