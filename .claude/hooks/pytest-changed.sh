#!/usr/bin/env bash
# PostToolUse (Edit|Write): po zmianie pliku tests/*.py uruchamia `uv run pytest <plik>`.
# Przy niepowodzeniu zwraca JSON z additionalContext, żeby agent zobaczył wynik testów.
# --no-cov: próg pokrycia z pyproject.toml dotyczy całego projektu, nie pojedynczego pliku.
# Wymaga jq i uv; bez nich hook po prostu nic nie robi.

command -v jq >/dev/null 2>&1 || exit 0
command -v uv >/dev/null 2>&1 || exit 0

root="${CLAUDE_PROJECT_DIR:-.}"
file=$(jq -r '.tool_input.file_path // empty')
rel=${file#"$root"/}

[[ "$rel" == tests/*.py ]] || exit 0
[[ -f "$root/$rel" ]] || exit 0

cd "$root" || exit 0

out=$(uv run --quiet pytest --no-cov -q "$rel" 2>&1)
status=$?

# 5 = plik bez testów (np. conftest.py), to nie jest błąd
if ((status != 0 && status != 5)); then
  jq -n --arg msg "pytest nie przeszedł po edycji ${rel##*/}. Wynik (ostatnie linie):
$(tail -80 <<<"$out")" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $msg}}'
fi

exit 0
