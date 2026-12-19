Script "stack_DEV_TOOLS_button_id_2015"

/*
# Name: button "Organize" of card "development tools" of stack "DEV TOOLS"
# ID:   button id 2015 of card id 1002 of stack "DEV TOOLS"
# Hash: akhA6avwLpyu+gSpWh5PQw==
*/


//>LOCALS
local sLeftMonitor, sPrimaryMonitor, sRightMonitor


on mouseEnter
     local tArrayBrowser, tBottom, tRectA, tRight, tScreenRects
     local tSingleMonitorRect
     
     if the controlKey is "up" then exit mouseEnter
     
     --OPTION PUTS SCRIPT EDITOR ON MONITOR TO THE RIGHT
     --SHIFT PUTS SCRIPT EDITOR ON MONITOR 1
     
     set hidepalettes to false
     put the screenrects into tScreenRects
     put exists(stack "arrayBrowser") into tArrayBrowser
     put line 1 of the screenrects into tRectA[1]
     if line 2 of the screenrects is not empty then put line 2 of the screenrects into tRectA[2]
     if line 3 of the screenrects is not empty then put line 3 of the screenrects into tRectA[3]
     if line 4 of the screenrects is not empty then put line 3 of the screenrects into tRectA[4]
     
     --FIGURE OUT MONITOR PLACEMENT
     --tRectA[sPrimaryMonitor] IS ALWAYS PRIMARY MONITOR
     repeat for each key xKey in tRectA
          switch
               case char 1 of tRectA[xKey] is "-"
                    --THIS MONITOR IS LEFT OF PRIMARY
                    put xKey into sLeftMonitor
                    break
                    
               case char 1 of tRectA[xKey] = 0
                    --THIS IS THE PRIMARY MONITOR
                    put xKey into sPrimaryMonitor
                    break
                    
               default
                    --THIS MONITOR IS RIGHT OF PRIMARY
                    put xKey into sRightMonitor
                    break
          end switch
     end repeat
     
     if the num of lines of tScreenRects > 1 then
          if not exists(stack "revNewScriptEditor 1") then exit mouseEnter
          --WORKING WITH MULTIPLE MONITORS
          switch
               --SHIFT KEY IS DOWN - FULL SCREEN arrayBrowser ON PRIMARY MONITOR AND FULL SCREEN SCRIPT EDITOR ON MONITOR TO THE RIGHT
               case tArrayBrowser and the shiftKey is "down" and the optionKey is "up"
                    --SCRIPT EDITOR
                    add 100 to item 2 of tRectA[sPrimaryMonitor]
                    subtract 10 from item 4 of tRectA[sPrimaryMonitor]
                    set the rect of stack "revNewScriptEditor 1" to tRectA[sPrimaryMonitor]
                    
                    --arrayBrowser
                    set the width of stack "arrayBrowser" to 500
                    set the height of stack "arrayBrowser" to 500
                    set the left of stack "arrayBrowser" to item 1 of tRectA[sRightMonitor] + 10
                    set the top of stack "arrayBrowser" to item 2 of tRectA[sRightMonitor] + 50
                    exit switch
                    break
                    
                    --OPTION KEY UP - BOTH arrayBrowser AND SCRIPT EDITOR ON MONITOR TO THE RIGHT
               case tArrayBrowser and the optionKey is "down" and the shiftKey is "up"
                    --SCRIPT EDITOR
                    add 50 to item 2 of tRectA[sRightMonitor]
                    set the rect of stack "revNewScriptEditor 1" to tRectA[sRightMonitor]
                    
                    --arrayBrowser
                    set the width of stack "arrayBrowser" to 500
                    set the height of stack "arrayBrowser" to 500
                    set the right of stack "arrayBrowser" to item 3 of tRectA[sPrimaryMonitor] - 10
                    set the top of stack "arrayBrowser" to item 2 of tRectA[sPrimaryMonitor] + 50
                    exit switch
                    break
                    
                    --SHIFT KEY IS DOWN - SCRIPT EDITOR ON PRIMARY MONITOR
               case tArrayBrowser is false and the shiftKey is "down" and the optionKey is "up"
                    --SCRIPT EDITOR
                    add 100 to item 2 of tRectA[sPrimaryMonitor]
                    subtract 10 from item 4 of tRectA[sPrimaryMonitor]
                    set the rect of stack "revNewScriptEditor 1" to tRectA[sPrimaryMonitor]
                    exit switch
                    break
                    
                    --OPTION KEY UP - SCRIPT EDITOR FULL SCREEN ON MONITOR TO THE RIGHT
               case tArrayBrowser is false and the optionKey is "down"
                    --SCRIPT EDITOR
                    add 50 to item 2 of tRectA[sRightMonitor]
                    set the rect of stack "revNewScriptEditor 1" to tRectA[sRightMonitor]
                    exit switch
                    break
          end switch
          
     else
          --WORKING WITH SINGLE MONITOR
          --SCRIPT EDITOR
          put item 3 of the screenRect into tRight
          put item 4 of the screenRect into tBottom
          
          put line 1 of the screenrects into tSingleMonitorRect
          add 100 to item 1 of tSingleMonitorRect
          add 120 to item 2 of tSingleMonitorRect
          if item 3 of the screenRect > 2000 then
               put .55 * item 3 of tSingleMonitorRect into item 3 of tSingleMonitorRect
          else
               put .75 * item 3 of tSingleMonitorRect into item 3 of tSingleMonitorRect
          end if
          subtract 40 from item 4 of tSingleMonitorRect
          if exists(stack "revNewScriptEditor 1") then set the rect of stack "revNewScriptEditor 1" to tSingleMonitorRect
     end if
     
     if exists(stack "revTools") then
          set the topleft of stack "revTools" to 1,(tBottom-60)
     end if
     
     if exists(stack "revArrayBrowser") and exists (stack "revNewScriptEditor 1") then
          --MAY NEED TO ADJUST THIS A BIT WHEN ONLY USING LAPTOP MONITOR
          set the left of stack "revArrayBrowser" to (the right of stack "revNewScriptEditor 1") + 2 --PERFECT WHEN AT WORK
          set the bottom of stack "revArrayBrowser" to the bottom of stack "revNewScriptEditor 1"
     else
          if exists(stack "revArrayBrowser") then set the topleft of stack "revArrayBrowser" to (tRight*.5),(tBottom-200) --GOOD FOR SMALLER MONITORS
     end if
end mouseEnter
