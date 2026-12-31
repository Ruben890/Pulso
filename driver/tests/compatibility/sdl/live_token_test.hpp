#pragma once
#include "dto/live_paths.hpp"

static_assert(live::validToken("01234567-89AB-CDEF-0123-456789ABCDEF"));
static_assert(!live::validToken("01234567-89AB-CDEF-0123-456789ABCDE"));
static_assert(!live::validToken("01234567-89AB-CDEF-0123-456789ABCDEF0"));
static_assert(!live::validToken("01234567-89AB-CDEF-0123-456789ABCDE/"));
static_assert(!live::validToken("01234567-89AB-CDEF-0123-456789ABCDEa"));
static_assert(!live::validToken("01234567-89AB-CDEF-0123-456789ABCDEG"));
