Script "stack_DEV_TOOLS_field_id_2000"

/*
# Name: field "clean put" of card "development tools" of stack "DEV TOOLS"
# ID:   field id 2000 of card id 1002 of stack "DEV TOOLS"
# Hash: s2YruxwwWxxkHGnSjIB0Eg==
*/


on mouseUp
     local tChar1, tChar2, tID, tCurrentLine, tStatement, tFoundWord, tNumOfWordsTotal
     local tEndWord, tTotalWordCount, tScriptEditor, tControlID, tStackName, tControlName, tControlType, tCardName
     
     set the caseSensitive to true
     
     put hilitedLine of me into tCurrentLine
     put line tCurrentLine of me into tCurrentLine
     
     if tCurrentLine is empty then exit mouseUp
     if word 1 of tCurrentLine <> "line" then exit mouseUp
     
     --GET THE CONTROL
     put wordOffset("CONTROL:",tCurrentLine) into tFoundWord
     put wordOffset("CARD:",tCurrentLine) into tEndWord
     if tFoundWord > 0 then
          put word (tFoundWord + 1) to (tEndWord - 1) of tCurrentLine into tControlID
          put word 1 of the name of tControlID into tControlType
          put the short name of tControlID into tControlName
     end if
     
     --GET THE CARD
     put wordOffset("CARD:",tCurrentLine) into tFoundWord
     if tFoundWord > 0 then
          put wordOffset("STACK:",tCurrentLine) into tEndWord
          put word (tFoundWord+1) to (tEndWord - 1) of tCurrentLine into tCardName
     end if
     
     --GET THE STACK
     put wordOffset("STACK:",tCurrentLine) into tFoundWord
     put the num of words of tCurrentLine into tTotalWordCount
     put word (tFoundWord+1) to tTotalWordCount of tCurrentLine into tStackName
     
     switch
          case tControlID is not empty
               --EDIT SCRIPT OF CONTROL
               put "edit the script of" && tControlID into tStatement
               break
               
          case tCardName is not empty
               --EDIT SCRIPT OF CONTROL
               put "edit the script of card" && tCardName && "of stack" && quote & tStackName & quote into tStatement
               exit switch
               break
               
          default
               --EDIT SCRIPT OF CONTROL
               put "edit the script of stack" && quote & tStackName & quote into tStatement
               break
     end switch
     
     put lf & "wait 20 milliseconds with messages" after tStatement
     
     --HILIGHT LINE OF CODE
     put lf & "set the backgroundColor of line" && word 2 of tCurrentLine && "of fld" && quote & "script" & quote && "of group" && quote & "Editor" & \
           quote && "of card" && quote & "main" & quote && "of stack" && quote & "revNewScriptEditor 1" & quote && "to" && "100,100,0" after tStatement
     
     --SELECT AFTER LINE (NEEDED TO AUTO SCROLL TO OFFENDING LINE)
     put lf & "select after line" && word 2 of tCurrentLine && "of fld" && quote & "script" & quote && "of group" && quote & "Editor" & quote &&\
           "of card" && quote & "main" & quote && "of stack" && quote & "revNewScriptEditor 1" & quote after tStatement
     
     put tStatement & lf after message box
     do (tStatement)
end mouseUp
