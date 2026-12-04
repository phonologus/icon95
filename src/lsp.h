/*
 * The language server (icon95 lsp): icontools' iconls (internal/lsp) on
 * icon95's C front end, with icon95's infrastructure (the root's library is
 * searched for linked and included files) (lsp.c).
 */
#ifndef ICON95_LSP_H
#define ICON95_LSP_H

/* lsp_main is the icon95 lsp command (argv[0] is "lsp"):
 *
 *	icon95 lsp [-log file] [-docs dir]   serve LSP on standard input and output
 *	icon95 lsp fetch-docs [-dir dir]      fetch the Icon reference pages
 *
 * It returns the exit status. */
int lsp_main(int argc, char **argv);

#endif
