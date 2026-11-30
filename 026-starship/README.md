# Starship

In Nushell:

```nu
ln -sf $"($env.PWD)/starship.toml" $"($env.HOME)/.config/starship.toml"
```

In Powershell:

```powershell
new-Item -ItemType SymbolicLink -Path "$env:HOME/.config/starship.toml" -Target "/path/to/repo/026-starship/starship.toml"
```
