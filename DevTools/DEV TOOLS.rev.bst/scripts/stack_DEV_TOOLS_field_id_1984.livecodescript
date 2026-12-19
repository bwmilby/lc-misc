Script "stack_DEV_TOOLS_field_id_1984"

/*
# Name: field "id output" of card "development tools" of stack "DEV TOOLS"
# ID:   field id 1984 of card id 1002 of stack "DEV TOOLS"
# Hash: +44wuRp45e3ceatr+25Z7w==
*/


//>GLOBALS
global gCanelaTimerFinalLogA, gCanelaTimerLogA, gCanelaTimerStartTime
global gCanelaTimerTotalTime

//>LOCALS
local sSavedStack



private command ____saveStackRequest
end ____saveStackRequest
on saveStackRequest
    //COMMENTING CODE BECAUSE NOT USING ANY LONGER
    --     local tStackName

    --     if not the hilited of btn "lc legacy" of stack "dev tools" then exit saveStackRequest --
    --     switch
    --          case char 1 of the version >= 8
    --               put the short name of this stack into tStackName
    --               if not sSavedStack then send "csi_saveStack" && tStackName to me in 200 millisecs else put empty into sSavedStack
    --               break
    --          default
    --               if the version = "6.1.3" then set the stackFileVersion to 2.7 else set the stackFileVersion to 5.5
    --               break
    --     end switch
    pass saveStackRequest
end saveStackRequest


command csi_saveStack pStackName
    put true into sSavedStack
    do "save stack" && quote & pStackName & quote && "with format 5.5" --into tProcess
end csi_saveStack



private command ____TIMER
end ____TIMER
command csi_timerStart
    put "hello world"

    ##TIMING CODE - START
    delete var gCanelaTimerLogA
    delete var gCanelaTimerTotalTime
    put the long millisecs into gCanelaTimerStartTime
end csi_timerStart


command csi_timerLabel pMarkerSpot, pLabel
    local tID

    ##DEV WANTS TO TIME A SETION OF CODE INSIDE A BIGGER TIMER
    if pLabel is empty then put "label" into pLabel

    --GENERATE NEW ID FOR STARTING INNER TIMER
    if pMarkerSpot = "start" then
         put uuid() into tID
         put tID into gCanelaTimerLogA[pLabel]["lastID"]
    else
         put gCanelaTimerLogA[pLabel]["lastID"] into tID
    end if

    --RECORD EVENT TIMING
    if gCanelaTimerLogA[pLabel][tID] is empty then
         --STORE START TIME
         put the long millisecs into gCanelaTimerLogA[pLabel][tID]
    else
         --CALCULATE FINAL TIME
         put (the long millisecs) - gCanelaTimerLogA[pLabel][tID] into gCanelaTimerLogA[pLabel][tID]
    end if
end csi_timerLabel


command csi_timerEnd
    local tArrayA, tAverage, tElementCount, tInnerTimerTotal
    local tListOfTimes, tMax, tMedian, tMin, tMode, tModeCount
    local tmp, tmpA, tResults, tReturnTotalTimeValue, tTimesSorted

    put empty into gCanelaTimerFinalLogA

    --CLEAN gCanelaTimerLogA BEFORE PROCESSING DATA
    repeat for each key xLabelKey in gCanelaTimerLogA
         delete var gCanelaTimerLogA[xLabelKey]["lastID"]

         --ADD UP EACH TIME FOR THIS LABEL
         put 0 into tInnerTimerTotal
         repeat for each key xIDKey in gCanelaTimerLogA[xLabelKey]
              add gCanelaTimerLogA[xLabelKey][xIDKey] to tInnerTimerTotal
         end repeat

         if tInnerTimerTotal is a number then

              --COUNT ITERATIONS
              put the num of elements of gCanelaTimerLogA[xLabelKey] into tElementCount

              --SORT DATA
              put 0 into tTimesSorted
              repeat for each key xID in gCanelaTimerLogA[xLabelKey]
                   put gCanelaTimerLogA[xLabelKey][xID] & lf after tTimesSorted
              end repeat
              sort tTimesSorted ascending numeric


              #####

              --AVERAGE/MEAN
              put tInnerTimerTotal / tElementCount into tAverage

              --MODE (value that occurs most often)
              put empty into tArrayA
              repeat for each line xValue in tTimesSorted
                   add 1 to tArrayA[xValue]
              end repeat
              combine tArrayA using lf and ":"
              set the itemDel to colon
              sort lines of tArrayA descending numeric by item 2 of each
              if (item 2 of line 1 of tArrayA) <> (item 2 of line 2 of tArrayA) then
                   put item 1 of line 1 of tArrayA into tMode
                   put item 2 of line 1 of tArrayA into tModeCount
              else
                   put "n/a" into tMode
              end if

              --MEDIAN (odd elements: middle element, even elements: two middle elements averaged)
              replace lf with comma in tTimesSorted
              put median(tTimesSorted) into tMedian

              --MAX (largest value)
              put max(tTimesSorted) into tMax

              --MIN (smallest value)
              put min(tTimesSorted) into tMin

              #####
              --CONVERT TIMING AS NEEDED
              set the itemDel to comma
              put "tInnerTimerTotal,tMin,tMax,tMedian,tMode,tAverage" into tListOfTimes

              repeat for each item xItem in tListOfTimes
                   if value(xItem) is a number then
                        put csi_convertTime(value(xItem)) into tmp
                        put tmp into tmpA[xItem]
                   else
                        put value(xItem) into tmpA[xItem] --MODE WILL NEED THIS WHEN THERE IS NO MODE VALUE
                   end if
              end repeat

              #####

              --BUILD ARRAY WITH LABEL VALUES
              put "*" & xLabelKey & "*" & lf into gCanelaTimerFinalLogA[xLabelKey] --TITLE
              put "iterations:" && tElementCount & lf after gCanelaTimerFinalLogA[xLabelKey] --ITERATIONS
              put "time:" && tmpA["tInnerTimerTotal"] & lf after gCanelaTimerFinalLogA[xLabelKey] --LABLE TOTAL
              put "avg/mean:" && tmpA["tAverage"] & lf after gCanelaTimerFinalLogA[xLabelKey] --AVERAGE
              put "mode:" && tmpA["tMode"] & lf after gCanelaTimerFinalLogA[xLabelKey] --MODE
              put "mode count:" && tModeCount & lf after gCanelaTimerFinalLogA[xLabelKey] --MODE COUNT
              put "median:" && tmpA["tMedian"] & lf after gCanelaTimerFinalLogA[xLabelKey] --MEDIAN
              put "max:" && tmpA["tMax"] & lf after gCanelaTimerFinalLogA[xLabelKey] --MAX
              put "min:" && tmpA["tMin"] & lf after gCanelaTimerFinalLogA[xLabelKey] --MIN
         end if
    end repeat

    put csi_convertTime((the long millisecs - gCanelaTimerStartTime)) into gCanelaTimerFinalLogA["csFinalTiming"]

    --OUTPUT RESULTS TO MESSAGE BOX
    put "Total time:" && gCanelaTimerFinalLogA["csFinalTiming"] & lf & lf into tResults
    put gCanelaTimerFinalLogA["csFinalTiming"] into tReturnTotalTimeValue
    delete var gCanelaTimerFinalLogA["csFinalTiming"]
    repeat for each key xLabel in gCanelaTimerFinalLogA
         put gCanelaTimerFinalLogA[xLabel] & lf after tResults
    end repeat

    put tResults & lf after message box

    return tReturnTotalTimeValue
end csi_timerEnd


private function csi_convertTime pTime
    put round(pTime,4) && "millisecs" into pTime

    --CONVERT TO SECONDS
    if word 1 of pTime > 500 then
         delete word 2 to -1 in pTime
         put pTime/1000 into pTime
         put round(pTime,2) && "secs" into pTime
    else
         --NEED TO RETURN HERE OR CONVERTS BELOW WILL RUN WHEN THEY SHOULDN'T
         return pTime
    end if

    --CONVERT TO MINUTES
    if word 1 of pTime > 60 then
         delete word 2 to -1 in pTime
         put pTime/60 into pTime
         put round(pTime,2) && "mins" into pTime
    end if

    --CONVERT TO HOURS
    if word 1 of pTime > 60 then
         delete word 2 to -1 in pTime
         put pTime/60 into pTime
         put round(pTime,2) && "hours" into pTime
    end if

    return pTime
end csi_convertTime



private command ____DEV_TOOLS
end ____DEV_TOOLS
on mouseMove
    local tData, tObject, tStack

    if the vis of stack "dev tools" is false then pass mouseMove

    --WHICH OBJECT ARE WE HOVERING OVER?
    put the mouseControl into tObject
    put word 2 of tObject into tObject --KEEP THE NUMERICAL VALUE
    if tObject is empty then pass mouseMove

    put the mouseStack into tStack
    if tStack is empty then pass mouseMove
    if "stack id" is in tStack then pass mouseMove

    put the long name of control tObject of stack tStack into tData

    --REMOVE THE TRAILING DATA THAT WE DO NOT NEED
    set the itemdel to quote
    delete the last item of tData
    delete char -11 to -1 of tData

    --ADD IN THE STACK NAME
    if the mainstack of this stack is not empty then
         put " of stack " & quote & the mainstack of this stack & quote after tData
    end if

    --OPTIONALLY PLACE CONTROL'S PATH IN THE CLIPBOARD
    if the optionKey is "down" and the commandKey is "up" then set the clipboardData to tData

    --JUMP OUT WHEN PROJECT BROWSER IS IN PLAY
    if "revIDEProjectBrowser" is in tData then pass mouseMove

    --THIS CODE ADJUSTS THE HANDLER FIELD COLORS TO BETTER WORK WITH LIVECODES COLOR SCHEME FOR DARK THEMES
    if item 1 of the version >=9 then
         if "revNewScriptEditor 1" is in tData and the shiftKey is "down" then
              if exists (field "Handlers" of group "Left Handler List" of group "Left Bar" of card "Main" of stack "revNewScriptEditor 1") then \
                          set the foregroundcolor of field "Handlers" of group "Left Handler List" of group "Left Bar" of card "Main" of stack "revNewScriptEditor 1" to 200,200,200
         end if
    end if

    --     --SHOW FIELD CONTENTS
    --     if word 1 of tData is "field" and "id output" is not in tData then
    --          put "   " & line 1 of control tObject of stack tStack after tData
    --     end if

    --ID INFO
    put lf & "ID: " & the ID of control tObject of stack tStack after tData

    --LAYER INFO
    put "   Layer:" && the layer of control tObject of stack tStack after tData

    --LOCK INFO
    try
         put "   Lock:" && the lockText of control tObject of stack tStack after tData
    end try

    --AUTO HILITE
    try
         put "   autoHilite:" && the autoHilite of control tObject of stack tStack after tData
    end try

    --WIDTH AND HEIGHT INFO
    put "    " & "Width:" && the width of control tObject of stack tStack after tData
    put "    " & "Height:" && the height of control tObject of stack tStack after tData

    --LEFT AND RIGHT INFO
    put "    " & "Left:" && the left of control tObject of stack tStack after tData
    put "    " & "Top:" && the top of control tObject of stack tStack after tData
    put "    " & "Right:" && the right of control tObject of stack tStack after tData
    put "    " & "Bottom:" && the bottom of control tObject of stack tStack after tData

    --TAB STOPS
    if word 1 of tData is "field" then put  "    " & "TabStops:" && the tabstops of control tObject of stack tStack after tData

    --PRESENT THE INFO
    lock screen
    put tData into fld "id output" of stack "dev tools"

    --COLORIZE
    set the foregroundColor of line 1 of fld "id output" of stack "dev tools" to 255,255,0
    unlock screen

    pass mouseMove
end mouseMove


on rawKeyDown pKey
    local tHidden, tStackList, tTool, tVersion, tVis

    //LOOKS LIKE MODERN VERSIONS OF LC NO LONGER NEED THIS CODE
    --     if pKey is 65309 then --SCROLL WHEEL UP
    --          if short name of target is "script" or short name of target is "handlers" then
    --               set the vScroll of target to (vScroll of target - 30)
    --          end if
    --          exit rawKeyDown
    --     end if

    --     if pKey is 65308 then --SCROLL WHEEL DOWN
    --          if short name of target is "script" or short name of target is "handlers" then
    --               set the vScroll of target to (vScroll of target + 30)
    --          end if
    --          exit rawKeyDown
    --     end if


    if the commandKey is "down" then
         set the itemDel to "."
         switch pKey
              --LIVECODE PROJECT BROWSER
              case 101 --E
                   put the stacks into tStackList
                   put the version into tVersion
                   switch
                        case item 1 of tVersion >= 8
                             if "revIDEprojectBrowser" is not in tStackList then
                                  modeless stack "revIDEprojectBrowser"
                             else
                                  close stack "revIDEprojectBrowser"
                             end if
                             break

                        case item 1 of tVersion < 8
                             if "revProjectBrowser" is not in tStackList then
                                  modeless stack "revProjectBrowser"
                             else
                                  close stack "revProjectBrowser"
                             end if
                             break
                   end switch
                   break
         end switch
         set the itemDel to comma
    end if


    if the controlKey is "down" then
         switch pKey
              --HANDLER LIST CONTROL
              case 65451 --NUM PAD FORWARD SLASH
              case 61 --REGULAR FORWARD SLASH
                   toggleHandlerList
                   break

                   --HIDE BOTTOM PANE CONTROL
              case 65450 --NUM PAD * KEY
              case 56 --REGULAR * KEY
                   cdt_toggleBottomPane
                   break

                   --TOGGLE BROWSE/POINTER MODES
              case 65289 --TAB KEY
                   put the tool into tTool
                   if word 1 of tTool is "pointer" then choose browse tool else choose pointer tool
                   break

                   --TOGGLE SHOWING NAVIGATOR
              case 65456 --NUM PAD ZERO
              case 48 --REGULAR ZERO KEY
                   if there is not a stack "revNavigator" then break
                   put (the cIamhidden of stack "revnavigator") into tHidden
                   if tHidden then
                        dispatch "setVisNavigator" to fld "navigator title" of stack "revNavigator" with true
                   else
                        dispatch "setVisNavigator" to fld "navigator title" of stack "revNavigator" with false
                   end if
                   break
         end switch
    end if



    if the optionKey is "down" then
         switch pKey
              --SHOW/HIDE DEV TOOLS
              case 122 --Z KEY
                   put the vis of stack "dev tools" into tVis
                   set the vis of stack "dev tools" to not(tVis)
                   exit rawKeyDown
                   break

                   --SHOW/HIDE MENUBAR
              case 32 --SPACE BAR
                   if the CSmenubar of stack "dev tools" is true then
                        hide menubar
                        set the CSmenubar of stack "dev tools" to false
                   else
                        show menubar
                        set the CSmenubar of stack "dev tools" to true
                   end if
                   break
         end switch
    end if

    pass rawKeyDown
end rawKeyDown

-- commenting out as it does not work well with OXT-Beyond
/*
command seColorizationLoadScheme pScheme, @rPreferencesArray
    if not the hilite of button "Dark Theme" of card "development tools" of stack "DEV TOOLS" then
         put "group commands none 73,116,200" & return & \
                     "group properties none 50,50,50" & return & \
                     "group functions none 246,127,23" & return & \
                     "class error none 255,0,0" & return & \
                     "class singlecomment bold 250,175,190" & return & \
                     "class multicomment italic 250,175,190" & return & \
                     "class identifier none 50,50,50" & return & \
                     "class literal none 50,50,50" & return & \
                     "class number none 50,50,50" & return & \
                     "class keyword none 50,50,50" & return & \
                     "class operator none 50,50,50" & return & \
                     "class continuation none 50,50,50" & return & \
                     "keyword command none 50,50,50" & return & \
                     "keyword private none 50,50,50" & return & \
                     "keyword on none 155,155,0" & return & \
                     "keyword end none 155,155,0" & return & \
                     "keyword if none 155,155,0" & return & \
                     "keyword then none 155,155,0" & return & \
                     "keyword else none 155,155,0" & return & \
                     "keyword function none 155,155,0" & return & \
                     "keyword setprop none 50,50,50" & return & \
                     "keyword getprop none 50,50,50" & return & \
                     "keyword repeat none 155,155,0" & return & \
                     "keyword switch none 155,155,0" & return & \
                     "keyword try none 155,155,0" & return & \
                     "keyword catch none 155,155,0" & return & \
                     "keyword case none 155,155,0" & return & \
                     "keyword default none 155,155,0" & return & \
                     "keyword finally none 155,155,0" & return & \
                     "keyword next none 155,155,0" & return & \
                     "keyword ; none 155,155,0" & return & \
                     "keyword exit none 155,155,0" & return into rPreferencesArray["colorization,config"]
         break
         pass seColorizationLoadScheme
    end if

    switch pScheme
         case "default"
              put "group commands none 173,216,230" & return & \
                          "group properties none 252,252,252" & return & \
                          "group functions none 246,127,23" & return & \
                          "class error none 255,0,0" & return & \
                          "class singlecomment bold 250,175,190" & return & \
                          "class multicomment italic 250,175,190" & return & \
                          "class identifier none 252,252,252" & return & \
                          "class literal none 252,252,252" & return & \
                          "class number none 252,252,252" & return & \
                          "class keyword none 252,200,252" & return & \
                          "class operator none 252,252,252" & return & \
                          "class continuation none 252,252,252" & return & \
                          "keyword command none 252,252,252" & return & \
                          "keyword private none 252,252,252" & return & \
                          "keyword on none 255,255,0" & return & \
                          "keyword end none 255,255,0" & return & \
                          "keyword if none 255,255,0" & return & \
                          "keyword then none 255,255,0" & return & \
                          "keyword else none 255,255,0" & return & \
                          "keyword function none 255,255,0" & return & \
                          "keyword setprop none 252,252,252" & return & \
                          "keyword getprop none 252,252,252" & return & \
                          "keyword repeat none 255,255,0" & return & \
                          "keyword switch none 255,255,0" & return & \
                          "keyword try none 255,255,0" & return & \
                          "keyword catch none 255,255,0" & return & \
                          "keyword case none 255,255,0" & return & \
                          "keyword default none 255,255,0" & return & \
                          "keyword finally none 255,255,0" & return & \
                          "keyword next none 255,255,0" & return & \
                          "keyword ; none 255,255,0" & return & \
                          "keyword exit none 255,255,0" & return into rPreferencesArray["colorization,config"]
              --set the ink of field "Script" of grp "Editor" of cd "Main" of stack "revNewScriptEditor 1" to "blendSrcOver"
              break

              --COBALT
              --IDEAL BACKGROUND: 23,47,82
              --IDEAL HILITECOLOR: 62,62,23
         case "revolution classic"
              put "group commands none 0,255,192" & return & \
                          "group properties none 255,98,140" & return & \
                          "group functions none 0,255,192" & return & \
                          "group structures none 202,5,23" & return & \
                          "class error none 255,30,0" & return & \
                          "class singlecomment none 0,160,255" & return & \
                          "class multicomment none 0,160,255" & return & \
                          "class identifier none 225,239,255" & return & \
                          "class literal none 58,217,0" & return & \
                          "class number none 58,217,0" & return & \
                          "class keyword none 225,239,255" & return & \
                          "class operator none 225,239,255" & return & \
                          "keyword on none 255,255,0" & return & \
                          "keyword command none 255,255,0" & return & \
                          "keyword private none 255,255,0" & return & \
                          "keyword end none 255,255,0" & return & \
                          "keyword if none 255,255,0" & return & \
                          "keyword then none 255,255,0" & return & \
                          "keyword else none 255,255,0" & return & \
                          "keyword function none 255,255,0" & return & \
                          "keyword setprop none 226,239,255" & return & \
                          "keyword getprop none 226,239,255" & return & \
                          "keyword repeat none 255,255,0" & return & \
                          "keyword switch none 255,255,0" & return & \
                          "keyword try none 255,255,0" & return & \
                          "keyword catch none 255,255,0" & return & \
                          "keyword case none 255,255,0" & return & \
                          "keyword default none 255,255,0" & return & \
                          "keyword finally none 255,255,0" into rPreferencesArray["colorization,config"]
              --set the ink of field "Script" of grp "Editor" of cd "Main" of stack "revNewScriptEditor 1" to "blendDifference"
              break

         case "no colorization"
              put "group commands none 0,0,0" & return & \
                          "group properties none 0,0,0" & return & \
                          "group functions none 0,0,0" & return & \
                          "class error none 0,0,0" & return & \
                          "class singlecomment none 0,0,0" & return & \
                          "class multicomment none 0,0,0" & return & \
                          "class identifier none 0,0,0" & return & \
                          "class literal none 0,0,0" & return & \
                          "class number none 0,0,0" & return & \
                          "class keyword none 0,0,0" & return & \
                          "class operator none 0,0,0" & return & \
                          "keyword on none 0,0,0" & return & \
                          "keyword end none 0,0,0" & return & \
                          "keyword if none 0,0,0" & return & \
                          "keyword then none 0,0,0" & return & \
                          "keyword else none 0,0,0" & return & \
                          "keyword function none 0,0,0" & return & \
                          "keyword setprop none 0,0,0" & return & \
                          "keyword getprop none 0,0,0" & return & \
                          "keyword repeat none 0,0,0" & return & \
                          "keyword switch none 0,0,0" & return & \
                          "keyword try none 0,0,0" & return & \
                          "keyword catch none 0,0,0" & return & \
                          "keyword case none 0,0,0" & return & \
                          "keyword default none 0,0,0" & return & \
                          "keyword finally none 0,0,0" into rPreferencesArray["colorization,config"]
              break
    end switch
end seColorizationLoadScheme
*/
