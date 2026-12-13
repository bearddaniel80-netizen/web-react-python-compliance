# sublime

[Back to main](../../README.md)

## Description
Sublime Text is a fast, lightweight, cross-platform text and code editor from Sublime HQ, known for its responsiveness even with very large files. It offers multiple cursors, a "Goto Anything" fuzzy finder, a command palette, split editing, and syntax highlighting for dozens of languages, with extra features added through packages (via Package Control) and a Python-based plugin API. Developers choose it for its speed, clean interface, and flexibility as a lightweight alternative to a full IDE. 
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -sublime
```

```zsh
zsh ./install.sh -sublime
```

[Dashboard](http://localhost:6080/vnc.html)

---

## Trouble shooting

Clipboard: the noVNC side panel has a clipboard box for copy/paste between your Mac and Sublime Text.

The version is set by SUBLIME_BUILD in the Dockerfile, so the way to update is to bump that number and rebuild. Check the current build number at sublimetext.com/download.

To stop the prompt, turn off the update check. In Sublime, go to Preferences → Settings and add this to the right-hand (user) pane:

json
{
    "update_check": false
}

Since you mount sublime-config, it persists between runs.

If you'd rather bake it into the image, add this to the RUN useradd ... block, before the chown -R line:

dockerfile
    && mkdir -p /home/${USERNAME}/.config/sublime-text/Packages/User \
    && echo '{ "update_check": false }' \
         > /home/${USERNAME}/.config/sublime-text/Packages/User/Preferences.sublime-settings \

The catch is that an existing sublime-config volume won't pick it up, because Docker only copies image contents into a volume the first time it's created. Run docker volume rm sublime-config before the next start, or just use the in-app setting.