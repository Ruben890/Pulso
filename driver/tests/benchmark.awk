# Internal SDL batch timing in microseconds. Allow scheduling noise on shared runners.
BEGIN {
  split("1 2 4 6 8 16", pads)
  split("125 250 500 1000", rates)
  for (p in pads) for (h in rates) expected[pads[p], rates[h]] = 1
}
/^SDL3 batch / {
  key = $3 SUBSEP $5
  if (!(key in expected) || seen[key]++ || $7 != 500 || $11 != "median" || $13 != "p95" ||
      $15 != "p99" || $19 != "reports_s" || $23 != "peak_RSS_bytes") bad = 1
  for (i = 12; i <= 24; i += 2) if ($i !~ /^[0-9]+([.][0-9]+)?$/) bad = 1
  if ($12 <= 0 || $12 > $14 || $14 > $16 || $14 > 5000 || $16 > 20000 ||
      $20 < $3 * $5 * 0.65 || $24 > 268435456) bad = 1
  if (bad) { print "Invalid measurement or budget exceeded", $0; exit 1 }
}
END {
  for (key in expected) if (seen[key] != 1) bad = 1
  if (bad) exit 1
  print "24 SDL batches within budget"
}
