/*
 * Literal tokens decoded (Gcon's Go reference's internal/lit): strings and
 * csets, exactly as icont decodes them (getstring in src/common/yylex.h,
 * the table in src/h/esctab.h); numbers. A string or cset is its bytes,
 * as in Icon 9.5.
 */
#ifndef ICON95_LIT_H
#define ICON95_LIT_H

#include "util.h"

/* An error decoding a literal: its message may quote the token, NUL
 * bytes and all, so it has a length. Functions return NULL for none. */
typedef struct LitError {
	char *msg;
	size_t len;
} LitError;

/* lit_string decodes a string or cset literal token (quotes included;
 * into *out (malloc'd, n bytes in *outn). A cset literal is 9.5's: its
 * members are the bytes of its text, decoded as a string's ("..", as in
 * 9.5, is the member "."). */
LitError *lit_string(const char *tok, size_t n, char **out, size_t *outn);

/* A numeric literal: an integer (in i, or big if beyond int64) or a
 * real. */
typedef struct LitNumber {
	int64_t i;
	BigNat big;
	bool isbig;
	double real;
	bool isreal;
} LitNumber;

LitError *lit_number(const char *tok, size_t n, LitNumber *out);

#endif
