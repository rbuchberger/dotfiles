# env.nu
#
# Installed by:
# version = "0.102.0"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.

# pnpm
$env.PNPM_HOME = "/home/robert/.local/share/pnpm"
$env.PATH = ($env.PATH | split row (char esep) | prepend $env.PNPM_HOME )
$env.ZK_NOTEBOOK_DIR = ($nu.home-dir | path join zk)
# pnpm end

# GUI passphrase prompt for ssh when there's no terminal (e.g. agents). gcr4-ssh-askpass only
# works when launched by gcr-ssh-agent, so use a zenity script.
$env.SSH_ASKPASS = ($env.HOME | path join ".local/bin/ssh-askpass-zenity")
