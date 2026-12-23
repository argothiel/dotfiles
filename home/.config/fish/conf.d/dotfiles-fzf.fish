# fzf runs previews in a child shell, so export the fallback command.
if not set -q fzf_preview_file_cmd; and not command -sq bat
    if command -sq batcat
        set -gx fzf_preview_file_cmd 'batcat --style=numbers --color=always --'
    else
        set -gx fzf_preview_file_cmd 'cat --'
    end
end
