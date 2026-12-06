implement Hbmenu;

include "sys.m";
	sys: Sys;
include "draw.m";
	draw: Draw;
	Display, Rect: import draw;
include "tk.m";
	tk: Tk;
include "sh.m";
include "keyboard.m";
include "daytime.m";
	daytime: Daytime;

Hbmenu: module
{
	init:	fn(ctxt: ref Draw->Context, argv: list of string);
};

MAXITEMS: con 6;

MENU_MAIN, MENU_GAMES: con iota;

MAIN_ITEMS: array of string;
GAME_ITEMS: array of string;
GAME_PATHS: array of string;
THEMES: array of array of string;

init(nil: ref Draw->Context, nil: list of string)
{
	sys = load Sys Sys->PATH;
	draw = load Draw Draw->PATH;
	tk = load Tk Tk->PATH;
	daytime = load Daytime Daytime->PATH;

	if(draw == nil || tk == nil){
		sys->fprint(sys->fildes(2), "hbmenu: cannot load Draw/Tk: %r\n");
		return;
	}

	MAIN_ITEMS = array[] of {
		"Games >",
		"System Info",
		"Date & Time",
		"Button Tester",
		"Cycle Theme",
		"Quit",
	};

	GAME_ITEMS = array[] of {
		"HouseQuest",
		"Tetris",
		"Snake",
		"Sweeper",
		".. Back",
	};

	GAME_PATHS = array[] of {
		"/dis/houseboy/housequest.dis",
		"/dis/houseboy/tetris.dis",
		"/dis/houseboy/snake.dis",
		"/dis/houseboy/sweeper.dis",
	};

	# { bg, fg, hdrbg, hdrfg, selbg, selfg, statbg, statfg }
	THEMES = array[] of {
		array[] of { "#101820", "#e0f8e8", "#0d3b66", "#ffffff", "#00c49a", "#000000", "#1b2a38", "#ffd166" },
		array[] of { "#0f380f", "#9bbc0f", "#306230", "#9bbc0f", "#8bac0f", "#0f380f", "#306230", "#9bbc0f" },
		array[] of { "#181020", "#f0e8ff", "#4a1c6b", "#ffffff", "#ff6b6b", "#000000", "#281838", "#ffe66d" },
	};

	display := Display.allocate(nil);
	if(display == nil)
		display = Display.allocate("/mnt/term/dev");
	if(display == nil){
		sys->fprint(sys->fildes(2), "hbmenu: Display.allocate failed: %r\n");
		return;
	}

	r := display.image.r;
	w := r.dx();
	h := r.dy();

	top := tk->toplevel(display, sys->sprint("-x 0 -y 0 -width %d -height %d -bd 0", w, h));
	if(top == nil){
		sys->fprint(sys->fildes(2), "hbmenu: tk->toplevel failed: %r\n");
		return;
	}

	wreqpidc := chan of int;
	spawn wreqdrain(top, display, wreqpidc);
	wreqpid := <-wreqpidc;

	# Build compact 220x176 Tk layout
	tkcmd(top, "frame .f -bd 0");
	tkcmd(top, "label .f.hdr -text {HOUSEBOY MENU} -anchor w -padx 6 -pady 2");
	tkcmd(top, "pack .f.hdr -fill x");

	tkcmd(top, "frame .f.list -bd 0");
	for(i := 0; i < MAXITEMS; i++){
		tkcmd(top, sys->sprint("label .f.list.i%d -anchor w -padx 6 -pady 1", i));
		tkcmd(top, sys->sprint("pack .f.list.i%d -fill x", i));
	}
	tkcmd(top, "pack .f.list -fill both -expand 1");

	tkcmd(top, "label .f.stat -text {Up/Dn:Move  A/Start:OK} -anchor w -padx 6 -pady 3");
	tkcmd(top, "pack .f.stat -fill x -side bottom");

	tkcmd(top, "pack .f -fill both -expand 1");
	tkcmd(top, "pack propagate . 0");
	tkcmd(top, sys->sprint(". configure -width %d -height %d", w, h));

	# Bind directly to display.image (zero 38.7KB offscreen image on Pico W)
	err := tk->putimage(top, ".", display.image, nil);
	if(err != nil){
		sys->fprint(sys->fildes(2), "hbmenu: putimage failed: %s\n", err);
		killpid(wreqpid);
		return;
	}

	menu := MENU_MAIN;
	sel := 0;
	theme := 0;
	btntest := 0;
	applytheme(top, theme, menu, sel);
	tkcmd(top, "update");

	keyc := chan of int;
	kfd := openkbd();
	if(kfd == nil){
		tkcmd(top, ".f.stat configure -text {No /dev/keyboard}");
		tkcmd(top, "update");
		killpid(wreqpid);
		return;
	}
	kpidc := chan of int;
	spawn kbdreader(kfd, keyc, kpidc);
	kbdpid := <-kpidc;

	for(;;){
		ch := <-keyc;
		if(ch < 0)
			break;

		if(btntest){
			if(ch == 'b' || ch == '\t' || ch == 'q' || ch == Keyboard->Esc){
				btntest = 0;
				setstatus(top, "Up/Dn:Move  A/Start:OK");
			} else {
				setstatus(top, "Key: " + keyname(ch) + "  (B=Back)");
			}
			tkcmd(top, "update");
			continue;
		}

		items := curitems(menu);
		nitems := len items;

		case ch {
		Keyboard->Up or 'k' or 'w' =>
			sel = (sel + nitems - 1) % nitems;
			updateitems(top, theme, menu, sel);
			setstatus(top, items[sel]);
		Keyboard->Down or 'j' or 's' =>
			sel = (sel + 1) % nitems;
			updateitems(top, theme, menu, sel);
			setstatus(top, items[sel]);
		Keyboard->Left =>
			if(menu == MENU_GAMES){
				menu = MENU_MAIN;
				sel = 0;
				applytheme(top, theme, menu, sel);
				setstatus(top, "Up/Dn:Move  A/Start:OK");
			} else {
				theme = (theme + len THEMES - 1) % len THEMES;
				applytheme(top, theme, menu, sel);
				setstatus(top, sys->sprint("Theme %d/%d", theme+1, len THEMES));
			}
		Keyboard->Right =>
			if(menu == MENU_MAIN && sel == 0){
				menu = MENU_GAMES;
				sel = 0;
				applytheme(top, theme, menu, sel);
				setstatus(top, "A/Start:Play  Sel:Exit");
			} else {
				theme = (theme + 1) % len THEMES;
				applytheme(top, theme, menu, sel);
				setstatus(top, sys->sprint("Theme %d/%d", theme+1, len THEMES));
			}
		'\t' =>
			if(menu == MENU_GAMES){
				menu = MENU_MAIN;
				sel = 0;
				applytheme(top, theme, menu, sel);
				setstatus(top, "Up/Dn:Move  A/Start:OK");
			} else {
				sel = (sel + 1) % nitems;
				updateitems(top, theme, menu, sel);
				setstatus(top, items[sel]);
			}
		'b' =>
			if(menu == MENU_GAMES){
				menu = MENU_MAIN;
				sel = 0;
				applytheme(top, theme, menu, sel);
				setstatus(top, "Up/Dn:Move  A/Start:OK");
			} else {
				setstatus(top, "Up/Dn:Move  A/Start:OK");
			}
		'\n' or '\r' or 'a' or ' ' =>
			if(menu == MENU_MAIN){
				case sel {
				0 =>
					menu = MENU_GAMES;
					sel = 0;
					applytheme(top, theme, menu, sel);
					setstatus(top, "A/Start:Play  Sel:Exit");
				1 =>
					setstatus(top, sysinfo(w, h));
				2 =>
					if(daytime != nil)
						setstatus(top, shorttime(daytime->time()));
					else
						setstatus(top, "daytime unavailable");
				3 =>
					btntest = 1;
					setstatus(top, "Press any key (B=Back)");
				4 =>
					theme = (theme + 1) % len THEMES;
					applytheme(top, theme, menu, sel);
					setstatus(top, sys->sprint("Theme %d/%d", theme+1, len THEMES));
				5 =>
					setstatus(top, "Bye!");
					tkcmd(top, "update");
					killpid(kbdpid);
					killpid(wreqpid);
					return;
				}
			} else {
				if(sel < len GAME_PATHS){
					# Hand off /dev/keyboard exclusively to the game
					killpid(kbdpid);
					kfd = nil;
					gerr := launchgame(display, GAME_PATHS[sel]);
					# Reclaim /dev/keyboard and force full Tk redraw
					kfd = openkbd();
					if(kfd == nil){
						killpid(wreqpid);
						return;
					}
					spawn kbdreader(kfd, keyc, kpidc);
					kbdpid = <-kpidc;
					tkcmd(top, ". configure -bg #000000");
					tkcmd(top, ".f configure -bg #000000");
					applytheme(top, theme, menu, sel);
					if(gerr != nil)
						setstatus(top, gerr);
					else
						setstatus(top, "A/Start:Play  B:Back");
				} else {
					menu = MENU_MAIN;
					sel = 0;
					applytheme(top, theme, menu, sel);
					setstatus(top, "Up/Dn:Move  A/Start:OK");
				}
			}
		'q' or Keyboard->Esc =>
			killpid(kbdpid);
			killpid(wreqpid);
			return;
		* =>
			setstatus(top, "Key: " + keyname(ch));
		}
		tkcmd(top, "update");
	}

	killpid(kbdpid);
	killpid(wreqpid);
}

curitems(menu: int): array of string
{
	if(menu == MENU_GAMES)
		return GAME_ITEMS;
	return MAIN_ITEMS;
}

launchgame(display: ref Display, path: string): string
{
	mod := load Command path;
	if(mod == nil)
		return sys->sprint("Load err: %r");

	ctxt := ref Draw->Context(display, nil, nil);
	done := chan of int;
	spawn runchild(mod, ctxt, path :: nil, done);
	<-done;
	return nil;
}

runchild(mod: Command, ctxt: ref Draw->Context, args: list of string, done: chan of int)
{
	sys->pctl(Sys->NEWPGRP, nil);
	{
		mod->init(ctxt, args);
	} exception {
	* =>
		;
	}
	done <-= 1;
}

wreqdrain(top: ref Tk->Toplevel, display: ref Display, pidc: chan of int)
{
	pidc <-= sys->pctl(0, nil);
	for(;;){
		req := <-top.wreq;
		if(len req >= 8 && req[0:8] == "!reshape")
			tk->putimage(top, ".", display.image, nil);
	}
}

openkbd(): ref Sys->FD
{
	fd := sys->open("/dev/keyboard", Sys->OREAD);
	if(fd == nil)
		fd = sys->open("/mnt/term/dev/keyboard", Sys->OREAD);
	if(fd == nil)
		fd = sys->open("/dev/cons", Sys->OREAD);
	return fd;
}

kbdreader(fd: ref Sys->FD, keyc, pidc: chan of int)
{
	pidc <-= sys->pctl(0, nil);
	buf := array[32] of byte;
	i := 0;
	for(;;){
		n := sys->read(fd, buf[i:], len buf - i);
		if(n <= 0){
			keyc <-= -1;
			return;
		}
		i += n;
		while(i > 0 && (nutf := sys->utfbytes(buf, i)) > 0){
			s := string buf[0:nutf];
			keyc <-= int s[0];
			buf[0:] = buf[nutf:i];
			i -= nutf;
		}
	}
}

applytheme(top: ref Tk->Toplevel, theme, menu, sel: int)
{
	th := THEMES[theme];
	hdr := "HOUSEBOY MENU";
	if(menu == MENU_GAMES)
		hdr = "HOUSEBOY / GAMES";
	tkcmd(top, ". configure -bg " + th[0]);
	tkcmd(top, ".f configure -bg " + th[0]);
	tkcmd(top, ".f.list configure -bg " + th[0]);
	tkcmd(top, ".f.hdr configure -text " + tk->quote(hdr) + " -bg " + th[2] + " -fg " + th[3]);
	tkcmd(top, ".f.stat configure -bg " + th[6] + " -fg " + th[7]);
	updateitems(top, theme, menu, sel);
}

updateitems(top: ref Tk->Toplevel, theme, menu, sel: int)
{
	th := THEMES[theme];
	items := curitems(menu);
	for(i := 0; i < MAXITEMS; i++){
		if(i < len items){
			if(i == sel){
				tkcmd(top, sys->sprint(".f.list.i%d configure -text {> %s} -bg %s -fg %s",
					i, items[i], th[4], th[5]));
			} else {
				tkcmd(top, sys->sprint(".f.list.i%d configure -text {  %s} -bg %s -fg %s",
					i, items[i], th[0], th[1]));
			}
		} else {
			tkcmd(top, sys->sprint(".f.list.i%d configure -text {} -bg %s -fg %s",
				i, th[0], th[1]));
		}
	}
}

setstatus(top: ref Tk->Toplevel, msg: string)
{
	tkcmd(top, ".f.stat configure -text " + tk->quote(msg));
}

sysinfo(w, h: int): string
{
	name := readfirst("/dev/sysname");
	if(name == "")
		name = "inferno";
	return sys->sprint("%s %dx%d", name, w, h);
}

readfirst(path: string): string
{
	fd := sys->open(path, Sys->OREAD);
	if(fd == nil)
		return "";
	b := array[64] of byte;
	n := sys->read(fd, b, len b);
	if(n <= 0)
		return "";
	s := string b[0:n];
	while(len s > 0 && (s[len s - 1] == '\n' || s[len s - 1] == '\r'))
		s = s[0:len s - 1];
	return s;
}

shorttime(t: string): string
{
	if(len t >= 19)
		return t[4:19];
	return t;
}

keyname(ch: int): string
{
	case ch {
	Keyboard->Up =>		return "UP";
	Keyboard->Down =>	return "DOWN";
	Keyboard->Left =>	return "LEFT";
	Keyboard->Right =>	return "RIGHT";
	'\n' or '\r' =>		return "START";
	'\t' =>			return "SELECT";
	'a' =>			return "A";
	'b' =>			return "B";
	Keyboard->Esc =>	return "ESC";
	* =>
		if(ch >= 16r20 && ch < 16r7f)
			return sys->sprint("'%c'", ch);
		return sys->sprint("0x%x", ch);
	}
}

killpid(pid: int)
{
	if(pid <= 0)
		return;
	fd := sys->open(sys->sprint("/prog/%d/ctl", pid), Sys->OWRITE);
	if(fd != nil)
		sys->fprint(fd, "kill");
}

tkcmd(top: ref Tk->Toplevel, cmd: string)
{
	e := tk->cmd(top, cmd);
	if(len e > 0 && e[0] == '!')
		sys->fprint(sys->fildes(2), "hbmenu: tk %q -> %s\n", cmd, e);
}
