Script "stack_DEV_TOOLS_card_id_1002"

/*
# Name: card "development tools" of stack "DEV TOOLS"
# ID:   card id 1002 of stack "DEV TOOLS"
# Hash: 1PbDEsp6xZ+AyoKFYLLwvA==
*/


//>GLOBALS
global gASPasskey, gCSPasskey

//>LOCALS
local sTopOffset, sWidthOffset


on preOpenCard
   local tHideMenuBarTitle
   
   set the hiliteColor to 160,90,60
   
   -- For Windows/Linux, option to hide the title bar of the menu
   put false into tHideMenuBarTitle
   
   switch the platform
      case "macos"
         put 0 into sWidthOffset
         put 0 into sTopOffset
         break
      case "win32"
         if tHideMenuBarTitle then \
               set the decorations of stack "revMenubar" to empty
         put 2 into sWidthOffset
         put 0 into sTopOffset --USE A VALUE OF 5 IF YOU PREFER TO SHOW ICONS AND NOT NEXT
         set the effective top of stack "revMenubar" to 0
         break
      case "linux"
         if tHideMenuBarTitle then \
               set the decorations of stack "revMenubar" to empty
         put 1 into sWidthOffset
         put 0 into sTopOffset
         set the top of stack "revMenubar" to 0
         break
   end switch
   
   --set the left of stack "revMenubar" to 0
   set the decorations of stack "dev tools" to empty
   set the style of stack "dev tools" to "palette"
   set the width of this stack to the width of stack "revMenubar" + sWidthOffset
   updateStackLocation
   
   -- Windows/Linux need additional prompting to correctly set the location
   send "updateStackLocation" to me in 10 millisecs
end preOpenCard


on updateStackLocation
   -- Use this line to put beside menu bar
   --set the topLeft of this stack to (the right of stack "revMenubar"),(the top of stack "revMenubar")
   -- Use this line to put under menu bar
   set the topLeft of this stack to (the left of stack "revMenubar"),\
         (the bottom of stack "revMenubar") - sTopOffset
end updateStackLocation


on openCard
   if exists(stack "devToolsSupport") then
      set the behavior of stack "dev tools" to the long id of stack "devToolsSupport"
      dispatch function "fetchSecureInfo" to stack "DEV TOOLS" with "passkey","AcuitySystem"
      put the result into gASPasskey
      dispatch function "fetchSecureInfo" to stack "DEV TOOLS" with "passkey","SK"
      put the result into gCSPasskey
   end if
   
   insert the script of fld "id output" into front
end openCard


on saveStackRequest
   put empty into field "id output"
   pass saveStackRequest
end saveStackRequest


on toggleHandlerList
   local tHandlerResizerLeft
   
   lock screen
   
   --MANAGE LEFT RESIZER
   put the left of button "left resizer" of cd "main" of stack "revNewScriptEditor 1" into tHandlerResizerLeft
   if tHandlerResizerLeft <= 0 then
      set the left of button "left resizer" of cd "main" of stack "revNewScriptEditor 1" to \
            the formattedWidth of fld "handlers" of grp "left handler list" of grp "left bar" \
            of cd "main" of stack "revNewScriptEditor 1"
   else
      set the left of button "left resizer" of cd "main" of stack "revNewScriptEditor 1" to 0
   end if
   
   put the left of button "left resizer" of cd "main" of stack "revNewScriptEditor 1" into tHandlerResizerLeft
   dispatch "sePrefSet" to stack "revNewScriptEditor 1" with "leftSplit",tHandlerResizerLeft
   dispatch "actionResizeStack" to stack "revNewScriptEditor 1"
   
   unlock screen
end toggleHandlerList


command cdt_toggleBottomPane pVisOverride
   local tButtonBottom, tNewBottom, tPrefSetCommand
   
   //NOTES ABOUT USING sePrefSet
   //THE INTERNAL VARIABLE NAMES (leftSplit, paneHeight, ETC) SHOULD BE USED FROM THE SCRIPT OF THE OBJECT IT MODIFIES
   //EX: paneHeight CAME FROM THE OBJECT SCRIPT OF THE RESIZER BUTTON
   //THERE IS NO CENTRALIZED LIST OF THESE VARIABLES, UNFORTUNATELY (AFAIK)
   
   if exists(stack "revNewScriptEditor 1") is false then exit cdt_toggleBottomPane
   
   lock screen
   
   //FIGURE OUT IF WE NEED TO HIDE THE ERROR DIALOG
   put the bottom of button "resizer" of cd "main" of stack "revNewScriptEditor 1" into tButtonBottom
   if pVisOverride is empty then put (tButtonBottom = the bottom of cd "main" of stack "revNewScriptEditor 1") into pVisOverride
   if pVisOverride then
      set the bottom of button "resizer" of cd "main" of stack "revNewScriptEditor 1" to (.7 * item 4 of the screenRect)
      get empty //FIX SCRIPT INDENTATION ISSUES
   else
      set the bottom of button "resizer" of cd "main" of stack "revNewScriptEditor 1" to \
            the bottom of cd "main" of stack "revNewScriptEditor 1"
   end if
   
   //SET THE INTERNAL PREFERENCE
   put (the bottom of cd "main" of stack "revNewScriptEditor 1") - \
         (the bottom of button "resizer" of cd "main" of stack "revNewScriptEditor 1") into tNewBottom
   put "sePrefSet" && quote & "paneHeight" & quote & comma & tNewBottom into tPrefSetCommand
   send tPrefSetCommand to stack "revNewScriptEditor 1"
   
   //CLEAN UP
   dispatch "actionResizeStack" to stack "revNewScriptEditor 1"
   dispatch "mouseUp" to button "Close" of grp "interactive find" of grp "Editor" of cd "main" of stack "revNewScriptEditor 1"
   
   unlock screen
end cdt_toggleBottomPane
