{
  pkgs,
  config,
  inputs,
  lib,
  ...
}: {
  programs.tmux = {
    enable = true;
    shortcut = "Space";
    clock24 = true;
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;

    # Theme comes from Stylix (stylix.targets.tmux).
    # Order matters: plugin options must be set before the plugin's run-shell.
    # continuum is loaded at the very end of extraConfig instead (see below).
    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
      {
        plugin = resurrect;
        extraConfig = "set -g @resurrect-capture-pane-contents 'on'";
      }
    ];

    extraConfig = ''
      set -g default-terminal "tmux-256color"
      set -ag terminal-overrides ",xterm-256color:Tc"

      set -g escape-time 0
      set -g status-interval 30
      set -g set-clipboard on
      set -g detach-on-destroy off
      set -g history-limit 1000000
      set -g allow-passthrough on

      # Split horizontally in CWD with \
      unbind %
      bind \\ split-window -h -c "#{pane_current_path}"

      # Split vertically in CWD with -
      unbind \"
      bind - split-window -v -c "#{pane_current_path}"

      # Kill pane / window without the y/n confirmation prompt
      bind x kill-pane
      bind & kill-window

      # New window in same path
      bind c new-window -c "#{pane_current_path}"

      # Use vim arrow keys to resize
      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r h resize-pane -L 5

      # Start selecting text with "v"
      bind-key -T copy-mode-vi 'v' send -X begin-selection

      # Copy text with "y"
      bind -T copy-mode-vi 'y' send-keys -X copy-pipe-and-cancel "wl-copy"

      # Paste yanked text with "Prefix + P" ("Prefix + p" goes to previous window)
      bind P paste-buffer

      # Don't exit copy mode when dragging with mouse
      unbind -T copy-mode-vi MouseDragEnd1Pane

      set -g status-left-length 200   # default: 10
      set -g status-right-length 200  # default: 10
      set -g status-justify centre

      set -g renumber-windows on # Automatically renumber windows when one is closed

      set -g allow-rename off
      set -g automatic-rename on
      set-option -g automatic-rename-format '#{pane_current_command}'

      # tmux-continuum: must load LAST. Its autosave hooks into status-right,
      # which the Stylix theme overwrites; loading it earlier silently disables
      # autosaving (and therefore auto-restore). Requires resurrect (loaded above).
      set -g @continuum-restore 'on'
      set -g @continuum-save-interval '15'
      run-shell ${pkgs.tmuxPlugins.continuum.rtp}
    '';
  };
}
