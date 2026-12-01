# This script is ONLY intend to use in nushell REPL.

module internal {
    export def fatal [error: string, help?: string] {
        use ../log.nu fatal
        fatal "ec" $error $help
    }

    export def check-envs [] {
        let env_names = $env | columns
        let invalid_env = required_env | where {|x| not ($x in $env_names) }
        if ($invalid_env | is-not-empty) {
            fatal $"envs not found: ($invalid_env)"
        }
    }

    def required_env [] {
        return [WEZTERM_CONFIG_PATH]
    }

    # For platform specific neovim config directory paths.
    def nvim_config_path [] {
        if $nu.os-info.name == "windows" {
            $env.LOCALAPPDATA | path join "nvim"
        } else {
            $env.HOME | path join ".config" "nvim"
        }
    }

    # For platform specific zellij config directory paths.
    def get-zellij-path [] {
        if $nu.os-info.name == "windows" {
            [$env.APPDATA, "Zellij", "config"] | path join
        } else {
            [$env.HOME, ".config", "zellij"] | path join
        }
    }

    # For platform specific alacritty config directory paths.
    def get-alacritty-path [] {
        if $nu.os-info.name == "windows" {
            $env.APPDATA | path join "alacritty"
        } else {
            $env.HOME | path join ".config" "alacritty"
        }
    }

    export def all_targets []: nothing -> table {
        return [
            [target, detail, path, use_lsp];
            ["nu", "nushell", $"($nu.default-config-dir)", true]
            ["nv", "neovim", $"(nvim_config_path)", true]
            ["zlj", "zellij", $"(get-zellij-path)", true]
            ["alc", "alacritty", $"(get-alacritty-path)", true]
            ["sts", "starship", $"("~" | path expand | path join ".config" "starship.toml")", true]
            ["ssh", "ssh", $"("~" | path expand | path join ".ssh" "config")", true]
        ]
    }
}

def "nu-complete targets" [] {
    use internal all_targets
    {
        completions: (all_targets)
    }
}

# Edit config.
#
# A shortcut to edit config files for different targets.
export def edit-config [
    target?: string@"nu-complete targets" # Target config name.
    --print-targets(-p) # Print all available targets.
] {
    use internal *

    check-envs

    if $print_targets {
        let targets = all_targets
        print "All available targets:"
        print ""
        print $targets
        print ""
        print "Use ec <target> to edit config."
        print ($"    e.g. ec ($targets | first | get target)")
        return
    }

    if ($target | is-empty) {
        fatal "target not set" "* Use `ec <target>` to edit targeted config\n* Use `ec -p/--print-target to check all configs available"
    }

    let found_target = all_targets | where $it.target == $target | first
    if $found_target == null {
        fatal "invalid target" $"invalid target ($target)"
    }

    let target_path = $found_target | get path
    if $found_target.use_lsp {
        nvim $target_path
    } else {
        with-env { "NVIM_NO_LSP": 1 } { nvim $target_path }
    }
}

export alias ec = edit-config
