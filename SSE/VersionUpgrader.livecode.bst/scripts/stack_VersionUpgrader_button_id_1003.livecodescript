Script "stack_VersionUpgrader_button_id_1003"

/*
# Name: button "Update Versions" of card id 1002 of stack "VersionUpgrader"
# ID:   button id 1003 of card id 1002 of stack "VersionUpgrader"
# Hash: zFe96jRLAkeGt+U62kvkaQ==
*/


on mouseup
   local tPath, tFiles, tVersion, tStackLongID
   put "/Users/milby/Developer/flc7/ide/Toolset/palettes/" into tPath
   put files(tPath) into tFiles
   repeat for each line tFile in tFiles
      put char 1 to 8 of url ("binfile:" & tPath & tFile) into tVersion
      if tVersion is "#!/bin/s" then
         put char 13 to 24 of url ("binfile:" & tPath & tFile) into tVersion
      end if
      put tVersion && "-" && tFile & lf after field 1
      if tVersion is "REVO7000" then next repeat
      lock messages
      try
         put the long id of stack (tPath & tFile) into tStackLongID
         put tStackLongID & lf after field 1
         save stack (tPath & tFile) with format 7.0
         delete stack (tPath & tFile)
      end try
      unlock messages
   end repeat
end mouseup
