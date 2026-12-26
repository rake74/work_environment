# Local Linux Environment Setup and Other Tools

This repository contains scripts, utilities, dotfiles, and custom scripts for setting up and managing a Linux development environment, primarily focused on WSL (Windows Subsystem for Linux) with AlmaLinux.

## Documenting scripts
The standard for this directory/repo to enable automated documentation is to ensure documentation is provided by the scripts themselves.

There are two primary methods used to get synopsis and documentation, in order:
* When the executable file contains ```--help```, and does not include the string ```no--help``, that output running it with ```--help``` will be used (first line as synopsis).
* The script will be scanned for lines that start with double hashes ```##```.

A script is provided in install-scripts/readme-builder.sh that will look for executable files, and recreate local README.md:
* If pre_README is present, it's contents will start the new ```README.md```.
* Create a section ```Contents``` table listing all the scripts linking to full help later.
* Create a section ```Scripts with --help output```.
* Create a section ```Scripts self documented with double hashes```.
* Within each, the scripts section header will link to the file followed by help output/documentation.
* If post_README is prsent, it's contents will close the new ```README.md```
* If ../README.md exists it will bescanned for ```^<!-- DIRNAME-TOC-Start -->$``` and ```<!-- DIRNAME-TOC-End -->$``` (where DIRNAME is name of the current directory in upper case) the lines between will be replaced by the ```Contents``` section, adjusting links to reference this README.
* It will look at one level of directory below current and repeat the process for each.
See below documentation for more information.

## Contents

### Installation Scripts

<!-- INSTALL-SCRIPTS-TOC-Start -->
* [AlmaLinux10_WSL_install_kde_ruby_openvox.sh](install-scripts/README.md#almalinux10_wsl_install_kde_ruby_openvoxsh) - Installs dnf groups for KDE Workstation Development, rbenv/ruby 3.4.9, openvox gems
* [readme-builder.sh](install-scripts/README.md#readme-buildersh) - Builds ./README.md from scripts self-documentation, and updates ../README.md.
<!-- INSTALL-SCRIPTS-TOC-End -->

### Utilities ([bin/](bin/))

Shell functions and scripts for daily workflow automation. See [bin/README.md](bin/README.md) for detailed documentation.

<!-- BIN-TOC-Start -->
* [bash_strings.sh](bin/README.md#bash_stringssh) - Defines shell function to print bash string manipulation cheat sheet.
* [check_lost_gui_apps.sh](bin/README.md#check_lost_gui_appssh) - Defines shell function to check for potentially lost WSL GUI applications.
* [cred_mgmt.sh](bin/README.md#cred_mgmtsh) - Defines shell functions to load and delete credentials as env vars.
* [get_ca_certs.sh](bin/README.md#get_ca_certssh) - Extract CA certificates from an HTTPS endpoint and install to system trust store.
* [gitlab_group_clone.sh](bin/README.md#gitlab_group_clonesh) - Clone and optionally update all GitLab repositories in a group.
* [gitlab_update_all_groups.sh](bin/README.md#gitlab_update_all_groupssh) - Uses gitlab_group_clone.sh to update group(s) repos.
* [repo.sh](bin/README.md#reposh) - Repo is a shell function that changes the current directory to a git repository
* [resolv_wrangler.sh](bin/README.md#resolv_wranglersh) - Manage/extend resolv.conf in WSL environment.
* [sc-filter.sh](bin/README.md#sc-filtersh) - Define shell function sc that wraps shellcheck to show only location, code, and error messages
* [shellcheck_update.sh](bin/README.md#shellcheck_updatesh) - Manage shellcheck local availability with symlink in ~/bin.
* [ssh_agenter.sh](bin/README.md#ssh_agentersh) - Ensures ssh-agent running saving vars for reuse in other sessions.
* [venv.sh](bin/README.md#venvsh) - Manage local Python virtual environment at .venv
<!-- BIN-TOC-End -->

### Dotfiles ([dotfiles/](dotfiles/))

Configuration files for shell and development tools. See [dotfiles/README.md](dotfiles/README.md) for details.

- **[bash_profile](dotfiles/bash_profile)** - Bash login shell configuration
- **[gitconfig](dotfiles/gitconfig)** - Git global configuration
- **[gitignore_global](dotfiles/gitignore_global)** - Git global gitignore, works in tandem with repo specific .gitignore files.
- **[shellcheckrc](dotfiles/shellcheckrc)** - shellcheckrc file, disabling a few checks.
- **[ssh_config](dotfiles/ssh_config)** - SSH client configuration (install to ~/.ssh/config)
- **[vimrc](dotfiles/vimrc)** - Vim editor configuration

## Quick Start

1. **Clone this repository:**
   ```bash
   git clone <repo-url>
   cd <repo-name>
   ```

2. **Link scripts to ~/bin**
   ```bash
   mkdir -p ~/bin
   cd ~/bin
   ln -fs <repo-path>/bin/*.sh .
   ```

3. **Install dotfiles** (review and customize first):
   ```bash
   ln -s <repo-path>/dotfiles/bash_profile     ~/.bash_profile
   ln -s <repo-path>/dotfiles/gitconfig        ~/.gitconfig
   ln -s <repo-path>/dotfiles/gitignore_global ~/.gitignore_global
   ln -s <repo-path>/dotfiles/shellcheckrc     ~/.shellcheckrc
   ln -s <repo-path>/dotfiles/ssh_config       ~/.ssh/config
   ln -s <repo-path>/dotfiles/vimrc            ~/.vimrc
   ```

4. **Setup ~/.bash_profile** (if not using above .bash_profile)
   Add to .bash_profile:
   ```bash
   scriptlets=(
     bash_strings.sh        # setup func to print Bash string manipulation cheat sheet.
     check_lost_gui_apps.sh # setup func to report on AWOL gui sessions (WSL shenanigans).
     cred_mgmt.sh           # setup funcs to load/unload cred env vars.
     dnf_vars.sh            # setup func to set vars as dnf/yum use them.
     repo.sh                # setup repo func to move CWD to repo.
     sc-filter.sh           # setup sc func to filter shellcheck output
     ssh_agenter.sh         # setup ssh-agent.
     venv.sh                # setup venv management function.
   )
   for scriptlet in ${scriptlets[@]} ; do
     [ -e ~/bin/${scriptlet} ] && source ~/bin/${scriptlet}
   done
   ```

## Notes

- Many scripts in ```bin/``` are designed to be **sourced**, not executed directly
- Scripts with ```--help``` support provide detailed usage information
- Scripts without ```--help``` should self document with lines starting with ```##```.
- WSL-specific utilities assume AlmaLinux or similar RHEL-based distribution
