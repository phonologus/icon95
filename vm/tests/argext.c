/*
 * argext: C functions that use icall.h's ArgExternal, which did not
 * compile in Icon 9.5's header (it read a field named funclist), for
 * tests/cfuncs.sh.
 */
#include <string.h>

#include "icall.h"

static int tname(int argc, descriptor argv[]) {
	(void)argc;
	RetConstString("tagged");
}

static funclist tfuncs = {NULL, NULL, tname, NULL};

int argextnew(int argc, descriptor argv[])	/*: make a tagged external */
{
	(void)argc;
	RetExternal(alcexternal(0, &tfuncs, NULL));
}

int argextcheck(int argc, descriptor argv[])	/*: check a tagged external */
{
	ArgExternal(1, &tfuncs);
	RetInteger(1);
}
