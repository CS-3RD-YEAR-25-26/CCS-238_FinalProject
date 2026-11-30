{ Program 4 (Pascal): prime table and labeled debug output }

{$mode iso}
{$R+}
program CompileTime(output);

const
  Limit = 50;

var
  composite: array[2..Limit] of boolean;
  i, j, count: integer;
  x, y: integer;

begin
  for i := 2 to Limit do composite[i] := false;
  for i := 2 to Limit do                 { sieve of Eratosthenes, at run time }
    if not composite[i] then begin
      j := i * i;
      while j <= Limit do begin
        composite[j] := true;
        j := j + i
      end
    end;
  count := 0;
  write('primes <= ', Limit:1, ':');
  for i := 2 to Limit do                 { print the primes found }
    if not composite[i] then begin
      write(' ', i:1);
      count := count + 1
    end;
  writeln;
  writeln('count = ', count:1, '   (computed at run time)');
  writeln;

  x := 3; y := 4;                        { labels are typed by hand }
  writeln('x * y + 1 = ', x * y + 1:1);
  writeln('(x + y) div 2 = ', (x + y) div 2:1);
  writeln('x * x + y * y = ', x * x + y * y:1)
end.
