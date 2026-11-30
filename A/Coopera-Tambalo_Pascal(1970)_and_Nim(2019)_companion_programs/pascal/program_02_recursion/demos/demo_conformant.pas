{ Demo 2a (Pascal): ISO conformant array parameter }

{$mode iso}
program DemoConformant(output);
type
  TSmall = array[1..3] of integer;
  TLarge = array[1..6] of integer;
var
  s: TSmall;
  g: TLarge;

function Sum(var a: array[lo..hi: integer] of integer): integer;   { accepts any array length }
var i, total: integer;
begin
  total := 0;
  for i := lo to hi do total := total + a[i];
  Sum := total
end;

begin
  s[1] := 1; s[2] := 2; s[3] := 3;
  g[1] := 1; g[2] := 2; g[3] := 3; g[4] := 4; g[5] := 5; g[6] := 6;
  writeln(Sum(s), Sum(g))   { one procedure, two different lengths }
end.
