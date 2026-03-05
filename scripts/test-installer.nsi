; ABOUTME: Standalone NSIS UI prototype for testing installer page layouts.
; ABOUTME: Compile with: makensis test-installer.nsi, then run test-installer.exe.

Unicode true

; Window size 660x416 (for custom nsDialogs pages)
!define MUI_CUSTOMPAGECHANGESIZE "660x416"

; ============================================================
; Basic setup
; ============================================================
!include "nsDialogs.nsh"
!include "LogicLib.nsh"
!include "WinMessages.nsh"
!include "FileFunc.nsh"
Name "OpenClaw Windows本地一键部署"
OutFile "test-installer.exe"
InstallDir "$LOCALAPPDATA\Programs\OpenClawWithLds"

; No standard NSIS branding text at bottom
BrandingText " "

; ============================================================
; Variables
; ============================================================
Var UseCustomDir    ; "1" = user clicked custom install
Var BtnInstall
Var LnkCustom
Var Dialog

; Font handles (reusable)
Var FontTitle       ; Large bold
Var FontBody        ; Normal body
Var FontSmall       ; Small text
Var FontBtn         ; Button text

; ============================================================
; Page flow
; ============================================================
Page custom WelcomePage WelcomePageLeave
Page directory DirectoryPre "" ""
Page instfiles
Page custom FinishPage

; Dummy section (real installer would extract files here)
Section
  SetOutPath $INSTDIR
SectionEnd

; ============================================================
; .onInit - Create shared fonts once
; ============================================================
Function .onInit
  StrCpy $UseCustomDir "0"

  CreateFont $FontTitle  "Microsoft YaHei UI" 22 700
  CreateFont $FontBody   "Microsoft YaHei UI" 11 400
  CreateFont $FontSmall  "Microsoft YaHei UI" 9  400
  CreateFont $FontBtn    "Microsoft YaHei UI" 14 700
FunctionEnd

; ============================================================
; Helper: hide all standard wizard buttons
; ============================================================
!macro HideWizardButtons
  GetDlgItem $0 $HWNDPARENT 1    ; Next
  ShowWindow $0 ${SW_HIDE}
  GetDlgItem $0 $HWNDPARENT 2    ; Cancel
  ShowWindow $0 ${SW_HIDE}
  GetDlgItem $0 $HWNDPARENT 3    ; Back
  ShowWindow $0 ${SW_HIDE}
!macroend

; Resize the wizard window to specified width x height (pixels)
!macro ResizeWindow width height
  ; Get current window rect
  System::Call 'user32::GetWindowRect(p $HWNDPARENT, p .r1)'
  ; Calculate new position to center it
  System::Call 'user32::GetSystemMetrics(i 0)'   ; SM_CXSCREEN
  Pop $2
  System::Call 'user32::GetSystemMetrics(i 1)'   ; SM_CYSCREEN
  Pop $3
  IntOp $2 $2 - ${width}
  IntOp $2 $2 / 2
  IntOp $3 $3 - ${height}
  IntOp $3 $3 / 2
  ; Resize and reposition
  System::Call 'user32::SetWindowPos(p $HWNDPARENT, p 0, i $2, i $3, i ${width}, i ${height}, i 0x16)'
!macroend

; ============================================================
; PAGE 1: Welcome
; ============================================================
;
;   Layout (approximate):
;   ┌──────────────────────────────────┐
;   │                                  │
;   │         [Product Icon]           │
;   │          OpenClaw                │
;   │    智能AI助手，一键部署到您的电脑   │
;   │  安装即同意《用户协议》和《隐私政策》│
;   │                                  │
;   │        [ 立 即 安 装 ]            │
;   │                                  │
;   │                    自定义安装 >   │
;   └──────────────────────────────────┘

Function WelcomePage
  !insertmacro HideWizardButtons

  nsDialogs::Create 1018
  Pop $Dialog
  ${If} $Dialog == error
    Abort
  ${EndIf}

  ; Resize window to 660x416
  !insertmacro ResizeWindow 660 416

  ; White background
  SetCtlColors $Dialog "" "FFFFFF"

  ; --- Product name ---
  ${NSD_CreateLabel} 0 25u 100% 18u "OpenClaw"
  Pop $1
  SetCtlColors $1 "2D3436" "FFFFFF"
  SendMessage $1 ${WM_SETFONT} $FontTitle 1
  ${NSD_AddStyle} $1 ${SS_CENTER}

  ; --- Tagline ---
  ${NSD_CreateLabel} 0 48u 100% 10u "智能AI助手，一键部署到您的电脑"
  Pop $1
  SetCtlColors $1 "636E72" "FFFFFF"
  SendMessage $1 ${WM_SETFONT} $FontBody 1
  ${NSD_AddStyle} $1 ${SS_CENTER}

  ; --- License text ---
  ${NSD_CreateLabel} 0 62u 100% 8u "安装即同意《用户协议》和《隐私政策》"
  Pop $1
  SetCtlColors $1 "B2BEC3" "FFFFFF"
  SendMessage $1 ${WM_SETFONT} $FontSmall 1
  ${NSD_AddStyle} $1 ${SS_CENTER}

  ; --- Install button (198x50 pixels, centered) ---
  ; Calculate center X: get dialog width, subtract button width, divide by 2
  System::Call 'user32::GetClientRect(p $Dialog, @ r1r1 r2r2 r3r3 r4r4)'
  IntOp $2 $3 - 198
  IntOp $2 $2 / 2
  ; Create button at calculated X, Y=180px from top, 198x50 pixels
  nsDialogs::CreateControl "BUTTON" \
    ${DEFAULT_STYLES}|${WS_TABSTOP} \
    0 \
    $2 180 198 50 \
    "立即安装"
  Pop $BtnInstall
  SendMessage $BtnInstall ${WM_SETFONT} $FontBtn 1
  ; Strip Windows visual theme so SetCtlColors works
  System::Call 'uxtheme::SetWindowTheme(p $BtnInstall, w " ", w " ")'
  ; Blue background (#0256FF), white text
  SetCtlColors $BtnInstall "FFFFFF" "0256FF"
  ${NSD_OnClick} $BtnInstall OnInstallClick

  ; --- Custom install link ---
  ${NSD_CreateLabel} 0 108u 100% 8u "自定义安装 >"
  Pop $LnkCustom
  SetCtlColors $LnkCustom "4A90D9" "FFFFFF"
  SendMessage $LnkCustom ${WM_SETFONT} $FontSmall 1
  ${NSD_AddStyle} $LnkCustom ${SS_CENTER}|${SS_NOTIFY}
  ${NSD_OnClick} $LnkCustom OnCustomClick

  nsDialogs::Show
FunctionEnd

Function OnInstallClick
  StrCpy $UseCustomDir "0"
  ; Trigger the hidden Next button to advance the page
  GetDlgItem $0 $HWNDPARENT 1
  SendMessage $0 ${BM_CLICK} 0 0
FunctionEnd

Function OnCustomClick
  StrCpy $UseCustomDir "1"
  GetDlgItem $0 $HWNDPARENT 1
  SendMessage $0 ${BM_CLICK} 0 0
FunctionEnd

Function WelcomePageLeave
FunctionEnd

; ============================================================
; PAGE 2: Directory selection (skipped if "立即安装")
; ============================================================
Function DirectoryPre
  ${If} $UseCustomDir == "0"
    Abort   ; Skip directory page, go straight to install
  ${EndIf}

  ; Restore standard buttons for directory page
  GetDlgItem $0 $HWNDPARENT 1
  ShowWindow $0 ${SW_SHOW}
  SendMessage $0 ${WM_SETTEXT} 0 "STR:安装"

  GetDlgItem $0 $HWNDPARENT 2
  ShowWindow $0 ${SW_SHOW}

  GetDlgItem $0 $HWNDPARENT 3
  ShowWindow $0 ${SW_SHOW}
FunctionEnd

; ============================================================
; PAGE 3: instfiles (progress bar)
;
; This is the standard NSIS install progress page.
; Can be customized later with a custom page if needed.
; ============================================================

; ============================================================
; PAGE 4: Finish
; ============================================================
;
;   ┌──────────────────────────────────┐
;   │                                  │
;   │          安装完成！               │
;   │  OpenClaw 已成功安装到您的电脑    │
;   │                                  │
;   │        [ 立 即 启 动 ]            │
;   │                                  │
;   └──────────────────────────────────┘

Function FinishPage
  ; Show only a close button
  GetDlgItem $0 $HWNDPARENT 1
  ShowWindow $0 ${SW_HIDE}
  GetDlgItem $0 $HWNDPARENT 3
  ShowWindow $0 ${SW_HIDE}
  GetDlgItem $0 $HWNDPARENT 2
  ShowWindow $0 ${SW_SHOW}
  SendMessage $0 ${WM_SETTEXT} 0 "STR:关闭"

  nsDialogs::Create 1018
  Pop $Dialog
  ${If} $Dialog == error
    Abort
  ${EndIf}

  ; Resize window to 660x416
  !insertmacro ResizeWindow 660 416

  SetCtlColors $Dialog "" "FFFFFF"

  ; --- Title ---
  ${NSD_CreateLabel} 0 30u 100% 18u "安装完成！"
  Pop $1
  SetCtlColors $1 "2D3436" "FFFFFF"
  SendMessage $1 ${WM_SETFONT} $FontTitle 1
  ${NSD_AddStyle} $1 ${SS_CENTER}

  ; --- Subtitle ---
  ${NSD_CreateLabel} 0 55u 100% 10u "OpenClaw 已成功安装到您的电脑"
  Pop $1
  SetCtlColors $1 "636E72" "FFFFFF"
  SendMessage $1 ${WM_SETFONT} $FontBody 1
  ${NSD_AddStyle} $1 ${SS_CENTER}

  ; --- Launch button ---
  ${NSD_CreateButton} 80u 80u 140u 18u "立即启动"
  Pop $1
  SendMessage $1 ${WM_SETFONT} $FontBtn 1
  ${NSD_OnClick} $1 OnLaunchClick

  nsDialogs::Show
FunctionEnd

Function OnLaunchClick
  ; In real installer: Exec "$INSTDIR\YourApp.exe"
  ; For prototype, just close
  GetDlgItem $0 $HWNDPARENT 2
  SendMessage $0 ${BM_CLICK} 0 0
FunctionEnd
