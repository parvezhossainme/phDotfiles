# phDotfiles Quickshell

The default shell starts from `~/.config/quickshell/shell.qml`:

```bash
qs
```

Useful IPC calls:

```bash
qs ipc call sidebar toggle
qs ipc call calendar toggle
qs ipc call wallpaper toggle
qs ipc call session toggle
qs ipc call welcome toggle
qs ipc call theme-manager reload
```

The separate overview app is started with:

```bash
qs -p ~/.config/quickshell/overview
```
