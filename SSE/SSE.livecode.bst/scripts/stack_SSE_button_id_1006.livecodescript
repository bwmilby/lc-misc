Script "stack_SSE_button_id_1006"

/*
# Name: button "Open Stack" of card id 1002 of stack "SSE"
# ID:   button id 1006 of card id 1002 of stack "SSE"
# Hash: k897e4eWfNp0Utlh+oR2Sg==
*/


on mouseUp
   local tFile
   answer file "Select stack to open"
   if it is not empty then
      put it into tFile
      put tFile into field "Stack"
      set the arraydata of widget "StackTree" to empty
      send "LoadStack" to me in 0 milliseconds
   end if
end mouseUp
