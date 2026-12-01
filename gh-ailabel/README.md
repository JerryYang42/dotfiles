# gh-ailabel

A [GitHub CLI](https://cli.github.com) extension that labels a pull request with how AI was used in it.

```
gh ailabel <no-ai|ai-assisted|sdd> [pr-number-or-url]
```

| Label         | Meaning                                  |
| ------------- | ---------------------------------------- |
| `no-ai`       | No AI was used                           |
| `ai-assisted` | AI assisted the work                     |
| `sdd`         | Spec-driven development                  |

The three labels are mutually exclusive: adding one removes the other two. If a label doesn't exist in the repository yet, it is created automatically.

## Requirements

- [GitHub CLI](https://cli.github.com) (`gh`), authenticated with `gh auth login`
- `bash`
- Permission to edit labels on the target repository

## Install

From GitHub (the repository must be named `gh-ailabel`):

```bash
gh extension install <owner>/gh-ailabel
```

From a local checkout (the directory must be named `gh-ailabel` and contain the executable `gh-ailabel`):

```bash
cd gh-ailabel
chmod +x gh-ailabel
gh extension install .
```

Check that it is installed:

```bash
gh extension list
```

## Upgrade

```bash
gh extension upgrade ailabel
```

A locally installed extension is symlinked, so edits take effect immediately.

## Uninstall

```bash
gh extension remove ailabel
```

If you set up shell completion (see below), also remove the line you added to your shell rc file.

## Usage

Label the PR for the current branch:

```bash
gh ailabel sdd
```

Label a PR by number:

```bash
gh ailabel no-ai 123
```

Label a PR by URL:

```bash
gh ailabel ai-assisted https://github.com/<owner>/<repo>/pull/123
```

Changing your mind is safe; the new label replaces the old one:

```bash
gh ailabel ai-assisted 123
gh ailabel sdd 123          # PR 123 now has only `sdd`
```

Any other tag is rejected:

```
$ gh ailabel bogus
error: invalid tag 'bogus'. Choose one of: no-ai ai-assisted sdd
```

## Shell completion

The extension prints a completion script that wraps `gh`'s own completion, so `gh ailabel <TAB>` offers the three tags. Add the line for your shell to its rc file, **after** the line that loads `gh`'s completion:

```bash
# bash (~/.bashrc)
eval "$(gh completion -s bash)"
eval "$(gh ailabel --completion bash)"

# zsh (~/.zshrc, after compinit)
eval "$(gh completion -s zsh)"
eval "$(gh ailabel --completion zsh)"

# fish (~/.config/fish/config.fish)
gh ailabel --completion fish | source
```

Only the tag argument is completed, not the PR number.

## Troubleshooting

| Problem                                | Fix                                                                 |
| -------------------------------------- | ------------------------------------------------------------------- |
| `could not find a pull request`        | Run it from a branch with an open PR, or pass a PR number or URL.   |
| Permission or `HTTP 403` errors        | Check `gh auth status` and that you can edit labels on the repo.    |
| Completion doesn't work                | Make sure the `ailabel` line comes after `gh`'s own completion line. |
