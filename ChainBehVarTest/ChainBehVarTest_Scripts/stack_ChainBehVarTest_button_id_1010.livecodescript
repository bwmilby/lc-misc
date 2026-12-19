Script "stack_ChainBehVarTest_button_id_1010"

/*
# Name: button "Behavior3" of card id 1002 of stack "ChainBehVarTest"
# ID: button id 1010 of card id 1002 of stack "ChainBehVarTest"
*/


local sBehavior3Var

on mouseUp pMouseButton
   put "=====" & lf before field "results"
   put "this me:" && the abbrev name of this me & lf before field "results"
   put "mouseUp:" && the abbrev name of me & lf before field "results"
end mouseUp

on mouseEnter
   put "=====" & lf before field "results"
   put "sBehavior3Var is" && sBehavior3Var & lf before field "results"
   put "mouseEnter:" && the abbrev name of me & lf before field "results"
end mouseEnter

on setBehavior3Var pValue
   put "=====" & lf before field "results"
   put "sBehavior3Var was" && sBehavior3Var & lf before field "results"
   put pValue into sBehavior3Var
   put "sBehavior3Var is" && sBehavior3Var & lf before field "results"
end setBehavior3Var

function getBehavior3Var
   return sBehavior3Var
end getBehavior3Var

command passTest pPassTo
   put "passTest top" && the short name of this me & lf before field "results"
   if pPassTo is not empty and the short name of this me is not pPassTo then
      pass passTest
   end if
   if the behavior of this me is not empty then
      passTest the short name of the behavior of this me
   end if
   put "passTest end" && the short name of this me & lf before field "results"
end passTest
