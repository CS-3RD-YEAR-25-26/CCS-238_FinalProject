{ Program 1 (Pascal): score validation with subrange and enum types }

{$mode iso}

{$R+}

program Validation(input, output);

const
  MaxScore = 100;

type
  TScore = 0..MaxScore;   { only 0..100 can be stored }

  TBand = (Failing, Passing, Merit, Distinction);   { four named bands }

  TStatus = (Valid, NotInteger, OutOfRange);   { result of parsing }

var
  raw: integer;
  status: TStatus;
  score: TScore;
  lineNo: integer;

function BandOf(s: TScore): TBand;   { choose a band for the score }
begin
  if s >= 95 then BandOf := Distinction
  else if s >= 85 then BandOf := Merit
  else if s >= 75 then BandOf := Passing
  else BandOf := Failing
end;

procedure WriteBand(b: TBand);   { enum -> text; ISO cannot print it directly }
begin
  case b of
    Failing:     write('Failing');
    Passing:     write('Passing');
    Merit:       write('Merit');
    Distinction: write('Distinction')
  end
end;

procedure ReadScore(var value: integer; var st: TStatus);   { parse one line by hand }
var
  ch: char;
  negative, sawDigit, bad, tooBig: boolean;
begin
  value := 0; negative := false; sawDigit := false;
  bad := false; tooBig := false;
  write('"');

  while (not eoln) and (input^ = ' ') do begin   { skip leading spaces }
    read(ch); write(ch)
  end;
  if (not eoln) and (input^ = '-') then begin    { handle a minus sign }
    read(ch); write(ch); negative := true
  end;
  while not eoln do begin                       { read the digits }
    read(ch); write(ch);
    if (ch >= '0') and (ch <= '9') and not bad then begin
      sawDigit := true;

      if value <= 9999 then                     { guard against overflow }
        value := value * 10 + (ord(ch) - ord('0'))
      else
        tooBig := true
    end
    else if ch <> ' ' then
      bad := true
  end;
  readln;                                       { consume the end of line }
  write('"');
  if negative then value := -value;
  if bad or not sawDigit then st := NotInteger
  else if tooBig or (value < 0) or (value > MaxScore) then st := OutOfRange
  else st := Valid
end;

begin
  lineNo := 0;
  while not eof do begin                        { one line at a time until EOF }
    lineNo := lineNo + 1;
    write(lineNo:2, '  ');
    ReadScore(raw, status);                     { text -> number + status }
    case status of
      Valid:
        begin
          score := raw;
          write('  score ', score:3, ' -> ');
          WriteBand(BandOf(score));
          writeln
        end;
      NotInteger: writeln('  rejected: not an integer');
      OutOfRange: writeln('  rejected: outside 0..100')
    end
  end
end.
