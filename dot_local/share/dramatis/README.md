# dramatis

Themed name rosters for agent identities — from *dramatis personae*, the cast
list at the front of a play.

The binary is `~/.local/bin/dramatis`; these `.txt` files are its data, read from
`$XDG_DATA_HOME/dramatis` (override with `$DRAMATIS_DIR`).

## Themes

| Theme | Names | Notes |
|---|---|---|
| `pokemon` | 158 | Gen 1 complete, plus notable Gen 2 |
| `shakespeare` | 156 | Across ~25 plays; comedies are richest |
| `elements` | 116 | All 118, minus two unpronounceables |
| `birds` | 106 | Skewed to raptors/waders — short, punchy |
| `star-trek` | 101 | TOS through Lower Decks, plus ship names |
| `computing-pioneers` | 97 | Surnames; CS, crypto, and mathematics |
| `tolkien` | 82 | Hobbit/LotR + Silmarillion |
| `moons` | 73 | Solar system natural satellites |
| `coffee` | 72 | Preparations, cultivars, origins |
| `muppets` | 56 | Muppet Show, Sesame-adjacent, Fraggle |
| `ewoks` | 41 | Canon is finite |
| `norse` | 77 | Gods, jotnar, valkyries, named beasts |
| `midsummer` | 23 | Just *A Midsummer Night's Dream* — a tight cast |

~1050 names total.

## Format

One name per line, lowercase ASCII and hyphens only. No spaces, colons, or
dots — so any name is directly usable as a tmux session name, git branch,
hostname, container name, or k8s label without quoting or escaping.

(Colons and dots specifically break `tmux switch-client -t`, since tmux parses
targets as `session:window.pane`.)

## Usage

```sh
dramatis -o moons         # next unused name in list order  <- the useful one
dramatis -l               # list themes
dramatis pokemon          # random name from one theme
dramatis -n 5 muppets     # 5 distinct names
dramatis -a ewoks         # dump a whole theme
dramatis -u star-trek     # exclude names live in tmux
dramatis -w moons         # exclude git branches + worktree dirs
dramatis -ouw moons       # combine: next unused, checked against everything
```

### Ordered vs random

`-o` walks the list in file order and returns the first *unused* name, so it is
stable and repeatable until you actually claim one. That is what builds a
recurring cast — `phobos`, `deimos`, `io` — instead of a different stranger from
the middle of the pool every time. Random draw is the default only because it is
the obvious behavior for a plain name list; for a roster you want `-o`.

Pool size barely matters under this model. A theme is a cast you get to know,
and most of the tail will never be used. That's fine — the tail exists so you
don't hit a wall mid-sprint.

Plain text, so ad-hoc use is easy too:

```sh
shuf -n1 ~/.local/share/dramatis/tolkien.txt
tmux new-session -s "$(dramatis -u birds)"
```

## Cross-theme overlaps

`cat *.txt | sort | uniq -d` reports ~21 collisions. Most are intrinsic: the
moons of Uranus are named after Shakespeare characters, so `puck`, `oberon`,
`ariel`, `miranda`, `titania` et al. legitimately appear in both. Others:
`robin` (bird/Muppet), `pike` (Rob Pike/Christopher Pike), `paris`
(Shakespeare/Tom Paris), `prometheus` (moon/starship), `kent` (coffee
cultivar/King Lear).

Only matters if you draw from multiple themes into one namespace.

## Using with worktrunk (`wt`)

`source ~/.local/share/dramatis/wt-integration.zsh` from `~/.zshrc` for:

| Function | Does |
|---|---|
| `wtt [theme]` | show or set this repo's theme (persists in git config) |
| `wtn [theme]` | next unused name for this repo (stable until claimed) |
| `wtr [theme]` | roster: which names are in play, and what's next |
| `wtc [theme]` | `wt switch --create <name>` and cd there |
| `wts [theme]` | same, plus a tmux session named `<repo>/<name>` |

Theme resolution, most specific first: an explicit argument, then the repo's
own `git config wt.nametheme` (set it with `wtt <theme>`), then
`$WT_NAME_THEME`, then `moons`. Per-repo is the useful one — a project's cast
should stay coherent:

```sh
cd ~/src/git/my-project && wtt midsummer   # oberon, puck, titania, bottom...
cd ~/src/git/another-repo && wtt norse     # freya, odin, thor, loki...
```

That writes to `.git/config`, which is local and never committed, so it won't
leak into a shared repo. Names are filtered against existing git branches, worktree
directory names, *and* live tmux sessions, so you never collide.

A name here is a **slot, not a description**. Naming worktrees after features
fails because an agent inevitably drifts across purposes and the name goes
stale; a persistent identity survives that drift, which is the whole point.
`wtr` is the "who's on the bench" view for when you've lost track.

Note these are shell functions, not `wt` aliases: the name has to be resolved
*before* `wt switch --create` receives it, and a `wt` alias can only expand
templates around a command `wt` itself runs. A `wt` alias still works fine for
the read-only case, if you'd rather have it under the `wt` namespace:

```toml
# ~/.config/worktrunk/config.toml
[aliases]
name = "dramatis -uw {{ args }}"
```

Then `wt name birds` prints a candidate. Alias templates run through a shell, so
`$(...)` works inside them too.

Worth knowing: `wt` ships its own `codename` filter
(`{{ branch | codename(2) }}`, ~1.26M combos), so worktree paths can be
auto-named without any of this. These themed lists trade that pool size for
names you'd actually choose to say out loud.

## Adding a theme

Drop a `<name>.txt` into `~/.local/share/dramatis/`, one name per line.
`dramatis` picks it up automatically. To stay consistent:

```sh
LC_ALL=C grep -n '[^a-z0-9-]' *.txt   # should print nothing
sort newtheme.txt | uniq -d           # should print nothing
```
