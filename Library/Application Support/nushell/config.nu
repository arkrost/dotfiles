$env.PATH = (
  [
    ($env.HOME | path join '.local/bin')
    ($env.HOME | path join '.cargo/bin')
    '/opt/homebrew/bin'
    '/opt/homebrew/sbin'
  ] ++ $env.PATH | uniq
)

$env.HOMEBREW_PREFIX = '/opt/homebrew'
$env.HOMEBREW_CELLAR = '/opt/homebrew/Cellar'
$env.HOMEBREW_REPOSITORY = '/opt/homebrew'

$env.config.show_banner = false
$env.config.edit_mode = 'emacs'
$env.config.cursor_shape.emacs = 'block'
$env.config.buffer_editor = 'hx'
$env.config.history.file_format = 'sqlite'
$env.config.color_config.shape_internalcall = 'default'
$env.config.color_config.shape_external = 'default'
$env.config.color_config.shape_external_resolved = 'default'
$env.config.color_config.shape_custom = 'default'
$env.config.color_config.shape_externalarg = 'default'
$env.config.color_config.shape_flag = 'default'
$env.config.color_config.shape_int = 'purple'
$env.config.color_config.shape_string = 'default'
$env.config.color_config.shape_operator = 'green'
$env.config.color_config.shape_pipe = 'green'
$env.config.color_config = ($env.config.color_config | merge {
  row_index: 'green'
  header: 'green'
  closure: 'green'
  glob: 'cyan'
  semver: 'cyan'
  'semver-range': 'cyan'
  binary_printable: 'cyan'
  binary_non_ascii: 'yellow'
  binary_whitespace: 'green'
  binary_ascii_other: 'purple'
  shape_string_interpolation: 'cyan'
  shape_list: 'cyan'
  shape_globpattern: 'cyan'
  shape_glob_interpolation: 'cyan'
  shape_binary: 'purple'
  shape_keyword: 'cyan'
  shape_float: 'purple'
  shape_signature: 'green'
  shape_range: 'yellow'
  shape_table: 'blue'
  shape_garbage: {fg: 'default', bg: 'red'}
  shape_closure: 'green'
  shape_redirection: 'purple'
  shape_block: 'blue'
  shape_datetime: 'cyan'
  shape_record: 'cyan'
})
$env.config.keybindings ++= [{
  name: nu_history_menu
  modifier: alt
  keycode: char_r
  mode: emacs
  event: { send: menu, name: history_menu }
}]

$env.EDITOR = 'hx'
$env.FZF_DEFAULT_OPTS = "--cycle --layout=reverse --no-bold
    --preview 'bat --style=numbers --color=always --line-range :500 {}'
    --color fg:7,bg:-1,hl:4,fg+:11,bg+:0,hl+:4
    --color pointer:1,spinner:2,marker:3,prompt:4,info:5"
$env.BAT_THEME = 'base16'
$env.LS_COLORS = 'di=94:ex=32:ln=95'
$env.MISE_MINIMUM_RELEASE_AGE = '0s'

$env.config.abbreviations = {
  c: 'clear'
  e: 'hx'
  g: 'lazygit'
  l: 'eza -l'
  ll: 'eza -TlL 4'
  la: 'eza -la'
  mgr: 'mg -r'
  dump: 'brew bundle dump --no-describe --force'
  up: 'brew update; brew upgrade --yes; mise upgrade; mise prune --yes; brew cleanup'
  gbc: 'git br --merged | lines | where {|branch| not ($branch | str starts-with "*")} | each {|branch| git br -D ($branch | str trim)}'
}

alias rm = ^trash

# Tempo
$env.MAVEN_OPTS = '-Djdk.tls.client.protocols=TLSv1.2'
$env.COMPOSE_ANSI = 'always'
$env.TESTCONTAINERS_RYUK_DISABLED = 'true'
$env.CDN_URL = ''
$env.BASE_URL_US = 'arost-1.dev.structure.app'
$env.BASE_URL_EU = 'arost-1.dev.structure.app'
$env.CLOUD_HOME = ($env.HOME | path join 'Projects/structure/cloud')
$env.LOCAL_DOMAIN = 'arost-1.dev.structure.app'

def --env arost_env [name: string] {
  $env.LOCAL_DOMAIN = $'arost-($name).dev.structure.app'
  ^($env.CLOUD_HOME | path join 'bootstrap/bfc.sh') $'arost-($name)'
}

# Generate integrations before Nushell loads the autoload directory.
let autoload_dir = ($nu.user-autoload-dirs | first)
^rm -rf -- $autoload_dir
mkdir $autoload_dir

^starship init nu | save -f ($autoload_dir | path join 'starship.nu')
^zoxide init nushell | save -f ($autoload_dir | path join 'zoxide.nu')
^atuin init nu --disable-up-arrow | save -f ($autoload_dir | path join 'atuin.nu')
^jj util completion nushell | save -f ($autoload_dir | path join 'jj.nu')

mkdir ($autoload_dir | path join 'modules')
^mise activate nu | save -f ($autoload_dir | path join 'modules/mise.nu')
'use modules/mise.nu' | save -f ($autoload_dir | path join 'mise.nu')
