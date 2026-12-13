{ pkgs }: pkgs.writers.writeBash "ways" ''
set -eu -o pipefail

## The problem with this is, it creates it as owned by the user running it;
## which means that if anybody else tries to log in... the exec fails, killing
## the script (because of the set -e above).  We could do the set -e after, but
## doing exec >& /tmp/ways.log and continuing if it fails is icky at best.
## The only thing that would get logged to the ways.log is the setting of `id`
## and possible creation of $XDG_RUNTIME_DIR - which seems unlikely anyway: as
## /run/user is root-owned and not go+w - hence that mkdir would probably never
## work.  So, let's just not try it.
## exec >& /tmp/ways.log
set -x

id="$(${pkgs.coreutils}/bin/id --user)"
: ''${XDG_RUNTIME_DIR:=/run/user/$id}
export XDG_RUNTIME_DIR

## /run/user is root-owned and 0755, so creating $XDG_RUNTIME_DIR would never
## work in practice
## [[ -d $XDG_RUNTIME_DIR ]] || ${pkgs.coreutils}/bin/mkdir $XDG_RUNTIME_DIR
[[ -d $XDG_RUNTIME_DIR ]] || { echo "$XDG_RUNTIME_DIR is missing" >&2; exit 77; }

exec >& >(/usr/bin/env TZ=UTC ${pkgs.moreutils}/bin/ts %FZ%T >| "$XDG_RUNTIME_DIR/sway.log")
TZ=UTC ${pkgs.coreutils}/bin/date +%Y-%m-%dZ%H:%M:%S
echo "PID: $$"

input_config=~/.config/sway/config
output_config=$XDG_RUNTIME_DIR/sway.rc

${pkgs.coreutils}/bin/rm -f $output_config
if [[ -x $input_config ]]; then
  echo "executing $input_config > $output_config" >&2
  $input_config > $output_config
else
  ${pkgs.coreutils}/bin/cp -v $input_config $output_config
fi

exec ${pkgs.sway}/bin/sway --config $output_config
''

# Local Variables:
# mode: sh
# End:
