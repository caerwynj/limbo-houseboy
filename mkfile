INFERNO=/home/caerwyn/inferno64
LIMBO=$INFERNO/Linux/arm64/bin/limbo
MOD=$INFERNO/module
DISDIR=$INFERNO/dis

all:V: install

install:V: $DISDIR/hbmenu.dis $DISDIR/houseboy/housequest.dis $DISDIR/houseboy/tetris.dis $DISDIR/houseboy/snake.dis $DISDIR/houseboy/sweeper.dis

$DISDIR/hbmenu.dis: hbmenu.b
	$LIMBO -I$MOD -o $target $prereq

$DISDIR/houseboy/%.dis: games/%.b
	mkdir -p $DISDIR/houseboy
	$LIMBO -I$MOD -o $target $prereq

clean:V:
	rm -f *.dis *.sbl games/*.dis games/*.sbl
