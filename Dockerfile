FROM ubuntu

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV NVM_DIR="/root/.nvm"
ENV PNPM_HOME="/pnpm"
ENV NODE_HOME="$NVM_DIR/versions/node/current"
ENV PATH="$NODE_HOME/bin:$PNPM_HOME:/root/.cargo/bin:$PATH"
ENV DOCKER_CONTAINER=true
ENV DISPLAY=:99
ENV EDITOR=code

RUN --mount=type=cache,id=apt-cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=apt-lists,target=/var/lib/apt/lists,sharing=locked \
    apt update -y && apt upgrade -y && apt-get install -y apt-utils openssl ripgrep curl lsof dtach libssl-dev build-essential gnome-keyring libsecret-1-0 libsecret-1-dev libsecret-tools dbus-x11 wget

# install gh cli
RUN mkdir -p -m 755 /etc/apt/keyrings \
	&& out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
	&& cat $out | tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
	&& chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
	&& mkdir -p -m 755 /etc/apt/sources.list.d \
	&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
	&& apt update -y \
	&& apt install gh -y

RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
RUN source "$NVM_DIR/nvm.sh" \
	&& nvm install 25 \
	&& node_dir="$NVM_DIR/versions/node/$(node -v)" \
	&& ln -sfn "$node_dir" "$NODE_HOME" \
	&& npm install -g corepack \
	&& corepack enable \
	&& corepack prepare pnpm@latest --activate \
	&& pnpm --version

RUN echo 'ignore-scripts=true' >> /root/.npmrc

RUN curl https://sh.rustup.rs -sSf | bash -s -- -y
RUN curl -L --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh | bash

RUN cargo binstall --strategies crate-meta-data jj-cli
# RUN curl -fsSL https://get.docker.com | sh

RUN mkdir -p /pnpm
RUN pnpm config set global-bin-dir /pnpm
RUN pnpm config set global-dir /pnpm

RUN pnpm install -g deno

# RUN --mount=type=cache,id=pnpm2,target=/pnpm/store pnpm install -g @anthropic-ai/claude-code
# RUN curl -fsSL https://ampcode.com/install.sh | bash

RUN mkdir -p /workspace /root/.config/code-server /root/.config/jj/conf.d /root/.local/share/code-server/User ~/.local/share/keyrings
COPY ./jujutsu.toml /workspace/jujutsu.toml
COPY ./bashrc /workspace/bashrc
COPY ./vscode-config /workspace/vscode-config
COPY ./start.sh /workspace/start.sh
RUN ln -sfn /workspace/jujutsu.toml /root/.config/jj/config.toml
RUN ln -sfn /workspace/vscode-config/config.yaml /root/.config/code-server/config.yaml
RUN ln -sfn /workspace/start.sh /root/start.sh && chmod +x /workspace/start.sh

WORKDIR /workspace

RUN mkdir -p /root/.ssh
RUN ssh-keygen -t ed25519 -f /root/.ssh/builder -C "vscode-docker-builder"
RUN chmod 700 /root/.ssh
RUN chmod 600 /root/.ssh/builder

# RUN docker context create workerd --docker "host=unix:///var/run/workerd.sock"

RUN ln -s /workspace/vscode-config/settings.json /root/.local/share/code-server/User/settings.json
RUN curl -fsSL https://code-server.dev/install.sh | sh

RUN code-server --uninstall-extension github.copilot-chat

#  --extensions-dir=/workspace/code-server/extensions --user-data-dir=/workspace/code-server/data

RUN code-server --install-extension github.github-vscode-theme
RUN code-server --install-extension svelte.svelte-vscode
RUN code-server --install-extension bradlc.vscode-tailwindcss
RUN code-server --install-extension kokakiwi.vscode-capnproto
RUN code-server --install-extension file-icons.file-icons
RUN code-server --install-extension visualjj.visualjj
RUN code-server --install-extension github.vscode-pull-request-github
RUN code-server --install-extension github.vscode-github-actions
RUN code-server --install-extension ms-vscode.vscode-github-issue-notebooks
RUN code-server --install-extension ms-playwright.playwright
RUN code-server --install-extension gruntfuggly.todo-tree
RUN code-server --install-extension yoavbls.pretty-ts-errors
RUN code-server --install-extension esbenp.prettier-vscode
RUN code-server --install-extension pomdtr.excalidraw-editor
RUN code-server --install-extension dbaeumer.vscode-eslint
RUN code-server --install-extension arktypeio.arkdark
RUN code-server --install-extension jellydn.toggle-excluded-files

RUN code-server --install-extension tamasfe.even-better-toml
RUN code-server --install-extension codesmith.markdown-inline-editor-vscode

RUN code-server --install-extension marp-team.marp-vscode

# RUN code-server --install-extension ms-azuretools.vscode-containers
# RUN code-server --install-extension ms-vscode.remote-explorer
# RUN code-server --install-extension ms-toolsai.jupyter
# RUN code-server --install-extension stateful.runme
# RUN code-server --install-extension xmonader.vscode-capnp
# RUN code-server --install-extension ms-vscode.remote-repositories
# RUN code-server --install-extension github.remotehub
# rangav.vscode-thunder-client TODO open alternative to this shit
# ms-vsliveshare.vsliveshare
# semanticdiff.semanticdiff
# karyfoundation.nearley
# RUN code-server --install-extension google.iwa-studio FIXME
# caddy
# working tab code completions:
# RUN code-server --install-extension kilocode.kilo-code
# lanes
# RUN code-server --install-extension l-igh-t.vscode-theme-seti-folder
# RUN code-server --install-extension thang-nm.flow-icons
# remove: dart, groovy, etc.

RUN sed -i 's/<meta name="apple-mobile-web-app-capable" content="yes" \/>/<meta name="apple-mobile-web-app-capable" content="yes" \/> <style>body { background-color: #000; }<\/style>/' /usr/lib/code-server/lib/vscode/out/vs/code/browser/workbench/workbench.html

RUN <<EOF cat >> /usr/lib/code-server/lib/vscode/out/vs/code/browser/workbench/workbench.css
body {
    background-color: #000 !important;
}
.tab.active > .tab-label {
    line-height: 26px !important;
    height: 26px !important;
    margin: 0 !important;
    background: var(--vscode-tab-activeBackground) !important;
    border-radius: 8px !important;
    margin-top: 3px !important;
    padding-left: 10px !important;
}

.tab.active > .tab-border-top-container {
    display: none !important;
}

.tabs-container > .tab, .tabs-container  > .tab.active {
    margin-left: 7px !important;
    border-right: transparent !important;
}

.monaco-workbench .part.editor > .content .editor-group-container.active > .title .tabs-container > div.tab:not(.selected):hover {
    background-color: transparent !important;
}

.tab.active .monaco-icon-label:before {
    margin-top: 0 !important;
}

body { background-color: #000 !important; }

.tab.active {
    background: transparent !important;
}

.tab.active > .tab-label {
    /* line-height: 25px !important;
    height: 25px !important;
    margin: 0 !important;
    background: var(--vscode-tab-activeBackground) !important;
    border-radius: 8px !important;
    margin-top: 5px !important;
    padding-left: 10px !important; */

    line-height: 25px !important;
    height: 25px !important;
    margin: 0 !important;
    background: var(--vscode-tab-activeBackground) !important;
    border-radius: 8px !important;
    margin-top: 5px !important;
    padding-left: 11px !important;
    margin-left: -11px !important;
    padding-right: 28px;
}

.tab.active > .tab-border-top-container {
    display: none !important;
}

.tab.active > .tab-actions {
    right: 0 !important;
    top: 7px !important;
    margin: 0 !important;
    height: 21px !important;
    position: absolute !important;
}
EOF

# RUN git config --global init.defaultBranch main
# RUN git config --global safe.directory "*"
# FIXME move to unified host/ vsccode/ agent uids  and remove init container  for better permissions!

# ?
# RUN gh auth setup-git 

# Or use Git's credential store?
# RUN git config --global credential.helper store

# RUN --mount=type=bind,source=./,target=/tmp/workdir jj git clone --colocate --depth 10 /tmp/workdir /workspace
# RUN jj new master
# RUN jj git remote set-url origin https://$GH_USERNAME:$GH_TOKEN@github.com/Agent54/xe-orchestrator.git
# RUN mv /tmp/node_workspace/node_modules /workspace/

# abandon-unreachable-commits = false

RUN ls -la /workspace/

RUN echo "source /workspace/bashrc" >> /root/.bashrc

# add .xe-state to global gitignore
RUN echo ".xe-state" >> /root/.gitignore

RUN echo 'ignore-scripts=true' >> /root/.npmrc

EXPOSE 8086
CMD ["/root/start.sh"]
