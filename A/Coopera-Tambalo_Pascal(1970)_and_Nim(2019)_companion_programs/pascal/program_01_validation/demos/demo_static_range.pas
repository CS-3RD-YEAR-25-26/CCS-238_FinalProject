{ Demo 1b (Pascal): out-of-range constant rejected at compile time }

{$mode iso}
program DemoStaticRange(output);
type
  TScore = 0..100;
var
  score: TScore;
begin
  score := 101;   { compiler can evaluate this, so it rejects it }
  writeln(score)
end.
