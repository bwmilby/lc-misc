Script "stack_SSE_button_id_1010"

/*
# Name: button "Do" of card id 1002 of stack "SSE"
# ID:   button id 1010 of card id 1002 of stack "SSE"
# Hash: uly+rwrrcTFnA1FteR78qg==
*/


on mouseUp pButtonNumber
   _log field "Command" of this card
   do field "Command" of this card
   if the result is not empty then
      _log "Result:" && the result
   end if
end mouseUp
