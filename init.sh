set -ex

if [ -z "$1" ]; then
    echo "Usage: $0 <ssh_port> / --no"
    exit 1
fi

SKIP_SSH_SERVER=0
SSH_PORT=""

if [ "${1:-}" = "--no" ]; then
    SKIP_SSH_SERVER=1
    shift
else
    SSH_PORT="${1:-}"
fi

mkdir -p /root/.ssh
chmod 700 /root/.ssh
cp $(pwd)/id_rsa /root/.ssh/id_rsa
echo "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCuZB7u9k5oMWBpqPk1ZCpYsLXvOPgATFkPN5rYq5Cp47H0PidVfOH0+ktw69acG2RQFw3Be3LSOcl0J0ktol/+dF4dyGzXmcabHFBS2CxSwoFuR3WvTv60inbN/Jz6HKHbS4gxqLBsr1T13FXavaL0BaQMbAYNCGFt/80Rd17ZAf6ZcOvFLh8bfmKl+e8P4OaTzgFEoZNPbvVoQvyy+qYZkgJoa9iZWcGByB/HcszD1LQ6POevldtL9FR2LODrozhYfoFDdbPbDFwgYAbngvVexMcJ3C87JSw5wlQ6KSzDeogMVWO4UIvJ29SaxRuHYco1s7N+hSt2RcnanEf9E2z9YqBoO1vL68OgmTGH2ub3nUxMKLug8UxdGBrKqLeRKZSIiNz4mHtRxMJwGSMRmWGnQv2Y0WKKJfSVytJ6SmVYsdgeSW/4nmE2jSE1tJ4/EOY4ECltkv2SITsH7FWF4D0EDMtffWOwvJY9Jscnm63uEOz3bqvlb4Z1BmGDhckRQPc= user@C02GQ5MPQ05P" >>~/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys /root/.ssh/id_rsa

sed -i 's/http:\/\/archive.ubuntu.com\/ubuntu/https:\/\/mirrors.aliyun.com\/ubuntu/g' /etc/apt/sources.list.d/ubuntu.sources
sed -i 's/http:\/\/security.ubuntu.com\/ubuntu/https:\/\/mirrors.aliyun.com\/ubuntu/g' /etc/apt/sources.list.d/ubuntu.sources
rm -rf ~/.pip  /etc/pip.conf /opt/conda/pip.conf /etc/xdg/pip/pip.conf ~/.config/pip  /usr/pip.conf
pip config set global.index-url http://pypi.devops.xiaohongshu.com/simple
pip config set global.trusted-host pypi.devops.xiaohongshu.com
apt update

APT_PACKAGES=(zsh zip vim tmux tree htop iftop net-tools)
if [ "$SKIP_SSH_SERVER" = "0" ]; then
    APT_PACKAGES=(openssh-server "${APT_PACKAGES[@]}")
fi

apt install -y "${APT_PACKAGES[@]}"

if [ "$SKIP_SSH_SERVER" = "0" ]; then
    service ssh restart

    if [ -n "$SSH_PORT" ]; then
        echo "Port $SSH_PORT" >> /etc/ssh/sshd_config
        service ssh restart
    fi
fi

git config --global user.name "Yuting Jia"
git config --global user.email "jiayuting@xiaohongshu.com"

mkdir -p /root/.ssh  
echo 'https_proxy="10.7.4.2:3128"' >>/etc/environment
if [ ! -d ~/.oh-my-zsh ]; then
https_proxy=10.7.4.2:3128 git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh --single-branch
cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc
sed -i "s/robbyrussell/agnoster/" ~/.zshrc
cat <<EOF >>~/.zshrc
bindkey '^[b' backward-word      # Option+左箭头，按单词向后移动
bindkey '^[f' forward-word       # Option+右箭头，按单词向前移动
# 也支持其他终端的键序列
bindkey '^[[1;3D' backward-word  # 备用：Option+左箭头
bindkey '^[[1;3C' forward-word   # 备用：Option+右箭头
bindkey '^[^[[C' emacs-forward-word
bindkey '^[^[[D' emacs-backward-word
unset https_proxy
EOF

https_proxy=10.7.4.2:3128 git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
https_proxy=10.7.4.2:3128 git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
https_proxy=10.7.4.2:3128 git clone https://github.com/zsh-users/zsh-completions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-completions
https_proxy=10.7.4.2:3128 git clone https://github.com/zsh-users/zsh-history-substring-search ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-history-substring-search
https_proxy=10.7.4.2:3128 git clone https://github.com/agkozak/zsh-z ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-z
sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-completions zsh-history-substring-search zsh-z)/' ~/.zshrc
fi

if [ ! -d /root/.cursor-server ]; then
mkdir -p /root/.cursor-server
ln -s "$(pwd)/extensions" /root/.cursor-server
fi

export https_proxy=10.7.4.2:3128
if [ ! -f /bin/clangd ]; then
cd /root
wget https://gh-proxy.org/https://github.com/clangd/clangd/releases/download/20.1.8/clangd-linux-20.1.8.zip
unzip clangd-linux-20.1.8.zip
ln -s /root/clangd_20.1.8/bin/clangd /bin/clangd
fi

if [ ! -f /bin/popcorn-cli ]; then
wget https://gh-proxy.org/https://github.com/gpu-mode/popcorn-cli/releases/download/v1.1.44/popcorn-cli-linux.tar.gz
tar -zxvf popcorn-cli-linux.tar.gz
mv popcorn-cli /bin/
fi

if [ ! -f /bin/lazygit ]; then
wget https://gh-proxy.org/https://github.com/jesseduffield/lazygit/releases/download/v0.55.1/lazygit_0.55.1_linux_x86_64.tar.gz
tar -zxvf lazygit_0.55.1_linux_x86_64.tar.gz
mv lazygit /bin
fi
unset https_proxy

cat <<EOF > ~/.vimrc
set nowrap
set nu
set incsearch " incremental search
set hlsearch " highlight search results
set ignorecase " ignore case when searching
nnoremap <leader>g :g!//d<left><left>
nnoremap <leader>h :g//d<left><left>
nnoremap <leader>r :source ~/.vimrc<CR>
"set wrap
EOF
