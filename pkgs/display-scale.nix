{ pkgs }: pkgs.writers.writeBashBin "display-scale" ''
set -eu -o pipefail

cat=${pkgs.coreutils}/bin/cat
perl=${pkgs.perl}/bin/perl
wlr_randr=${pkgs.wlr-randr}/bin/wlr-randr

progname="''${0##*/}"

warn()      { echo "$@" >&2; }
die()       { warn "''${@:2}"; exit "$1"; }
die_usage() { die 2 "$progname: $1" "''${@:2}"; }

declare -A scale=()

pscript='$x=$1 if/^(\S+)/;say "$x $1" if/^\s+Scale:\s*([\d.]+)+\s*$/'
while read nm sc; do
  scale[$nm]="$sc"
done < <($wlr_randr | $perl -nlE "$pscript")

## USAGE
USAGE="$($cat <<EOF
Usage:

  $progname (SCREEN|SCALE|[SCREEN=SCALE]+)?

SCREEN is the name of a screen, e.g., eDP-1
SCALE is a screen scale, expressed as a decimal; e.g., 1.2 or 1

- With 0 arguments, the known set of screens and their current scales is shown
- With 1 argument, if it is the name of a screen: then it scale is shown
- With 1 argument, if it is a decimal: then the single screen scale is set to
  that value; it is an error to do this if there is more than one known screen
- With 1 or more arguments of the form SCREEN=SCALE; then each named screen is
  set to the given scale

EOF
)"

for arg in "$@"; do
  if [[ $arg == -h ]] || [[ $arg == --help ]]; then
    die_usage "$USAGE"
  elif [[ ${arg:0:1} == - ]]; then
    die_usage "argument '$arg' not recognized: use --help for usage"
  fi
done

case $# in
  0) for nm in "''${!scale[@]}"; do
       sc="''${scale[$nm]}"
       printf '%-10s: %f\n' "$nm" "$sc"
     done
     ;;

  1) if [[ $1 =~ ^[[:digit:]]+(\.([[:digit:]]+)?)?$ ]]; then
       if [[ ''${#scale[@]} -eq 1 ]]; then
         scale_keys=( "''${!scale[@]}" )
         nm="''${scale_keys[0]}"
         sc="$1"
         exec $wlr_randr --output "$nm" --scale $sc
       else
         (IFS=,; die_usage "please choose a screen (''${!scale[*]})")
       fi
     elif [[ $1 =~ ^([^[:blank:]]+)=([[:digit:]]+(\.([[:digit:]]+)?)?)$ ]]; then
       nm="''${BASH_REMATCH[1]}"
       sc=''${BASH_REMATCH[2]}
       if [[ -v scale[$nm] ]]; then
         exec $wlr_randr --output "$nm" --scale $sc
       else
         die_usage "unknown screen: '$nm' (please choose one of [''${!scale[@]}])"
       fi
     else
       nm="$1"
       if [[ -v scale[$nm] ]]; then
         printf '%f\n' "''${scale[$nm]}"
       else
         IFS=,
         die_usage "unknown screen: '$nm' (please choose one of [''${!scale[@]}])"
       fi
     fi
     ;;

  *) declare -A changes=()

     for arg in "$@"; do
       if [[ $arg =~ ^([^[:blank:]]+)=([[:digit:]]+(\.([[:digit:]]+)?)?)$ ]]; then
         nm="''${BASH_REMATCH[1]}"
         sc=''${BASH_REMATCH[2]}
         if [[ -v scale[$nm] ]]; then
           changes[$nm]=$sc
         else
           die_usage "unknown screen: '$nm' in '$arg' (please choose one of [''${!scale[@]}])"
         fi
       else
           die_usage "failed to parse '$arg' as screen=scale"
       fi
     done

     for nm in "''${!changes[@]}"; do
       sc="''${changes[$nm]}"
       $wlr_randr --output "$nm" --scale $sc
     done
     ;;
esac
''

# Local Variables:
# mode: sh
# End:
