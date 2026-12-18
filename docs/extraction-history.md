# Extraction history

The statusline was extracted from [`flurdy/ai-tools`](https://github.com/flurdy/ai-tools) `pi/statusline` at source HEAD `4149b5468fd7a25093e8d24f4c06a31edc0f635c`.

All 68 non-merge path-scoped commits were replayed with `git format-patch -k --relative=pi/statusline` and `git am -k`, without squashing or rewriting the source repository. Only the statusline portion of the 21 cross-component commits was imported. Author name, email, date and complete message were compared exactly for every commit; new commit IDs reflect the standalone ancestry, from `63d32c7400ebe071b662972886544f0bbc2ea336` to `b40d019b13d38dd3e127632bc900921d61e77d99`.

Before standalone hardening, the imported root tree and the source `pi/statusline` tree both hashed to `798590a1abb1f1d032bda3dffd34b7142a49094c`, proving all 32 tracked files and modes were preserved without additions.

Standalone hardening then added package metadata, a lockfile, license, ignore rules, repository guidance, local copies of two producer fixtures, and package and Git-install checks.
