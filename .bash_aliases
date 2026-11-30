shopt -s expand_aliases
alias ls='ls --color=auto'
alias sl='ls'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias ll='ls -alF'
alias lld='ls -alFtr'
alias la='ls -A'
alias l='ls -CF'
alias dua='du -sch .[!.]* * |sort -h'
alias vimod='set -o vi'
alias novimod='set -o emacs'
alias start='xdg-open'
alias open='xdg-open'
alias ssh-basic='ssh -X -A -L 8080:localhost:80'
alias ssh-onetime='ssh -X -A -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o StrictHostKeyChecking=no'
alias ssh-proxy='ssh -o "ProxyCommand=ncat --proxy-type socks4 --proxy 127.0.0.1:1080 %h %p"'
alias sftp-onetime='sftp -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o StrictHostKeyChecking=no'
alias ssh='ssh -X -A'
alias vimg='vim -c GV -c "silent! G" -c "silent! tabonly"'
alias vims='S_MODE=1 vim'
alias vimlog='vim -u ~/.config/nvim/config/util.vim -u ~/.config/nvim/config/shortcut.vim -N -c "set number" -c "set smartcase" -c "set ignorecase" -c "packadd cfilter" -c "set nowrap"'
alias vimclean='vim --clean -N -c "set number" -c "set smartcase" -c "set ignorecase"'
alias catkin_make_compile_commands='catkin_make -DCMAKE_EXPORT_COMPILE_COMMANDS=1'
alias watchexec='f(){ watch -n1 "watch -t -g ls --full-time \"$1\" >/dev/null && $2"; unset -f f;}; f'
alias ssh-start-agent='eval $(keychain -q --eval ~/.ssh/<your_key>)'
alias ssh-agent-start='eval "$(ssh-agent)"'
alias timesync='if grep -qE "(Microsoft|WSL)" /proc/version &>/dev/null; then sudo hwclock -s; else sudo timedatectl set-ntp off && sudo timedatectl set-ntp on; fi'
# alias claude='/usr/local/n/versions/node/22.17.1/bin/node /usr/bin/claude'
# alias codex='/usr/local/n/versions/node/24.11.1/bin/node /usr/local/bin/codex'
# alias fvim='NVIM_APPNAME=fvim nvim'
# alias fvimg='NVIM_APPNAME=fvim nvim -c GV -c "silent! G" -c "silent! tabonly"'
alias claude-work='CLAUDE_CONFIG_DIR=$HOME/.claude-work claude'
alias claude-set-work='export CLAUDE_CONFIG_DIR=$HOME/.claude-work'
alias claude-set-personal='export CLAUDE_CONFIG_DIR=$HOME/.claude'

# rust cargo
alias cargo-test='RUST_BACKTRACE=1 RUST_LOG=info cargo test -- --test-threads 1'

# deb specific
alias install-build-deps="sudo mk-build-deps --install --tool='apt-get -o Debug::pkgProblemResolver=yes --no-install-recommends --yes' debian/control"

# windows (wsl) specific
alias pwsh='powershell -Command'
alias explore='pwsh start . && exit'

# Print names of Hyper-V VMs in the given states (running off saved paused).
_VM_JS="${XDG_CACHE_HOME:-$HOME/.cache}/hyperv-vms.js"
_VM_CSCRIPT=/mnt/c/Windows/System32/cscript.exe

_get_vm_status()
{
  local arg filter=''
  for arg in "$@"
  do
    case ${arg,,} in
      running) filter+="${filter:+ OR }EnabledState = 2" ;;
      off)     filter+="${filter:+ OR }EnabledState = 3" ;;
      saved)   filter+="${filter:+ OR }EnabledState = 6" ;;
      paused)  filter+="${filter:+ OR }EnabledState = 9" ;;
    esac
  done
  mkdir -p "${_VM_JS%/*}"
  cat > "$_VM_JS" <<'EOF'
var svc = GetObject("winmgmts:{impersonationLevel=impersonate}!\\\\.\\root\\virtualization\\v2");
var where = "Caption = 'Virtual Machine'";
if (WScript.Arguments.length > 0) where += " AND (" + WScript.Arguments(0) + ")";
// 0x30: forward-only and return immediately, so rows stream as enumerated.
var rows = svc.ExecQuery("SELECT ElementName FROM Msvm_ComputerSystem WHERE " + where, "WQL", 0x30);
for (var e = new Enumerator(rows); !e.atEnd(); e.moveNext()) WScript.StdOut.WriteLine(e.item().ElementName);
EOF
  "$_VM_CSCRIPT" //Nologo //E:jscript "$(wslpath -w "$_VM_JS")" ${filter:+"$filter"} \
    </dev/null 2>/dev/null | tr -d '\r'
}

_pwsh()
{
  local cur prev

  cur=${COMP_WORDS[COMP_CWORD]}
  prev=${COMP_WORDS[COMP_CWORD-1]}

  case ${COMP_CWORD} in
    1)
      COMPREPLY=($(compgen -W "get-vm start-vm stop-vm suspend-vm save-vm resume-vm set-vmmemory vmconnect virtmgmt choco sudo winget ipconfig" -- ${cur}))
      ;;
    2)
      case ${prev} in
        start-vm)
          COMPREPLY=($(compgen -W "$(_get_vm_status off saved)" -- ${cur}))
          ;;
        stop-vm)
          COMPREPLY=($(compgen -W "$(_get_vm_status running)" -- ${cur}))
          ;;
        suspend-vm)
          COMPREPLY=($(compgen -W "$(_get_vm_status running)" -- ${cur}))
          ;;
        save-vm)
          COMPREPLY=($(compgen -W "$(_get_vm_status running)" -- ${cur}))
          ;;
        resume-vm)
          COMPREPLY=($(compgen -W "$(_get_vm_status paused)" -- ${cur}))
          ;;
        set-vmmemory)
          COMPREPLY=($(compgen -W "$(_get_vm_status off saved)" -- ${cur}))
          ;;
        vmconnect)
          COMPREPLY=($(compgen -W "localhost" -- ${cur}))
          ;;
        sudo)
          COMPREPLY=($(compgen -W "choco" -- ${cur}))
          ;;
        choco)
          COMPREPLY=($(compgen -W "search find info" -- ${cur}))
          ;;
        winget)
          COMPREPLY=($(compgen -W "install show search upgrade uninstall import export" -- ${cur}))
          ;;
      esac
      ;;
    3)
      case ${COMP_WORDS[1]} in
        sudo)
          case ${prev} in
            choco)
              COMPREPLY=($(compgen -W "search find info install uninstall upgrade" -- ${cur}))
              ;;
          esac
          ;;
        vmconnect)
          case ${prev} in
            localhost)
              COMPREPLY=($(compgen -W "$(_get_vm_status)" -- ${cur}))
              ;;
          esac
          ;;
        set-vmmemory)
          COMPREPLY=($(compgen -W "-startupbytes" -- ${cur}))
          ;;
      esac
      ;;
    *)
      COMPREPLY=()
      ;;
  esac
}

complete -F _pwsh pwsh
