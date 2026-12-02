module Calculator exposing (calculate, main)

import Browser -- Import libraries
import Html exposing (Html, button, div, input, text)
import Html.Attributes exposing (placeholder, value)
import Html.Events exposing (onClick, onInput)

type Op -- Calculator Operations
    = Add
    | Subtract
    | Multiply
    | Divide

type alias Model =
    { left : String -- contents of the first input box
    , right : String -- contents of the second input box
    , result : String -- text shown in the result line
    }
    
-- calculate: takes an operation and two input strings and returns the result as a string or a msg
calculate : Op -> String -> String -> String 
calculate op leftText rightText =
    case ( String.toFloat leftText, String.toFloat rightText ) of
        ( Just a, Just b ) -> -- Both inputs are valid numbers: perform the operation
            case op of
                Add ->
                    String.fromFloat (a + b)

                Subtract ->
                    String.fromFloat (a - b)

                Multiply ->
                    String.fromFloat (a * b)

                -- Division: guard against dividing by zero
                Divide ->
                    if b == 0 then
                        "Cannot divide by zero"

                    else
                        String.fromFloat (a / b)
        _ ->
            "Please enter two numbers"

type Msg 
    = LeftChanged String 
    | RightChanged String --   LeftChanged / RightChanged: the user typed in an input box
    | Calculate Op        --   Calculate: the user clicked an operator button

update : Msg -> Model -> Model -- Receives a message and the current model, and returns a new model
update msg model =
    case msg of
        LeftChanged newValue -> -- Store what the user typed in the first box
            { model | left = newValue }
        RightChanged newValue -> -- Store what the user typed in the second box
            { model | right = newValue }
        Calculate op -> -- Run the chosen operation and save its result
            { model | result = calculate op model.left model.right }


-- ------------------------------------------------------------
-- View
-- ------------------------------------------------------------
-- Describes the page for a given model: two input boxes, four
-- operator buttons, and a line displaying the result. It is
-- re-rendered automatically whenever the model changes.
 

view : Model -> Html Msg
view model =
    div []
        [             -- Input boxes (value is tied to the model, so Elm controls them)
          input [ placeholder "First number", value model.left, onInput LeftChanged ] []
        , input [ placeholder "Second number", value model.right, onInput RightChanged ] []
        , div []      -- Operator buttons: each sends a Calculate message when clicked
            [ button [ onClick (Calculate Add) ] [ text "+" ]
            , button [ onClick (Calculate Subtract) ] [ text "-" ]
            , button [ onClick (Calculate Multiply) ] [ text "×" ]
            , button [ onClick (Calculate Divide) ] [ text "÷" ]
            ]
        , div [] [ text ("Result: " ++ model.result) ]   -- Displays the most recent result (or error message)
        ] 

main : Program () Model Msg
main =
    Browser.sandbox
        { init = { left = "", right = "", result = "" }  -- init: the starting state (all fields empty)
        , update = update                                -- update: how state changes
        , view = view                                    -- view: how state is displayed
        }

