!ifndef BUILD_UNINSTALLER
!include "nsDialogs.nsh"
!include "LogicLib.nsh"

Var SLBuildPath
Var SLWrapperParent
Var SLBuildInput
Var SLParentInput
Var SLFolderButton
Var SLZipButton
Var SLParentButton
Var SLDialog
Var SLBuildIsZip
Var SLProgressPath
Var SLResultPath
Var SLProgressBar
Var SLProgressLabel
Var SLExportResult
Var SLExportComplete

!include "WinMessages.nsh"
!define PBS_MARQUEE 0x08

!macro customWelcomePage
  !insertmacro MUI_PAGE_WELCOME
  Page custom SLSelectCoursePage SLSelectCourseLeave
!macroend

!macro customInstall
  ${ifNot} ${isUpdated}
    ${if} $SLBuildPath != ""
      StrCpy $SLProgressPath "$PLUGINSDIR\wrapper-progress.txt"
      StrCpy $SLResultPath "$PLUGINSDIR\wrapper-result.txt"
      Delete "$SLProgressPath"
      Delete "$SLResultPath"
      DetailPrint "Preparing the selected course wrapper..."
      Exec '"$INSTDIR\SL Course Wrapper.exe" --installer-create-wrapper "$SLBuildPath" "$SLWrapperParent" --installer-progress "$SLProgressPath" --installer-result "$SLResultPath"'
      IfErrors 0 +4
        FileOpen $0 "$SLResultPath" w
        FileWrite $0 "error:Could not start the background wrapper builder.$\r$\n"
        FileClose $0
        ClearErrors
    ${endIf}
  ${endIf}
!macroend

!macro customFinishPage
  Page custom SLWrapperProgressPage SLWrapperProgressLeave
  !insertmacro MUI_PAGE_FINISH
!macroend

Function SLSelectCoursePage
  nsDialogs::Create 1018
  Pop $SLDialog
  ${If} $SLDialog == error
    Abort
  ${EndIf}

  ${NSD_CreateLabel} 0 0 100% 18u "Choose the Unity WebGL build and where to save the finished wrapper."
  Pop $0
  ${NSD_CreateLabel} 0 24u 100% 12u "WebGL build folder"
  Pop $0
  ${NSD_CreateText} 0 38u 68% 14u "$SLBuildPath"
  Pop $SLBuildInput
  ${NSD_CreateButton} 70% 38u 30% 14u "Browse folder..."
  Pop $SLFolderButton
  ${NSD_OnClick} $SLFolderButton SLBrowseBuildFolder

  ${NSD_CreateLabel} 0 56u 100% 12u "Or choose a WebGL ZIP"
  Pop $0
  ${NSD_CreateButton} 0 70u 34% 15u "Browse ZIP..."
  Pop $SLZipButton
  ${NSD_OnClick} $SLZipButton SLBrowseBuildZip

  ${NSD_CreateLabel} 0 96u 100% 12u "Output parent folder"
  Pop $0
  ${NSD_CreateText} 0 110u 68% 14u "$SLWrapperParent"
  Pop $SLParentInput
  ${NSD_CreateButton} 70% 110u 30% 14u "Browse folder..."
  Pop $SLParentButton
  ${NSD_OnClick} $SLParentButton SLBrowseWrapperParent

  nsDialogs::Show
FunctionEnd

Function SLBrowseBuildFolder
  StrCpy $SLBuildIsZip "0"
  ${NSD_GetText} $SLBuildInput $SLBuildPath
  nsDialogs::SelectFolderDialog "Select the Unity WebGL build folder" "$SLBuildPath"
  Pop $0
  ${If} $0 != "error"
    StrCpy $SLBuildPath $0
    ${NSD_SetText} $SLBuildInput $SLBuildPath
  ${EndIf}
FunctionEnd

Function SLBrowseBuildZip
  StrCpy $SLBuildIsZip "1"
  ${NSD_GetText} $SLBuildInput $SLBuildPath
  nsDialogs::SelectFileDialog open "$SLBuildPath" "Unity WebGL ZIP|*.zip|All files|*.*"
  Pop $0
  ${If} $0 != ""
    StrCpy $SLBuildPath $0
    ${NSD_SetText} $SLBuildInput $SLBuildPath
  ${EndIf}
FunctionEnd

Function SLBrowseWrapperParent
  ${NSD_GetText} $SLParentInput $SLWrapperParent
  nsDialogs::SelectFolderDialog "Choose where to create the wrapper folder" "$SLWrapperParent"
  Pop $0
  ${If} $0 != "error"
    StrCpy $SLWrapperParent $0
    ${NSD_SetText} $SLParentInput $SLWrapperParent
  ${EndIf}
FunctionEnd

Function SLSelectCourseLeave
  ${NSD_GetText} $SLBuildInput $SLBuildPath
  ${NSD_GetText} $SLParentInput $SLWrapperParent
  ${If} $SLBuildPath == ""
    MessageBox MB_ICONEXCLAMATION|MB_OK "Choose a WebGL build folder or ZIP to continue."
    Abort
  ${EndIf}
  ${If} $SLBuildIsZip == "1"
    IfFileExists "$SLBuildPath" buildPathExists
      MessageBox MB_ICONEXCLAMATION|MB_OK "The selected WebGL ZIP cannot be found."
      Abort
  ${Else}
    IfFileExists "$SLBuildPath\." buildPathExists
      MessageBox MB_ICONEXCLAMATION|MB_OK "The selected WebGL build folder cannot be found."
      Abort
  ${EndIf}
  buildPathExists:
  ${If} $SLWrapperParent == ""
    MessageBox MB_ICONEXCLAMATION|MB_OK "Choose an output parent folder to continue."
    Abort
  ${EndIf}
  IfFileExists "$SLWrapperParent\." outputPathExists
    CreateDirectory "$SLWrapperParent"
    IfErrors outputPathInvalid
  outputPathExists:
  Return
  outputPathInvalid:
    MessageBox MB_ICONEXCLAMATION|MB_OK "The selected output folder cannot be created."
    Abort
FunctionEnd

Function SLWrapperProgressPage
  StrCpy $SLExportComplete "0"
  StrCpy $SLExportResult ""
  nsDialogs::Create 1018
  Pop $SLDialog
  ${If} $SLDialog == error
    Abort
  ${EndIf}
  ${NSD_CreateLabel} 0 0 100% 20u "Creating the course wrapper. Keep this installer open while the files are prepared."
  Pop $0
  ${NSD_CreateLabel} 0 30u 100% 14u "Starting the wrapper builder..."
  Pop $SLProgressLabel
  ${NSD_CreateProgressBar} 0 50u 100% 12u ""
  Pop $SLProgressBar
  ${NSD_AddStyle} $SLProgressBar ${PBS_MARQUEE}
  SendMessage $SLProgressBar ${PBM_SETMARQUEE} 1 40
  ${NSD_CreateTimer} SLWrapperProgressTimer 500
  nsDialogs::Show
FunctionEnd

Function SLWrapperProgressTimer
  IfFileExists "$SLProgressPath" 0 checkWrapperResult
    ClearErrors
    FileOpen $R0 "$SLProgressPath" r
    IfErrors checkWrapperResult
      FileRead $R0 $R1
      FileClose $R0
      ${NSD_SetText} $SLProgressLabel $R1
  checkWrapperResult:
  IfFileExists "$SLResultPath" 0 timerDone
    ClearErrors
    FileOpen $R0 "$SLResultPath" r
    IfErrors timerDone
      FileRead $R0 $SLExportResult
      FileClose $R0
      StrCpy $SLExportComplete "1"
      SendMessage $SLProgressBar ${PBM_SETMARQUEE} 0 0
      ${NSD_KillTimer} SLWrapperProgressTimer
      ${If} $SLExportResult == "success"
        ${NSD_SetText} $SLProgressLabel "Wrapper created. Its folder has been opened."
      ${Else}
        ${NSD_SetText} $SLProgressLabel $SLExportResult
      ${EndIf}
  timerDone:
FunctionEnd

Function SLWrapperProgressLeave
  ${If} $SLExportComplete != "1"
    Abort
  ${EndIf}
FunctionEnd
!endif
