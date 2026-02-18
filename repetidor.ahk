#Requires AutoHotkey v2.0
#SingleInstance Force

/*
Grabadora de Macros Completa v2.2 (Fix Click Derecho)
=====================================================
Cambios:
- Traducción automática de RButton -> Right, LButton -> Left, etc.
- Corrección en la función de reproducción para usar sintaxis válida de Click v2.
- Mantiene delays, coordenadas relativas y limpieza de hotkeys.

Atajos:
^!r (Ctrl+Alt+R) -> Iniciar / Detener Grabación
^!t (Ctrl+Alt+T) -> Reproducir última secuencia cargada
^!a (Ctrl+Alt+A) -> Cargar una secuencia guardada (.txt)
*/

; ==============================================================================
; CONFIGURACIÓN GLOBAL
; ==============================================================================
CoordMode "Mouse", "Window" ; Coordenadas relativas a la ventana activa
SetWorkingDir A_ScriptDir   ; Guardar archivos en la misma carpeta

; Instancia global
Global Recorder := MacroRecorder()

; ==============================================================================
; ATAJOS DE TECLADO
; ==============================================================================

^!r::Recorder.ToggleRecording()
^!t::Recorder.Play()
^!a::Recorder.LoadFile()

; ==============================================================================
; CLASE MACRO RECORDER
; ==============================================================================

class MacroRecorder {
    IsRecording := false
    Actions := []       ; Array de acciones
    LastTime := 0       ; Timestamp para calcular delay
    KeyHook := ""       ; InputHook del teclado
    
    __New() {
        ; Configuramos el InputHook para capturar teclas sin bloquearlas
        this.KeyHook := InputHook("V L0") 
        this.KeyHook.KeyOpt("{All}", "N") ; Notificar sobre todas las teclas
        this.KeyHook.OnKeyDown := ObjBindMethod(this, "RecordKey", "Down")
        this.KeyHook.OnKeyUp := ObjBindMethod(this, "RecordKey", "Up")
    }

    ; --- CONTROL DE GRABACIÓN ---
    
    ToggleRecording() {
        if (this.IsRecording) {
            this.Stop()
        } else {
            this.Start()
        }
    }

    Start() {
        this.Actions := [] 
        this.IsRecording := true
        this.LastTime := A_TickCount
        
        ; 1. Iniciar captura de teclado
        this.KeyHook.Start()
        
        ; 2. Iniciar captura de mouse
        ; Usamos los nombres de Hotkey estándar (LButton, RButton...)
        Hotkey "~*LButton", ObjBindMethod(this, "RecordMouse", "LButton"), "On"
        Hotkey "~*RButton", ObjBindMethod(this, "RecordMouse", "RButton"), "On"
        Hotkey "~*MButton", ObjBindMethod(this, "RecordMouse", "MButton"), "On"
        Hotkey "~*WheelUp", ObjBindMethod(this, "RecordMouse", "WheelUp"), "On"
        Hotkey "~*WheelDown", ObjBindMethod(this, "RecordMouse", "WheelDown"), "On"
        
        Tooltip "🔴 GRABANDO...`n(Ctrl+Alt+R para Parar)"
        SetTimer () => ToolTip(), -3000
        SoundBeep 1000, 200
    }

    Stop() {
        this.IsRecording := false
        this.KeyHook.Stop()
        
        ; Apagar hooks de mouse
        Hotkey "~*LButton", "Off"
        Hotkey "~*RButton", "Off"
        Hotkey "~*MButton", "Off"
        Hotkey "~*WheelUp", "Off"
        Hotkey "~*WheelDown", "Off"
        
        ; Limpiar la secuencia de parada
        this.CleanStopKeys()

        ; Guardar archivo
        this.SaveFile()
        
        Tooltip "⏹️ GRABACIÓN FINALIZADA.`nGuardada."
        SetTimer () => ToolTip(), -3000
        SoundBeep 500, 200
    }

    CleanStopKeys() {
        loopCount := 10
        if (this.Actions.Length < 10)
            loopCount := this.Actions.Length

        Loop loopCount {
            if (this.Actions.Length = 0)
                break
                
            lastIndex := this.Actions.Length
            lastAction := this.Actions[lastIndex]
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

    ; --- MÉTODOS DE CAPTURA ---

    RecordMouse(ButtonName, *) {
        if (!this.IsRecording)
            return
            
        elapsed := A_TickCount - this.LastTime
        this.LastTime := A_TickCount
        
        MouseGetPos &x, &y
        
        ; Convertimos el nombre del Hotkey al nombre que espera la función Click()
        switch ButtonName {
            case "LButton": ButtonName := "Left"
            case "RButton": ButtonName := "Right"
            case "MButton": ButtonName := "Middle"
            ; WheelUp y WheelDown se mantienen igual
        }
        ; -----------------------------------------

        action := Map()
        action["Type"] := "Mouse"
        action["Button"] := ButtonName 
        action["X"] := x
        action["Y"] := y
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

        action := Map()
        action["Type"] := "Key"
        action["State"] := State
        action["Key"] := keyName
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
        CoordMode "Mouse", "Window"
        
        for action in this.Actions {
            if (action["Delay"] > 0)
                Sleep action["Delay"]
            
            if (action["Type"] = "Mouse") {
                ; Movemos primero a la posición
                MouseMove action["X"], action["Y"]
                
                btn := action["Button"]

                if (InStr(btn, "Wheel")) {
                    Click btn
                } else {

                    Click btn 
                }
                ; -----------------------------------
                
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

    ; --- GUARDADO Y CARGA (IO) ---

    SaveFile() {
        if (this.Actions.Length = 0)
            return

        timestamp := FormatTime(, "yyyyMMdd_HHmmss")
        rnd := Random(10, 99)
        fileName := "Macro_" timestamp "_" rnd ".txt"
        
        content := ""
        
        for action in this.Actions {
            line := ""
            if (action["Type"] = "Mouse") {
                line := "M|" action["Button"] "|" action["X"] "|" action["Y"] "|" action["Delay"]
            } else {
                line := "K|" action["State"] "|" action["Key"] "|" action["Delay"]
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
                    action["X"] := Integer(parts[3])
                    action["Y"] := Integer(parts[4])
                    action["Delay"] := Integer(parts[5])
                } else if (parts[1] = "K") { 
                    action["Type"] := "Key"
                    action["State"] := parts[2]
                    action["Key"] := parts[3]
                    action["Delay"] := Integer(parts[4])
                }
                this.Actions.Push(action)
            }
            MsgBox "Macro cargada: " selectedFile
        } catch as err {
            MsgBox "Error leyendo archivo: " err.Message
        }
    }
}