# .github/workflows/

GitHub Actions のワークフロー。

- `ci.yml`: PR と main への push で、整形・vet・lint・テストを回す。ジョブ名は `check`
  - 中身は `make check` と同じ 4 つ。確認を足すときは Makefile とここの両方に足す
  - ツールのバージョンは直下の `mise.toml` に従う
- create-pr skill は `check` の結果を見てマージを判断する。ジョブ名を変えたら `.claude/skills/create-pr/SKILL.md` も直す
