module TempConv exposing (main)

-- Libraries used 
import Browser
import Html exposing (Html, div, input, text)
import Html.Attributes exposing (placeholder, value)
import Html.Events exposing (onInput)

-- kelvin: Celsius -> Kelvin
kelvin : Float -> Float
kelvin c =
    c + 273.15

-- Celsius -> Fahrenheit
fahrenheit : Float -> Float
fahrenheit c =
    32 + c * 9 / 5

parse : String -> Maybe Float -- parse: turns the text from the box into a temperature, if it is valid.
parse s =
    String.toFloat s -- String.toFloat returns `Nothing` if the text is not a number.
        |> Maybe.andThen
            (\c ->
                if c < -273.15 then -- Reject anything below absolute zero (-273.15 °C), which is physicaly impossible
                    Nothing

                else
                    Just c
            )

result : String -> String -- result: builds the text shown under the input box.
result s =
    case parse s of
        Just c ->
            String.fromFloat c
                ++ " °C -> "
                ++ String.fromFloat (kelvin c)
                ++ " K | "
                ++ String.fromFloat (fahrenheit c)
                ++ " °F"

        -- Invalid input (not a number, or below absolute zero).
        Nothing ->
            "Enter a number of at least -273.15"

-- view: describes what the page looks like for the current text `s`.
-- `Html String` means the page can send messages that are Strings.
view : String -> Html String 
view s =
      div []
        [ input [ placeholder "Temperature in °C", value s, onInput identity ] []
        , div [] [ text (result s) ]  -- A line of text below the box that shows the conversion result.
        ]

main : Program () String String -- main: the entry point of the program.
main =
    Browser.sandbox { init = "", update = \s _ -> s, view = view }  -- Browser.sandbox is the simplest way to build an Elm app.