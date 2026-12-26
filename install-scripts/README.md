## Contents
<!-- TOC-Start -->
* [AlmaLinux10_WSL_install_kde_ruby_openvox.sh](#almalinux10_wsl_install_kde_ruby_openvoxsh) - Installs dnf groups for KDE Workstation Development, rbenv/ruby 3.4.9, openvox gems
* [readme-builder.sh](#readme-buildersh) - Builds ./README.md from scripts self-documentation, and updates ../README.md.
<!-- TOC-End -->

---

## Scripts with --help output

### [readme-builder.sh](readme-builder.sh)
```
Usage: readme-builder.sh [OPTIONS]

Builds ./README.md from scripts self-documentation, and updates ../README.md.

Looks for executable files in current directory and recreates local README.md:
- If pre_README is present, its contents will start the new 'README.md'.
- Create a section 'Contents' listing all the scripts linking to full help.
- Create a section 'Scripts with --help output'.
- Create a section 'Scripts self documented with double hashes'.
- Within each section, each script is a sub-section whose header will link to
  the file followed by help output/documentation.
- If post_README is present, its contents will close the new 'README.md'.

If ../README.md exists it will be scanned for lines matching, where DIRNAME is
the name of the current directory in upper case:
  <!-- DIRNAME-TOC-Start -->
  <!-- DIRNAME-TOC-End -->
If Start is found before End, the lines between will be replaced by the
local 'Contents' section, adjusting links to reference the local README.md.

Will repeat the process for one-level of sub-directories repeating for each
(does not recurse), unless the --nosub option is set, and skipping dirs with
'.rebuild-readme-ignore' found inside.

OPTIONS:

  -v, --verbose  Be chatty while working, helpful when debugging.
                 Current: false

  -N, --nosub    Do not perform the same work in subdirectories.

  -n, --noop     Write to README.md.log files for previewing.
                 Current: false

  -h, --help     Show this message and exit.
```

---

## Scripts self documented with double hashes

### [AlmaLinux10_WSL_install_kde_ruby_openvox.sh](AlmaLinux10_WSL_install_kde_ruby_openvox.sh)
```
Installs dnf groups for KDE Workstation Development, rbenv/ruby 3.4.9, openvox gems
Written under/for AlmaLinux 10 WSL
```
