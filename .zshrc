zle-push

source $ZDOTDIR/config/zshrc
if [[ -n $ZCALC_HISTORY_FILE && -e $ZCALC_HISTORY_FILE && -L $ZDOTDIR/.zcalc_history ]]; then
  _zcalc_link=$ZDOTDIR/.zcalc_history
  [[ $_zcalc_link:P == $ZCALC_HISTORY_FILE:P ]] || /bin/ln -sfn -- $ZCALC_HISTORY_FILE $_zcalc_link
  unset _zcalc_link
fi
define $ZDOTDIR/definitions
if [[ $OSTYPE == linux* ]]; then
  for _mac_function ( htop shortcut selfsign ); do
    (( $+functions[$_mac_function] )) && unfunction $_mac_function
  done
  unset _mac_function
fi

__reset-tty
__reset
zle-push

() {
  local fn
  for fn ( ${functions[(I)zmath-?*]} ) {
    local x=${fn##*+} opts=( ) args=( ${${fn%+*}#zmath-} 1 -1 )
    local -a match mbegin mend

    case $x {
      (zmath-*);;
      ((*,|)raw(,*|)) opts+=( -s ) && args[2,3]=( 1 1 );|
      ((#b)(*,|)name=([^,]##)(,*|)) args[1]=$match[2];|
      ((#b)(*,|)min=([0-9]##)(,*|)) args[2]=$match[2];|
      ((#b)(*,|)max=([0-9]##)(,*|)) args[3]=$match[2];|
    }
    functions -M $opts -- $args $fn
  }
}

() {
  local fn
  for fn ( $functions[(I)__?*] ) {
    if [[ $functions_source[$fn] != $fpath[1]/hooks/(*/)#__?* ]] continue;
    case ${${${fn#__}%%+*}%%\=*} {
      (chpwd|precmd|preexec|periodic) ;&
      (zshaddhistory|zshexit|zsh_directory_name) add-zsh-hook ${${${fn#__}%%+*}%%\=*} $fn;;
      (isearch-exit|isearch-update|line-pre-redraw|line-init) ;&
      (line-finish|history-line-set|keymap-select) 
        zle -N zle-func-${${fn#__}%%+*} $fn
        add-zle-hook-widget ${${${fn#__}%%+*}%%\=*} zle-func-${${fn#__}%%+*};;
      (*) console:error invalid hook: $fn
    }
  }
}

() {
  local i
  for i ( $functions[(I)--?*] ) {
    [[ $functions_source[$i] == $fpath[1]/zle/(*/|)--?* ]] && zle -N -- "${i#--}" "$i"
  }
}

LASTCMDSTART=-1
elapsed=( )

CURRENT_GIT_BRANCH=''
TITLE=''
TABTITLE=''
WORDCHARS='*?'

PS1=$'%K{blue} %3~ '\
$'%F{blue}%(4V"%K{%1v}%F{%2v} %B%3v%4v%5v%b %F{%1v}")'\
$'%K{%(9V/%(?.green.red)/244)}%F{white} %(9V"${${$(( $? >= 100 || $? <= -10 ))/0/}:+$?}\${${$(( $? >= 10 && $? < 100 ))/0/}:++$?}'\
$'${${$(( $? >= 0 && $? < 10 ))/0/}:+<$?>}${${$(( $? > -10 && $? < 0 ))/0/}:+-0${?#-}}"---) %F{%(9V/%(?.green.red)/244)}'\
$'%K{%6v}%F{%7v} %8vs %f%k%-50(l" "\n%k%f)%(#"%B%F{red}%b")%# %f'
PS2=$'%K{208}%F{black} $(
  builtin eval "$SETUP"
  printf %s ${${(j"  ")${${=${(%):-%_}}}}[1,-12]}
) %k%f%b%s %(#"%B%F{red}%#%b%f"%#) '
PS3=$'%K{green}%F{black} ? %k%f%b%s '
PS4='%K{red}%F{white} %e %N:%i %D{.%6.} %k%f%b%s '
SPROMPT="%K{8} '%R' to '%r'  [n]o  yes  abort  edit %k%f%b%s "
TIMEFMT=$'\e[48;5;8m %J  \e[38;5;244m%U user %S system %P cpu  \e[38;5;214m%*E total \e[0m'

__reset
zle-push

true # $? == 0
