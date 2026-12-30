---
name: open-source-review
tldr: Check whether a repository is ready for an open-source release
description: Review of a repository's readiness for a high-quality open-source release, covering leaked secrets and private information in the history, licence, citation and credits, documentation, community guidelines, versioning, and tests. Use whenever the user asks to review, audit, or prepare a repository for release, publication, or open-sourcing on GitHub or a similar platform, including making a private repository public or releasing the code of a paper, even if the user only asks "is this ready to publish?". Do not use to review the correctness or quality of the code itself.
---

# Open-Source Review

Review whether a repository is ready for a high-quality open-source release, and report the gaps. Report only: don't change files, rewrite the history, or publish anything unless the user asks.

## What to check

### Safety of the history

Check this first. Once the repository is public, anything in its history must be considered disclosed, even if it was deleted in a later commit.

- **Leaks**: no credentials, keys, or tokens anywhere in the project history, not only in the current files. Use a dedicated scanner such as `gitleaks` over all branches and tags, with secrets redacted from its output
- **Private information**: no private communications or inside knowledge in commit messages, past file versions, code comments, or notebook outputs, nor in issues and pull requests if you can access them. Look for internal discussions, unpublished plans or results, personal data, and internal hosts or paths

### Legal and credits

- **Licence**: a licence file is present, and agrees with the licence declared in the package metadata and the README
- **Citation**: a valid `CITATION.cff` file is present, and agrees with the authors, version, and paper (if any) of the project
- **Authors**: the people who contributed to the software are explicitly stated, e.g. in `README.md` or `pyproject.toml`. Compare them with the commit authors
- **Acknowledgments**: funding and affiliations are acknowledged. If they aren't mentioned, ask the user whether any are due

### Documentation

- **Motivation**: a section, preferably in `README.md`, answers "why should I use this tool?": the problem it solves, who it's for, and what sets it apart from the alternatives
- **Quickstart**: a short section, preferably in `README.md`, takes a new user from installation to a first result
- **Installation**: it's clear how to install both the dependencies and the software itself, with instructions that are complete and easy to follow
- **Examples**: examples or notebooks show how to use the software, are well documented, and match the current API
- **Repository structure**: the purpose of the main directories and files is documented somewhere

### Community

- **Contributing**: a file such as `CONTRIBUTING.md` explains how to contribute, from reporting an issue to setting up the project for development and opening a pull request
- **Code of conduct**: a file such as `CODE_OF_CONDUCT.md` states the expected behavior and gives a working contact for reports, with no template placeholders left

### Software

- **Versioning**: version numbers follow a standard such as semantic versioning (`x.y.z`), and agree across package metadata, tags, and changelog
- **Tests**: unit tests cover the main functionality, pass, and come with instructions to run them

## Rules

- Verify instead of assuming: a file that exists can still be empty, outdated, or a template. Try the documented commands when it's cheap and safe to do so.
- Be specific: cite the file and line, or the commit, behind each gap.
- Never copy a secret into the report. Give its type and location, and recommend revoking it: removing it from the history isn't enough.
- If a check couldn't be done (a missing tool, no access to the issues), say so and tell the user how to complete it. Never report it as passed.
- Don't guess what only the user knows, such as missing authors, funding, or whether a passage is confidential: ask.

## Output format

Keep the report brief, and don't describe what is already in order.

- **Verdict**: 1-2 sentences on whether the repository is ready for release, and the most important gap to close
- **Blockers**: gaps to close before the release, such as leaks, private information, or a missing licence. Numbered list, most severe first, each entry with where it is, what's missing or wrong, and a concrete fix
- **Other gaps**: the remaining ones, grouped by the sections above, one line each with its fix
- **Questions for the user**: what needs their confirmation, including missing authors, funding, or affiliations
- **Not checked**: anything that couldn't be verified, and why
