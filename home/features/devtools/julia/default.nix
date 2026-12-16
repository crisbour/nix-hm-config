{ pkgs, ... }:
{
  home.packages = with pkgs; [
    julia-bin
  ];

  programs.neovim.plugins = with pkgs.vimPlugins; [
    julia-vim
    vim-pluto
    {
      plugin = vim-slime;
      type = "viml";
      config = ''
        let g:slime_target = "tmux"
        let g:slime_bracketed_paste = 1
        let g:slime_paste_file = tempname()
        let g:slime_default_config = {"socket_name": "default", "target_pane": "{right-of}"}

        let g:localleader = ";"
        vnoremap <localleader>ss :SlimeSend<CR>
        nnoremap <localleader>ss :SlimeSendCurrentLine<CR>
      '';
    }
  ];

  home.file.".julia/config/startup.jl".source = ./startup.jl;
  home.file.".julia/config/startup_ijulia.jl".text = ''
    # automatically reload code of imported libraries
    # https://timholy.github.io/Revise.jl/stable/config
    try
        @eval using Revise
    catch e
        @warn "Error initializing Revise" exception=(e, catch_backtrace())
    end
  '';

}
