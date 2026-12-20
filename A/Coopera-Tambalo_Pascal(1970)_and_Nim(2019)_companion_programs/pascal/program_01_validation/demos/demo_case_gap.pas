{ Demo 1c (Pascal): case statement with a missing enum value }

{$mode iso}
program DemoCaseGap(output);
type
  TBand = (Failing, Passing, Merit, Distinction);
var
  b: TBand;
begin
  for b := Failing to Distinction do begin   { visit every enum value }
    case b of
      Failing: writeln('Failing');
      Passing: writeln('Passing');
      Merit:   writeln('Merit')            { Distinction is missing }
    end
  end;
  writeln('loop finished')
end.
