#Requires AutoHotkey v2.0
#SingleInstance Force
^Esc:: ExitApp()    ;ctrl + Esc = cierra script
!r:: Reload()       ;alt + r = refresca script
/*
Grabadora de Macros v5.0 (Drag & Drop Fixed + Smart Focus Fixed)
================================================================
Correcciones Críticas:
1. Drag & Drop: Usa nombres nativos (LButton) para que Send funcione correctamente.
2. Smart Focus: Formato correcto ahk_exe + ahk_class.
3. Coordenadas: Absolutas (Screen) para máxima precisión.

Instrucciones:
- Ctrl+Alt+R: Grabar / Parar.
- Ctrl+Alt+T: Reproducir.
- Ctrl+Alt+A: Cargar archivo.
*/

; ==============================================================================
; CONFIGURACIÓN
; ==============================================================================
CoordMode "Mouse", "Screen" 
CoordMode "Pixel", "Screen"
SetWorkingDir A_ScriptDir

Global Recorder := MacroRecorder()

; ==============================================================================
; ATAJOS
; ==============================================================================
^!r::Recorder.ToggleRecording()
^!t::Recorder.Play()
^!a::Recorder.LoadFile()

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
        
        ; --- HOOKS DE MOUSE (Solución 1: Usar nombres nativos LButton/RButton) ---
        
        ; Left Button
        Hotkey "~*LButton", ObjBindMethod(this, "RecordMouse", "LButton", "Down"), "On"
        Hotkey "~*LButton Up", ObjBindMethod(this, "RecordMouse", "LButton", "Up"), "On"
        
        ; Right Button
        Hotkey "~*RButton", ObjBindMethod(this, "RecordMouse", "RButton", "Down"), "On"
        Hotkey "~*RButton Up", ObjBindMethod(this, "RecordMouse", "RButton", "Up"), "On"
        
        ; Middle Button
        Hotkey "~*MButton", ObjBindMethod(this, "RecordMouse", "MButton", "Down"), "On"
        Hotkey "~*MButton Up", ObjBindMethod(this, "RecordMouse", "MButton", "Up"), "On"
        
        ; Rueda (Evento único)
        Hotkey "~*WheelUp", ObjBindMethod(this, "RecordWheel", "WheelUp"), "On"
        Hotkey "~*WheelDown", ObjBindMethod(this, "RecordWheel", "WheelDown"), "On"
        
        Tooltip "🔴 GRABANDO...`n(Arrastre habilitado)"
        SetTimer () => ToolTip(), -3000
        SoundBeep 1000, 200
    }

    Stop() {
        this.IsRecording := false
        this.KeyHook.Stop()
        
        Hotkey "~*LButton", "Off"
        Hotkey "~*LButton Up", "Off"
        Hotkey "~*RButton", "Off"
        Hotkey "~*RButton Up", "Off"
        Hotkey "~*MButton", "Off"
        Hotkey "~*MButton Up", "Off"
        Hotkey "~*WheelUp", "Off"
        Hotkey "~*WheelDown", "Off"
        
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
                if (k = "LControl" || k = "RControl" || k = "LAlt" || k = "RAlt" || k = "r" || k = "R")
                    shouldDelete := true
            }
            
            if (shouldDelete)
                this.Actions.Pop()
            else
                break 
        }
    }

    ; --- UTILIDAD: Obtener Info Ventana ---
    GetWindowInfo() {
        MouseGetPos ,, &hWnd
        try {
            exe := WinGetProcessName(hWnd)
            cls := WinGetClass(hWnd)
            return exe "/" cls ; Guardamos separado por barra
        }
        return ""
    }

    ; --- MÉTODOS DE CAPTURA ---

    RecordMouse(ButtonName, EventType, *) {
        if (!this.IsRecording)
            return
            
        elapsed := A_TickCount - this.LastTime
        this.LastTime := A_TickCount
        
        MouseGetPos &x, &y
        wInfo := this.GetWindowInfo()

        ; NO cambiamos el nombre. Guardamos "LButton", "RButton", etc.
        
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
        
        for action in this.Actions {
            if (action["Delay"] > 0)
                Sleep action["Delay"]
            
            ; --- SMART FOCUS FIX ---
            if (action.Has("WinInfo") && action["WinInfo"] != "") {
                parts := StrSplit(action["WinInfo"], "/")
                if (parts.Length = 2) {
                    ; Reconstruimos la cadena válida para AHK
                    target := "ahk_exe " parts[1] " ahk_class " parts[2]
                    
                    if (WinExist(target) && !WinActive(target)) {
                        try {
                            WinActivate target
                            WinWaitActive target, , 0.1
                        }
                    }
                }
            }
            ; -----------------------

            if (action["Type"] = "Mouse") {
                MouseMove action["X"], action["Y"]
                
                btn := action["Button"]   ; Ej: "LButton", "RButton"
                evt := action["Event"]    ; "Down", "Up"
                
                ; Send "{LButton down}" -> Correcto para Drag & Drop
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
        
        Tooltip
        SoundBeep 800, 200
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
                ; M | LButton | Down | X | Y | Delay | exe/class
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