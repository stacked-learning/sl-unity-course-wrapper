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

!macro customWelcomePage
  !insertmacro MUI_PAGE_WELCOME
  Page custom SLSelectCoursePage SLSelectCourseLeave
!macroend

!macro customInstall
  ${ifNot} ${isUpdated}
    ${if} $SLBuildPath != ""
      Exec '"$INSTDIR\SL Course Wrapper.exe" --installer-create-wrapper "$SLBuildPath" "$SLWrapperParent"'
    ${endIf}
  ${endIf}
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
!endif
