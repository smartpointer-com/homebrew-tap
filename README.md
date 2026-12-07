# Homebrew tap of SmartPointer AG

The [Homebrew](https://brew.sh) formulae for software by SmartPointer
AG. Install one with:

```sh
brew install smartpointer-com/tap/<name>
```

## wealthdb

[wealthdb](https://github.com/smartpointer-com/wealthdb) keeps a
household's finances from every bank and broker in one database on your
own computer.

```sh
brew install smartpointer-com/tap/wealthdb
wealthdb config
```

`wealthdb config` asks a few questions and names the next command at
each step.

The formula builds wealthdb's latest release from source, for Apple
Silicon Macs.

## If Homebrew says "mismatched algorithms"

This tap is a SHA-256 git repository. A copy of the tap that Homebrew
made from a SHA-1 repository cannot be updated. `brew update` then
says `mismatched algorithms: client sha1; server sha256`, and
`brew upgrade` finds no new release. Delete that copy and add the tap
again:

```sh
rm -rf "$(brew --repo smartpointer-com/tap)"
brew tap smartpointer-com/tap
```

What you installed from the tap stays installed, and the tap stays
trusted. `brew upgrade wealthdb` works again.

## What a formula here may download

A formula is a program that runs on your computer when you install. So
this tap keeps to a few rules:

- A release's formula names every file it downloads with a SHA-256
  checksum. Homebrew refuses a file that does not match.
- A release's formula installs from that release only, never from a
  branch.
- The build downloads nothing else, except libraries whose checksums
  the source itself holds.
- Before a release's checksum is written here, the archive it belongs
  to is compared file by file with the release's tag.
- What a formula depends on comes from Homebrew's own repository.

wealthdb downloads two more files the first time its dashboards start,
not at install: Metabase and its DuckDB driver. Each is held to a
checksum that the release pins.

Read a formula before you install it:

```sh
brew cat smartpointer-com/tap/wealthdb
```

## How this repository is kept

- Only the maintainer can change it. Each change to the main branch is
  a signed commit, and its history cannot be rewritten.
- It runs no automation: no workflow, no token and no key may write to
  it.
- `Formula/wealthdb.rb` is written by `shared/brew/formula.sh` in the
  wealthdb repository, and for a release by `release-formula.sh` beside
  it. A change to the formula starts there.

To report a security problem, see [SECURITY.md](SECURITY.md).
