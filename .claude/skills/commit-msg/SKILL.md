---
name: commit-msg
description: Analizuje staged zmiany (git diff --staged) i proponuje komunikat commita w konwencji Conventional Commits. Nie wykonuje commita.
disable-model-invocation: true
allowed-tools: Bash(git diff *)
---

## Staged zmiany

!`git diff --staged --stat ; git diff --staged -- . ':!uv.lock' | head -400`

## Instrukcje

1. Jeśli sekcja powyżej jest pusta, napisz, że nic nie jest w staging area (`git add`), i zakończ.
2. Zaproponuj komunikat w formacie Conventional Commits: `typ(zakres): opis` w trybie rozkazującym, po angielsku,
   bez kropki na końcu, do 72 znaków w pierwszej linii. Typy: `feat`, `fix`, `docs`, `test`, `chore`, `refactor`.
   Zakres opcjonalny, np. `frontend`. Jeśli zmiany mieszają typy, zaproponuj podział na kilka commitów.
3. Dodaj krótką treść (po pustej linii), tylko gdy zmiana wymaga wyjaśnienia "dlaczego".
4. Nie dopisuj stopek `Co-Authored-By` ani wzmianek o Claude (zasada projektu).
5. Nie uruchamiaj `git commit`, `git add`, `git reset` ani `git push`. Komunikat zostaw użytkownikowi.
