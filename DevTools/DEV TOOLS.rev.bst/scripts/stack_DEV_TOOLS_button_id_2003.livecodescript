Script "stack_DEV_TOOLS_button_id_2003"

/*
# Name: button "Time" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 2003 of card id 1002 of stack "DEV TOOLS"
# Hash: vJt+uX71bkNMKJky2VpKlQ==
*/


on mouseUp
     local tCode, tOptionKey, tShiftKey
     
     //DOCUMENTATION
     //EASILY PLACE TIMERS IN YOUR CODE FOR BENCHMARKING PURPOSES
     //YOU CAN EITHER TYPE THE TIME REFERENCES HANDLERS OR HAVE THEM PLACED IN YOUR CLIPBOARD THE FOLLWING WAY
     
     //'--*****' IS A REFERENCE THAT WE USE TO FIND CODE THAT SHOULD BE DELETED AFTER USE
     //DOING A SEARCH FOR THAT STRING GLOBALLY WILL ALLOW YOU TO FIND TEMPORARY CODE QUICKLY
     //WE PLACE THAT BEHIND OUR TIMING CODE TO REMIND OURSELVES TO DELETE THE TIMING CODE WHEN WE ARE DONE
     
     //CLICK 'TIME' TO GET 'csi_timerStart' (REQUIRED FOR TIME CODE TO WORK)
     //CLICK 'TIME' + 'SHIFT KEY' TO GET 'csi_timerEnd' (REQUIRED FOR TIME CODE TO WORK)
     //CLICK 'TIME' + 'OPTION/ALT KEY' TO GET 'csi_timerLabel' (OPTIONAL TIMERS FOR CODE BETWEEN START AND END)
     //    YOU WOULD THEN CHANGE THE VALUE OF 'lableHere' TO A MEANINGFUL VALUE (POSSIBLLY THE NAME OF THE HANDLER BEING TIMED)
     //    USE OF THIS OPTION WILL SKEW YOUR TIMING VALUES FOR LONG LOOPS. IT IS SUGGESTED YOU USE THE BUILD IN FEATURE IN LC 9 
     //    FOR MORE COMPLEX TIMING
     
     --ACTUAL TIMING CODES IS IN field "id output" OF DEV TOOLS
     
     put the optionKey is "up" into tOptionKey
     put the shiftKey is "up" into tShiftKey
     
     switch
          case tOptionKey is true and tShiftKey is true
               put "csi_timerStart --*****" into tCode
               break
               
          case tOptionKey is false and tShiftKey is true
               put "csi_timerLabel" && quote & "start" & quote & comma && quote & "labelHere" & quote && "--*****" into tCode
               break
               
          case tOptionKey is true and tShiftKey is false
               put "csi_timerEnd --*****" into tCode
               break
     end switch
     set the clipboarddata to tCode
end mouseUp
