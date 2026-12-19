Script "stack_DEV_TOOLS_button_id_2001"

/*
# Name: button "Clean" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 2001 of card id 1002 of stack "DEV TOOLS"
# Hash: 67XrIBAJXwXFpRVURlgNlg==
*/


on mouseUp
     local tChoice
     
     //DOCUMENTATION
     //THIS IS A CODE LINTER/CLEANER
     //WARNING: IT ASSUMES A CERTAIN STYLE OF VARIABLE NAMING
     //EG: VARIABLES THAT START WITH:
     //g = GLOBAL
     //s = SCRIPT LOCAL
     //t = HANDLER LOCAL
     //k = CONTANTS
     //p = PARAMETERS
     //r = REFERENCE PARAMETERS
     //x = IN/OUT PARAMETERS
     
     //ALL HANDLER LOCALS ARE MOVED TO TOP OF HANDLER
     //ALL GLOBALS, SCRIPT LOCALS, AND CONTANTS ARE MOVED TO TOP OF SCRIPT
     
     //COMMENTS OUTSIDE OF A HANDLER ARE MOVED TO THE TOP
     //WE STRONGLY SUGGEST HAVING 'SCRIPT COMPILIATION MODE' ENGAGED AT ALL TIMES
     
     
     #answer "Please choose:" with "Indent" or "Clean"
     #put it into tChoice
     put "Clean" into tChoice
     
     switch tChoice
          case "Indent"
               cdt_FastIndent
               break
               
          case "Clean"
               cdt_CleanCode "editor" --clipboard, editor, hilite
               break
     end switch
end mouseUp
