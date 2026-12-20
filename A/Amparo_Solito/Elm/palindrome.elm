module Main exposing (main, check)

-- Libraries used by this program.
import Browser
import Html exposing (Html, div, input, text)
import Html.Attributes exposing (placeholder, value)
import Html.Events exposing (onInput)

check : String -> String -- check: takes the user's text and returns a message about it.
check s =
    let 
        chars =
            s |> String.toList |> List.filter Char.isAlphaNum |> List.map Char.toLower
    in
    if String.isEmpty s then -- The cases are checked in order, and the first true one decides the result.
        "No input"

    else if List.isEmpty chars then -- The text had characters, but none were letters or digits. 
        "No letters or digits found"

    else if chars == List.reverse chars then -- == compares the two lists element by element.
        "A palindrome"

    else
        "Not a palindrome"

view : String -> Html String -- view: describes what the page looks like for the current text `s`.
view s =
    div []
        [ input [ placeholder "Enter text", value s, onInput identity ] []
        , div [] [ text (check s) ]]

main : Program () String String -- main: the entry point of the program.
main =
    Browser.sandbox { init = "", update = \s _ -> s, view = view }
