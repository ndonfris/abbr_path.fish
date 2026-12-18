<div align="center"><h1><a alt-text="abbr_path.fish" href="#abbr_path.fish"><code>abbr_path.fish</code></a>

[![fish](https://img.shields.io/badge/shell-fish%20%E2%89%A5%204.1.0-4AAE9B?logo=gnometerminal&logoColor=white)](https://fishshell.com/) [![fisher](https://img.shields.io/badge/plugin-fisher-blue)](https://github.com/jorgebucaran/fisher) [![license](https://img.shields.io/badge/license-MIT-green)](LICENSE.md)

</h1>

<img src="assets/demo4-2.narrow.gif" alt="abbr_path.fish demo" width="100%">
<b><sub><sup>Turn your most-used paths into abbreviations that expand <i>anywhere</i> on the command line.</sup></sub></b>

</div>

<!-- NOTE:    tab character in examples is:  ⇥  -->
<!-- NOTE: cursor character in examples is:  █  -->
## What is it?

`abbr_path.fish` is a tiny [fish shell](https://fishshell.com/) utility that wraps fish's native [`abbr`](https://fishshell.com/docs/current/cmds/abbr.html) to create **path abbreviations**.

Define a short alias once, and from then on it expands to a real filesystem path **anywhere** in a command.

```fish
abbr_path f_cf ~/.config/fish/config.fish
```

```console
❯ nvim f_cf⇥
❯ nvim ~/.config/fish/config.fish█
```

It works as an argument to *any* command: `cat`, `cp`, `ls`, `nvim`, `source`, you name it.

## Why?

There are plenty of great tools for jumping *around* a filesystem (`z`, `zoxide`, `fzf`, …), and `abbr_path` can stand in for some of them, but that wasn't the motivation.

The goal is to make your **frequently-used files and directories available as arguments to any command**.

Instead of remembering (or `cd`-ing toward) a deep path, you type a short mnemonic and let fish expand it in place:

```console
❯ cat   f_cf⇥   →   cat   ~/.config/fish/config.fish█
❯ ls    f_⇥     →   ls    ~/.config/fish/█
❯ cp x  D_⇥     →   cp x  ~/Downloads/█
```

Because it builds on `abbr --position=anywhere`, the expansion is **inline, visible, and editable** before you hit enter. There's no magic, no subshell, just fish doing what it already does well.

## Installation

#### Requirements

- [fish](https://fishshell.com/) `≥ 4.1.0`
- [fisher](https://github.com/jorgebucaran/fisher)

```fish
fisher install ndonfris/abbr_path.fish
```

<details>
<summary><samp>Manual installation (curl)</samp> <img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

```fish
curl -L https://raw.githubusercontent.com/ndonfris/abbr_path.fish/master/conf.d/abbr_path.fish \
  -o ~/.config/fish/conf.d/abbr_path.fish
```

</details>

## Usage

```help
abbr_path <NAME> <PATH> [...OPTIONS]
```

<br/>

| Argument<img src="assets/table-spacer.svg" width="800" height="0" align="left" alt=""> | Description<img src="assets/table-spacer.svg" width="6700" height="0" align="left" alt=""> |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `<ABBR_NAME>`                                                                          | The short alias you'll type. A trailing-marker like `_` reads nicely.                      |
| `<PATH>`                                                                               | The directory or file the alias expands to.                                                |

<br/>

| Options<img src="assets/table-spacer.svg" width="2600" height="0" align="left" alt=""> | Description<img src="assets/table-spacer.svg" width="7500" height="0" align="left" alt=""> |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| [`--cd`](#cd)                                                                          | Add a `cd<NAME>` abbr expanding to `cd <PATH>` (shorthand for `--command cd`)              |
| [`--editor [ALIAS...]`](#editor)                                                       | Add `$EDITOR<NAME>` (and `ALIAS<NAME>`) abbrs expanding to `$EDITOR <PATH>`                |
| [`--command CMD...`](#command)                                                         | Add a `CMD<NAME>` abbr expanding to `CMD <PATH>`, for every `CMD`                          |
| [`--extra-name NAME...`](#names)                                                       | Extra names: an anywhere abbr, plus every command abbr                                     |
| [`--extra-suffix NAME...`](#names)                                                     | Extra names used only for command abbrs (no anywhere abbr)                                 |
| [`--anywhere-regex REGEX`](#anywhere-regex)                                            | Only names matching `REGEX` get an anywhere abbr                                           |
| [`--suffix-strip-regex REGEX`](#suffix-strip-regex)                                    | Regex removed from each name to make its command abbr suffix (default `'_$'`)              |
| [`--tilde`](#tilde)                                                                    | Create the abbr with `$HOME` replaced in `<PATH>` using a tilde (`~`)                      |
| [`--warn-missing-slash`](#warn-missing-slash)                                          | Show a warning when `abbr_path` is called with <PATH> directory missing trailing `/`       |

List options (`--extra-name`, `--extra-suffix`, `--command`, `--editor`) take every following value until
the next switch, or comma separated values via `--option=a,b`.

<br/>

| Universal Variables<img src="assets/table-spacer.svg" width="2200" height="0" align="left" alt=""> | Description<img src="assets/table-spacer.svg" width="6500" height="0" align="left" alt=""> |
| -------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| [`ABBR_PATH_EDITOR`](#abbr_path_editor)                                                            | Override which editor `--editor` uses (default: `$EDITOR`, then `nvim`)                    |
| [`ABBR_PATH_DEFAULT_OPTS`](#abbr_path_default_opts)                                                | Options to pass to every `abbr_path` function call                                         |

<br/>

<blockquote>
<details>
<summary><samp>❯ abbr_path --help</samp><a id='help'><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></a></summary>

<!-- markdownlint-disable MD040-->
<!-- CMDSYNC codeblock: fish --no-config -c 'source conf.d/abbr_path.fish; abbr_path --help' -->
```
abbr_path <NAME> <PATH> [...OPTIONS]

SUMMARY:
   Creates an abbreviation <NAME> that expands to <PATH> anywhere in the commandline,
   plus optional companion command abbrs (e.g., 'cdNAME' -> 'cd PATH').

   List options take every following value until the next switch, or comma separated
   values via '--option=a,b'. Command abbrs strip one trailing '_' from each name
   (see '--suffix-strip-regex').

NAMES:
   --extra-name NAME...     extra names: anywhere abbr + every command abbr suffix
   --extra-suffix NAME...   extra command abbr suffixes only (no anywhere abbr)
   --anywhere-regex REGEX   only names matching REGEX get an anywhere abbr
                            (the rest are still used for command abbrs)
   --suffix-strip-regex REGEX
                            REGEX removed from each name to make its command abbr suffix
                            (default: '_$', one trailing '_'; '' disables stripping)

COMMANDS:
   --command CMD...         'CMD<name>' expands to 'CMD PATH', for every name
   --cd                     shorthand for '--command cd'
   --editor [ALIAS...]      '$EDITOR<name>' expands to '$EDITOR PATH', and so does
                            'ALIAS<name>' for every ALIAS given

PATH:
   --tilde                  replace $HOME in PATH with '~'
   --warn-missing-slash     warn when a folder PATH is missing its trailing '/'

   --help                   show this help message
   --version                show the abbr_path version

LEGACY:
   --add-cd-abbr[=NAME,...]      same as '--cd --extra-suffix NAME,...'
   --add-editor-abbr[=NAME,...]  same as '--editor --extra-suffix NAME,...'

UNIVERSAL VARIABLES:
   $ABBR_PATH_EDITOR        editor used by '--editor' (default: $EDITOR, then nvim)
   $ABBR_PATH_DEFAULT_OPTS  options for every 'abbr_path' call (call options win)
                            (TYPICALLY: '--tilde --warn-missing-slash')

EXAMPLES:
   ❯ abbr_path f_ '~/.config/fish/' --cd
     f_<TAB>   ->  ~/.config/fish/
     cdf<TAB>  ->  cd ~/.config/fish/

   ❯ abbr_path f_cf '~/.config/fish/config.fish' --editor v --extra-suffix f
     nvimf_cf<TAB>, nvimf<TAB>, vf_cf<TAB>, vf<TAB>  ->  nvim ~/.config/fish/config.fish

   ❯ abbr_path f_ '~/.config/fish/' --command cd ls --extra-name fish --extra-suffix do
     anywhere:  f_  fish
     command:   cdf  cdfish  cddo  lsf  lsfish  lsdo

   ❯ abbr_path do_ ~/Downloads --command cd ls --extra-name do --anywhere-regex '_$' --suffix-strip-regex ''
   ❯ abbr_path do_ ~/Downloads --command cd ls --extra-suffix do --suffix-strip-regex ''  # same
     anywhere:  do_
     command:   cddo  cddo_  lsdo  lsdo_

   ❯ set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash --anywhere-regex '_|^[^A-Z]*[A-Z][^A-Z]*$'
     # only names with an '_', or exactly one uppercase letter, expand anywhere
     # e.g., '--extra-name fish F' -> 'F' expands anywhere, 'fish' is command-only

COMMON USE CASES:
   ❯ abbr_path f_   '~/.config/fish/' --cd
   ❯ abbr_path f_cf '~/.config/fish/config.fish' --editor --extra-suffix f
   ❯ abbr_path f_f  '~/.config/fish/functions/' --cd --extra-suffix ff
   ❯ abbr_path n_   '~/.config/nvim/' --cd
   ❯ abbr_path D_   '~/Downloads/' --cd
   ❯ abbr_path r_   '~/repos/'

HELPFUL KEYBINDING:
   ❯ bind / expand-abbr or self-insert
   ❯ bind space self-insert expand-abbr

SEE ALSO:
   • https://github.com/ndonfris/abbr_path.fish
   • https://fishshell.com/docs/current/cmds/abbr.html
```

</details>
</blockquote>
<!-- markdownlint-enable MD040-->

### Creating a path abbreviation

<!-- GIF: typing `abbr_path f_ ~/.config/fish/` and then using it.
     Suggested file: assets/create.gif -->
<!-- ![Creating an abbreviation](assets/create.gif) -->

```fish
abbr_path f_ '~/.config/fish/'
# if you want to keep `~/.config/fish/` expansion exactly either 
#   >_ abbr f_ '~/.config/fish/'
#   >_ abbr f_ ~/.config/fish/ --tilde
```

Now `f_` expands to `~/.config/fish/` wherever it appears:

```console
❯ cd f_⇥
❯ cd ~/.config/fish/█

❯ ls f_⇥
❯ ls ~/.config/fish/█
```

### Files work too

<!-- GIF: expanding a file abbreviation into different commands.
     Suggested file: assets/files.gif -->
<img src="assets/abbr_path_f_test_no_exit.narrow.gif" alt="File abbreviations" width="100%">

```fish
abbr_path f_cf '~/.config/fish/config.fish'
```

```console
❯ nvim f_cf⇥
❯ nvim ~/.config/fish/config.fish█

❯ cat f_cf⇥
❯ cat ~/.config/fish/config.fish█
```

### A naming convention that scales

A loose convention keeps a growing set of abbreviations memorable: a leading letter for the "area", `_` as the marker, and extra letters to drill in:

<!-- GIF: showing a handful of abbreviations in action across commands.
     Suggested file: assets/convention.gif -->
<!-- ![Naming convention](assets/convention.gif) -->

```fish
# fish config
abbr_path f_    '~/.config/fish/' --cd
abbr_path f_f   '~/.config/fish/functions/' --extra-suffix ff --cd
abbr_path f_c   '~/.config/fish/completions/' --extra-suffix fc --cd
abbr_path f_cd  '~/.config/fish/conf.d/' --extra-suffix fd fcd --cd 
abbr_path f_cf  '~/.config/fish/config.fish' --extra-suffix f --command nvim vim emacs hx # no overlap with cdf

# common config folders
abbr_path c_    '~/.config/' --cd
abbr_path n_    '~/.config/nvim/' --cd
abbr_path t_    '~/.tmux/' --cd
abbr_path t_cf  '~/.tmux/tmux.conf' --extra-suffix t --command nvim vim emacs hx

# project locations
abbr_path r_    '~/repos/' --cd
abbr_path p_    '~/projects/' --cd
abbr_path w_    '~/work/' --cd
abbr_path d_    '~/.dots/' --cd

# asset locations
abbr_path D_    '~/Downloads/' --cd --extra-name do_
abbr_path docs_    '~/Documents/' --cd
abbr_path P_    '~/Pictures/' --cd
abbr_path V_    '~/Videos/' --cd --extra-name v_
```

> [!TIP]
> Directory paths read best with a trailing `/`, since fish completes *into* them naturally,
> so `f_⇥` becomes `~/.config/fish/` ready for the next path segment.

> [!IMPORTANT]
> For an **even better example** checkout the [<b><var>config using helper functions</var></b>](#helper-functions-example)

### Prevent PATH expansion with `--tilde` flag <a id="tilde"/>

Use the related `--tilde` flag to rewrite an absolute, `$HOME`-prefixed path back to `~` before it's stored.

**Handy if you:**

- build the path from `$PWD` or a completion
- don't want to quote `<PATH>` arguments

```fish
abbr_path f_ /home/you/.config/fish/ --tilde   # stored as ~/.config/fish/
```

```console
❯ f_⇥
❯ ~/.config/fish/█
```

### Get a `cd` shortcut with `--cd` <a id='cd'></a>

Pass `--cd` and `abbr_path` creates an **extra, companion abbreviation** for jumping straight into a directory, on top of the usual anywhere-expansion.

<!-- GIF: `cdf⇥` expanding to `cd ~/.config/fish/` and changing directory.
     Suggested file: assets/add-cd-abbr.gif -->
<img src="assets/cdf.narrow.gif" alt="cd shortcut" width="100%">

```fish
abbr_path f_ '~/.config/fish/' --cd
```

You now have **two** abbreviations from that one line:

| Type<img src="assets/table-spacer.svg" width="400" height="0" align="left" alt=""> | Expands to<img src="assets/table-spacer.svg" width="1800" height="0" align="left" alt=""> | Position<img src="assets/table-spacer.svg" width="800" height="0" align="left" alt=""> | Use it for<img src="assets/table-spacer.svg" width="3400" height="0" align="left" alt=""> |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| `f_`                                                                               | `~/.config/fish/`                                                                         | *anywhere*                                                                             | the path as an argument to any cmd                                                        |
| `cdf`                                                                              | `cd ~/.config/fish/`                                                                      | *command*                                                                              | hopping into the directory                                                                |

```console
❯ cdf⇥
❯ cd ~/.config/fish/█
```

**Behavior & rules:**

- The cd-abbr is named `cd` + your abbr name with **one trailing `_` stripped** (A name without a trailing `_`, e.g. `proj`, becomes `cdproj`.)
- The `cd` prefix keeps it namespaced, so it won't collide with your `f_` path abbreviation or with real commands.
- It expands only in **command position**, so it acts like a normal command and never interferes with `f_` used mid-line.
- It's only meaningful for **directories**. Pointing it at a file produces a `cd` that errors at runtime, so reserve `--cd` for folder paths.

### Get an `$EDITOR` shortcut with `--editor` <a id='editor'></a>

Pass `--editor` when `<PATH>` is a file, to add **companion abbreviations** for opening the editor straight into the file.
Any values after `--editor` are **aliases**: extra prefixes that also expand to `$EDITOR <PATH>`.

> [!NOTE]
> The editor is the first non-empty of `$ABBR_PATH_EDITOR`, `$EDITOR`, then `nvim`

```fish
# assume `$EDITOR` is set to `nvim`
abbr_path f_cf '~/.config/fish/config.fish' --editor v e
```

```console
❯ nvimf_cf⇥
❯ nvim ~/.config/fish/config.fish█

❯ vf_cf⇥
❯ nvim ~/.config/fish/config.fish█
```

### Any command prefix with `--command` <a id='command'></a>

`--command` takes every following value (until the next switch) as a command, and creates a
`CMD<NAME>` abbr expanding to `CMD <PATH>`. `--cd` is shorthand for `--command cd`.

```fish
abbr_path f_ '~/.config/fish/' --command cd ls tree
# cdf   -> cd ~/.config/fish/
# lsf   -> ls ~/.config/fish/
# treef -> tree ~/.config/fish/
```

- comma separated values work too: `--command=cd,ls,tree`

### More names with `--extra-name` and `--extra-suffix` <a id='names'></a>

Every command abbr (`--cd`, `--editor`, `--command`) is created once per **suffix**. The suffixes are
`<NAME>`, plus any given with:

| Switch<img src="assets/table-spacer.svg" width="2200" height="0" align="left" alt=""> | anywhere abbr (`NAME` → `PATH`)<img src="assets/table-spacer.svg" width="3800" height="0" align="left" alt=""> | command abbr suffix (`CMDNAME` → `CMD PATH`)<img src="assets/table-spacer.svg" width="4000" height="0" align="left" alt=""> |
| ------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------: |
| `<NAME>`                                                                              | ✅ (unless `--anywhere-regex` filters it)                                                                      | ✅                                                                                                                          |
| `--extra-name NAME...`                                                                | ✅ (unless `--anywhere-regex` filters it)                                                                      | ✅                                                                                                                          |
| `--extra-suffix NAME...`                                                              | ❌                                                                                                             | ✅                                                                                                                          |

```fish
abbr_path f_ '~/.config/fish/' --cd --editor --extra-name fish --extra-suffix f
# anywhere: f_  fish
# command:  cdf  cdfish  nvimf  nvimfish
```

#### Changing the suffix with `--suffix-strip-regex` <a id='suffix-strip-regex'></a>

Each name has the first match of `--suffix-strip-regex REGEX` removed to make its command abbr suffix. The default is `'_$'`, which strips one trailing `_` (`f_` -> `cdf`):

| `--suffix-strip-regex`<img src="assets/table-spacer.svg" width="2000" height="0" align="left" alt=""> | `f_`<img src="assets/table-spacer.svg" width="400" height="0" align="left" alt=""> | `f_cf`<img src="assets/table-spacer.svg" width="600" height="0" align="left" alt=""> | Use it for<img src="assets/table-spacer.svg" width="3500" height="0" align="left" alt=""> |
| ----------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------- |
| `'_$'` *(default)*                                                                                    | `cdf`                                                                              | `cdf_cf`                                                                             | the `f_` naming convention                                                                |
| `''`                                                                                                  | `cdf_`                                                                             | `cdf_cf`                                                                             | keeping names exactly as written                                                          |
| `'_'`                                                                                                 | `cdf`                                                                              | `cdfcf`                                                                              | dropping the first `_` wherever it is                                                     |
| `'\.$'`                                                                                               | `cdf_`                                                                             | `cdf_cf`                                                                             | a `f.` naming convention (`f.` -> `cdf`)                                                  |

- A name that is stripped down to nothing (e.g., `_`) gets no command abbrs.

#### Filtering anywhere abbrs with `--anywhere-regex` <a id='anywhere-regex'></a>

Switch `--anywhere-regex REGEX` limits which names (`<NAME>` and `--extra-name`) get an **anywhere** abbr.

Names that don't match are **not dropped**: they're still used as command abbr suffixes.

This is for short names that are useful after a command, but would get in the way if they expanded anywhere on the commandline (`do` is a real word you'd type in a `for` loop!):

```txt
abbr_path do_ ~/Downloads \
  --command cd ls nvim vim unzip \
  --extra-name do \
  --anywhere-regex '_$' \
  --suffix-strip-regex '' \
  --tilde
```

| Name<img src="assets/table-spacer.svg" width="1000" height="0" align="left" alt=""> | matches `_$`?<img src="assets/table-spacer.svg" width="1100" height="0" align="left" alt=""> | anywhere abbr<img src="assets/table-spacer.svg" width="1300" height="0" align="left" alt=""> | command abbrs<img src="assets/table-spacer.svg" width="3500" height="0" align="left" alt=""> |
| ----------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------: | -------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| `do_` (NAME)                                                                        | ✅                                                                                           | `do_`                                                                                        | `cddo_` `lsdo_` `nvimdo_` `vimdo_` `unzipdo_`                                                |
| `do` (extra)                                                                        | ❌                                                                                           | *(none)*                                                                                     | `cddo` `lsdo` `nvimdo` `vimdo` `unzipdo`                                                     |

> [!TIP]
> Without `--suffix-strip-regex ''`, `do_` is stripped to `do`, so you would only get the
> `cddo`, `lsdo`, ... abbrs (plus the `do_` anywhere abbr).

For a single call, `--extra-suffix` does **exactly the same thing** without needing a regex, because `--extra-suffix` names never get an anywhere abbr:

```txt
abbr_path do_ ~/Downloads/ \
    --extra-suffix do \
    --command cd ls nvim vim unzip \
    --suffix-strip-regex '' \
    --tilde
# identical abbrs to the `--anywhere-regex` example above
```

So use `--extra-suffix` when you want this for one call, and `--anywhere-regex` when you want it as a **rule** for every call, by setting it in [`$ABBR_PATH_DEFAULT_OPTS`](#abbr_path_default_opts):

```fish
# a name only expands anywhere when it contains an `_`, or exactly one uppercase letter
set -Ux ABBR_PATH_DEFAULT_OPTS --anywhere-regex '_|^[^A-Z]*[A-Z][^A-Z]*$'

abbr_path f_ '~/.config/fish/' --cd --extra-name fish F
# anywhere: f_  F
# command:  cdf  cdfish  cdF

abbr_path do_ ~/Downloads/ --cd --extra-name do D
# anywhere: do_  D
# command:  cddo  cdD
```

| Regex branch<img src="assets/table-spacer.svg" width="1600" height="0" align="left" alt=""> | Matches<img src="assets/table-spacer.svg" width="5100" height="0" align="left" alt=""> | Doesn't match<img src="assets/table-spacer.svg" width="1300" height="0" align="left" alt=""> |
| ------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| `_`                                                                                         | every `<NAME>` in these docs: `f_`, `f_cf`, `n_l`, `do_`, `D_`, ...                    | `fish`, `do`, `f`                                                                            |
| `^[^A-Z]*[A-Z][^A-Z]*$`                                                                     | names with exactly one uppercase letter: `F`, `D`, `Fish`                              | `DL`, `fish`                                                                                 |

Plain lowercase words like `fish` and `do` never match, so they're only used as command abbr suffixes.

### Using `--warn-missing-slash` <a id='warn-missing-slash' />

This flag is generally meant to be used in the [`$ABBR_PATH_DEFAULT_OPTS`](#abbr_path_default_opts) universal variable.

```fish
set -Ux ABBR_PATH_DEFAULT_OPTS --warn-missing-slash
```

```console
❯ abbr_path f_f '~/.config/fish/functions'    # WARNING!
❯ abbr_path f_f '~/.config/fish/functions/'   # No warning.
❯ abbr_path f_cf '~/.config/fish/config.fish' # No warning. <PATH> is a file
```

### Using Universal Variables

Set these universal variables in an interactive session, and they will be used across every `abbr_path` call.

#### `ABBR_PATH_EDITOR` <a id='abbr_path_editor' />

The editor that `--editor` abbrs are prefixed with and expand to

**EXAMPLE:**

```console
❯ # interactive session
❯ set -Ux ABBR_PATH_EDITOR emacs

❯ abbr_path f_cf '~/.config/fish/config.fish' \
  --editor \
  --extra-suffix f F

❯ emacsf⇥
❯ emacs ~/.config/fish/config.fish█

❯ emacsF⇥
❯ emacs ~/.config/fish/config.fish█
```

#### `ABBR_PATH_DEFAULT_OPTS` <a id='abbr_path_default_opts' />

The arguments to append to the end of `$argv` for every `abbr_path` function call.

This variable can be useful to avoid passing `--tilde` for every `abbr_path` usage, if you don't want to quote the `<PATH>` argument.

You can also enable warnings for `abbr_path` locations that didn't include trailing `/` for folders.

```console
❯ # interactive session
❯ set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash

❯ abbr_path f_cf ~/.config/fish  # WARNING
❯ abbr_path f_cf ~/.config/fish/ # NO WARNING
```

### Making abbreviations permanent

`abbr_path` creates a session abbreviation. To keep your favorites across shells, add the `abbr_path` calls to a file that fish sources on startup, e.g. `~/.config/fish/config.fish` or a dedicated `~/.config/fish/conf.d/my_paths.fish`.

<details>
<summary> Full example: <code>~/.config/fish/conf.d/abbr_paths.fish</code></summary>

```fish
## All definitions `abbr` usages from fisher plugin `ndonfris/abbr_path.fish`
## 
## Located in ~/.config/fish/conf.d/abbr_paths.fish
##
status is-interactive || return

# OPTIONAL: function to edit this file
function abbr_pathed -d 'function to edit `conf.d/abbr_paths.fish`'
  $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
  and source  ~/.config/fish/conf.d/abbr_paths.fish 
end

# fish
abbr_path f_   '~/.config/fish/' --cd
abbr_path f_f  '~/.config/fish/functions/' --cd --extra-suffix ff
abbr_path f_c  '~/.config/fish/completions/' --cd --extra-suffix fc
abbr_path f_cd '~/.config/fish/conf.d/' --cd --extra-suffix fcd
abbr_path f_cf '~/.config/fish/config.fish' --command nvim --extra-suffix f

# nvim
abbr_path n_ ~/.config/nvim/ --cd --tilde
abbr_path n_l ~/.config/nvim/lua/ --cd --tilde --extra-suffix nl
abbr_path n_n ~/.config/nvim/init.lua --tilde --command nvim --extra-suffix n

# ~/.config
abbr_path c_ '~/.config/' --cd

# Other
abbr_path D_ '~/Downloads/' --cd
abbr_path P_ '~/Pictures/' --cd
abbr_path V_ '~/Videos/' --cd
abbr_path R_ '~/repos/' --cd
```

</details>

## Example Configs

Each example is a complete `~/.config/fish/conf.d/abbr_paths.fish`. The comments after each call list the abbreviations it creates (assuming `$EDITOR` is `nvim`).

<details>
<summary> simple <code>conf.d/abbr_paths.fish</code><a id='simple-example' /><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

> ```fish
> ## ~/.config/fish/conf.d/abbr_paths.fish
> ## abbreviations from fisher plugin `ndonfris/abbr_path.fish`
> status is-interactive || return
> 
> # OPTIONAL: function to edit (and reload) this file
> function abbr_pathed -d 'edit `conf.d/abbr_paths.fish`'
>     $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
>     and source ~/.config/fish/conf.d/abbr_paths.fish
> end
> 
> # fish
> abbr_path f_   '~/.config/fish/'             --cd                        # f_    cdf
> abbr_path f_f  '~/.config/fish/functions/'   --cd --extra-suffix ff      # f_f   cdf_f  cdff
> abbr_path f_c  '~/.config/fish/completions/' --cd --extra-suffix fc      # f_c   cdf_c  cdfc
> abbr_path f_cd '~/.config/fish/conf.d/'      --cd --extra-suffix fcd     # f_cd  cdf_cd cdfcd
> abbr_path f_cf '~/.config/fish/config.fish'  --editor --extra-suffix fcf # f_cf  nvimf_cf nvimfcf
> 
> # nvim
> abbr_path n_   '~/.config/nvim/'             --cd                        # n_    cdn
> abbr_path n_l  '~/.config/nvim/lua/'         --cd --extra-suffix nl      # n_l   cdn_l  cdnl
> abbr_path n_i  '~/.config/nvim/init.lua'     --editor --extra-suffix ni  # n_i   nvimn_i nvimni
> 
> # ~/.config
> abbr_path c_   '~/.config/'                  --cd                        # c_    cdc
> 
> # assets
> abbr_path D_   '~/Downloads/'                --cd                        # D_    cdD
> abbr_path P_   '~/Pictures/'                 --cd                        # P_    cdP
> abbr_path V_   '~/Videos/'                   --cd                        # V_    cdV
> 
> # projects
> abbr_path r_   '~/repos/'                    --cd                        # r_    cdr
> ```

</details>

<details>
<summary> using universal variables with <code>conf.d/abbr_paths.fish</code><a id='universal-variables-example' /><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

> Universal variables persist across shells, so set them **once** in an interactive session instead of in the file (a `set -U` in `conf.d/` would rewrite them on every shell startup):
>
> ```fish
> set -Ux ABBR_PATH_EDITOR nvim
> set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash
> ```
>
> With `--tilde` in the defaults, `<PATH>` no longer needs quotes, and any folder `<PATH>` missing its trailing `/` prints a warning when the file is sourced:
>
> ```fish
> ## ~/.config/fish/conf.d/abbr_paths.fish
> ## abbreviations from fisher plugin `ndonfris/abbr_path.fish`
> ## expects (set once, interactively):
> ##   set -Ux ABBR_PATH_EDITOR nvim
> ##   set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash
> status is-interactive || return
> 
> # OPTIONAL: function to edit (and reload) this file
> function abbr_pathed -d 'edit `conf.d/abbr_paths.fish`'
>     $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
>     and source ~/.config/fish/conf.d/abbr_paths.fish
> end
> 
> # fish
> abbr_path f_   ~/.config/fish/             --cd                        # f_    cdf
> abbr_path f_f  ~/.config/fish/functions/   --cd --extra-suffix ff      # f_f   cdf_f  cdff
> abbr_path f_c  ~/.config/fish/completions/ --cd --extra-suffix fc      # f_c   cdf_c  cdfc
> abbr_path f_cd ~/.config/fish/conf.d/      --cd --extra-suffix fcd     # f_cd  cdf_cd cdfcd
> abbr_path f_cf ~/.config/fish/config.fish  --editor --extra-suffix fcf # f_cf  nvimf_cf nvimfcf
> 
> # nvim
> abbr_path n_   ~/.config/nvim/             --cd                        # n_    cdn
> abbr_path n_l  ~/.config/nvim/lua/         --cd --extra-suffix nl      # n_l   cdn_l  cdnl
> abbr_path n_i  ~/.config/nvim/init.lua     --editor --extra-suffix ni  # n_i   nvimn_i nvimni
> 
> # ~/.config
> abbr_path c_   ~/.config/                  --cd                        # c_    cdc
> 
> # assets
> abbr_path D_   ~/Downloads/                --cd                        # D_    cdD
> abbr_path P_   ~/Pictures/                 --cd                        # P_    cdP
> abbr_path V_   ~/Videos/                   --cd                        # V_    cdV
> 
> # projects
> abbr_path r_   ~/repos/                    --cd                        # r_    cdr
> ```

</details>

<details>
<summary> more commands with <code>--command</code> and editor aliases<a id='commands-example' /><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

> Folders get `cd`, `ls` and `tree` abbrs, and files get `$EDITOR` (plus `v`/`e` aliases, which
> still run `$EDITOR`) and `bat` abbrs:
>
> ```fish
> ## ~/.config/fish/conf.d/abbr_paths.fish
> ## abbreviations from fisher plugin `ndonfris/abbr_path.fish`
> status is-interactive || return
> 
> # OPTIONAL: function to edit (and reload) this file
> function abbr_pathed -d 'edit `conf.d/abbr_paths.fish`'
>     $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
>     and source ~/.config/fish/conf.d/abbr_paths.fish
> end
> 
> # fish
> abbr_path f_   '~/.config/fish/' --cd --command ls tree
> # f_  cdf  lsf  treef
> 
> abbr_path f_f  '~/.config/fish/functions/' --cd --command ls --extra-suffix ff
> # f_f  cdf_f cdff  lsf_f lsff
> 
> abbr_path f_c  '~/.config/fish/completions/' --cd --command ls --extra-suffix fc
> # f_c  cdf_c cdfc  lsf_c lsfc
> 
> abbr_path f_cf '~/.config/fish/config.fish' --editor v e --command bat --extra-suffix fcf
> # f_cf  nvimf_cf nvimfcf  vf_cf vfcf  ef_cf efcf  batf_cf batfcf
> 
> # nvim
> abbr_path n_   '~/.config/nvim/' --cd --command ls tree
> # n_  cdn  lsn  treen
> 
> abbr_path n_i  '~/.config/nvim/init.lua' --editor v e --command bat --extra-suffix ni
> # n_i  nvimn_i nvimni  vn_i vni  en_i eni  batn_i batni
> 
> # tmux
> abbr_path t_cf '~/.config/tmux/tmux.conf' --editor v e --command bat --extra-suffix tcf
> # t_cf  nvimt_cf nvimtcf  vt_cf vtcf  et_cf etcf  batt_cf battcf
> 
> # assets
> abbr_path D_   '~/Downloads/' --cd --command ls
> # D_  cdD  lsD
> 
> abbr_path P_   '~/Pictures/' --cd --command ls
> # P_  cdP  lsP
> 
> # projects
> abbr_path r_   '~/repos/' --cd --command ls tree
> # r_  cdr  lsr  treer
> ```

</details>

<details>
<summary> naming rules with <code>--anywhere-regex</code> and <code>--suffix-strip-regex</code><a id='naming-rules-example' /><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

> Rules in `$ABBR_PATH_DEFAULT_OPTS` apply to every call. Here a name only expands **anywhere** when it contains an `_`, or exactly one uppercase letter. Plain words like `fish` or `do` are still used for command abbrs, but never expand in the middle of a commandline:
>
> ```fish
> ## ~/.config/fish/conf.d/abbr_paths.fish
> ## abbreviations from fisher plugin `ndonfris/abbr_path.fish`
> status is-interactive || return
> 
> # OPTIONAL: function to edit (and reload) this file
> function abbr_pathed -d 'edit `conf.d/abbr_paths.fish`'
>     $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
>     and source ~/.config/fish/conf.d/abbr_paths.fish
> end
> 
> # `-g`: only for this shell session, re-applied every time this file is sourced
> set -g ABBR_PATH_DEFAULT_OPTS --tilde --anywhere-regex '_|^[^A-Z]*[A-Z][^A-Z]*$'
> 
> # fish
> abbr_path f_   ~/.config/fish/ --cd --extra-name fish
> # anywhere: f_                   (`fish` doesn't match the regex)
> # command:  cdf  cdfish
> 
> abbr_path f_f  ~/.config/fish/functions/ --cd --extra-suffix ff
> # anywhere: f_f
> # command:  cdf_f  cdff
> 
> abbr_path f_cf ~/.config/fish/config.fish --editor --extra-name F_ --extra-suffix f
> # anywhere: f_cf  F_
> # command:  nvimf_cf  nvimF  nvimf
> 
> # nvim
> abbr_path n_   ~/.config/nvim/ --cd --extra-name nvim N
> # anywhere: n_  N                (`nvim` doesn't match the regex)
> # command:  cdn  cdnvim  cdN
> 
> # assets
> abbr_path do_  ~/Downloads/ --cd --command ls unzip --extra-name D --extra-suffix do
> # anywhere: do_  D
> # command:  cddo  cdD  lsdo  lsD  unzipdo  unzipD
> 
> abbr_path pi_  ~/Pictures/ --cd --extra-name P
> # anywhere: pi_  P
> # command:  cdpi  cdP
> 
> # projects: keep the trailing `_` in command abbrs, for these calls only
> abbr_path r_   ~/repos/ --cd --suffix-strip-regex ''
> # anywhere: r_
> # command:  cdr_
> 
> abbr_path w_   ~/work/ --cd --suffix-strip-regex ''
> # anywhere: w_
> # command:  cdw_
> ```

</details>

<details open>
<summary> using helper functions for grouping folders and files together<a id='helper-functions-example' /> <img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

> Two small wrappers keep every folder (and every file) using the **same group of switches**, so each line only needs `<NAME> <PATH>`. Any extra switches given to a helper are passed through to `abbr_path`:
>
> ```fish
> ## ~/.config/fish/conf.d/abbr_paths.fish
> ## abbreviations from fisher plugin `ndonfris/abbr_path.fish`
> status is-interactive || return
> 
> # OPTIONAL: function to edit (and reload) this file
> function abbr_pathed -d 'edit `conf.d/abbr_paths.fish`'
>     $EDITOR ~/.config/fish/conf.d/abbr_paths.fish
>     and source ~/.config/fish/conf.d/abbr_paths.fish
> end
> 
> # folders: <NAME> anywhere, plus `cd`, `ls` and `tree` abbrs
> function abbr_dir -a name path -d '`abbr_path` for a folder' -w abbr_path
>     abbr_path $name $path $argv[3..] --tilde --warn-missing-slash --cd --command ls tree
> end
> 
> # files: <NAME> anywhere, plus `$EDITOR`, `v` (runs $EDITOR) and `bat` abbrs
> function abbr_file -a name path -d '`abbr_path` for a file' -w abbr_path
>     abbr_path $name $path $argv[3..] --tilde --editor v --command bat
> end
> 
> # fish
> abbr_dir  F_   "$__fish_data_dir/"
> # F_  cdF  lsF  treeF
> abbr_dir  F_f   "$__fish_data_dir/functions/"
> # F_f  cdF_f  lsF_f  treeF_f
> abbr_dir  F_c   "$__fish_data_dir/completions/"
> # F_c  cdF_c  lsF_c  treeF_c
> abbr_dir  F_cd   "$__fish_data_dir/conf.d/"
> # F_cd  cdF_cd  lsF_cd  treeF_cd
>
> abbr_dir  f_   ~/.config/fish/
> # f_  cdf  lsf  treef
> 
> abbr_dir  f_f  ~/.config/fish/functions/ --extra-suffix ff --editor 
> # f_f  cdf_f cdff  lsf_f lsff  treef_f treeff  nvimf_f nvimff
> 
> abbr_dir  f_c  ~/.config/fish/completions/ --extra-suffix fc --editor
> # f_c  cdf_c cdfc  lsf_c lsfc  treef_c treefc  nvimf_c nvimfc
>
> abbr_dir  f_cd  ~/.config/fish/completions/ --extra-name f_d --editor --extra-suffix fd
> # f_cd f_d  cdf_cd cdf_d cdfd  lsf_cd lsf_d lsfd  treef_cd treef_d treefd  nvimf_cd nvimf_d nvimfd
> 
> abbr_file f_cf ~/.config/fish/config.fish --extra-suffix fcf f
> # f_cf  nvimf_cf nvimfcf nvimf  vf_cf vfcf vf  batf_cf batfcf batf
> 
> # nvim
> abbr_dir  n_   ~/.config/nvim/
> # n_  cdn  lsn  treen
> 
> abbr_file n_i  ~/.config/nvim/init.lua --extra-suffix ni n
> # n_i  nvimn_i nvimni nvimn  vn_i vni vn  batn_i batni batn
> 
> # tmux
> abbr_dir t_ ~/.config/tmux/tmux.conf
> # t_  cdt  lst  treet
> abbr_file t_cf ~/.config/tmux/tmux.conf --extra-suffix t
> # t_cf  nvimt_cf nvimt  vt_cf vt  batt_cf batt
> 
> # assets
> abbr_dir  D_   ~/Downloads/
> # D_  cdD  lsD  treeD
> 
> abbr_dir  P_   ~/Pictures/
> # P_  cdP  lsP  treeP
> 
> # projects
> abbr_dir  r_   ~/repos/
> # r_  cdr  lsr  treer
> ```

</details>

## How it works

Under the hood, `abbr_path` is a thin wrapper around fish's own abbreviation engine:

```fish
abbr -a $name --set-cursor --position=anywhere -- $path%
```

- `--position=anywhere` lets the abbreviation expand mid-command, not just as the first token.
- `--set-cursor` (`%` marker) drops your cursor right after the expanded path, ready to keep typing.

That's the whole trick: no background process, no shell hooks.

## Uninstalling

<blockquote>
<details>
<summary><samp>fisher removal</samp><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

```fish
fisher remove ndonfris/abbr_path.fish
```

</details>
</blockquote>

<blockquote>
<details>
<summary><samp>curl removal</samp><img align="right" src="assets/click-to-expand.svg" alt="click to expand"></summary>

```fish
emit abbr_path_uninstall
rm -f ~/.config/fish/conf.d/abbr_path.fish
```

</details>
</blockquote>

> [!IMPORTANT]
> Remove any saved `abbr_path` calls from your config **before** uninstalling, otherwise fish will try to run a command that no longer exists on startup. To find them:
>
> ```fish
> cd ~/.config/fish/ && grep -rE 'abbr_path' **/*.fish
> ```

## Contributing

Contributions are welcome! Please [open an issue](https://github.com/ndonfris/abbr_path.fish/issues) or submit a pull request.

The [Usage](#usage) help text is generated from `abbr_path --help` by [`cmdsync`](https://www.npmjs.com/package/cmdsync). Enable the pre-commit hook that keeps it up to date with:

```fish
git config core.hooksPath .githooks
```

<!-- The GIFs in this README are seeded from [`assets/demo.fish`](assets/demo.fish), which defines the -->
<!-- exact abbreviations shown above. Re-record them with: -->
<!---->
<!-- ```fish -->
<!-- source assets/demo.fish        # seed the demo abbreviations in a fresh shell -->
<!-- source assets/demo.fish --help # print the commands to type while recording -->
<!-- ``` -->

## See also

- [fish `abbr` documentation](https://fishshell.com/docs/current/cmds/abbr.html)
- [fisher](https://github.com/jorgebucaran/fisher)

## License

[MIT](LICENSE.md)
