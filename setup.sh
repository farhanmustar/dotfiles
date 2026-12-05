#!/bin/bash

UBUNTU_YEAR=$(lsb_release -sr | cut -d '.' -f1)

SCRIPTPATH="$( cd "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"

read -p "Set timezone in ~/.profile to 'Asia/Kuala_Lumpur' ? (y/n) : " tzyn
read -p "Remove existing dotfiles and replace with link to repo? (y/n) : " dotfilesyn
read -p "Setup byobu? (y/n) : " byobuyn
read -p "Update git using git-core ppa? (y/n) : " gityn
read -p "Install git-delta? (y/n) " gitdeltayn
read -p "Install neovim and its companion? (y/n) : " nvimyn
read -p "Install devscripts and equivs? (y/n) : " devscriptsyn
read -p "Harden SSH (key-only login, disable root)? (y/n) : " sshyn

if [ "$tzyn" = "y" ]; then
  echo "TZ='Asia/Kuala_Lumpur'; export TZ" >> ~/.profile
fi

if [ "$dotfilesyn" = "y" ]; then
  rm -rf ~/.bash_aliases
  ln -sT $SCRIPTPATH/.bash_aliases ~/.bash_aliases
  rm -rf ~/.gitconfig
  cp $SCRIPTPATH/.gitconfig ~/.gitconfig
  rm -rf ~/.gitignore_global
  ln -sT $SCRIPTPATH/.gitignore_global ~/.gitignore_global
fi

if [ "$byobuyn" = "y" ]; then
  rm -rf ~/.byobu && ln -sT $SCRIPTPATH/.byobu/ ~/.byobu
fi

if [ "$gityn" = "y" ]; then
  sudo add-apt-repository ppa:git-core/ppa -y
  sudo apt-get update
  sudo apt-get install git -y
fi

if [ "$gitdeltayn" = "y" ]; then
  curl -fsSL -o /tmp/git-delta.deb https://github.com/dandavison/delta/releases/download/0.18.2/git-delta_0.18.2_amd64.deb
  sudo apt-get install /tmp/git-delta.deb -y
  rm /tmp/git-delta.deb
fi

if [ "$nvimyn" = "y" ]; then
  mkdir ~/.config > /dev/null 2>&1
  rm -rf ~/.config/nvim
  ln -sT $SCRIPTPATH/.config/nvim/ ~/.config/nvim
  if [ "$UBUNTU_YEAR" -lt 20 ]; then
    sudo add-apt-repository ppa:x4121/ripgrep -y
  fi
  sudo apt-get update
  sudo apt-get install ripgrep xclip jq -y
  # build neovim
  sudo apt-get install build-essential ninja-build gettext cmake unzip curl -y
  git clone https://github.com/neovim/neovim.git -b v0.10.4 --depth 1 /tmp/neovim
  (cd /tmp/neovim && make CMAKE_BUILD_TYPE=Release && sudo make install)
  rm -rf /tmp/neovim
  # setup neovim
  sudo update-alternatives --install $(which vim || echo "/usr/bin/vim") vim $(which nvim) 50
  sudo update-alternatives --install /usr/bin/editor editor /usr/bin/vim 100
  vim -c PlugInstall -c "qa"
fi

if [ "$devscriptsyn" = "y" ]; then
  sudo apt-get update
  sudo apt-get install devscripts equivs -y
fi

if [ "$sshyn" = "y" ]; then
  keys=$(ssh-add -L 2>/dev/null)
  if [ -z "$keys" ]; then
    echo "ERROR: ssh-add -L returned no keys. Load your keys into the agent first."
    echo "Skipping SSH hardening to avoid lockout."
  else
    mkdir -p ~/.ssh
    chmod 700 ~/.ssh
    touch ~/.ssh/authorized_keys
    chmod 600 ~/.ssh/authorized_keys
    while IFS= read -r key; do
      grep -qF "$key" ~/.ssh/authorized_keys || echo "$key" >> ~/.ssh/authorized_keys
    done <<< "$keys"
    echo "Added $(echo "$keys" | wc -l) key(s) to ~/.ssh/authorized_keys (duplicates skipped)."

    if [ "$UBUNTU_YEAR" -le 20 ]; then
      kbd_auth="ChallengeResponseAuthentication no"
    else
      kbd_auth="KbdInteractiveAuthentication no"
    fi

    sudo tee /etc/ssh/sshd_config.d/99-hardening.conf > /dev/null <<EOF
PasswordAuthentication no
PermitRootLogin no
$kbd_auth
PermitEmptyPasswords no
MaxAuthTries 3
EOF

    if sudo sshd -t; then
      sudo systemctl restart sshd
      echo "SSH hardened: password login disabled, root login disabled."
    else
      echo "ERROR: sshd config test failed. Removing hardening config."
      sudo rm -f /etc/ssh/sshd_config.d/99-hardening.conf
    fi
  fi
fi
