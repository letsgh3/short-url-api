#!/usr/bin/env bash
# postToolUse: po zmianie pliku tests/*.py uruchamia `uv run pytest <plik>`.
# Przy niepowodzeniu zwraca JSON z additionalContext, żeby agent zobaczył wynik testów.
# --no-cov: próg pokrycia z pyproject.toml dotyczy całego projektu, nie pojedynczego pliku.
# Wymaga jq i uv; bez nich hook po prostu nic nie robi.
# Narzędzia i pliki rozpoznaje tak samo jak py-check.sh.

command -v jq >/dev/null 2>&1 || exit 0
command -v uv >/dev/null 2>&1 || exit 0

input=$(cat)

tool=$(jq -r '.toolName // .tool_name // empty' <<<"$input" 2>/dev/null)
grep -Eiq 'edit|create|write|replace|insert|patch' <<<"$tool" || exit 0

cd "$(dirname "$0")/../.." || exit 0

args=$(jq -r '(.toolArgs // .tool_input // empty) | if type == "string" then . else tojson end' <<<"$input" 2>/dev/null)

existing=()
while IFS= read -r f; do
  f=${f#"$PWD"/}
  [[ "$f" == tests/*.py && -f "$f" ]] && existing+=("$f")
done < <(grep -oE '[^"\\[:space:],:]+\.py' <<<"$args" | sort -u)
((${#existing[@]})) || exit 0

out=$(uv run --quiet pytest --no-cov -q "${existing[@]}" 2>&1)
status=$?

# 5 = plik bez testów (np. conftest.py), to nie jest błąd
if ((status != 0 && status != 5)); then
  jq -n --arg msg "pytest nie przeszedł po edycji ${existing[*]}. Wynik (ostatnie linie):
$(tail -80 <<<"$out")" '{additionalContext: $msg}'
fi

exit 0
