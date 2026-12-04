/*
 * icon95 vet: as Go's vet, it reports what is almost certainly a mistake
 * (Gcon's design/design.md, "gcon vet"). The first checks find code that fails
 * at run time:
 *
 *   - a field reference x.name where no record has a field name
 *     (run-time error 207);
 *   - a numeric comparison with a literal that is not a number (102);
 *   - a call of a local or static that shadows a procedure, record
 *     constructor or built-in function and is never assigned (106);
 *   - string invocation ("name"(...)) of a procedure or record the
 *     linker discards, not being reached from main or declared
 *     invocable (106);
 *   - a link declaration whose file is the program's own main file, so
 *     that nothing is linked.
 *
 * The checks of the whole program
 * (fields, string invocation) are made only for a complete program
 * that declares main.
 */
#ifndef ICON95_VET_H
#define ICON95_VET_H

#include "sema.h"

typedef struct VetFinding {
	SemaFile *file;
	size_t offset, end; /* byte span in file->syn */
	char *msg;
	bool doc; /* a doc comment's warning (doccomment.h), which does not
		     * change vet's exit status */
} VetFinding;
typedef VEC(VetFinding) VetFindings;

/* How a link declaration's file resolved, as the caller's linker sees
 * it: VetLinkSelf, to the program's own main file (already part of the
 * program, so nothing is linked, as in icont); VetLinkMissing, to no
 * reports a missing file itself). */
typedef enum VetLinkKind { VetLinkOther, VetLinkSelf, VetLinkMissing } VetLinkKind;
typedef VetLinkKind VetLink(void *ctx, SemaInfo *from, Token *name);

typedef struct VetOptions {
	VetLink *link; /* how link declarations resolved; NULL if not known */
	void *linkctx;
} VetOptions;

/* VetResolver returns the resolution of a file of the program; vet
 * asks for files other than the one it checks only when it needs to
 * know which procedures the linker keeps. */
typedef SemaInfo *VetResolver(void *ctx, SemaFile *f);

/* vet_file appends the findings in file f (resolved as info) of
 * program p to out, in source order. */
void vet_file(Program *p, SemaInfo *info, VetResolver *resolve, void *ctx, VetOptions opts, VetFindings *out);

#endif
