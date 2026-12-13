# vim

[Back to main](../../README.md)

## Description
Vim is a free, open-source modal text editor that runs in the terminal (with optional GUI versions), evolved from the classic Unix editor vi. Its defining feature is its modes: you switch between inserting text and issuing compact keyboard commands for navigating, editing, and transforming text, so you rarely need a mouse. It supports syntax highlighting, macros, split windows, regular-expression search, and a large plugin ecosystem, and it is installed by default on most Linux and Unix systems. Developers choose it for its speed, efficiency once learned, and ubiquity, especially for editing files over SSH or inside containers, though it has a steep learning curve.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -vim
```

```zsh
zsh ./install.sh -vim
```

## Trouble shooting

Then the host needs an X server, and what you pass depends on the OS:

Linux host: your socket mount works. Run xhost +local: once on the host, then add -e DISPLAY=$DISPLAY to docker run. You don't need -it in this case.
macOS or Windows (Docker Desktop): the /tmp/.X11-unix socket isn't usable there. Install XQuartz on macOS, or VcXsrv on Windows, and allow network clients. On macOS, run xhost +localhost and pass -e DISPLAY=host.docker.internal:0

### osMac
xhost ships with XQuartz, so macOS doesn't have it until you install that.

Install it with brew install --cask xquartz, then log out and back in. The login is required for DISPLAY to be set up.
Open XQuartz, go to Settings → Security, and tick "Allow connections from network clients". Then quit XQuartz completely and reopen it.
In a terminal, allow the container to connect:
/opt/X11/bin/xhost +localhost

The terminal may not have /opt/X11/bin on its PATH, which is why I gave the full path. Add export PATH="$PATH:/opt/X11/bin" to your ~/.zshrc if you want plain xhost to work.

Run the container with the display pointed at your Mac, and without the /tmp/.X11-unix mount, which does nothing on macOS:
docker run --rm -w /app \
  -e DISPLAY=host.docker.internal:0 \
  -v "$(pwd)":/app \
  toolbox_vim

*vim.sh*
Make it executable with chmod +x vim.sh, then run it from any project folder with ./vim.sh. It mounts the folder you run it from, so Vim opens in that project. If you want to use it from anywhere, move it to a directory on your PATH, such as /usr/local/bin/hx-docker.

The open -a XQuartz line starts XQuartz if it isn't running, which also removes the earlier unable to open display error. The sleep 2 after it gives XQuartz a moment to start, and you can lengthen it if xhost still complains on a cold start.