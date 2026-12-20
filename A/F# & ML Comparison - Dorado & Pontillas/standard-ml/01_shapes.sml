structure Shapes =
struct
  datatype shape = Circle of real
                 | Rectangle of real * real
                 | Triangle of real * real
  exception InvalidDimension
  (* Zero is a valid dimension. *)
  fun dimension x =
    if Real.isFinite x andalso x >= 0.0 then x else raise InvalidDimension
  fun area (Circle radius) =
        let val validRadius = dimension radius
        in Math.pi * validRadius * validRadius end
    | area (Rectangle (width, height)) = dimension width * dimension height
    | area (Triangle (base, height)) = dimension base * dimension height / 2.0
  fun name (Circle _) = "Circle"
    | name (Rectangle _) = "Rectangle"
    | name (Triangle _) = "Triangle"
  val shapes = [Circle 5.0, Rectangle (4.0, 6.0), Triangle (3.0, 8.0)]
  val areas = List.map area shapes
  fun total values = List.foldl (fn (value, sum) => sum + value) 0.0 values
  fun format value = Real.fmt (StringCvt.FIX (SOME 4)) value
  fun demo () =
    (ListPair.app (fn (shape, value) =>
       print (name shape ^ " area: " ^ format value ^ "\n")) (shapes, areas);
     print ("Total area: " ^ format (total areas) ^ "\n"))
end
val _ = Shapes.demo ();
