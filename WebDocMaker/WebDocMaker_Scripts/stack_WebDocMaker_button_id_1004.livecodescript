Script "stack_WebDocMaker_button_id_1004"

/*
# Name: button "Copy HTML/CSS/JS Files" of card id 1002 of stack "WebDocMaker"
# ID: button id 1004 of card id 1002 of stack "WebDocMaker"
*/


on mouseUp
   local tDestPath, tDocumentationPath, tSourcePath, tTemplate, tFileRelativePath
   local tDocsCSSFolder, tDocsJSFolder, tDataPath
   local tIDEGuidesFolder, tRepoGuidesFolder
   local tLine, tArgCode, tTabs
   
   set the itemdel to slash
   put item 1 to -2 of the filename of this stack into tDestPath
   set the itemdel to comma
   
   # delete previously copied data
   repeat for each item tFolder in "guides,css,fonts,js,resources"
      revDeleteFolder tDestPath & slash & tFolder
   end repeat
   
   put revIDESpecialFolderPath("documentation") into tDocumentationPath
   revCopyFolder tDocumentationPath & slash & "guides", tDestPath
   
   put tDocumentationPath & slash & "html_viewer" into tSourcePath
   revCopyFolder tSourcePath & slash & "css", tDestPath
   revCopyFolder tSourcePath & slash & "fonts", tDestPath
   revCopyFolder tSourcePath & slash & "js", tDestPath
   create folder tDestPath & slash & "resources"
   revCopyFolder tSourcePath & slash & "resources" & slash & "media", \
         tDestPath & slash & "resources"
   
   put "." & slash & "css" into tDocsCSSFolder
   put "." & slash & "js" into tDocsJSFolder
   put "." & slash & "guides" into tIDEGuidesFolder
   put revIDESpecialFolderPath("repo guides") into tRepoGuidesFolder
   
   # create API HTML file
   put url ("binfile:" & tSourcePath & slash & "api.html.template") into tTemplate
   put "." & slash & "built_api.js" into tDataPath
   local tLibraryName, tEntryName, tEntryType
   put empty into tLibraryName
   put empty into tEntryName
   put empty into tEntryType
   put merge(tTemplate) into tTemplate
   -- No longer needed, added # based method to file in project
   --   put lf & tab & tab & tab into tTabs
   --   put tab & tab & tab & \
   --         "// Read goEntryName arguments from URL query parameters" & tTabs & \
   --         "// api.html?LibraryName=livecode_script&EntryName=get&EntryType=command" & tTabs & \
   --         "const _urlParams = new URLSearchParams(window.location.search);" & tTabs & \
   --         "const _arg1 = _urlParams.get('LibraryName') || '';" & tTabs & \
   --         "const _arg2 = _urlParams.get('EntryName') || '';" & tTabs & \
   --         "const _arg3 = _urlParams.get('EntryType') || '';" & tTabs & \
   --         "goEntryName(_arg1, _arg2, _arg3);" into tArgCode
   --   put lineoffset("goEntryName('",tTemplate) into tLine
   --   put tArgCode into line tLine of tTemplate
   put tTemplate into url ("binfile:" & tDestPath & slash & "api.html")
   
   # create Guide HTML file
   put url ("binfile:" & tSourcePath & slash & "guide.html.template") into tTemplate
   put "." & slash & "built_guide.js" into tDataPath
   put merge(tTemplate) into tTemplate
   put tTemplate into url ("binfile:" & tDestPath & slash & "guide.html")
   
   try
      # ensure that the files are writable on OS X
      get shell ("chmod -R u+w" && quote & tDestPath & quote)
   end try
   
   # update paths in lcdoc.css file
   put url ("binfile:" & tDestPath & "/css/lcdoc.css") into tTemplate
   replace "../../../Toolset/" with "../" in tTemplate
   # fix to allow clicks/touches to work on iOS to select entries
   replace "#lcdoc_list {" & lf & "}" with "#lcdoc_list {" & lf & \
         tab & "cursor: pointer;" & lf & "}" in tTemplate
   put tTemplate into url ("binfile:" & tDestPath & "/css/lcdoc.css")
end mouseUp
