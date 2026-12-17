# r8q: add per-user tool directories to PATH for all login shells.
for _r8q_dir in \
    "$HOME/.local/bin" \
    "$HOME/.opencode/bin" \
    "$HOME/.cargo/bin" \
    "$HOME/.bun/bin" \
    "$HOME/.local/share/pnpm" \
    "$HOME/go/bin" \
    "$HOME/.npm-global/bin" \
    "$HOME/.local/share/flatpak/exports/bin" \
    "/var/lib/flatpak/exports/bin"
do
    [ -d "$_r8q_dir" ] || continue
    case ":$PATH:" in
        *":$_r8q_dir:"*) ;;
        *) PATH="$_r8q_dir:$PATH" ;;
    esac
done
export PATH
unset _r8q_dir
