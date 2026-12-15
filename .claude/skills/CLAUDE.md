# .claude/skills/

このリポジトリ用の Claude Code の skill。各 skill のディレクトリは `SKILL.md` が説明を兼ねるので、`CLAUDE.md` は置かない。

- `create-pr/`: いまのブランチを PR にして、CI を見張り、通ったらマージするところまで運ぶ。`scripts/watch-checks.sh` は CI の見張り用(Monitor ツールから呼ぶ)
- `code-reviewer/`: 差分のレビュー。create-pr が push の前に呼ぶ。外部のテンプレート(MIT、claude-code-templates)をそのまま置いているので、書き換えない

どちらも別のリポジトリ(非公開)で使っていたものを持ってきた。create-pr はこのリポジトリに合わせて書き直してある。
