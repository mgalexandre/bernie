#!/bin/zsh
# Usage: tests/run.zsh [Arc.dmg Dia.dmg]   Uses a throwaway profile and preferences; never touches your Arc.
set -u
repo=${0:A:h:h}; t=$(mktemp -d); fails=0
export BERNIE_HOME=$t/home BERNIE_PROFILE=$t/profile BERNIE_DOMAIN=bernie.test.$$ BERNIE_APPS=$t/apps
trap 'defaults delete $BERNIE_DOMAIN >/dev/null 2>&1; rm -f ~/Library/Preferences/$BERNIE_DOMAIN.plist; rm -rf $t' EXIT
# Everything here is isolated, so your real Arc may stay open: pretend about pgrep instead
mkdir $t/bin; print '#!/bin/sh\ntest -e "'$t'/arc-open"' > $t/bin/pgrep; chmod +x $t/bin/pgrep; path=($t/bin $path)
e() { $repo/bernie "$@" >$t/out 2>&1 }
ok() { if eval "$2"; then print "ok    $1"; else print "FAIL  $1"; tail -5 $t/out; (( ++fails )); fi }
mkdir -p $t/profile $t/apps; print one > $t/profile/tabs; defaults write $BERNIE_DOMAIN keep -string one

ok "doctor" 'e doctor'
ok "unknown command fails" '! e nonsense'
ok "build without installers fails" '! e build'
touch $t/arc-open; ok "refuses while Arc is open" '! e banner off && ! e backup && ! e build'; rm $t/arc-open
ok "banner off writes 2 keys" 'e banner off && [[ $(defaults read $BERNIE_DOMAIN | grep -c farewell) == 2 ]]'
ok "banner on removes them" 'e banner on && ! defaults read $BERNIE_DOMAIN | grep -q farewell'
ok "backup" 'e backup && [[ $(cat $t/home/backups/*/Arc/tabs) == one ]]'
ok "backup is private" '[[ $(stat -f %Lp $t/home/backups/*(N[1])) == 700 ]]'
name=$(print $t/home/backups/*(N[1]:t))
print two > $t/profile/tabs; defaults write $BERNIE_DOMAIN keep -string two; defaults write $BERNIE_DOMAIN extra -string x; sleep 1
ok "restore brings back profile" 'e restore $name && [[ $(cat $t/profile/tabs) == one ]]'
ok "restore brings back prefs" '[[ $(defaults read $BERNIE_DOMAIN keep) == one ]] && ! defaults read $BERNIE_DOMAIN extra 2>/dev/null'
ok "restore saved the replaced profile" 'grep -qx two $t/home/backups/*/Arc/tabs'
ok "restore rejects paths" '! e restore ../x'
( source $repo/bernie; print -l a b c > $t/n; print -l a c > $t/h; [[ $(missing $t/n $t/h) == b ]] ); r=$?
ok "missing symbols are detected" '(( r == 0 ))'
mkdir $t/apps/Arc.app
ok "never replaces a foreign Arc" '! e setup /dev/null && [[ -d $t/apps/Arc.app ]] && ! e uninstall'
rmdir $t/apps/Arc.app

if (( $# == 2 )); then
  arc=${1:A} dia=${2:A}; mkdir -p $t/home/installers; cp -c $dia $t/home/installers/Dia.dmg
  ok "setup" 'e setup $arc && [[ -x $t/apps/Arc.app/Contents/MacOS/Arc ]]'
  ok "uses Dia's core" '[[ -d $t/apps/Arc.app/Contents/Frameworks/ArcCore.framework/Versions/A/Headers ]]'
  ok "rebuild keeps the previous build" 'e build && [[ -d $t/home/app/Arc-previous.app ]]'
  ok "rollback" 'e rollback && [[ -d $t/home/app/Arc.app && -d $t/home/app/Arc-previous.app ]]'
  mkdir $t/repo; cp $repo/bernie $t/repo/; print "# empty" > $t/repo/tested.txt
  ok "untested versions are refused" '! $t/repo/bernie build >$t/out 2>&1 && grep -q "not been tested" $t/out'
  ok "--untested allows them" '$t/repo/bernie build --untested >$t/out 2>&1'
  cp $arc $t/home/installers/Dia.dmg
  ok "wrong Dia image fails, build survives" '! e build && [[ -d $t/home/app/Arc.app ]]'
  ok "uninstall" 'e uninstall && [[ ! -e $t/apps/Arc.app ]]'
  ok "no images left mounted" '! mount | grep -q "/tmp\..*/\(arc\|dia\) "'
else print "skip  build tests (pass Arc.dmg and Dia.dmg)"; fi
print; (( fails )) && { print "$fails failed"; exit 1 }; print "all passed"
