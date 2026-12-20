Script "stack_UpdateStackVersion_button_id_1009"

/*
# Name: button "SaveAs Version 7" of card id 1002 of stack "UpdateStackVersion"
# ID:   button id 1009 of card id 1002 of stack "UpdateStackVersion"
# Hash: mkXPPIY6qKgrGIWBzf40rg==
*/


on mouseup
   local tStack
   put field "fldStackPath" of cd 1 of stack "UpdateStackVersion" into tStack
   lock messages
   save stack tStack with format 7.0
   unlock messages
end mouseup
