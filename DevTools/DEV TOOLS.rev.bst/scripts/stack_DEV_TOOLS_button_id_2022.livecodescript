Script "stack_DEV_TOOLS_button_id_2022"

/*
# Name: button "Local Put" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 2022 of card id 1002 of stack "DEV TOOLS"
# Hash: 0A6DpvQgyb2cg31umFZ93g==
*/


on mouseUp
     cleanOrphanedPuts
end mouseUp


on cleanOrphanedPuts pScript
     local tCompressedScriptA, tFoundLine, tNoCommentedCode, tNumOfDuplicates
     local tScriptMaster, tSkipLines, tTempLine
     
     //DOCUMENTATION
     //THIS CODE WILL FIND ORPHANED PUTS AND PLACE (--& LF after message box) AFTER THE LINE OF CODE
     //WARNING: THIS CODE WILL MODIFY YOUR SCRIPT IN THE CLIPBOARD
     //YOUR CODE WILL NOT BE TOUCHED IN YOUR PROGRAM
     
     //INPUT: PUT CODE TO BE CHECKED INTO CLIPBOARD
     //ACTION: CLICK 'LOCAL PUT' BUTTON
     //OUTPUT: CLIPBOARD WILL CONTAIN UPDATED CODE
     
     --GET CODE
     if pScript is empty then put the clipboardData into pScript
     put pScript into tScriptMaster
     
     --BUILD EXPRESSION
     --put "^\s*put\s+\" & quote into tExpression
     
     --FILTER CODE
     --filter pScript with regex pattern tExpression
     filter pScript with "* put *"
     filter pScript without "*into*"
     filter pScript without "*after*"
     filter pScript without "*before*"
     filter pScript without "*\"
     
     --REMOVE COMMENTED OUT CODE
     repeat for each line xLine in pScript
          put xLine into tTempLine
          replace " " with empty in tTempLine
          
          if char 1 to 2 of tTempLine = "//" or char 1 to 2 of tTempLine = "--" or char 1 to 2 of tTempLine = "##" then
               --DO NOTHING
          else
               --REMOVE LINE FROM pScript
               put xLine & lf after tNoCommentedCode
          end if
     end repeat
     
     --PUT NO COMMENTED CODE BACK INTO pScript
     put tNoCommentedCode into pScript
     
     --SORT LINES OF pScript TO PUT DUPLICATES NEXT TO EACH OTHER
     sort lines of pScript
     
     --COUNT DUPLICATE TERMS
     repeat for each line xLine in pScript
          add 1 to tCompressedScriptA[xLine]
     end repeat
     
     --WE MAY HAVE DUPLICATE TERMS TO SEARCH FOR
     --THUS, WE MUST DESIGN THE REPEAT TO SEARCH FOR DUPLICATE TERMS ALL THE WAY THROUGH THE CODE BEFORE MOVING TO THE NEXT SEARCH TERM
     set wholeMatches to true
     
     repeat for each key xTerm in tCompressedScriptA
          put tCompressedScriptA[xTerm] into tNumOfDuplicates
          put 0 into tSkipLines
          
          repeat with xCurrentLine = 1 to tNumOfDuplicates
               --FIND TERM
               put lineOffset(xTerm,tScriptMaster,tSkipLines) into tFoundLine
               if tFoundLine > 0 then put tSkipLines + tFoundline into tFoundline else next repeat
               
               --MODIFY CODE
               put xTerm & " & lf after message box" into line tFoundLine of tScriptMaster
               
               put tFoundLine into tSkipLines
          end repeat
     end repeat
     
     set the clipboarddata to tScriptMaster
end cleanOrphanedPuts
