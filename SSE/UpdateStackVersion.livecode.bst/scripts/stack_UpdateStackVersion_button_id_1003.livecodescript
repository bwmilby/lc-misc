Script "stack_UpdateStackVersion_button_id_1003"

/*
# Name: button "Get Stack" of card id 1002 of stack "UpdateStackVersion"
# ID:   button id 1003 of card id 1002 of stack "UpdateStackVersion"
# Hash: HWviHdZEu6NrLQLLxuLI6Q==
*/


on mouseup
   local tStack, tData
   answer file "Select stack"
   put it into tStack
   put tStack into field "fldStackPath"
   lock messages
   open tStack
   unlock messages
   put url ("binfile:" & tStack) into tData
   put (char 1 to 8 of tData) into tData
   put tData into field "fldStackFileVersion" of cd 1 of stack "UpdateStackVersion"
   put the minStackFileVersion of stack tStack into tData
   put tData into field "fldMinStackFileVersion" of cd 1 of stack "UpdateStackVersion"
end mouseup
