INFERNO=/home/caerwyn/inferno64
LIMBO=$INFERNO/Linux/arm64/bin/limbo
MOD=$INFERNO/module
DISDIR=$INFERNO/dis

GAMES=\
	$DISDIR/houseboy/housequest.dis\
	$DISDIR/houseboy/hal.dis\
	$DISDIR/houseboy/tetris.dis\
	$DISDIR/houseboy/snake.dis\
	$DISDIR/houseboy/sweeper.dis\
	$DISDIR/houseboy/reversi.dis\
	$DISDIR/houseboy/c4.dis\
	$DISDIR/houseboy/clock.dis\
	$DISDIR/houseboy/stopwatch.dis

all:V: install

install:V: $DISDIR/hbmenu.dis $GAMES

$DISDIR/hbmenu.dis: hbmenu.b hbgame.m
	$LIMBO -I. -I$MOD -o $target hbmenu.b

$DISDIR/houseboy/%.dis: games/%.b hbgame.m
	mkdir -p $DISDIR/houseboy
	$LIMBO -I. -I$MOD -o $target games/$stem.b

clean:V:
	rm -f *.dis *.sbl games/*.dis games/*.sbl
