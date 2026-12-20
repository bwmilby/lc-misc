Script "stack_SSE_widget_id_1003"

/*
# Name: widget "StackTree" of card id 1002 of stack "SSE"
# ID:   widget id 1003 of card id 1002 of stack "SSE"
# Hash: 62vS1ZcoKXVnEjbDwZ6QTQ==
*/


-- Sent when an element is hilited
-- Use the hilitedElement property to get a comma-delimited list of
-- keys in the underlying array
on hiliteChanged
   local tElement, tStackLongId, tId, tGetScript
   put the hilitedElement of the target into tElement
   clearScript
   set the itemDelimiter to comma
   logElement tElement
   put getStackLongId(item 1 of tElement) into tStackLongId
   if the number of items in tElement is 1 then
      setObject tStackLongId
      setValue "stack"
      getScript tStackLongId
   else if item -1 of tElement is a number then
      put item -1 of tElement into tId
      put true into tGetScript
   else if item -2 of tElement is a number then
      put item -2 of tElement into tId
      put false into tGetScript
   else if item -3 of tElement is a number then
      put item -3 of tElement into tId
      put false into tGetScript
   else if item -4 of tElement is a number then
      put item -4 of tElement into tId
      put false into tGetScript
   else
      setObject tStackLongId
   end if
   if tId is a number then
      if there is a control id tId of tStackLongId then
         setObject the long id of control id tId of tStackLongId
         _log the long name of control id tId of tStackLongId
         if tGetScript then
            getScript the long id of control id tId of tStackLongId
         end if
      else if there is a card id tId of tStackLongId then
         setObject the long id of card id tId of tStackLongId
         _log the long name of card id tId of tStackLongId
         if tGetScript then
            getScript the long id of card id tId of tStackLongId
         end if
      else if there is a bkgnd id tId of tStackLongId then
         setObject the long id of bkgnd id tId of tStackLongId
         _log the long name of bkgnd id tId of tStackLongId
         if tGetScript then
            getScript the long id of bkgnd id tId of tStackLongId
         end if
      end if
   end if
end hiliteChanged
