module Shapes =
    type Shape =
        | Circle of radius: float
        | Rectangle of width: float * height: float
        | Triangle of baseLength: float * height: float
    exception InvalidDimension
    // Zero is a valid dimension.
    let dimension x =
        if System.Double.IsFinite x && x >= 0.0 then x
        else raise InvalidDimension
    let area shape =
        match shape with
        | Circle radius ->
            let validRadius = dimension radius
            System.Math.PI * validRadius * validRadius
        | Rectangle (width, height) -> dimension width * dimension height
        | Triangle (baseLength, height) -> dimension baseLength * dimension height / 2.0
    let name shape =
        match shape with
        | Circle _ -> "Circle"
        | Rectangle _ -> "Rectangle"
        | Triangle _ -> "Triangle"
    let shapes = [Circle 5.0; Rectangle (4.0, 6.0); Triangle (3.0, 8.0)]
    let areas = shapes |> List.map area
    let total values = values |> List.fold (fun sum value -> sum + value) 0.0
    let format (value: float) = value.ToString("F4", System.Globalization.CultureInfo.InvariantCulture)
    let demo () =
        List.zip shapes areas
        |> List.iter (fun (shape, value) -> printfn "%s area: %s" (name shape) (format value))
        printfn "Total area: %s" (total areas |> format)
Shapes.demo ()
