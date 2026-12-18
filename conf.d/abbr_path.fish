#   AUTHOR:     Nick Donfris | @ndonfris
#  LICENSE:     MIT
#  VERSION:     1.1.0
#     REPO:     https://github.com/ndonfris/abbr_path.fish

# ┌─────────┐
# │ Summary │
# └─────────┘
# `abbr_path` creates an abbreviation that expands to a path
#   Usage:   `abbr_path <abbr_name> <path>`
#   Example: 
#             1. `abbr_path f_ ~/.config/fish/`
#
#             ❯ cd f_<TAB>
#             ❯ cd ~/.config/fish/<CURSOR>
#
#             ❯ ls f_<TAB>
#             ❯ ls ~/.config/fish/<CURSOR>
#
#             2. `abbr_path f_cf ~/.config/fish/config.fish` 
#
#             ❯ nvim f_cf<TAB>
#             ❯ nvim ~/.config/fish/config.fish
#
#             ❯ cat f_cf<TAB> 
#             > cat ~/.config/fish/config.fish


# ---------------------------------------------------------------------------------------

# ┌───────────────────┐
# │ install/uninstall │
# └───────────────────┘
#
# • a normal install w/ fisher:
#
#     ❯ fisher install ndonfris/abbr_path.fish
#
# • fisher uninstall:
#
#     ❯ fisher remove ndonfris/abbr_path.fish
#
#   NOTE: make sure you remove the abbr_path abbreviations before uninstalling,
#         otherwise they will remain in your config and cause error)
#  
#     ❯ cd ~/.config/fish/ && grep -E 'abbr_path' **/*.fish
#
# ---------------------------------------------------------------------------------------

# ┌─────────────────────┐
# │ universal variables │
# └─────────────────────┘

# set -Ux ABBR_PATH_EDITOR 'nvim'
# set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash

# ---------------------------------------------------------------------------------------

# ┌────────────┐
# │ completion │
# └────────────┘

# HELPERS
# ---------------------------------------------------------------------------------------
# >_ abbr_path <NAME> <PATH> <OPTS?...> # `_abbr_path_completion_name_token` helper outputs <NAME>
function _abbr_path_completion_name_token -d 'abbr_path.fish completion helper to get `abbr_path <NAME>` from commandline'
    set -l tokens (commandline -xpc)
    test (count $tokens) -gt 1 && echo $tokens[2]
end

# Prints the values already given to the list switch(es) named in $argv, parsed the same way
# `abbr_path` parses them (every value until the next switch, or `--switch=a,b`):
# >_ abbr_path f_ ~/ --command cd ls --tilde --command=tree
# >_ _abbr_path_completion_used_values command   # cd, ls, tree
function _abbr_path_completion_used_values -d 'abbr_path.fish completion helper'
    set -l current ''
    for tok in (commandline -xpc)[4..]
        if string match -q -- '-*' $tok
            set -l kv (string split -m 1 -- = $tok)
            set current (string replace -r -- '^--' '' $kv[1])
            if set -q kv[2]
                contains -- $current $argv && string split -n -- , $kv[2]
                set current ''
            end
        else if contains -- $current $argv
            string split -n -- , $tok
        end
    end
end

# Every prefix of `abbr_path <NAME>` (longest first), minus names already given to
# `--extra-name`/`--extra-suffix`:
# >_ abbr_path abcd ~/ --extra-name abc <TAB>    # abcd, ab, a
function _abbr_path_completion_names -d 'abbr_path.fish completion helper for `--extra-name`/`--extra-suffix` values'
    set -l name (_abbr_path_completion_name_token)
    set -l used (_abbr_path_completion_used_values extra-name extra-suffix)
    for i in (seq (string length -- "$name") -1 1)
        set -l prefix (string sub -l $i -- "$name")
        contains -- $prefix $used
        or printf "%s\t%s\n" $prefix 'prefix of `abbr_path <NAME>`'
    end
end

# Command names, minus commands already given to `--command` (and `cd`, when `--cd` was used)
function _abbr_path_completion_commands -d 'abbr_path.fish completion helper for `--command` values'
    set -l used (_abbr_path_completion_used_values command)
    __fish_seen_argument -l cd && set -a used cd
    if not set -q used[1]
        __fish_complete_command
        return
    end
    set -l pattern (string join '|' -- (string escape --style=regex -- $used))
    __fish_complete_command | string match -rv -- "^(?:$pattern)(?:\t|\$)"
end

# Condition for offering a switch: only after <NAME> <PATH>, at most once (list switches take
# every value until the next switch, so repeating one is never needed), and never after --help or
# --version. Passing no switch name only checks the position, --help and --version.
function _abbr_path_completion_allow_switch -a flag -d 'abbr_path.fish completion helper'
    set -l tokens (commandline -opc)[2..]
    test (count $tokens) -ge 2 || return 1
    for tok in $tokens[3..]
        switch $tok
            case -- --help '--help=*' --version '--version=*' "--$flag" "--$flag=*"
                return 1
        end
    end
    return 0
end

# Condition for offering `--help`/`--version`: only when no other switch has been used yet
function _abbr_path_completion_allow_help -d 'abbr_path.fish completion helper'
    not string match -q -- '-*' (commandline -opc)[2..]
end

# True when the last switch before the cursor is `--$flag`, i.e. a list switch that is still
# collecting space separated values:
# >_ abbr_path f_ ~/ --command cd ls <TAB>   # `_abbr_path_in_list command` is true
function _abbr_path_in_list -a flag -d 'abbr_path.fish completion helper'
    set -l tokens (commandline -opc)[4..]
    for tok in $tokens[-1..1]
        if string match -q -- '-*' $tok
            test "$tok" = "--$flag"
            return
        end
    end
    return 1
end

# Disable default file completions
complete -c abbr_path -f
# Second argument: complete directories (will automatically include trailing /)
complete -c abbr_path -n 'test (count (commandline -opc)) -eq 2' -a '(__fish_complete_directories)'

# NAMES
complete -c abbr_path -n '_abbr_path_completion_allow_switch extra-name'      -l extra-name     -x -d 'extra names: anywhere abbr + every command abbr' -ka '(_abbr_path_completion_names)'
complete -c abbr_path -n '_abbr_path_completion_allow_switch extra-suffix'    -l extra-suffix   -x -d 'extra suffixes: command abbrs only'              -ka '(_abbr_path_completion_names)'
complete -c abbr_path -n '_abbr_path_in_list extra-name; or _abbr_path_in_list extra-suffix'           -kxa '(_abbr_path_completion_names)'
complete -c abbr_path -n '_abbr_path_completion_allow_switch anywhere-regex'  -l anywhere-regex -x -d 'only names matching REGEX get an anywhere abbr'
complete -c abbr_path -n '_abbr_path_completion_allow_switch suffix-strip-regex' -l suffix-strip-regex -x -d "REGEX removed from names for command abbr suffixes ('_\$' default, '' disables)"

# COMMANDS
complete -c abbr_path -n '_abbr_path_completion_allow_switch command' -l command -x -d 'add CMD<name> abbrs expanding to `CMD PATH`' -a '(_abbr_path_completion_commands)'
complete -c abbr_path -n '_abbr_path_in_list command'                             -x -a '(_abbr_path_completion_commands)'
complete -c abbr_path -n '_abbr_path_completion_allow_switch cd'      -l cd         -d 'shorthand for `--command cd`'
complete -c abbr_path -n '_abbr_path_completion_allow_switch editor'  -l editor     -d 'add $EDITOR<name> (and ALIAS<name>) abbrs expanding to `$EDITOR PATH`'

# PATH
complete -c abbr_path -n '_abbr_path_completion_allow_switch tilde'              -l tilde              -d 'replace $HOME in PATH with `~`'
complete -c abbr_path -n '_abbr_path_completion_allow_switch warn-missing-slash' -l warn-missing-slash -d 'warn when a folder PATH is missing its trailing `/`'
# LEGACY (v1) switches: only offered once `--add` has been typed, to keep `--<TAB>` uncluttered
complete -c abbr_path -n '_abbr_path_completion_allow_switch; and string match -q -- "--add*" (commandline -ct)' -l add-cd-abbr     -d '(legacy) same as `--cd`; `=NAME` adds `--extra-suffix NAME`'
complete -c abbr_path -n '_abbr_path_completion_allow_switch; and string match -q -- "--add*" (commandline -ct)' -l add-editor-abbr -d '(legacy) same as `--editor`; `=NAME` adds `--extra-suffix NAME`'
complete -c abbr_path -n '_abbr_path_completion_allow_help'                      -l help               -d 'show help message'
complete -c abbr_path -n '_abbr_path_completion_allow_help'                      -l version            -d 'show version'

# ---------------------------------------------------------------------------------------

# ┌──────────┐
# │ function │
# └──────────┘

# A simple function that creates an abbreviation that expands to a path. The
# abbreviation can be used anywhere in the command line and will expand to the
# specified path. Companion command abbrs (e.g., `cdf` -> `cd ~/.config/fish/`)
# can be added with the `--cd`, `--command` and `--editor` switches.
function abbr_path -d 'creates an abbr named $argv[1], that allows path $argv[2] to be expanded anywhere'

    # ┌─────────┐
    # │ parsing │
    # └─────────┘
    # List switches (`--extra-name`, `--extra-suffix`, `--command`, `--editor`) take every following
    # value until the next switch, which `argparse` can't express on its own. So the arguments are
    # first rewritten into one `--switch=value` per value (`__abbr_path_expand_lists`), and then
    # parsed by `argparse`. Comma separated values (`--command=cd,ls`) are split after parsing.
    # (`warn-folders-missing-slash` is a hidden v1 alias of `warn-missing-slash`: not in completions
    # or `--help`, kept so configs that used it keep working)
    set -l spec help version tilde warn-missing-slash warn-folders-missing-slash cd \
        'extra-name=+' 'extra-suffix=+' 'command=+' 'editor=*' \
        'anywhere-regex=!__abbr_path_validate_regex' \
        'suffix-strip-regex=!__abbr_path_validate_regex' \
        'add-cd-abbr=*' 'add-editor-abbr=*'

    # v1 compatibility: v1.0.0 silently ignored unknown switches and arguments after <NAME> <PATH>.
    # They are still ignored (with a warning), never an error, so `argparse` runs with
    # `--ignore-unknown`, which leaves them in $argv. It also drops a `--`, so everything after the
    # call's first `--` is split off beforehand: those tokens are always arguments, never switches.
    set -l args
    set -l after_dashes
    set -l seen_dashes
    for tok in (__abbr_path_expand_lists $argv | string split0)
        if set -q seen_dashes[1]
            set -a after_dashes $tok
        else if test "$tok" = --
            set seen_dashes 1
        else
            set -a args $tok
        end
    end

    # $ABBR_PATH_DEFAULT_OPTS is rewritten on its own (so a trailing list switch in it can't take
    # <NAME> as a value), checked on its own (so its errors name it), and parsed first so the
    # call's values win. Anything in it that isn't a known switch is dropped (and warned about).
    set -l defaults (__abbr_path_expand_lists $ABBR_PATH_DEFAULT_OPTS | string split0)
    set -l ignored_defaults
    begin # block scope: this check's `argparse` must not leave $argv or $_flag_* behind
        argparse -n 'abbr_path ($ABBR_PATH_DEFAULT_OPTS)' --ignore-unknown --strict-longopts $spec -- $defaults
        or return 1
        set ignored_defaults $argv
    end
    for tok in $ignored_defaults
        set -e defaults[(contains -i -- $tok $defaults)[1]]
    end

    argparse -n abbr_path --ignore-unknown --strict-longopts $spec -- $defaults $args
    or return 1

    if set -q _flag_help
        __abbr_path_help
        return 0
    end

    if set -q _flag_version
        echo "abbr_path, version $(__abbr_path_version)"
        return 0
    end

    # what `argparse` didn't recognize: unknown switches, and the call's arguments
    set -l unknown (string match -r -- '^-.+' $argv)
    set -l positional (string match -rv -- '^-.+' $argv) $after_dashes

    if test (count $positional) -lt 2
        echo "abbr_path: expected '<NAME> <PATH>', got: $positional" >&2
        echo "           (see `abbr_path --help`)" >&2
        return 1
    end

    set -l name $positional[1]
    set -l path $positional[2]

    for tok in $ignored_defaults
        echo "abbr_path $name: ignoring '$tok' in \$ABBR_PATH_DEFAULT_OPTS (not a known switch)" >&2
    end
    for tok in $unknown
        echo "abbr_path $name: ignoring unknown option '$tok'" >&2
    end
    for tok in $positional[3..]
        echo "abbr_path $name: ignoring extra argument '$tok' (expected '<NAME> <PATH>')" >&2
    end

    set -q _flag_warn_folders_missing_slash && set -l _flag_warn_missing_slash $_flag_warn_folders_missing_slash

    # legacy (v1) switches: `--add-cd-abbr[=NAME,...]` == `--cd --extra-suffix NAME,...`
    #                       `--add-editor-abbr[=NAME,...]` == `--editor --extra-suffix NAME,...`
    set -q _flag_add_cd_abbr && set -l _flag_cd --cd
    set -q _flag_add_editor_abbr && set -l _flag_editor $_flag_editor ''
    set -l _flag_extra_suffix $_flag_extra_suffix $_flag_add_cd_abbr $_flag_add_editor_abbr

    # list switches also take comma separated values (`--command=cd,ls`): split them in place
    # (a bare `--editor` becomes an empty, but still set, $_flag_editor)
    for flag in _flag_extra_name _flag_extra_suffix _flag_command _flag_editor
        set -q $flag && set -f $flag (string split -n -- , $$flag)
    end

    # default: strip one trailing '_' from command abbr suffixes ('' disables stripping)
    set -ql _flag_suffix_strip_regex || set -l _flag_suffix_strip_regex '_$'

    # ┌──────┐
    # │ path │
    # └──────┘

    # expand a leading '~' (e.g., quoted '~/.config/') so `test -d` can see the folder
    set -l expanded_path (string replace -r -- '^~(?=/|$)' "$HOME" "$path")

    # add '/' if $path doesn't end with it
    if test -d "$expanded_path" && not string match -rq -- '^.*/$' "$path"
        set -q _flag_warn_missing_slash
        and echo "Warning: `abbr_path $name $path` missing trailing '/'" >&2

        set path "$path/"
    end

    set -q _flag_tilde && string match -rq "^$HOME" "$path"
    and set path (string replace -r -- "^$HOME" '~' $path)

    # ┌───────┐
    # │ names │
    # └───────┘

    # anywhere abbrs: <NAME> and --extra-name values, filtered by --anywhere-regex
    set -l anywhere_names
    for n in $name $_flag_extra_name
        if test -z "$_flag_anywhere_regex"; or string match -qr -- "$_flag_anywhere_regex" "$n"
            contains -- $n $anywhere_names || set -a anywhere_names $n
        end
    end

    # command abbr suffixes: every name, with the first --suffix-strip-regex match removed
    # (default '_$', e.g., `f_` -> `cdf`)
    set -l suffixes
    for n in $name $_flag_extra_name $_flag_extra_suffix
        test -n "$_flag_suffix_strip_regex"
        and set n (string replace -r -- "$_flag_suffix_strip_regex" '' $n)
        test -n "$n" && not contains -- $n $suffixes && set -a suffixes $n
    end

    # ┌───────┐
    # │ abbrs │
    # └───────┘

    # note: most folder expansions should end with trailing '/' character
    for n in $anywhere_names
        abbr -a $n --set-cursor --position=anywhere -- $path%
    end

    set -q _flag_cd && set -p _flag_command cd
    for cmd in $_flag_command
        __abbr_path_add_prefixed $cmd $cmd $path $suffixes
    end

    if set -q _flag_editor
        # first non-empty value of: $ABBR_PATH_EDITOR, $EDITOR, nvim
        set -l editor (string match -r -- '.+' $ABBR_PATH_EDITOR $EDITOR nvim)[1]
        for prefix in $editor $_flag_editor
            __abbr_path_add_prefixed $prefix $editor $path $suffixes
        end
    end

    return 0
end

# Rewrites space separated list values into one `--switch=value` token each, for `argparse`:
# >_ __abbr_path_expand_lists f_ ~/ --command cd ls --tilde --editor v
#    f_ ~/ --command=cd --command=ls --tilde --editor --editor=v
# A bare `--editor` is kept (it turns the editor abbrs on), the value after a regex switch is passed
# through untouched (it may be '' or start with '-'), and so is everything after `--`.
# Prints NUL separated tokens (read them back with `string split0`).
function __abbr_path_expand_lists -d "helper to `abbr_path` plugin `ndonfris/abbr_path.fish`"
    set -l list ''
    set -l i 0
    while test $i -lt (count $argv)
        set i (math $i + 1)
        set -l tok $argv[$i]
        if test "$tok" = --
            printf '%s\0' $argv[$i..]
            return 0
        else if string match -q -- '-*' "$tok"
            set list ''
            switch $tok
                case --extra-name --extra-suffix --command
                    set list $tok
                    continue
                case --editor
                    set list $tok
                case --anywhere-regex --suffix-strip-regex
                    printf '%s\0' $tok
                    set i (math $i + 1)
                    set -q argv[$i] || continue
                    set tok $argv[$i]
            end
            printf '%s\0' $tok
        else if test -n "$list"
            printf '%s\0' "$list=$tok"
        else
            printf '%s\0' $tok
        end
    end
end

# `argparse` validator for `--anywhere-regex`/`--suffix-strip-regex` values
function __abbr_path_validate_regex -d "helper to `abbr_path` plugin `ndonfris/abbr_path.fish`" --no-scope-shadowing
    string match -qr -- "$_flag_value" '' 2>/dev/null
    test $status -le 1 && return 0
    echo "abbr_path: invalid '--$_flag_name' regex '$_flag_value'" >&2
    return 1
end

# creates an abbr `$prefix$name` that expands to `$command $path`, for each name in $argv[4..]
function __abbr_path_add_prefixed -a prefix command path -d "helper to `abbr_path` plugin `ndonfris/abbr_path.fish`"
    for name in $argv[4..]
        abbr -a $prefix$name --set-cursor -- $command $path%
    end
end

# the single source of the plugin version, printed by `abbr_path --version` (keep the header's
# `VERSION:` comment in step)
function __abbr_path_version -d "helper to `abbr_path` plugin `ndonfris/abbr_path.fish`"
    echo 1.1.0
end

function __abbr_path_help -d "helper to `abbr_path` plugin `ndonfris/abbr_path.fish`"
    echo "abbr_path <NAME> <PATH> [...OPTIONS]"
    echo ""
    echo "SUMMARY:"
    echo "   Creates an abbreviation <NAME> that expands to <PATH> anywhere in the commandline,"
    echo "   plus optional companion command abbrs (e.g., 'cdNAME' -> 'cd PATH')."
    echo ""
    echo "   List options take every following value until the next switch, or comma separated"
    echo "   values via '--option=a,b'. Command abbrs strip one trailing '_' from each name"
    echo "   (see '--suffix-strip-regex')."
    echo ""
    echo "NAMES:"
    echo "   --extra-name NAME...     extra names: anywhere abbr + every command abbr suffix"
    echo "   --extra-suffix NAME...   extra command abbr suffixes only (no anywhere abbr)"
    echo "   --anywhere-regex REGEX   only names matching REGEX get an anywhere abbr"
    echo "                            (the rest are still used for command abbrs)"
    echo "   --suffix-strip-regex REGEX"
    echo "                            REGEX removed from each name to make its command abbr suffix"
    echo "                            (default: '_\$', one trailing '_'; '' disables stripping)"
    echo ""
    echo "COMMANDS:"
    echo "   --command CMD...         'CMD<name>' expands to 'CMD PATH', for every name"
    echo "   --cd                     shorthand for '--command cd'"
    echo "   --editor [ALIAS...]      '\$EDITOR<name>' expands to '\$EDITOR PATH', and so does"
    echo "                            'ALIAS<name>' for every ALIAS given"
    echo ""
    echo "PATH:"
    echo "   --tilde                  replace \$HOME in PATH with '~'"
    echo "   --warn-missing-slash     warn when a folder PATH is missing its trailing '/'"
    echo ""
    echo "   --help                   show this help message"
    echo "   --version                show the abbr_path version"
    echo ""
    echo "LEGACY:"
    echo "   --add-cd-abbr[=NAME,...]      same as '--cd --extra-suffix NAME,...'"
    echo "   --add-editor-abbr[=NAME,...]  same as '--editor --extra-suffix NAME,...'"
    echo ""
    echo "UNIVERSAL VARIABLES:"
    echo "   \$ABBR_PATH_EDITOR        editor used by '--editor' (default: \$EDITOR, then nvim)"
    echo "   \$ABBR_PATH_DEFAULT_OPTS  options for every 'abbr_path' call (call options win)"
    echo "                            (TYPICALLY: '--tilde --warn-missing-slash')"
    echo ""
    echo "EXAMPLES:"
    echo "   ❯ abbr_path f_ '~/.config/fish/' --cd"
    echo "     f_<TAB>   ->  ~/.config/fish/"
    echo "     cdf<TAB>  ->  cd ~/.config/fish/"
    echo ""
    echo "   ❯ abbr_path f_cf '~/.config/fish/config.fish' --editor v --extra-suffix f"
    echo "     nvimf_cf<TAB>, nvimf<TAB>, vf_cf<TAB>, vf<TAB>  ->  nvim ~/.config/fish/config.fish"
    echo ""
    echo "   ❯ abbr_path f_ '~/.config/fish/' --command cd ls --extra-name fish --extra-suffix do"
    echo "     anywhere:  f_  fish"
    echo "     command:   cdf  cdfish  cddo  lsf  lsfish  lsdo"
    echo ""
    echo "   ❯ abbr_path do_ ~/Downloads --command cd ls --extra-name do --anywhere-regex '_\$' --suffix-strip-regex ''"
    echo "   ❯ abbr_path do_ ~/Downloads --command cd ls --extra-suffix do --suffix-strip-regex ''  # same"
    echo "     anywhere:  do_"
    echo "     command:   cddo  cddo_  lsdo  lsdo_"
    echo ""
    echo "   ❯ set -Ux ABBR_PATH_DEFAULT_OPTS --tilde --warn-missing-slash --anywhere-regex '_|^[^A-Z]*[A-Z][^A-Z]*\$'"
    echo "     # only names with an '_', or exactly one uppercase letter, expand anywhere"
    echo "     # e.g., '--extra-name fish F' -> 'F' expands anywhere, 'fish' is command-only"
    echo ""
    echo "COMMON USE CASES:"
    echo "   ❯ abbr_path f_   '~/.config/fish/' --cd"
    echo "   ❯ abbr_path f_cf '~/.config/fish/config.fish' --editor --extra-suffix f"
    echo "   ❯ abbr_path f_f  '~/.config/fish/functions/' --cd --extra-suffix ff"
    echo "   ❯ abbr_path n_   '~/.config/nvim/' --cd"
    echo "   ❯ abbr_path D_   '~/Downloads/' --cd"
    echo "   ❯ abbr_path r_   '~/repos/'"
    echo ""
    echo "HELPFUL KEYBINDING:"
    echo "   ❯ bind / expand-abbr or self-insert"
    echo "   ❯ bind space self-insert expand-abbr"
    echo ""
    echo "SEE ALSO:"
    echo "   • https://github.com/ndonfris/abbr_path.fish"
    echo "   • https://fishshell.com/docs/current/cmds/abbr.html"
end

function _abbr_path_uninstall --on-event abbr_path_uninstall
    set -eU ABBR_PATH_EDITOR
    set -eU ABBR_PATH_DEFAULT_OPTS
end
