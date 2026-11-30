{ Demo 1a (Pascal): out-of-range value without a manual check }

{$mode iso}
program DemoRuntimeRange(input, output);
type
  TScore = 0..100;
var
  raw: integer;
  score: TScore;
begin
  read(raw);        { number known only at run time }
  score := raw;     { -Cr traps > 100; without -Cr it is stored silently }

  writeln('stored score = ', score)
end.
