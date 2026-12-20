{ Demo 2b (Pascal): array type mismatch without conformant arrays }

{$mode iso}
program DemoTypeMismatch(output);
type
  TSmall = array[1..3] of integer;
  TLarge = array[1..6] of integer;
var
  s: TSmall;

function Sum(var a: TLarge): integer;   { accepts TLarge only }
var i, total: integer;
begin
  total := 0;
  for i := 1 to 6 do total := total + a[i];
  Sum := total
end;

begin
  s[1] := 1; s[2] := 2; s[3] := 3;
  writeln(Sum(s))   { error: s is TSmall, not TLarge }
end.
