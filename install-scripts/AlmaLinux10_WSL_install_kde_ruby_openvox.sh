#!/bin/bash

## Installs dnf groups for KDE Workstation Development, rbenv/ruby 3.4.9, openvox gems
## Written under/for AlmaLinux 10 WSL

# Install KDE and Dev tools
sudo dnf -y install epel-release --enable-repo='extras' --enable-repo='crb'
sudo dnf config-manager --set-enabled extras crb epel
sudo dnf -y groupinstall Workstation "KDE Plasma Workspaces" "Development Tools"

# Install ruby 3.4.9
sudo dnf -y install libffi-devel libyaml-devel
[ ! -d ~/.rbenv ] && git clone https://github.com/rbenv/rbenv.git ~/.rbenv
eval "$(~/.rbenv/bin/rbenv init - --no-rehash bash)"
rbenv init
source ~/.bash_profile
if rbenv install 2>&1 | grep -q 'no such command' ; then
  echo 'Installing missing ruby-build rbenv plugin'
  git clone https://github.com/rbenv/ruby-build.git "$(rbenv root)"/plugsin/ruby-build
fi
rbenv versions | grep -qF 3.4.9 || rbenv install 3.4.9
rbenv shell 3.4.9
gem update --system

# Install openvox and openvox-lint via ruby
gem install openvox openvox-lint
