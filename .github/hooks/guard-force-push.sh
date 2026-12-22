#!/usr/bin/env bash
# preToolUse: blokuje `git push --force` (także --force-with-lease, --force-if-includes, -f).
# Sprawdza tylko polecenia, które zaczynają się od `git push`, a nie tekst w argumentach
# (np. echo "git push --force" przechodzi).
# Deny = exit 2 + JSON {"permissionDecision":"deny",...} na stdout, powód na stderr.

input=$(cat)

deny() {
  local reason="force push nadpisuje historię zdalnego brancha. Użyj zwykłego 'git push' albo zapytaj użytkownika."
  echo "Zablokowano: $reason" >&2
  printf '{"permissionDecision":"deny","permissionDecisionReason":"%s"}\n' "$reason"
  exit 2
}

# Argumenty mogą przyjść jako obiekt albo jako tekst z JSON-em.
# Bez jq albo pola `command` dopasowujemy surowe wejście: lepszy fałszywy alarm niż przepuszczony force push.
cmd=$(jq -r '(.toolArgs // .tool_input) | if type == "string" then fromjson else . end | .command // empty' <<<"$input" 2>/dev/null)
if [[ -z "$cmd" ]]; then
  tool=$(grep -oE '"(toolName|tool_name)"[[:space:]]*:[[:space:]]*"[^"]*"' <<<"$input" | head -n1 | sed -E 's/.*:[[:space:]]*"([^"]*)"/\1/')
  if [[ -z "$tool" ]] || grep -Eiq 'bash|powershell|shell|terminal|exec|command' <<<"$tool"; then
    grep -Eq 'git[[:space:]]+push.*[[:space:]](--force|-[[:alpha:]]*f)' <<<"$input" && deny
  fi
  exit 0
fi

# Rozbijamy złożone polecenia (&&, ;, |, nawiasy) i sprawdzamy każdy człon osobno.
while IFS= read -r segment; do
  segment=${segment#"${segment%%[![:space:]]*}"}
  if [[ "$segment" =~ ^git[[:space:]]+push([[:space:]]|$) ]] &&
    [[ "$segment" =~ [[:space:]](--force(-with-lease|-if-includes)?|-[[:alpha:]]*f[[:alpha:]]*)([[:space:]=]|$) ]]; then
    deny
  fi
done < <(sed -E 's/&&|\|\||[;|&()]/\n/g' <<<"$cmd")

exit 0
