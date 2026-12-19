Script "stack_DEV_TOOLS_card_id_1002"

/*
# Name: card "development tools" of stack "DEV TOOLS"
# ID:   card id 1002 of stack "DEV TOOLS"
# Hash: gstWGQb47gMoxx1Y9R458w==
*/


//>GLOBALS
global gASPasskey, gCSPasskey


/* 
DEV TOOLS
Normally used with Toolbar Icons turned off
Dev Tools will place itself under the LC toolbar
GNU LESSER GENERAL PUBLIC LICENSE (LGPL3), full license in stack 'dev tools' UNDER HANDLER 'GNULICENSE'

LIVECODE
- Clear message box history
- Upper case everything in clipboard
- Toggle 'hidePalette' property
- Support for script editor dark themes. You manually set the dark colors in script editor preferences. Select 'default' for colorization. This changes the font colors in script editor to work with dark backgrounds. Supports the differences between LC 8/9 in terms of how the handler list is generated. 
- Various keyboard shortcuts for:
-   toggling pointer/browse tool (ctrl - tab)
-   hide/show handler list in script editor (ctrl - +)
-   hide/show lower pane in script editor (ctrl - *)
-   hide/show menubar in Mac (option - spacebar)
-   hide/show Dev Tools (option/alt - z)
-   hide/show LC project browser (cmd - e)

TIMING
- Easily time code for benchmarking

CODE LINTER/CLEANER
- Check code for variable rules
- Cleans spacing between handlers
- With 'script compilation mode' engaged, find variables that could not be cleaned or auto declared

ORPHANED PUTS
- Globally searches all code and generates a list of lines with orphaned puts
-    Click on list to be taken to statements found
- Check one script in the clipboard and add '& LF after the message box' when you want to use puts as a log

SOCKETS
- List all open sockets
- Optionally close all sockets

CONTROL DETAILS
- Hover over a control and get the full path of the control in 'Dev Tools'
-    Optionally: hold down the option key while hovering a have the full path of control placed in clipboard
- Other useful details about the control are listed as well like: id, layer, lock, autoHilite, width, height, top/left/right,bottom

OTHER THINGS
- If you poke around, you will find other nuggets in there that may/not be useful to you. Those listed above are used daily. 
*/

local sWidthOffset, sTopOffset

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
         put 5 into sTopOffset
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
   
   set the left of stack "revMenubar" to 0
   set the decorations of stack "dev tools" to empty
   set the style of stack "dev tools" to "palette"
   set the width of this stack to the width of stack "revMenubar" + sWidthOffset
   updateStackLocation
   
   -- Windows/Linux need additional prompting to correctly set the location
   send "updateStackLocation" to me in 10 millisecs
end preOpenCard

on updateStackLocation
   set the topLeft of this stack to 0,(the bottom of stack "revMenubar") - sTopOffset
end updateStackLocation

on openCard
   insert the script of fld "id output" into front
   set the hidePalettes to false
end openCard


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
