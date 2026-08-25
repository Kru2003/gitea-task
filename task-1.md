## Task 1: Gitea Local Setup & Understanding

### 1. Clone gitea repository
    git clone https://github.com/go-gitea/gitea.git

### 2. Go through repository structure 

### 3. Install go in local system
    wget https://go.dev/dl/go1.27.0.linux-amd64.tar.gz
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf go1.27.0.linux-amd64.tar.gz
    echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
    go version

### 4. Install node and pnpm using nvm
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.7/install.sh | bash
    \. "$HOME/.nvm/nvm.sh"
    nvm install 24
    corepack enable pnpm

### 5. Install make
    sudo apt install -y make 

### 6. Build gitea binary
    TAGS="bindata sqlite sqlite_unlock_notify" make build

### 7. Run gitea binary
    ./gitea web

Then it will be accessible on http://localhost:3000
