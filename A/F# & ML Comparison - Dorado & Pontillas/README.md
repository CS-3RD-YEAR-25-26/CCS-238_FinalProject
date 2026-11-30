# Standard ML and F# Companion Programs

CCS 238 comparative programming languages project by Louise Marielle V. Dorado and Steven Ken E. Pontillas.

Three small problems are implemented in both languages. Each program runs independently with a built-in dataset and prints its results in the terminal.

The Geometric Shape Calculator (`01_shapes.sml` and `01_shapes.fsx`) uses variant types, pattern matching, map and fold to calculate the areas of a circle, a rectangle and a triangle. The sample areas are 78.5398, 24.0000 and 12.0000, for a total of 114.5398.

The Bank Account System (`02_bank_account.sml` and `02_bank_account.fsx`) demonstrates deposits, withdrawals and account fees. The SML version uses an abstract module. The F# version uses classes, inheritance and an interface. The sample savings balance goes from 1000 to 1500, then stays at 1200 for the last three steps. The separate savings and current account withdrawal examples leave balances of 700 and 690, respectively.

Customer Records Processing (`03_customer_records.sml` and `03_customer_records.fsx`) filters records, counts missing emails, totals purchases and demonstrates validation exceptions. The sample has four customers, two missing emails and 8000 in total purchases. Ben and David meet the 2000 threshold and have 5700 in purchases between them. The final example rejects an empty name.

## Requirements

All six programs were tested with SML/NJ 110.99.8 (32-bit) and .NET SDK 8.0.200 with F# Interactive 12.8.200.0 for F# 8.0. The Standard ML programs require [SML/NJ](https://www.smlnj.org/) and the F# programs require the [.NET SDK](https://dotnet.microsoft.com/download).

## Run Standard ML

Open a terminal in this repository folder, start SML/NJ with `sml`, and enter these commands separately.

```sml
use "standard-ml/01_shapes.sml";
use "standard-ml/02_bank_account.sml";
use "standard-ml/03_customer_records.sml";
```

If `sml` is unavailable on PATH, start the installed `sml.bat` using its full path. SML/NJ displays inferred types and module signatures alongside program output. Check compiler diagnostics when running a file.

## Run F#

From the repository folder, execute each script separately.

```powershell
dotnet fsi --exec ./fsharp/01_shapes.fsx
dotnet fsi --exec ./fsharp/02_bank_account.fsx
dotnet fsi --exec ./fsharp/03_customer_records.fsx
```

## Input rules

Shape dimensions may be zero. Negative and non-finite dimensions raise `InvalidDimension`. Extremely large finite dimensions may still overflow the area calculation.

Accounts use whole 32-bit integer units. Initial balances must be nonnegative and transaction amounts positive. Savings withdrawals are free. Current account withdrawals cost 10 additional units. Rejected transactions preserve the balance, including when an addition would overflow.

Customer IDs must be positive, names nonblank and purchases nonnegative. Emails are optional, but supplying a blank email is invalid. Filtering includes purchases equal to the threshold. Totals raise an exception on 32-bit overflow. Text comparisons were checked with ASCII inputs. The example accepts any nonblank email and allows duplicate IDs.
