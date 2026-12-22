#!/usr/bin/env bash
# PreToolUse (Bash): blokuje `git push --force` (także --force-with-lease, --force-if-includes, -f).
# Sprawdza tylko polecenia, które zaczynają się od `git push`, a nie tekst w argumentach
# (np. echo "git push --force" przechodzi). Exit 2 = blokada, a stderr wraca do Claude'a jako powód.

input=$(cat)

deny() {
  echo "Zablokowano: force push nadpisuje historię zdalnego brancha. Użyj zwykłego 'git push' albo zapytaj użytkownika." >&2
  exit 2
}

# Bez jq dopasowujemy surowe wejście: lepiej o jeden fałszywy alarm za dużo niż przepuszczony force push.
if ! command -v jq >/dev/null 2>&1; then
  grep -Eq 'git[[:space:]]+push.*[[:space:]](--force|-[[:alpha:]]*f)' <<<"$input" && deny
  exit 0
fi

cmd=$(jq -r '.tool_input.command // empty' <<<"$input")

# Rozbijamy złożone polecenia (&&, ;, |, nawiasy) i sprawdzamy każdy człon osobno.
while IFS= read -r segment; do
  segment=${segment#"${segment%%[![:space:]]*}"}
  if [[ "$segment" =~ ^git[[:space:]]+push([[:space:]]|$) ]] &&
    [[ "$segment" =~ [[:space:]](--force(-with-lease|-if-includes)?|-[[:alpha:]]*f[[:alpha:]]*)([[:space:]=]|$) ]]; then
    deny
  fi
done < <(sed -E 's/&&|\|\||[;|&()]/\n/g' <<<"$cmd")

exit 0
