Script "stack_SSE_card_id_1002"

/*
# Name: card id 1002 of stack "SSE"
# ID:   card id 1002 of stack "SSE"
# Hash: oBISza1G/sptGb1e2RCMYA==
*/


local sTemplatePropsA
local sSkipSets         // custom property sets to skip
local sSkipKeys         // custop property keys to skip (default set only)
local sMissingTemplates // array of missing template props
local sFailedExports    // stacks with export errors
local sStackPath        // path of current stack being worked
local sUnplacedGroup    // current group is not placed on any cards
local sScriptObject

local sStack
local sStackTree

on preOpenStack
   start using font file (specialFolderPath("resources") & \
         "SourceCodePro-Regular.ttf")
end preOpenStack


on LoadStack
   local tStackName
   --
   getTemplateProps
   --
   put field "Stack" into sStack
   put char 1 to 8 of url ("binfile:" & sStack) into \
         field "Version" of me
   lock messages
   put the long id of stack sStack into sStack
   unlock messages
   put sStack & lf & lf into field "Script" of me
   --
   put empty into sStackTree
   put the short name of sStack into tStackName
   put tStackName into sStackTree["#mainstack"]
   getStackData tStackName, sStackTree
   repeat for each line tSubstack in sStackTree[tStackName]["#substacks"]
      getStackData tSubstack, sStackTree
   end repeat
   --
   set the arraydata of widget "StackTree" of me to sStackTree
end LoadStack

command getStackData pStackName, @xDataA
   local tStackLongID, tObjectID, tObjectLongID, tObjectLongName, tAddress
   --
   put "stack" && _q(pStackName) into tStackLongID
   if pStackName is not xDataA["#mainstack"] then
      put " of stack" && _q(xDataA["#mainstack"]) after tStackLongID
   else
      put _sort(the substacks of tStackLongID) into \
            xDataA[pStackName]["#substacks"]
   end if
   --
   put pStackName into tAddress[1]
   getUniqueProps tStackLongID, xDataA, tAddress
   getPropertySets tStackLongID, xDataA, tAddress
   put "childcontrols" into tAddress[2]
   --
   put tStackLongID into xDataA[pStackName]["longID"]
   put _sort(the backgroundIDs of tStackLongID) into xDataA[pStackName]["backgroundIDs"]
   put _sort(the sharedGroupIDs of tStackLongID) into xDataA[pStackName]["sharedGroupIDs"]
   put _sort(the cardIDs of tStackLongID) into xDataA[pStackName]["cardIDs"]
   --
   // Manually build all long IDs so that the short stack name is used
   // and to ensure that references do not change based on whether a
   // card has been visited and which card is currently selected
   --
   // save background and shared group scripts and objects
   repeat for each line tObjectID in xDataA[pStackName]["sharedGroupIDs"]
      // background/shared groups can provide inconsistent long IDs
      // force a short version that does not use group/card
      put "bkgnd id" && tObjectID && "of" && tStackLongID into tObjectLongID
      put _longName(tObjectLongID, tStackLongID) into tObjectLongName
      put "bkgnd" into word 1 of tObjectLongName
      --
      try
         get the cardids of tObjectLongID
         put (it is empty) into sUnplacedGroup
      catch e
         put true into sUnplacedGroup
      end try
      if sUnplacedGroup then
         _log "Unplaced:" && tObjectLongID
         put true into xDataA[tAddress][tObjectID]["#unplaced"]
      end if
      --
      getUniqueProps tObjectLongID, xDataA, tAddress
      getPropertySets tObjectLongID, xDataA, tAddress
      getChildControlData pStackName, xDataA, tObjectLongID, tObjectLongName, tAddress
   end repeat
   --
   // save card scripts and objects
   repeat for each line tObjectID in xDataA[pStackName]["cardIDs"]
      put "card id" && tObjectID && "of" && tStackLongID into tObjectLongID
      put _longName(tObjectLongID, tStackLongID) into tObjectLongName
      getUniqueProps tObjectLongID, xDataA, tAddress
      getPropertySets tObjectLongID, xDataA, tAddress
      getChildControlData pStackName, xDataA, tObjectLongID, tObjectLongName, tAddress
   end repeat
end getStackData

command getChildControlData \
      pStackName,      /* stack short name            */ \
      @xDataA,         /* export data array           */ \
      pObjectLongID,   /* long ID of parent control   */ \
      pObjectLongName, /* long name of parent control */ \
      pAddress         /* address in data array       */
   local tChildControlIDs, tControlLongID, tControlLongName, tSharedGroupIDs
   local tStackLongID, tIndex
   --
   try
      if the dgProps["Control Type"] of pObjectLongID is "Data Grid" then
         // do not export the automatically generated dgGrid groups and controls
         put "#data grid group" into xDataA[pAddress]["childcontrols"]
         exit getChildControlData
      end if
      --
      put the childControlIDs of pObjectLongID into tChildControlIDs
      if tChildControlIDs is empty then exit getChildControlData
   catch tError
      exit getChildControlData
   end try
   --
   //_log "getChildControlData" && pObjectLongID
   put xDataA[pStackName]["longID"] into tStackLongID
   put xDataA[pStackName]["sharedGroupIDs"] into tSharedGroupIDs
   --
   put item 2 of the extents of pAddress into tIndex
   put word 3 of pObjectLongID into pAddress[tIndex + 1]
   --
   if xDataA[pAddress]["customproperties"]["viewProp"] is not empty then
      // do not export data view group child controls
      put "#data view group" into xDataA[pAddress]["childcontrols"]
      exit getChildControlData
   end if
   --
   put "childcontrols" into pAddress[tIndex + 2]
   --
   repeat for each line tControlID in tChildControlIDs
      if tControlID is among the lines of tSharedGroupIDs then
         put "#shared group" into xDataA[pAddress][tControlID]
         next repeat
      end if
      put the abbreviated id of control id tControlID of tStackLongID && "of" \
            && pObjectLongID into tControlLongID
      if there is no tControlLongID then next repeat
      put _longName(tControlLongID, pObjectLongName) into tControlLongName
      getUniqueProps tControlLongID, xDataA, pAddress
      getPropertySets tControlLongID, xDataA, pAddress
      getChildControlData pStackName, xDataA, tControlLongID, tControlLongName, pAddress, pPath
   end repeat
end getChildControlData

command getUniqueProps pObject, @xDataA, pAddress
   local tKind, tProps, tControl, tIndex
   --
   //_log "getUniqueProps" && pObject
   put word 1 of pObject into tKind
   if tKind is "stack" then
      put the short name of pObject into tControl
   else
      put word 3 of pObject into tControl
      put item 2 of the extents of pAddress into tIndex
      put tControl into pAddress[tIndex + 1]
   end if
   --
   // getting properties of a colorPalette or toolbar crashes HyperXTalk
   // using a try block does not prevent the crash, so we skip it entirely
   if tKind is among the items of "colorPalette,toolbar" then
      put "%no properties%" into xDataA[pAddress]["properties"]
   else
      try
         put the properties of pObject into xDataA[pAddress]["properties"]
      catch e
         put "%no properties%" into xDataA[pAddress]["properties"]
      end try
   end if
   put sTemplatePropsA[tKind] into tProps
   --
   if tKind is "widget" then
      put the kind of pObject into xDataA[pAddress]["$kind"]
      //_log "exporting widget" && pObject & lf & xDataA[pAddress]["$kind"]
      // widgets without export code crash HyperXTalk, so we skip them
      if xDataA[pAddress]["$kind"] is not among the items of \
            "com.livecode.widget.colorSwatch,com.livecode.widget.gradientRampEditor," \
            & "com.livecode.widget.tile" then
         export pObject to array xDataA[pAddress]
      end if
      put the id of pObject into tProps["id"]
      put the rect of pObject into tProps["rect"]
      put the short name of pObject into tProps["name"]
      put tProps into xDataA[pAddress]["properties"]
      put empty into tProps
   else if tKind is "field" and xDataA[pAddress]["properties"]["sharedText"] is false \
         and pAddress[3] is in xDataA[pAddress[1]]["sharedGroupIDs"] then
      getNonSharedText pObject, xDataA, pAddress
   else if tProps is empty then
      _log tKind && "does not have property template"
      put true into sMissingTemplates[tKind]
   end if
   --
   local tKeys
   put the keys of xDataA[pAddress]["properties"] into tKeys
   repeat for each line l in tKeys
      if xDataA[pAddress]["properties"][l] is tProps[l] then
         delete variable xDataA[pAddress]["properties"][l]
      end if
   end repeat
   // HXT added `markdownText` but it duplicates data already captured
   // Removing the key and only keeping the `htmltext` export
   delete variable xDataA[pAddress]["properties"]["markdownText"]
   --
   try
      put the name of pObject into xDataA[pAddress]["#name"]
   catch e
      put tKind && tControl into xDataA[pAddress]["#name"]
      _log "error getting name for" && pObject && ":" && e
   end try
end getUniqueProps

command getNonSharedText pObject, @xDataA, pAddress
   local tCardIds, tControl
   --
   put xDataA[pAddress[1]]["cardIDs"] into tCardIds
   repeat for each line tCardId in tCardIds
      if there is no group id (word 6 of pObject) of card id tCardId \
            of stack _q(pAddress[1]) then
         // skip card if the group is not placed there 
         next repeat
      end if
      put "control id" && word 3 of pObject && "of card id" && tCardId && \
            "of stack" && _q(pAddress[1]) into tControl
      try
         put the htmltext of tControl into \
               xDataA[pAddress]["properties"]["htmlText"][tCardId]
      catch e
         _log "error getting nonsharedtext for" && pObject & lf & e
      end try
   end repeat
end getNonSharedText

command getPropertySets pObject, @xDataA, pAddress
   local tControl, tIndex
   //_log "getPropertySets" && pObject
   if word 1 of pObject is "stack" then
      put the short name of pObject into tControl
   else
      put word 3 of pObject into tControl
      put item 2 of the extents of pAddress into tIndex
      put tControl into pAddress[tIndex + 1]
   end if
   --
   try
      repeat for each line l in the custompropertysets of pObject
         if l is among the lines of sSkipSets then next repeat
         put the customproperties[l] of pObject into \
               xDataA[pAddress]["custompropertysets"][l]
      end repeat
      --
      put the customproperties of pObject into xDataA[pAddress]["customproperties"]
      if xDataA[pAddress]["customproperties"] is empty then
         delete variable xDataA[pAddress]["customproperties"]
      else
         repeat for each key l in xDataA[pAddress]["customproperties"]
            if l is among the lines of sSkipKeys then
               delete variable xDataA[pAddress]["customproperties"][l]
            end if
         end repeat
      end if
   catch e
      _log "error getting customproperties for" && pObject & lf & e
   end try
end getPropertySets

command getTemplateProps
   -- commented out templates crash HyperXTalk
   put the properties of the templateAudioClip into sTemplatePropsA["audioclip"]
   put the properties of the templateButton into sTemplatePropsA["button"]
   put the properties of the templateCard into sTemplatePropsA["card"]
   --put the properties of the templateEPS into sTemplatePropsA["eps"]
   put the properties of the templateField into sTemplatePropsA["field"]
   put the properties of the templateGraphic into sTemplatePropsA["graphic"]
   put the properties of the templateGroup into sTemplatePropsA["group"]
   put the properties of the templateGroup into sTemplatePropsA["bkgnd"]
   put the properties of the templateImage into sTemplatePropsA["image"]
   --put the properties of the templatePlayer into sTemplatePropsA["player"]
   put the properties of the templateScrollbar into sTemplatePropsA["scrollbar"]
   put the properties of the templateStack into sTemplatePropsA["stack"]
   --put the properties of the templateVideoClip into sTemplatePropsA["videoclip"]
end getTemplateProps

command clearScript
   put empty into field "Object" of me
   put empty into field "Value" of me
   if sScriptObject is not empty then
      put empty into field "Script" of me
      put empty into sScriptObject
      set the disabled of button "Update Script" of me to true
   end if
end clearScript

command getScript pObjectLongID
   set the disabled of button "Update Script" of me to true
   try
      if pObjectLongID is empty then exit getScript
      if the script of pObjectLongID is empty then exit getScript
   catch e
      exit getScript
   end try
   setValue "script"
   put the script of pObjectLongID into field "Script" of me
   put pObjectLongID into sScriptObject
   set the disabled of button "Update Script" of me to false
end getScript

command storeScript
   if sScriptObject is not empty then
      set the script of sScriptObject to field "Script" of me
      clearScript
      _log "script saved to stack"
   end if
end storeScript

command logElement pElement
   local tElement
   put pElement into tElement
   split tElement by comma
   if sStackTree[tElement] is an array then
      _log pElement && sStackTree[tElement]["#name"]
      setValue item -1 of pElement
   else
      _log pElement & lf & sStackTree[tElement]
      setValue sStackTree[tElement]
   end if
end logElement

function getStackLongId tElement
   return sStackTree[tElement]["longID"]
end getStackLongId

command setObject tObject
   _log tObject
   if there is a tObject then
      put _q(sStackTree["#mainstack"]) into word -1 of tObject
   end if
   put tObject into field "Object" of me
end setObject

command setValue tValue
   put tValue into field "Value" of me
end setValue

function _sort pText
   sort pText
   return pText
end _sort

function _q pText
   return quote & pText & quote
end _q

private function _longName pObjectLongID, pParentLongName
   try
      return (the abbreviated name of pObjectLongID) && "of" && pParentLongName
   catch e
      return pObjectLongID
   end try
end _longName

command _log pText
   put pText & lf & lf after field "Script" of me
   --   put the long time & " - " & line 1 of pText & lf after field "Script" of me
   --   delete line 1 of pText
   --   if pText is empty then exit _log
   --   --
   --   local tText
   --   repeat for each line tLine in pText
   --      put "   " & tLine & lf after tText
   --   end repeat
   --   put tText after field "Script" of me
end _log
