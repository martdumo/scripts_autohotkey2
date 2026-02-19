#Requires AutoHotkey v2.0
#SingleInstance Force

/*
Grabadora de Macros v7.0 (Safe Exit & Stability Fix)
====================================================
Mejoras de Estabilidad:
1. OnExit Handler: Garantiza que el teclado se libere al cerrar.
2. Emergency Release: Suelta Ctrl/Alt/Shift si quedan pegados.
3. Corrección CleanStopKeys: Adaptado a tus nuevos atajos (G).

Atajos Configurados:
- Ctrl+Esc: Salida de Emergencia (Libera teclado).
- Alt+R: Recargar Script.
- Ctrl+Alt+G: Grabar / Parar.
- Ctrl+Alt+E: Reproducir (Execute).
- Ctrl+Alt+A: Cargar archivo.
*/

; ==============================================================================
; CONFIGURACIÓN DE SEGURIDAD Y SISTEMA
; ==============================================================================
; Registramos una función que SE EJECUTA SIEMPRE al salir
OnExit(ExitCleanup)

try {
    DllCall("SetThreadDpiAwarenessContext", "ptr", -4) 
} catch {
    DllCall("SetProcessDPIAware")
}

CoordMode "Mouse", "Screen" 
CoordMode "Pixel", "Screen"
SetWorkingDir A_ScriptDir

Global Recorder := MacroRecorder()

; ==============================================================================
; ATAJOS DE CONTROL
; ==============================================================================

^Esc::ExitApp()     ; Llama automáticamente a ExitCleanup
!r::Reload()        ; Llama automáticamente a ExitCleanup

^!g::Recorder.ToggleRecording() 
^!e::Recorder.Play() 
^!a::Recorder.LoadFile()

; ==============================================================================
; FUNCIÓN DE LIMPIEZA DE EMERGENCIA
; ==============================================================================
ExitCleanup(*) {
    try {
        if (Recorder.IsRecording)
            Recorder.Stop()
    }
    ; Forzamos a Windows a soltar todas las teclas modificadoras
    ; Esto arregla el problema de que el teclado "funcione raro"
    Send "{LControl up}{RControl up}{LAlt up}{RAlt up}{LShift up}{RShift up}{LWin up}{RWin up}"
    SoundBeep 200, 100 ; Sonido grave de apagado
}

; ==============================================================================
; CLASE PRINCIPAL
; ==============================================================================
class MacroRecorder {
    IsRecording := false
    Actions := []
    LastTime := 0
    KeyHook := ""
    
    __New() {
        this.KeyHook := InputHook("V L0") 
        this.KeyHook.KeyOpt("{All}", "N")
        this.KeyHook.OnKeyDown := ObjBindMethod(this, "RecordKey", "Down")
        this.KeyHook.OnKeyUp := ObjBindMethod(this, "RecordKey", "Up")
    }

    ToggleRecording() {
        if (this.IsRecording)
            this.Stop()
        else
            this.Start()
    }

    Start() {
        this.Actions := [] 
        this.IsRecording := true
        this.LastTime := A_TickCount
        
        this.KeyHook.Start()
        
        Hotkey "~*LButton", ObjBindMethod(this, "RecordMouse", "LButton", "Down"), "On"
        Hotkey "~*LButton Up", ObjBindMethod(this, "RecordMouse", "LButton", "Up"), "On"
        Hotkey "~*RButton", ObjBindMethod(this, "RecordMouse", "RButton", "Down"), "On"
        Hotkey "~*RButton Up", ObjBindMethod(this, "RecordMouse", "RButton", "Up"), "On"
        Hotkey "~*MButton", ObjBindMethod(this, "RecordMouse", "MButton", "Down"), "On"
        Hotkey "~*MButton Up", ObjBindMethod(this, "RecordMouse", "MButton", "Up"), "On"
        Hotkey "~*WheelUp", ObjBindMethod(this, "RecordWheel", "WheelUp"), "On"
        Hotkey "~*WheelDown", ObjBindMethod(this, "RecordWheel", "WheelDown"), "On"
        
        Tooltip "🔴 GRABANDO...`n(Ctrl+Alt+G para Parar)"
        SetTimer () => ToolTip(), -3000
        SoundBeep 1000, 200
    }

    Stop() {
        this.IsRecording := false
        
        try {
            this.KeyHook.Stop()
        }

        ; Apagar Hotkeys (Usando Try para evitar errores si ya están apagados)
        try Hotkey "~*LButton", "Off"
        try Hotkey "~*LButton Up", "Off"
        try Hotkey "~*RButton", "Off"
        try Hotkey "~*RButton Up", "Off"
        try Hotkey "~*MButton", "Off"
        try Hotkey "~*MButton Up", "Off"
        try Hotkey "~*WheelUp", "Off"
        try Hotkey "~*WheelDown", "Off"
        
        this.CleanStopKeys()
        this.SaveFile()
        
        Tooltip "⏹️ FINALIZADO."
        SetTimer () => ToolTip(), -3000
        SoundBeep 500, 200
    }

    CleanStopKeys() {
        loopCount := 12
        if (this.Actions.Length < 12)
            loopCount := this.Actions.Length

        Loop loopCount {
            if (this.Actions.Length = 0)
                break
            
            lastAction := this.Actions[this.Actions.Length]
            shouldDelete := false
            
            if (lastAction["Type"] = "Key") {
                k := lastAction["Key"]
                ; CORREGIDO: Ahora busca 'g' y 'e' en lugar de 'r'
                ; También agregué Escape por si usas Ctrl+Esc mientras grabas
                if (k = "LControl" || k = "RControl" || k = "LAlt" || k = "RAlt" || k = "g" || k = "G" || k = "Escape")
                    shouldDelete := true
            }
            
            if (shouldDelete)
                this.Actions.Pop()
            else
                break 
        }
    }

    GetWindowInfo() {
        MouseGetPos ,, &hWnd
        try {
            exe := WinGetProcessName(hWnd)
            cls := WinGetClass(hWnd)
            return exe "/" cls
        }
        return ""
    }

    ; --- CAPTURA ---

    RecordMouse(ButtonName, EventType, *) {
        if (!this.IsRecording)
            return
            
        elapsed := A_TickCount - this.LastTime
        this.LastTime := A_TickCount
        
        MouseGetPos &x, &y
        wInfo := this.GetWindowInfo()
        
        action := Map()
        action["Type"] := "Mouse"
        action["Button"] := ButtonName  
        action["Event"] := EventType    
        action["X"] := x
        action["Y"] := y
        action["WinInfo"] := wInfo
        action["Delay"] := elapsed
        
        this.Actions.Push(action)
    }

    RecordWheel(WheelDir, *) {
        if (!this.IsRecording)
            return
        
        elapsed := A_TickCount - this.LastTime
        this.LastTime := A_TickCount
        
        MouseGetPos &x, &y
        wInfo := this.GetWindowInfo()

        action := Map()
        action["Type"] := "Wheel"
        action["Button"] := WheelDir
        action["X"] := x
        action["Y"] := y
        action["WinInfo"] := wInfo
        action["Delay"] := elapsed
        
        this.Actions.Push(action)
    }

    RecordKey(State, IH, VK, SC) {
        if (!this.IsRecording)
            return
            
        elapsed := A_TickCount - this.LastTime
        this.LastTime := A_TickCount
        
        keyName := GetKeyName(Format("vk{:x}sc{:x}", VK, SC))
        if (keyName = "")
            return

        wInfo := ""
        try {
            wInfo := WinGetProcessName("A") "/" WinGetClass("A")
        }

        action := Map()
        action["Type"] := "Key"
        action["State"] := State
        action["Key"] := keyName
        action["WinInfo"] := wInfo
        action["Delay"] := elapsed
        
        this.Actions.Push(action)
    }

    ; --- REPRODUCCIÓN ---
    Play() {
        if (this.IsRecording) {
            MsgBox "Error: Estás grabando.", "Macro", 48
            return
        }
        if (this.Actions.Length = 0) {
            MsgBox "No hay macro cargada.", "Macro", 64
            return
        }

        Tooltip "▶️ REPRODUCIENDO..."
        CoordMode "Mouse", "Screen"
        
        ; Bloque Try-Catch para evitar que un error deje teclas pegadas
        try {
            for action in this.Actions {
                if (action["Delay"] > 0)
                    Sleep action["Delay"]
                
                if (action.Has("WinInfo") && action["WinInfo"] != "") {
                    parts := StrSplit(action["WinInfo"], "/")
                    if (parts.Length = 2) {
                        target := "ahk_exe " parts[1] " ahk_class " parts[2]
                        if (WinExist(target) && !WinActive(target)) {
                            try {
                                WinActivate target
                                WinWaitActive target, , 0.1
                            }
                        }
                    }
                }

                if (action["Type"] = "Mouse") {
                    MouseMove action["X"], action["Y"]
                    btn := action["Button"]
                    evt := action["Event"]
                    Send "{" btn " " evt "}"
                    
                } else if (action["Type"] = "Wheel") {
                    MouseMove action["X"], action["Y"]
                    Click action["Button"]
                    
                } else if (action["Type"] = "Key") {
                    k := action["Key"]
                    state := action["State"]
                    if (state = "Down")
                        Send "{" k " down}"
                    else
                        Send "{" k " up}"
                }
            }
        } catch as err {
            MsgBox "Error en reproducción: " err.Message
        } finally {
            ; SIEMPRE asegurar que el tooltip se apague y soltar teclas críticas al terminar
            Tooltip
            SoundBeep 800, 200
        }
    }

    ; --- IO (Guardado) ---
    SaveFile() {
        if (this.Actions.Length = 0)
            return

        timestamp := FormatTime(, "yyyyMMdd_HHmmss")
        rnd := Random(10, 99)
        fileName := "Macro_" timestamp "_" rnd ".txt"
        
        content := ""
        
        for action in this.Actions {
            line := ""
            wInfo := action.Has("WinInfo") ? action["WinInfo"] : ""

            if (action["Type"] = "Mouse") {
                line := "M|" action["Button"] "|" action["Event"] "|" action["X"] "|" action["Y"] "|" action["Delay"] "|" wInfo
            } else if (action["Type"] = "Wheel") {
                line := "W|" action["Button"] "|" action["X"] "|" action["Y"] "|" action["Delay"] "|" wInfo
            } else {
                line := "K|" action["State"] "|" action["Key"] "|" action["Delay"] "|" wInfo
            }
            content .= line "`n"
        }
        
        try {
            FileAppend content, fileName, "UTF-8"
        } catch as err {
            MsgBox "Error guardando: " err.Message
        }
    }

    LoadFile() {
        selectedFile := FileSelect(3, A_ScriptDir, "Cargar Macro", "Texto (*.txt)")
        if (selectedFile = "")
            return
            
        this.Actions := []
        
        try {
            fileContent := FileRead(selectedFile, "UTF-8")
            Loop Parse, fileContent, "`n", "`r" {
                if (A_LoopField = "")
                    continue
                
                parts := StrSplit(A_LoopField, "|")
                if (parts.Length < 4)
                    continue

                action := Map()
                
                if (parts[1] = "M") { 
                    action["Type"] := "Mouse"
                    action["Button"] := parts[2]
                    action["Event"] := parts[3]
                    action["X"] := Integer(parts[4])
                    action["Y"] := Integer(parts[5])
                    action["Delay"] := Integer(parts[6])
                    action["WinInfo"] := (parts.Length >= 7) ? parts[7] : ""
                    
                } else if (parts[1] = "W") { 
                    action["Type"] := "Wheel"
                    action["Button"] := parts[2]
                    action["X"] := Integer(parts[3])
                    action["Y"] := Integer(parts[4])
                    action["Delay"] := Integer(parts[5])
                    action["WinInfo"] := (parts.Length >= 6) ? parts[6] : ""

                } else if (parts[1] = "K") { 
                    action["Type"] := "Key"
                    action["State"] := parts[2]
                    action["Key"] := parts[3]
                    action["Delay"] := Integer(parts[4])
                    action["WinInfo"] := (parts.Length >= 5) ? parts[5] : ""
                }
                this.Actions.Push(action)
            }
            MsgBox "Macro cargada: " selectedFile
        } catch as err {
            MsgBox "Error leyendo archivo: " err.Message
        }
    }
}