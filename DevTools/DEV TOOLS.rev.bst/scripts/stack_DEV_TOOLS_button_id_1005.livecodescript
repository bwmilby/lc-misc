Script "stack_DEV_TOOLS_button_id_1005"

/*
# Name: button "LC" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 1005 of card id 1002 of stack "DEV TOOLS"
# Hash: UuH0bPJNKU009tmQq9wU1Q==
*/


// Windows does not draw the black background on the LC menu.  Attempt to change the color
// when the menu is down so that it is visible on that platform.

on menuPick pWhich
   local tOffset
   set the foregroundcolor of me to 0,255,0
   switch pWhich
      case "Edit DEV TOOLS"
         lock screen
         set the style of stack "dev tools" to "topLevel"
         set the decorations of stack "dev tools" to "default"
         set the effective topLeft of stack "dev tools" to 0,(the bottom of stack "revMenubar")
         unlock screen
         break
         
      case "Save DEV TOOLS"
         lock screen
         set the decorations of stack "dev tools" to empty
         set the style of stack "dev tools" to "palette"
         updateStackLocation
         save stack "dev tools"
         unlock screen
         break
         
      case "Clear MessageBox History"
         set the IDEsingleLineMessageHistory of stack "revPreferences" to empty
         set the IDEmultipleLineMessageHistory of stack "revPreferences" to empty
         
         put empty into fld "message" of cd "single line" of stack "message box"
         put empty into fld "results" of cd "single line" of stack "message box"
         put empty into field "script" of group "fields" of card "Multiple Lines" of stack "Message Box"
         put empty into field "results" of group "fields" of card "Multiple Lines" of stack "Message Box"
         
         save stack "revPreferences"
         close stack "message box"
         break
         
      case "toUpper"
         set the clipboardData to toUpper(the clipboardData)
         break
         
      case "Toggle hidePalettes"
         set the hidePalettes to not the hidePalettes
         put the hidePalettes & lf after message box
         break
   end switch
end menuPick


on mouseDown
   if the platform is "win32" and the foregroundcolor of me is 0,255,0 then
      set the foregroundcolor of me to 0,0,0
   else
      set the foregroundcolor of me to 0,255,0
   end if   
end mouseDown
