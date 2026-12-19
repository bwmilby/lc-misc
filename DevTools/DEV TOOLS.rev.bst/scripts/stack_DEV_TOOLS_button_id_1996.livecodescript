Script "stack_DEV_TOOLS_button_id_1996"

/*
# Name: button "Sockets" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 1996 of card id 1002 of stack "DEV TOOLS"
# Hash: BAzWZV/QsRMnI2JK2IsfVQ==
*/


on mouseUp
     local tSocketList
     
     --SHOW CURRENT SOCKETS
     put the openSockets into tSocketList
     put tSocketList & lf after message box
     
     if the optionKey is "down" then
          --REMOVE CLIPBOARD LIST OF SOCKETS TO KILL
          repeat for each line xSocket in tSocketList
               if "." is in xSocket then close socket xSocket
          end repeat
          
          put "Closed all sockets" & lf after message box
     end if
end mouseUp
