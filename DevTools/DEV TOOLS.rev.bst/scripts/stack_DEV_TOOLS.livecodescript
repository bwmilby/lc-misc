Script "stack_DEV_TOOLS"

/*
# Name: stack "DEV TOOLS"
# ID:   stack "DEV TOOLS"
# Hash: bb+KLE7Z/eydADp7jQaPuw==
*/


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
- If you poke around, you will find other nuggets in there that may/not be useful to you. Those listed above are used regularly.
*/




//>CONSTANTS
constant kCC_AlphabetizeHandlers = "false"
constant kCC_CommentOrganizationMode = "compact"
constant kCC_EnforceNamingRules = "true"
constant kCC_HandlerSpacing = 2
constant kCC_MaxCharsPerVarLine = 60
constant kCC_RemoveOptionalDeclarations = "true"
constant kCC_RemoveUnusedDeclarations = "true"
constant kCC_RescopeConstants = "true"
constant kCC_RescopeGlobals = "true"
constant kCC_RescopeScriptLocals = "true"
constant kCC_TidyCode = "true"
constant kCC_ZapGremlins = "true"



private function ____CODE_FORMATTING
end ____CODE_FORMATTING
command cdt_FastIndent
   local tHandlerList, tOffset, tProgressSoFar
   --
   if not(exists(fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1")) then exit cdt_FastIndent
   
   lock screen
   put the text of fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1" into tHandlerList
   filter tHandlerList with "end *"
   filter tHandlerList without "* switch" //IGNORE NON-HANDLER KEYWORDS
   filter tHandlerList without "* repeat" //IGNORE NON-HANDLER KEYWORDS
   filter tHandlerList without "* try" //IGNORE NON-HANDLER KEYWORDS
   filter tHandlerList without "* if" //IGNORE NON-HANDLER KEYWORDS
   
   put 0 into tProgressSoFar
   
   set the wholeMatches to true
   repeat for each line xLine in tHandlerList
      put lineOffset(xLine, fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1", tProgressSoFar) into tOffset
      select before line tOffset+tProgressSoFar of \
            fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1"
      dispatch "tabKey" to fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1"
      add tOffset to tProgressSoFar
   end repeat
   unlock screen
end cdt_FastIndent



private function ____CODE_CLEAN_FRONT_END
end ____CODE_CLEAN_FRONT_END
command cdt_CleanCode pSource
   local tCurrentlyEditing, tData
   --
   //     DISCLAIMERS:
   //     1) ALL GLOBAL DECLARATIONS WILL BE MOVED TO THE TOP OF THE SCRIPT
   //     2) ALL CONSTANT DECLARATIONS WILL BE MOVED TO THE TOP OF THE SCRIPT
   //     3) ALL SCRIPT LOCAL DECLARATIONS WILL BE MOVED TO THE TOP OF THE SCRIPT
   //     4) CODE THAT IS NOT INDENTED MAY CAUSE HANDLER LOCALS MAY BE CONVERTED TO SCRIPT LOCALS
   //     5) COMMENTS THAT ARE BETWEEN HANDLERS WILL BE MOVED TO THE TOP
   //     6) IN-LINE CONDITIONAL DECLARATIONS WILL PROBABLY BREAK
   //     7) BLOCK COMMENTS WILL BE CONVERTED TO # COMMENTS
   //     8) IF YOU RE-ASSIGN A 'FOR EACH' COUNTER IN-LOOP IT WILL DECLARE IT AS A LOCAL VARIABLE
   switch pSource
      case "editor"
         if not(exists(stack "revNewScriptEditor 1")) then exit cdt_CleanCode
         put the title of stack "revNewScriptEditor 1" into tCurrentlyEditing
         put fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1" into tData
         break
         
      case "clipboard"
         put the clipboarddata into tData
         break
         
      default
         put pSource into tData
         break
   end switch
   
   put cdt_CleanCode(tData) into tData
   switch pSource
      case "editor"
         if the title of stack "revNewScriptEditor 1" is not tCurrentlyEditing then
            answer "You've change your script editor's tab - not sure where to inject the cleaned code." with "Stop"
            exit cdt_CleanCode
         end if
         put tData into fld "script" of grp "editor" of cd "main" of stack "revNewScriptEditor 1"
         cdt_FastIndent
         beep
         break
      case "clipboard"
         set the clipboarddata to tData
         beep
         break
      default
         break
   end switch
   
   return tData
end cdt_CleanCode



private function ____CODE_CLEANER
end ____CODE_CLEANER
private command cdt_Documentation
   //#######################
   //  CODE CLEANER / LINTER
   // BUILD: 2016-05-13 1216
   //#######################
   
   //#############
   // USAGE NOTES:
   //#############
   
   //1.
   //THIS TOOL IS VASTLY MORE USEFUL WHEN USED IN CONJUNCTION WITH 'STRICT COMPILATION MODE'
   //IN FACT, IT WAS ORIGINALLY CREATED TO FACILIATE BRINGING LEGACY CODE INTO 'STRICT' COMPLIANCE
   
   //2.
   //UNDECLARED VARIABLES IN WHICH DATA IS ASSIGNED TO SPECIFIC CHUNK, FOR EXAMPLE:
   //
   //     put "John" into line 1 of tUserData
   //
   //WILL *NOT* BE DETECTED BY THE AUTO-DECLARER
   //IT IS (IN GENERAL) A BETTER AND SAFER PRACTICE TO DECLARE THESE VARIABLES AS EMPTY BEFORE USING THEM:
   //
   //     put empty into tUserData
   //     put "John" into line 1 of tUserData
   //
   
   //3.
   //VARIABLE DECLARATIONS WILL BE COMBINED BY SCOPE, IE SCRIPT-LOCALS WILL BE COLLECTED
   //AT THE TOP OF THE SCRIPT, HANDLER-LOCALS AT THE TOP OF THE HANDLER, ETC
   
   //4.
   //HANDLER NAMES THAT ARE PREPENDED WITH FOUR (4) UNDERSCORES WILL BE STYLED AS
   //'CODE FOLDERS', AND WILL THEREFORE IGNORE NORMAL HANDLER SPACING RULES,
   //ABUTTING DIRECTLY AGAINST THE HANDLER FOLLOWING THEM
   
   //5.
   //THERE IS A KNOWN PERFORMANCE PENALTY OF 10X-15X FOR CLEANING CODE IN LIVECODE 7 AND 8
   //THIS IS CURRENTLY BEING ADDRESSED AT AN ENGINE LEVEL BY THE LIVECODE TEAM
   
   //##########
   // SETTINGS:
   //##########
   
   // kCC_AlphabetizeHandlers
   //     HANDLERS' ORDER OF APPEARANCE WILL BE RE-SORTED ALPHABETICALLY; NOTE THAT THIS CAN PRODUCE
   //     UNINTUITIVE RESULTS WHEN USED IN CONJUNCTION WITH THE 'COLLAPSE' COMMENT ORGANIZATION MODE
   
   // kCC_CommentOrganizationMode
   //     * COMMENTS WRITTEN OUTSIDE OF INDIVIDUAL HANDLERS CAN BE HANDLED IN THE FOLLOWING WAYS *
   //     REMOVE   - COMMENTS OUTSIDE OF HANDLERS WILL BE REMOVED ENTIRELY (DEFAULT; THIS IS THE FASTEST MODE)
   //     COMBINE  - COMMENTS WILL BE COMBINED AND MOVED TO THE TOP OF THE SCRIPT
   //     COMPACT  - COMMENTS WILL BE STRIPPED OF EXCESS WHITE SPACE AND LEFT IN PLACE INTERSTITIALLY
   
   // kCC_EnforceNamingRules
   //     * VARIABLES MUST COMPLY WITH THE FOLLOWING RULES (PLUS A SLIGHTLY LONGER CLEANING) *
   //       - HANDLER-LOCAL VARIABLES START WITH T
   //       - SCRIPT-LOCAL VARIABLES START WITH S
   //       - CONSTANTS START WITH K
   //       - GLOBALS START WITH G
   //       - PARAMS START WITH P IF PASSED BY COPY
   //       - PARAMS START WITH R IF EXPLICITLY PASSED BY REFERENCE
   //       - PARAMS START WITH X IF EXPLICITLY PASSED BY REFERENCE FOR IN/OUT
   //     * NON-COMPLIANCE WILL RESULT IN THE CODE BEING MODIFIED TO THROW A COMPILE-TIME ERROR *
   
   // kCC_HandlerSpacing
   //     THE NUMBER OF LINES SEPARATING DISTINCT HANDLERS AND SCRIPT-SCOPED COMMENT BLOCKS
   
   // kCC_MaxCharsPerVarLine
   //     THE NUMBER OF CHARACTERS A LINE OF NON-LITERAL DECLARATIONS TAKE BEFORE RE-FLOWING ONTO THE NEXT LINE
   
   // kCC_RescopeConstants
   //     HANDLER-LOCAL CONSTANTS WILL BE RE-SCOPED TO SCRIPT-LOCAL
   
   // kCC_RescopeGlobals
   //     HANDLER-LOCAL GLOBALS WILL BE RE-SCOPED TO SCRIPT-LOCAL
   
   // kCC_RescopeScriptLocals
   //     HANDLER-LOCAL SCRIPT-LOCALS (sVarName) WILL BE RE-SCOPED TO SCRIPT-LOCAL
   
   // kCC_RemoveOptionalDeclarations
   //     VARIABLES NOT NEEDED TO SATISFY STRICT COMPILATION WILL NOT BE DECLARED (MOSTLY STYLISTIC)
   
   // kCC_RemoveUnusedDeclarations
   //     VARIABLES THAT DO NOT APPEAR IN THE CODE TO WHICH THEY ARE SCOPED WILL BE REMOVED
   
   // kCC_TidyCode
   //     REMOVE UNNECESSARY TRAILING SPACES FROM SCRIPT
   //     ~15% SLOWDOWN, BUT MAKES CODE DIFFS MUCH EASIER BETWEEN DEVELOPERS
   
   // kCC_ZapGremlins
   //     ASCII CHARACTERS BETWEEN 0 AND 31 INCLUSIVE WILL BE REMOVED FROM THE CODE BEFORE CLEANING
   //     ~2.5% SLOWDOWN
end cdt_Documentation


private command GNULICENSE
   /*
   GNU LESSER GENERAL PUBLIC LICENSE (LGPL3)
   Version 3, 29 June 2007
   
   Copyright (C) 2007 Free Software Foundation, Inc. <http://fsf.org/>
   Everyone is permitted to copy and distribute verbatim copies
   of this license document, but changing it is not allowed.
   
   
   This version of the GNU Lesser General Public License incorporates
   the terms and conditions of version 3 of the GNU General Public
   License, supplemented by the additional permissions listed below.
   
   0. Additional Definitions.
   
   As used herein, "this License" refers to version 3 of the GNU Lesser
   General Public License, and the "GNU GPL" refers to version 3 of the GNU
   General Public License.
   
   "The Library" refers to a covered work governed by this License,
   other than an Application or a Combined Work as defined below.
   
   An "Application" is any work that makes use of an interface provided
   by the Library, but which is not otherwise based on the Library.
   Defining a subclass of a class defined by the Library is deemed a mode
   of using an interface provided by the Library.
   
   A "Combined Work" is a work produced by combining or linking an
   Application with the Library.  The particular version of the Library
   with which the Combined Work was made is also called the "Linked
   Version".
   
   The "Minimal Corresponding Source" for a Combined Work means the
   Corresponding Source for the Combined Work, excluding any source code
   for portions of the Combined Work that, considered in isolation, are
   based on the Application, and not on the Linked Version.
   
   The "Corresponding Application Code" for a Combined Work means the
   object code and/or source code for the Application, including any data
   and utility programs needed for reproducing the Combined Work from the
   Application, but excluding the System Libraries of the Combined Work.
   
   1. Exception to Section 3 of the GNU GPL.
   
   You may convey a covered work under sections 3 and 4 of this License
   without being bound by section 3 of the GNU GPL.
   
   2. Conveying Modified Versions.
   
   If you modify a copy of the Library, and, in your modifications, a
   facility refers to a function or data to be supplied by an Application
   that uses the facility (other than as an argument passed when the
   facility is invoked), then you may convey a copy of the modified
   version:
   
   a) under this License, provided that you make a good faith effort to
   ensure that, in the event an Application does not supply
   the function or data, the facility still operates, and performs
   whatever part of its purpose remains meaningful, or
   
   b) under the GNU GPL, with none of the additional permissions of
   this License applicable to that copy.
   
   3. Object Code Incorporating Material from Library Header Files.
   
   The object code form of an Application may incorporate material from
   a header file that is part of the Library.  You may convey such object
   code under terms of your choice, provided that, if the incorporated
   material is not limited to numerical parameters, data structure
   layouts and accessors, or small macros, inline functions and templates
   (ten or fewer lines in length), you do both of the following:
   
   a) Give prominent notice with each copy of the object code that the
   Library is used in it and that the Library and its use are
   covered by this License.
   
   b) Accompany the object code with a copy of the GNU GPL and this license
   document.
   
   4. Combined Works.
   
   You may convey a Combined Work under terms of your choice that,
   taken together, effectively do not restrict modification of the
   portions of the Library contained in the Combined Work and reverse
   engineering for debugging such modifications, if you also do each of
   the following:
   
   a) Give prominent notice with each copy of the Combined Work that
   the Library is used in it and that the Library and its use are
   covered by this License.
   
   b) Accompany the Combined Work with a copy of the GNU GPL and this license
   document.
   
   c) For a Combined Work that displays copyright notices during
   execution, include the copyright notice for the Library among
   these notices, as well as a reference directing the user to the
   copies of the GNU GPL and this license document.
   
   d) Do one of the following:
   
   0) Convey the Minimal Corresponding Source under the terms of this
   License, and the Corresponding Application Code in a form
   suitable for, and under terms that permit, the user to
   recombine or relink the Application with a modified version of
   the Linked Version to produce a modified Combined Work, in the
   manner specified by section 6 of the GNU GPL for conveying
   Corresponding Source.
   
   1) Use a suitable shared library mechanism for linking with the
   Library.  A suitable mechanism is one that (a) uses at run time
   a copy of the Library already present on the user's computer
   system, and (b) will operate properly with a modified version
   of the Library that is interface-compatible with the Linked
   Version.
   
   e) Provide Installation Information, but only if you would otherwise
   be required to provide such information under section 6 of the
   GNU GPL, and only to the extent that such information is
   necessary to install and execute a modified version of the
   Combined Work produced by recombining or relinking the
   Application with a modified version of the Linked Version. (If
   you use option 4d0, the Installation Information must accompany
   the Minimal Corresponding Source and Corresponding Application
   Code. If you use option 4d1, you must provide the Installation
   Information in the manner specified by section 6 of the GNU GPL
   for conveying Corresponding Source.)
   
   5. Combined Libraries.
   
   You may place library facilities that are a work based on the
   Library side by side in a single library together with other library
   facilities that are not Applications and are not covered by this
   License, and convey such a combined library under terms of your
   choice, if you do both of the following:
   
   a) Accompany the combined library with a copy of the same work
   based on the Library, uncombined with any other library facilities,
   conveyed under the terms of this License.
   
   b) Give prominent notice with the combined library that part of it
   is a work based on the Library, and explaining where to find the
   accompanying uncombined form of the same work.
   
   6. Revised Versions of the GNU Lesser General Public License.
   
   The Free Software Foundation may publish revised and/or new versions
   of the GNU Lesser General Public License from time to time. Such new
   versions will be similar in spirit to the present version, but may
   differ in detail to address new problems or concerns.
   
   Each version is given a distinguishing version number. If the
   Library as you received it specifies that a certain numbered version
   of the GNU Lesser General Public License "or any later version"
   applies to it, you have the option of following the terms and
   conditions either of that published version or of any later version
   published by the Free Software Foundation. If the Library as you
   received it does not specify a version number of the GNU Lesser
   General Public License, you may choose any version of the GNU Lesser
   General Public License ever published by the Free Software Foundation.
   
   If the Library as you received it specifies that a proxy can decide
   whether future versions of the GNU Lesser General Public License shall
   apply, that proxy's public statement of acceptance of any version is
   permanent authorization for you to choose that version for the
   Library.
   */
end GNULICENSE


function cdt_CleanCode pCode
   local tAppearanceOrder, tCommentEnd, tCommentsA, tCommentStart
   local tDefinitionList, tHandlerList, tHumanCodeA, tKeepBlankLine
   local tLineOffset, tMachineCodeA, tPadding, tParamBlock
   --
   //###################################################
   // INPUT: pCode, A COMPLETE COPY OF A LIVECODE SCRIPT
   //OUTPUT: A CLEANED AND LINTED VERSION OF THAT SCRIPT
   //###################################################
   
   //CHECK FOR INCOMPATIBLE VERSIONS
   switch version()
      case "8.0.0-rc-1"
         return pCode //DO NOT CLEAN CODE IN THIS VERSION, IT WILL MUNCH IT
         break
   end switch
   
   _zapGremlins pCode //REMOVE GREMLINS IF REQUESTED
   
   
   _buildMachineCode pCode, tMachineCodeA //PRE-PROCESS THE CODE
   put the keys of tMachineCodeA["variables defined on lines"] into tDefinitionList
   delete variable tMachineCodeA["variables defined on lines"]
   
   
   //WE'VE NOW PARSED THE CODE INTO A FORMAT WE CAN USE MORE EASILY
   //LET'S CLEAN UP THE VARIABLES TO DETERMINE WHAT WE NEED TO DEFINE AND WHERE
   put _orderedHandlerList(tMachineCodeA) into tHandlerList
   repeat for each line tHandler in tHandlerList
      repeat for each key tVariableType in tMachineCodeA[tHandler]["declared"]
         //REMOVE THE EXPLICIT VARIABLE DECLARATION TAGS
         repeat with tLineCounter = 1 to (the num of lines of tMachineCodeA[tHandler]["declared"][tVariableType])
            delete word 1 of line tLineCounter of tMachineCodeA[tHandler]["declared"][tVariableType]
         end repeat
         
         //BREAK EACH DECLARATION ONTO A SEPARATE LINE
         put _encodeDefinitionList(tMachineCodeA[tHandler]["declared"][tVariableType]) into \
               tMachineCodeA[tHandler]["declared"][tVariableType]
         split tMachineCodeA[tHandler]["declared"][tVariableType] with lf and "="
         
         //REMOVE EXPLICIT DECLARATIONS THAT MATCH THESE CONDITIONS:
         repeat for each key tVariableName in tMachineCodeA[tHandler]["declared"][tVariableType]
            switch
               case _varIsUnused(tHandler, tVariableName, tMachineCodeA) //VARIABLE IS NEVER USED
               case tHandler is not "empty" and _varIsOptional(tMachineCodeA[tHandler]["script"],tVariableName) //VARIABLE IS OPTIONAL
               case tHandler is not "empty" and _varIsKeyword(tVariableName) //VARIABLE IS KEYWORD
                  delete variable tMachineCodeA[tHandler]["declared"][tVariableType][tVariableName]
                  break
            end switch
            
            //NO MORE VARIABLES TO CHECK
            if the num of elements of tMachineCodeA[tHandler]["declared"][tVariableType] = 0 then
               delete variable tMachineCodeA[tHandler]["declared"][tVariableType]
               exit repeat
            end if
         end repeat
      end repeat
      if the num of elements of tMachineCodeA[tHandler]["declared"] is 0 then \
            delete variable tMachineCodeA[tHandler]["declared"]
      
      //COMBINE THE USED VARIABLES
      combine tMachineCodeA[tHandler]["used"] with lf and comma
      replace ",true" with empty in tMachineCodeA[tHandler]["used"]
      replace "[" with " [" in tMachineCodeA[tHandler]["used"]
      replace "(" with " (" in tMachineCodeA[tHandler]["used"]
      split tMachineCodeA[tHandler]["used"] with lf and quote
      if the num of elements of tMachineCodeA[tHandler]["used"] = 0 then \
            delete variable tMachineCodeA[tHandler]["used"]
      
      //MOVE ANY USED VARIABLES THAT ARE NOT DECLARED INSIDE OR OUTSIDE THE HANDLER TO "REQUIRED" AND DELETE USED
      repeat for each key tVariableName in tMachineCodeA[tHandler]["used"]
         put word 1 of tVariableName into tVariableName
         switch
            case _varIsKeyword(tVariableName) //DON'T DECLARE VARIABLES THAT ARE ACTUALLY KEYWORDS
            case tVariableName is among the keys of tMachineCodeA[tHandler]["declared"]["local"]   //OR THOSE THAT
            case tVariableName is among the keys of tMachineCodeA["empty"]["declared"]["global"]   //HAVE ALREADY
            case tVariableName is among the keys of tMachineCodeA["empty"]["declared"]["local"]    //BEEN
            case tVariableName is among the keys of tMachineCodeA["empty"]["declared"]["constant"] //DECLARED
               next repeat
               break
            case kCC_RescopeGlobals is true and char 1 of tVariableName is "g"
               put empty into tMachineCodeA["empty"]["declared"]["global"][tVariableName]
               break
            case kCC_RescopeScriptLocals is true and char 1 of tVariableName is "s"
               put empty into tMachineCodeA["empty"]["declared"]["local"][tVariableName]
               break
            default
               put true into tMachineCodeA[tHandler]["needed"][tVariableName]
               break
         end switch
      end repeat
      delete variable tMachineCodeA[tHandler]["used"]
      
      //THROW THE PARAMS INTO THE MIX SO WE CAN ENFORCE VARIABLE NAMING ON THEM IF NEEDED
      //breakpoint --YOU CAN BREAKPOINT HERE TO EVALUATE THE CONTENTS OF THE VARIABLES BELOW
      put char 1+(the num of chars of tHandler)+1 to -1 of line 1 of tMachineCodeA[tHandler]["script"] into tParamBlock
      if tHandler is "private command cdt_Documentation" and tParamBlock is not empty then throw "Bad line parsing found!"
      if kCC_EnforceNamingRules then
         repeat for each item tNeededParam in tParamBlock
            if char 1 of tNeededParam is "@" then \
                  put true into tMachineCodeA[tHandler]["needed"][char 2 to -1 of tNeededParam & "$added"] else \
                  put true into tMachineCodeA[tHandler]["needed"][tNeededParam & "$added"]
         end repeat
      end if
      
      //REMOVE AUTOMATIC VARS AND PARAMS FROM NEEDED VARS AND PUT REMAINING NEEDED VARS INTO DECLARATIONS
      repeat for each key tNeededName in tMachineCodeA[tHandler]["needed"]
         switch
            case _varIsParam(tParamBlock, tNeededName) //IS IT A PARAMETER?
            case _varIsOptional(tMachineCodeA[tHandler]["script"], tNeededName) //IS IT AN AUTOMATIC VARIABLE?
               next repeat
               break
            default //IF NOT, WE STILL NEED IT
               put empty into tMachineCodeA[tHandler]["declared"]["local"][tNeededName]
               break
         end switch
      end repeat
      delete variable tMachineCodeA[tHandler]["needed"]
   end repeat
   
   
   //NOW LET'S REMOVE ALL EXPLICIT DECLARATIONS FROM THE HUMAN CODE
   sort tDefinitionList descending numeric
   repeat until tDefinitionList is empty
      put empty into line (line 1 of tDefinitionList) of pCode
      delete line 1 of tDefinitionList
   end repeat
   
   
   //DICE UP HUMAN CODE SO WE CAN RE-ASSEMBLE THE SCRIPT
   put empty into tHumanCodeA
   repeat for each line tHandler in tHandlerList
      if tHandler is not "empty" and tMachineCodeA[tHandler]["lineEnd"] is not a number then
         answer ("There was a problem parsing a handler:" & lf & tHandler) with "Abort"
         exit to top
      end if
      
      put tMachineCodeA[tHandler]["lineStart"] & comma & tMachineCodeA[tHandler]["lineEnd"] & comma & tHandler & lf after tAppearanceOrder
      
      put line tMachineCodeA[tHandler]["lineStart"] to tMachineCodeA[tHandler]["lineEnd"] of pCode into tHumanCodeA[tHandler]
      put tMachineCodeA[tHandler]["lineStartAlt"] - tMachineCodeA[tHandler]["lineStart"] into tLineOffset
      add 2 to tLineOffset
      put 5 into tPadding
      repeat until line tLineOffset of tHumanCodeA[tHandler] is not empty
         subtract 1 from tPadding
         delete line tLineOffset of tHumanCodeA[tHandler]
         if tPadding <= 0 then exit repeat
      end repeat
   end repeat
   
   
   //WE ALSO NEED TO GRAB THE COMMENTS SO WE CAN PLACE THEM INTERSTITIALLY IF ORDER-OF-APPEARANCE IS MAINTAINED
   if kCC_CommentOrganizationMode is "combine" or \
         kCC_CommentOrganizationMode is "compact" then
      sort tAppearanceOrder ascending numeric by item 1 of each
      repeat with tCurrentLine=1 to (the num of lines of tAppearanceOrder)
         put (item 2 of line tCurrentLine of tAppearanceOrder) + 1 into tCommentStart
         put (item 1 of line tCurrentLine+1 of tAppearanceOrder) into tCommentEnd
         if tCurrentLine is 1 then
            //HANDLE THE EMPTY CASE SPECIALLY, BUT LEAVE IT IN THE LOOP SO IT WILL BE BUILT THE SAME WAY
            put 1 into tCommentStart
            put item 1 of line 2 of tAppearanceOrder into tCommentEnd
         end if
         if tCommentEnd is empty then put the num of lines of pCode + 1 into tCommentEnd
         put empty into tCommentsA[tCurrentLine]
         put false into tKeepBlankLine
         repeat while tCommentStart < tCommentEnd
            if line tCommentStart of pCode is not empty then
               put line tCommentStart of pCode & lf after tCommentsA[tCurrentLine]
               put true into tKeepBlankLine
            else if tKeepBlankLine then
               put lf after tCommentsA[tCurrentLine]
               put false into tKeepBlankLine
            end if
            add 1 to tCommentStart
         end repeat
         if tCurrentLine is 1 then filter tCommentsA[tCurrentLine] without "[/][/][>]*" //REMOVE CLEANER-EMBEDDED COMMENTS
         repeat while char -1 of tCommentsA[tCurrentLine] is lf
            delete char -1 of tCommentsA[tCurrentLine]
         end repeat
      end repeat
   end if
   
   //MOVE ALL THE COMMENTS TO THE TOP IF REQUESTED (OR IF WE'RE ABOUT TO RE-ORDER THE HANDLERS)
   if kCC_CommentOrganizationMode is "combine" then
      combine tCommentsA with lf
      put tCommentsA into tCommentsA[1]
      filter tCommentsA[1] without empty //COMBINING MANY EMPTY KEYS PRODUCES EMPTY SPACE
   end if
   
   
   //RE-INSERT NEEDED AND EXPLICIT DECLARATIONS BACK INTO THE HUMAN CODE
   _buildDeclarationBlocks tMachineCodeA, tHandlerList
   _reassembleCode tMachineCodeA, tHumanCodeA, tCommentsA, tHandlerList
   _tidyCode tHumanCodeA
   
   return tHumanCodeA
end cdt_CleanCode



private function ____HELPERS
end ____HELPERS
private command _zapGremlins @rCode
   local tCleanCode, tCleanLine
   --
   if not kCC_ZapGremlins then exit _zapGremlins
   
   repeat for each line tLineData in rCode
      put empty into tCleanLine
      repeat for each char tEachChar in tLineData
         if charToNum(tEachChar) = 10 or charToNum(tEachChar) >= 32 then \
               put tEachChar after tCleanLine
      end repeat
      put tCleanLine & lf after tCleanCode
   end repeat
   
   put tCleanCode into rCode
end _zapGremlins


private command _buildMachineCode @rHumanCode, @rMachineCodeA
   local tCharCursor, tCharTotal, tCR, tCurrentHandler, tDefinitionLine
   local tEndingChar, tExpectingVariable, tFinishedWord, tHandlerType
   local tInBlockComment, tInDeclaration, tInDefinition, tInLineComment
   local tInString, tLastChar, tLastWord, tLineWordNumber, tNewLine
   local tNextChar, tNextWord, tRawLineNumber, tThisChar, tThisWord
   local tTrailingChar
   --
   put numToCodepoint(13) into tCR -- define actual CR character
   
   put the num of chars of rHumanCode into tCharTotal
   put empty into tCharCursor
   put empty into tCurrentHandler
   put empty into tDefinitionLine
   put empty into tEndingChar
   put empty into tExpectingVariable
   put empty into tFinishedWord
   put empty into tHandlerType
   put empty into tInBlockComment
   put empty into tInDeclaration
   
   put empty into rMachineCodeA
   put empty into tThisChar
   put empty into tLastChar
   put empty into tNextChar
   put empty into tThisWord
   put empty into tNextWord
   put empty into tLastWord
   put "empty" into tCurrentHandler
   put 1 into tRawLineNumber
   put 0 into tLineWordNumber
   put tRawLineNumber into rMachineCodeA[tCurrentHandler]["lineStart"]
   
   put false into tInBlockComment
   put false into tInLineComment
   put false into tInString
   put false into tInDeclaration
   put false into tInDefinition
   put true into tNewLine
   
   put 0 into tCharCursor
   repeat until tCharCursor >= tCharTotal
      add 1 to tCharCursor
      
      //LOAD CHARACTERS
      put tThisChar into tLastChar
      put char tCharCursor of rHumanCode into tThisChar
      put char tCharCursor+1 of rHumanCode into tNextChar
      
      if tThisChar is tCR then
         if tNextChar is lf then
            add 1 to tCharCursor
            put char tCharCursor+1 of rHumanCode into tNextChar
         end if
         put lf into tThisChar
      end if
      if tThisChar is lf then
         add 1 to tRawLineNumber
      end if
      
      //FIRST PROCESSING PASS
      switch
         case not tInString and not tInLineComment and tThisChar is "/" and tNextChar is "*"
            //STARTING A BLOCK COMMENT
            put true into tInBlockComment
            next repeat
            break
         case tInBlockComment and tLastChar is "*" and tThisChar is "/"
            //CLOSING A BLOCK COMMENT
            put false into tInBlockComment
            next repeat
            break
         case tInLineComment and tThisChar is lf
            //CLOSING A LINE COMMENT
            put false into tInLineComment
            break
         case tInLineComment or tInBlockComment
            next repeat
            break
         case tInString and tThisChar is quote
            //CLOSING A STRING LITERAL
            put false into tInString
            if tInDeclaration is false then next repeat
            break
         case not(tInString) and tThisChar is quote
            //STARTING A STRING LITERAL
            put true into tInString
            if tInDeclaration is false then next repeat
            break
         case tInString and tThisChar is lf
            //STRING LITERAL HIT THE END OF A LINE (ILLEGAL CODE)
            put false into tInString
            next repeat
            break
         case tInString and tInDeclaration is false
            //FLAGS SAY TO IGNORE THIS CHARACTER
            next repeat
            break
         case not tInString and tThisChar is "#"
         case not tInString and tThisChar is "/" and tNextChar is "/"
         case not tInString and tThisChar is "-" and tNextChar is "-"
            //STARTING A LINE COMMENT
            put true into tInLineComment
            next repeat
            break
         case tThisChar is "\" and tNextChar is lf
            //MANUAL LINE BREAK - COLLAPSE TO SINGLE LINE
            put space into tThisChar
            add 1 to tCharCursor
            add 1 to tRawLineNumber
            break
         case not(tInString) and tThisChar is ";"
            //SEMICOLON - BREAK SINGLE LINE INTO MULTIPLE
            put lf into tThisChar
            break
      end switch
      
      //SECOND PROCESSING PASS
      put char -1 of rMachineCodeA[tCurrentHandler]["script"] into tTrailingChar
      switch
         case tInString
            //WE'RE IN A VARIABLE'S STRING LITERAL DEFINITION, USE IT AS-IS
            put tThisChar after rMachineCodeA[tCurrentHandler]["script"]
            break
         case tTrailingChar is lf and tThisChar is lf
         case tTrailingChar is space and tThisChar is space
            //DON'T ALLOW DUPLICATE WHITESPACE
            next repeat
            break
         case tTrailingChar is lf and tThisChar is space
         case tTrailingChar is comma and tThisChar is space
         case tTrailingChar is "=" and tThisChar is space
            //DELETE UNWANTED SPACES
            next repeat
            break
         case tTrailingChar is space and tThisChar is lf
         case tTrailingChar is space and tThisChar is "="
            //DELETE SPACES FROM END OF LINE
            delete char -1 of rMachineCodeA[tCurrentHandler]["script"]
            //break INTENTIONALLY OMITTED
         default
            //USE THIS CHARACTER
            put tThisChar after rMachineCodeA[tCurrentHandler]["script"]
            break
      end switch
      
      //DID WE FINISH BUILDING THIS WORD?
      put false into tFinishedWord
      switch
         case tThisChar is space
            put tThisWord into tLastWord
            put tNextWord into tThisWord
            put empty into tNextWord
            put false into tNewLine
            put true into tFinishedWord
            add 1 to tLineWordNumber
            break
         case tThisChar is lf
            put tThisWord into tLastWord
            put tNextWord into tThisWord
            put empty into tNextWord
            put true into tNewLine
            put true into tFinishedWord
            put 0 into tLineWordNumber
            break
         default
            put tNextWord & tThisChar into tNextWord
            break
      end switch
      
      //IF THIS IS A NEW LINE, RESET THE WORDS
      if tThisChar is lf then
         //IF WE JUST HAD A DECLARATION, FILE IT AWAY FOR STORAGE
         if tInDeclaration then
            //CONSTANTS AND GLOBALS GET FILED INTO 'NONE', LOCALS GO INTO WHERE
            put word 1 of line -1 of rMachineCodeA[tCurrentHandler]["script"] into tHandlerType
            switch
               case kCC_RescopeScriptLocals is false and tHandlerType is "local"
               case kCC_RescopeScriptLocals is true and tHandlerType is "local" and \
                     char 1 of word 2 of line -1 of rMachineCodeA[tCurrentHandler]["script"] is "t"
               case kCC_RescopeGlobals is false and tHandlerType is "global"
               case kCC_RescopeConstants is false and tHandlerType is "constant"
                  put line -1 of rMachineCodeA[tCurrentHandler]["script"] & lf after rMachineCodeA[tCurrentHandler]["declared"][tHandlerType]
                  delete line -1 of rMachineCodeA[tCurrentHandler]["script"]
                  break
               case tHandlerType is "constant"
               case tHandlerType is "global"
               case tHandlerType is "local" //MOVE SCRIPT-LOCALS DEFINED IN HANDLERS
                  put line -1 of rMachineCodeA[tCurrentHandler]["script"] & lf after rMachineCodeA["empty"]["declared"][tHandlerType]
                  delete line -1 of rMachineCodeA[tCurrentHandler]["script"]
                  break
               default
                  //THIS IS A SPECIALIZED DECLARATION, LEAVE IT ALONE FOR NOW
                  break
            end switch
         end if
         
         if the number of lines of rMachineCodeA[tCurrentHandler]["script"] is 1 and \
               tLastWord is word -1 of rMachineCodeA[tCurrentHandler]["script"] then
            put tRawLineNumber - 1 into rMachineCodeA[tCurrentHandler]["lineStartAlt"]
         end if
         
         put false into tExpectingVariable
         put false into tInDeclaration
      end if
      
      //THIRD PROCESSING PASS
      switch
         case tInDefinition and tThisWord is not empty and tNextWord is not empty and \
               (tNextChar is space or tNextChar is lf)
            if tDefinitionLine is not a number then put tRawLineNumber into tDefinitionLine
            if tThisWord is "private" then next repeat //NOT AT THE MEAT YET, KEEP GOING
            
            //WE'VE SEEN A NEW HANDLER DEFINITION, START PUTTING DATA IN THERE NOW INSTEAD
            get line -1 of rMachineCodeA[tCurrentHandler]["script"]
            delete line -1 of rMachineCodeA[tCurrentHandler]["script"]
            
            put tThisWord && tNextWord into tCurrentHandler
            if tLastWord is "private" then put tLastWord & space before tCurrentHandler
            
            if matchText(tCurrentHandler,".+\[") then
               set the itemDel to "["
               put item 1 of tCurrentHandler into tCurrentHandler
            end if
            
            if tCurrentHandler is among the keys of rMachineCodeA then
               //DUPLICATE DEFINITION FOR A PARTICULAR FUNCTION
               answer ("You've declared the same handler twice in the same script:" & lf & tCurrentHandler) with "Abort"
               exit to top
            end if
            
            put tDefinitionLine into rMachineCodeA[tCurrentHandler]["lineStart"]
            put tRawLineNumber into rMachineCodeA[tCurrentHandler]["lineStartAlt"]
            put empty into tDefinitionLine
            
            put (word 1 of tCurrentHandler is "private") into rMachineCodeA[tCurrentHandler]["isPrivate"]
            put it into rMachineCodeA[tCurrentHandler]["script"]
            put false into tInDefinition
            break
         case tThisWord = word -1 of tCurrentHandler and tLastWord is "end"
            //WE REACHED THE END OF THIS HANDLER DEFINITION, GO BACK TO THE GLOBAL NAMESPACE
            put tRawLineNumber into rMachineCodeA[tCurrentHandler]["lineEnd"]
            if tNewLine then subtract 1 from rMachineCodeA[tCurrentHandler]["lineEnd"] //DON'T INCLUDE THE NEXT LINE'S LINE COUNT
            put "empty" into tCurrentHandler
            break
         case tLineWordNumber is 1 and tThisWord is among the words of "local global constant"
            //WE'RE ABOUT TO DECLARE A VARIABLE'S VALUE - DON'T IGNORE STRING LITERALS UNTIL THE NEXT LF
            put true into tInDeclaration
            put true into rMachineCodeA["variables defined on lines"][tRawLineNumber]
            break
         case tNewLine and not matchText(tNextChar,"[A-Za-z0-9]") and tNextWord is among the words of "getProp setProp private function on command before after"
            put true into tInDefinition
            break
         case not tInDeclaration and not tInDefinition and tNextWord is not empty and tThisWord is among the words of "into before after" and \
               (not matchText(tNextChar,"[A-z0-9]"))
            //WE CHECK WHETHER IT'S A KEYWORD LATER IN THE PROCESS - JUST GRAB EVERYTHING FOR NOW
            put true into tExpectingVariable
            put true into rMachineCodeA[tCurrentHandler]["used"][tNextWord]
            break
      end switch
   end repeat
   
   //IF THERE'S NO TRAILING CHAR AFTER THE LAST HANDLER, WE NEED TO MAKE SURE THAT HANDLER STILL ENDS
   if rMachineCodeA[tCurrentHandler]["lineEnd"] is not a number then \
         put tRawLineNumber into rMachineCodeA[tCurrentHandler]["lineEnd"]
end _buildMachineCode


private function _orderedHandlerList @rMachineCodeA
   local tHandlerList, tNewHandlerList
   --
   if kCC_AlphabetizeHandlers then
      //ALPHABETIC HANDLER LIST
      put the keys of rMachineCodeA into tHandlerList
      filter tHandlerList without "*empty*"
      sort lines of tHandlerList ascending text by word -1 of each
      put tHandlerList into tNewHandlerList
   else
      //ORDER OF APPEARANCE HANDLER LIST
      repeat for each key tHandler in rMachineCodeA
         if tHandler is "empty" then next repeat
         put tHandler && rMachineCodeA[tHandler]["lineStart"] & lf after tHandlerList
      end repeat
      sort lines of tHandlerList ascending numeric by word -1 of each
      repeat for each line thisLine in tHandlerList
         put word 1 to -2 of thisLine & lf after tNewHandlerList
      end repeat
   end if
   
   put "empty" & lf before tNewHandlerList
   return tNewHandlerList
end _orderedHandlerList


private function _encodeDefinitionList pList
   local tInString, tNewList
   --
   //CAN'T BE MADE INTO @REFERENCE - ACCESSES SUBKEYS INSIDE ARRAYS
   
   put false into tInString
   repeat with tCharNum = 1 to (the num of chars of pList)
      switch
         case tInString and char tCharNum of pList is quote
            put false into tInString
            break
         case char tCharNum of pList is quote
            put true into tInString
            break
         case not(tInString) and char tCharNum of pList is comma
         case char tCharNum of pList is lf
            put lf after tNewList
            put false into tInString
            next repeat
            break
      end switch
      put char tCharNum of pList after tNewList
   end repeat
   filter tNewList without empty
   if char -1 of tNewList is lf then delete char -1 of tNewList
   return tNewList
end _encodeDefinitionList


private command _buildDeclarationBlocks @rMachineCodeA, pHandlerList
   local tCollapsedVars, tDeclarationBlock, tIndentLevel, tWithoutValues
   local tWithValues
   --
   //FETCH INDENTATION PREFERENCE IF POSSIBLE
   try
      put the customKeys of stack "revPreferences" into tIndentLevel
      filter tIndentLevel with "cScriptEditor,editor,tabdepth*"
      get the tIndentLevel of stack "revPreferences"
      put empty into tIndentLevel
      repeat it
         put space after tIndentLevel
      end repeat
   end try
   if char 1 of tIndentLevel is not space then put empty into tIndentLevel
   
   repeat for each line tHandlerName in pHandlerList
      repeat for each key tVariableType in rMachineCodeA[tHandlerName]["declared"]
         repeat for each key tVariableName in rMachineCodeA[tHandlerName]["declared"][tVariableType]
            //DON'T CHECK PUNISHMENT DECLARATIONS FOR VALIDITY, THEY'RE OBVIOUSLY INVALID
            if kCC_EnforceNamingRules and "$added" is in tVariableName then next repeat
            
            //REMOVE INVALID VARIABLES
            if _varIsInvalid(tHandlerName,tVariableType,tVariableName) then
               delete variable rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName]
               next repeat
            end if
            
            //WRAP BOOLEANS IN QUOTES (REQUIRED FOR STRICT COMPILATION MODE)
            if rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is "false" or \
                  rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is "true" then \
                  put quote & rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] & quote into \
                  rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName]
            
            //MAKE SURE NUMBERS ARE NUMBERS AND NOT STRINGS
            if rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is empty or \
                  char 1 of rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is not quote or \
                  char -1 of rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is not quote or \
                  char 2 to -2 of rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] is not a number then \
                  next repeat
            
            put char 2 to -2 of rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName] into \
                  rMachineCodeA[tHandlerName]["declared"][tVariableType][tVariableName]
         end repeat
         
         combine rMachineCodeA[tHandlerName]["declared"][tVariableType] with lf and "="
         put rMachineCodeA[tHandlerName]["declared"][tVariableType] into tWithValues
         put rMachineCodeA[tHandlerName]["declared"][tVariableType] into tWithoutValues
         
         filter tWithValues without "*="
         set the itemDel to "="
         sort tWithValues ascending text by item 1 of each
         repeat with tLineNum = 1 to (the num of lines of tWithValues)
            put (tVariableType & space) before item 1 of line tLineNum of tWithValues
            put space after item 1 of line tLineNum of tWithValues
            put space before item 2 of line tLineNum of tWithValues
         end repeat
         
         set the itemDel to comma
         put empty into tCollapsedVars
         filter tWithoutValues with "*="
         replace "$added" with empty in tWithoutValues //REMOVE PUNISHMENT TAG FROM INVALID VARIABLES
         sort tWithoutValues ascending text
         put 1 into tLineNum
         repeat until tWithoutValues is empty
            if the num of chars of line tLineNum of tCollapsedVars > kCC_MaxCharsPerVarLine then \
                  add 1 to tLineNum
            if line tLineNum of tCollapsedVars is empty then \
                  put char 1 to -2 of line 1 of tWithoutValues into line tLineNum of tCollapsedVars else \
                  put comma & space & char 1 to -2 of line 1 of tWithoutValues after line tLineNum of tCollapsedVars
            if word 1 of line tLineNum of tCollapsedVars is not tVariableType then
               put tVariableType & space before line tLineNum of tCollapsedVars
               if tHandlerName is not "empty" then put tIndentLevel before line tLineNum of tCollapsedVars
            end if
            delete line 1 of tWithoutValues
         end repeat
         
         if tWithValues is not empty then put lf & tWithValues after tCollapsedVars
         if char 1 of tCollapsedVars is lf then delete char 1 of tCollapsedVars
         put tCollapsedVars into rMachineCodeA[tHandlerName]["declared"][tVariableType]
      end repeat
      
      if tHandlerName is "empty" then
         if rMachineCodeA[tHandlerName]["declared"]["global"] is not empty then \
               put "//>GLOBALS" & lf before rMachineCodeA["empty"]["declared"]["global"]
         if rMachineCodeA[tHandlerName]["declared"]["constant"] is not empty then \
               put "//>CONSTANTS" & lf before rMachineCodeA["empty"]["declared"]["constant"]
         if rMachineCodeA[tHandlerName]["declared"]["local"] is not empty then \
               put "//>LOCALS" & lf before rMachineCodeA["empty"]["declared"]["local"]
      end if
      
      put empty into tDeclarationBlock
      if rMachineCodeA[tHandlerName]["declared"]["global"] is not empty then \
            put rMachineCodeA[tHandlerName]["declared"]["global"] after tDeclarationBlock
      if rMachineCodeA[tHandlerName]["declared"]["constant"] is not empty then \
            put lf & lf & rMachineCodeA[tHandlerName]["declared"]["constant"] after tDeclarationBlock
      if rMachineCodeA[tHandlerName]["declared"]["local"] is not empty then \
            put lf & lf & rMachineCodeA[tHandlerName]["declared"]["local"] after tDeclarationBlock
      repeat until char 1 of tDeclarationBlock is not lf
         delete char 1 of tDeclarationBlock
      end repeat
      
      put tDeclarationBlock into rMachineCodeA[tHandlerName]["declared"]
   end repeat
end _buildDeclarationBlocks


private command _reassembleCode @rMachineCodeA, @rHumanCodeA, @rCommentsA, pHandlerList
   local tComment, tCurrentOrder, tLastHandler, tLine, tLineAfterDefinition
   local tNewHumanCode, tSpacer
   --
   repeat kCC_HandlerSpacing
      put lf after tSpacer //BUILD THE SPACER ONLY ONCE
   end repeat
   
   //SPECIAL HANDLING FOR SCRIPT-SCOPED CODE
   put rCommentsA[1] into tNewHumanCode
   if tNewHumanCode is not empty then put lf & tSpacer after tNewHumanCode
   put rMachineCodeA["empty"]["declared"] after tNewHumanCode
   delete line 1 of pHandlerList //GET RID OF 'EMPTY' HANDLER
   put empty into tLastHandler
   put false into tComment
   
   put 1 into tCurrentOrder
   repeat for each line tHandler in pHandlerList
      add 1 to tCurrentOrder
      if tNewHumanCode is not empty then put lf after tNewHumanCode
      
      put rMachineCodeA[tHandler]["lineStartAlt"] - rMachineCodeA[tHandler]["lineStart"] + 2 \
            into tLineAfterDefinition
      repeat until the num of words of line tLineAfterDefinition of rHumanCodeA[tHandler] > 0
         delete line tLineAfterDefinition of rHumanCodeA[tHandler]
      end repeat
      
      repeat until the num of words of line -2 of rHumanCodeA[tHandler] > 0
         delete line -2 of rHumanCodeA[tHandler]
      end repeat
      
      //INJECT DECLARATIONS INTO HANDLER
      if rMachineCodeA[tHandler]["declared"] is not empty then
         put (rMachineCodeA[tHandler]["lineStartAlt"] - rMachineCodeA[tHandler]["lineStart"])+1 \
               into tLine
         put lf & rMachineCodeA[tHandler]["declared"] after \
               line tLine of rHumanCodeA[tHandler]
         //ENSURE LINE FOLLOWING DECLARATIONS IS THE "--" COMMENT
         add the number of lines of rMachineCodeA[tHandler]["declared"] to tLine
         if the num of words of line tLine+1 of rHumanCodeA[tHandler] = 0 then
            put "--" into line tLine+1 of rHumanCodeA[tHandler]
         end if
         if word 1 of line tLine+1 of rHumanCodeA[tHandler] is not "--" then
            put "--" & lf before line tLine+1 of rHumanCodeA[tHandler]
         end if
      end if
      
      //ADDED tComment TO REMOVE SPACE BETWEEN COMMENT AND HANDLER
      if tNewHumanCode is not empty and "____" is not in tLastHandler and not tComment then put tSpacer after tNewHumanCode
      if "____" is in tHandler then put lf after tNewHumanCode //EXTRA SPACE BEFORE FOLDERS
      put rHumanCodeA[tHandler] after tNewHumanCode
      put rCommentsA[tCurrentOrder] is not empty into tComment
      if tComment then //ONLY ONE LINE BETWEEN FOLDER AND COMMENT
         if "____" is not in tHandler then
            put tSpacer after tNewHumanCode
         else
            put lf after tNewHumanCode
         end if
         put lf & rCommentsA[tCurrentOrder] after tNewHumanCode
      end if
      put tHandler into tLastHandler
   end repeat
   put lf after tNewHumanCode
   
   put tNewHumanCode into rHumanCodeA
end _reassembleCode


private command _tidyCode @rCode
   local tCurrentLine, tLineData, tNewCode
   --
   if not kCC_TidyCode then exit _tidyCode //NOT REQUESTED
   put empty into tNewCode //FASTER TO BUILD A NEW VAR THAN TO WORK IN-PLACE
   put 0 into tCurrentLine
   repeat until tCurrentLine >= the num of lines of rCode
      add 1 to tCurrentLine
      
      //REMOVE TRAILING SPACES
      put line tCurrentLine of rCode into tLineData
      repeat until char -1 of tLineData <> space
         delete char -1 of tLineData
      end repeat
      put tLineData & lf after tNewCode
   end repeat
   put tNewCode into rCode
end _tidyCode


private function _varIsInvalid pVarContext, pVarType, pVarName
   //CAN'T BE MADE INTO @REFERENCE - ACCESSES SUBKEYS INSIDE ARRAYS
   
   switch
      case not(kCC_EnforceNamingRules)
         return false //SHORT CIRCUIT THE REST OF THE SWITCH COMPARISONS
         break
      case pVarType is "local" and pVarContext is not "empty" and kCC_RescopeScriptLocals is true \
            and char 1 of pVarName is not in "st" //DON'T DISALLOW SCRIPT-LOCALS IF RESCOPING
      case pVarType is "local" and pVarContext is not "empty" and char 1 of pVarName is not "t" //HANDLER-LOCALS START WITH T
      case pVarType is "local" and pVarContext is "empty" and char 1 of pVarName is not "s" //SCRIPT-LOCALS START WITH S
      case pVarType is "constant" and char 1 of pVarName is not "k" //CONSTANTS START WITH K
      case pVarType is "global" and char 1 of pVarName is not "g" //GLOBALS START WITH G
         return true
         break
      default
         return false
         break
   end switch
end _varIsInvalid


private function _varIsKeyword pVarName
   //CAN'T BE MADE INTO @REFERENCE - ACCESSES SUBKEYS INSIDE ARRAYS
   
   //YOU MAY NEED TO ADD NEW KEYWORDS HERE THAT I HAVE ACCIDENTALLY OMITTED
   return pVarName is among the words of \
         "back btn button char character control field first fld front group grp image img it item last line me message msg part text the this url word"
end _varIsKeyword


private function _varIsOptional pScript, pVarName
   //CAN'T BE MADE INTO @REFERENCE - ACCESSES SUBKEYS INSIDE ARRAYS
   
   switch
      case not(kCC_RemoveOptionalDeclarations)
         return false
         break
      case matchText(pScript,(".*repeat for each (char|character|item|key|line|token|word) .*" & pVarName & ".* in .*"))
      case matchText(pScript,(".*repeat with .*" & pVarName & ".*=.*to .*"))
         return true
         break
      default
         return false
         break
   end switch
end _varIsOptional


private function _varIsParam pParamBlock, pVarName
   switch
      case char -6 to -1 of pVarName is "$added" //WE PULLED IT DIRECTLY FROM THE PARAMS
      case matchText(pParamBlock,("^@*" & pVarName & "$")) //ONLY PARAM
      case matchText(pParamBlock,("^@*" & pVarName & ",.*")) //FIRST PARAM
      case matchText(pParamBlock,(".*,@*" & pVarName & ",.*")) //MIDDLE PARAM
      case matchText(pParamBlock,(".*,@*" & pVarName & "$")) //LAST PARAM
         if not(kCC_EnforceNamingRules) then return true //RETURN ONLY IF WE DON'T NEED TO CHECK ANY FURTHER
         break
      default
         return false //IT'S NOT A PARAMETER OF ANY KIND
         break
   end switch
   
   //IT IS A PARAMETER, BUT WE NEED TO DETERMINE ITS NAMING VALIDITY
   if not matchText(char 1 of pVarName,"[prx]") then return false //IT DOESN'T START WITH P OR R OR X, DECLARE IT AS PUNISHMENT
   if char 1 of pVarName is "r" then put "@" before pVarName
   if char 1 of pVarName is "x" then put "@" before pVarName
   replace "$added" with empty in pVarName
   switch
      case matchText(pParamBlock,("^" & pVarName & "$")) //ONLY PARAM
      case matchText(pParamBlock,("^" & pVarName & ",.*")) //FIRST PARAM
      case matchText(pParamBlock,(".*," & pVarName & ",.*")) //MIDDLE PARAM
      case matchText(pParamBlock,(".*," & pVarName & "$")) //LAST PARAM
         return true //IT DOES COMPLY
         break
      default
         return false //IT DOES NOT COMPLY
         break
   end switch
end _varIsParam


private function _varIsUnused pHandlerName, pVariableName, @rMachineCodeA
   if not(kCC_RemoveUnusedDeclarations) then return false
   if pHandlerName is not "empty" then \
         return pVariableName is not in rMachineCodeA[pHandlerName]["script"]
   
   //WE NEED TO LOOK AROUND MORE FOR THE GLOBAL SCOPE
   repeat for each key tHandler in rMachineCodeA
      if pVariableName is in rMachineCodeA[tHandler]["script"] then return false
   end repeat
   return true
end _varIsUnused
