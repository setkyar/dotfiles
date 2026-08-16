# Bash interactive configuration.

case $- in
  *i*) ;;
  *) return 0 ;;
esac

[ -r "$HOME/.shellrc" ] && . "$HOME/.shellrc"
[ -r "$HOME/.aliases" ] && . "$HOME/.aliases"
