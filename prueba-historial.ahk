#Requires AutoHotkey v2.0
#SingleInstance Off
global historialVisible := true, modoMini := false, colorFondoHistorial := "121422", optTypeReveal := false
global typeRevealHwnd := 0, typeRevealTotal := 0, typeRevealPos := 0, typeRevealColor := "", typeRevealActivo := false
Comprobar(ok, etiqueta) {
    FileAppend((ok ? "OK " : "FALLO ") etiqueta "`r`n", "resultado.txt", "UTF-8")
    if !ok
        throw Error(etiqueta)
}
FalloPrueba(e, modo) {
    FileAppend("Error " e.Line " " e.Message " " e.Stack "`n", "resultado.txt", "UTF-8")
    ExitApp(1)
}
OnError(FalloPrueba)
DllCall("LoadLibrary", "Str", "Msftedit.dll", "Ptr")
global historialGui := Gui("+AlwaysOnTop +ToolWindow -Caption")
historialGui.SetFont("s11", "Segoe UI")
; RichEdit multilínea con rueda y copia de texto, sin WS_VSCROLL ni WS_HSCROLL.
historialBox := historialGui.Add("Custom", "ClassRICHEDIT50W x10 y35 w250 h110 +0x4 +0x40 +0x800 -TabStop vHistorial")
MensajeHistorial(historialBox.Hwnd, 0x0443, 0, HexToBGR(colorFondoHistorial))
OcultarBarrasHistorial(historialBox.Hwnd)
OnMessage(0x020A, RuedaHistorial, -1)


historialGui.Show("x35 y45 w270 h352")
hRich := historialBox.Hwnd
ptR := Buffer(16)
DllCall("GetWindowRect", "Ptr", hRich, "Ptr", ptR)
sx := NumGet(ptR,0,"Int")+33, sy := NumGet(ptR,4,"Int")+27, posicion := sx | (sy << 16)
Comprobar(RatonSobreHistorial(sx,sy) && !RatonSobreHistorial(1,1), "solo sobre el historial")
Loop 150 {
    largo := EscribirEntradaHistorial(hRich, "Mensaje " A_Index "`r`n", "F0EEDD")
}
n := MensajeHistorial(hRich,0x00BA)
Comprobar(n=151, "líneas en RichEdit " n " longitud " largo)
Comprobar(!(WinGetStyle(historialBox) & 0x300000), "sin barras tras insertar")
otra := Gui()
otra.Add("Edit", "w100", "Otro control")
otra.Show("x370 y70")
Sleep(90)
foco := WinExist("A")
PostMessage(0x20A, (-120 & 0xFFFF) << 16, posicion, historialBox)
Sleep(90)
primera := MensajeHistorial(hRich,0x00CE)
Comprobar(primera=3 && foco=WinExist("A"), "rueda sin foco ni selección " primera)
RuedaHistorial(60 << 16, posicion, 0x20A, hRich)
RuedaHistorial(60 << 16, posicion, 0x20A, hRich)
Comprobar(MensajeHistorial(hRich,0x00CE)=0, "rueda de precisión hacia arriba")
ScrollHistorial(16)
antes := MensajeHistorial(hRich,0x00CE)
largo := EscribirEntradaHistorial(hRich, "Entrada nueva que es lo bastante larga para ocupar varias líneas al modificar el tamaño de la ventana`r`n", "99DD88")
despues := MensajeHistorial(hRich,0x00CE)
Comprobar(antes=16 && despues=antes+MensajeHistorial(hRich,0x00BA)-n, "conservar posición " antes " -> " despues " total " MensajeHistorial(hRich,0x00BA))
EscribirEntradaHistorial(hRich,"Otra (x2)`r`n","FFFFFF",largo)
Comprobar(MensajeHistorial(hRich,0x00CE)=17 && MensajeHistorial(hRich,0x00BA)=152, "agrupación conserva posición")
ScrollHistorial(-9000)
optTypeReveal := true
EscribirEntradaHistorial(hRich, "Escritura progresiva`r`n","CCCCCC")
ScrollHistorial(6)
Sleep(160)
Comprobar(!typeRevealActivo && MensajeHistorial(hRich,0x00CE)=6, "la animación no fuerza el inicio")
ScrollHistorial(9000)
Comprobar(MensajeHistorial(hRich,0x00CE)>130 && !(WinGetStyle(historialBox) & 0x300000), "final sin barras")
ScrollHistorial(-9000)
Comprobar(MensajeHistorial(hRich,0x00CE)=0, "volver al comienzo")

ExitApp(0)
TrailVentanaBajoCursor(x, y) {
    punto := (y << 32) | (x & 0xFFFFFFFF)
    hwnd := DllCall("WindowFromPoint", "Int64", punto, "Ptr")
    if !hwnd
        return 0
    raiz := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    pidMacro := DllCall("GetCurrentProcessId", "UInt")
    if !raiz
        return 0
    rect := Buffer(16)
    ; WindowFromPoint puede devolver el overlay transparente, según el píxel
    ; que esté pintado. Solo entonces recorremos el orden real de ventanas.
    while raiz {
        if (DllCall("IsWindowVisible", "Ptr", raiz, "Int") && !DllCall("IsIconic", "Ptr", raiz, "Int")
            && DllCall("GetWindowRect", "Ptr", raiz, "Ptr", rect, "Int")
            && x >= NumGet(rect,0,"Int") && x < NumGet(rect,8,"Int")
            && y >= NumGet(rect,4,"Int") && y < NumGet(rect,12,"Int")) {
            estilo := DllCall("GetWindowLongW", "Ptr", raiz, "Int", -20, "Int")
            if !(estilo & 0x20) {
                pid := 0
                DllCall("GetWindowThreadProcessId", "Ptr", raiz, "UInt*", &pid)
                return pid = pidMacro ? raiz : 0
            }
        }
        raiz := DllCall("GetWindow", "Ptr", raiz, "UInt", 2, "Ptr")
    }
    return 0
}

HexToBGR(hex) {
    hex := RegExReplace(hex, "^#")
    if (StrLen(hex) != 6)
        return 0x000000
    r := Integer("0x" SubStr(hex, 1, 2))
    g := Integer("0x" SubStr(hex, 3, 2))
    b := Integer("0x" SubStr(hex, 5, 2))
    return (b << 16) | (g << 8) | r
}



EscribirEntradaHistorial(h, linea, color, reemplazo := 0) {
    global optTypeReveal, colorFondoHistorial
    global typeRevealHwnd, typeRevealTotal, typeRevealPos, typeRevealColor, typeRevealActivo
    static operaciones := 0
    previo := A_IsCritical
    Critical("On")
    visible := DllCall("IsWindowVisible", "Ptr", h)
    if visible
        MensajeHistorial(h, 0x000B, 0)
    try {
        primera := MensajeHistorial(h, 0x00CE)
        seleccion := Buffer(8, 0)
        MensajeHistorial(h, 0x0434, 0, seleccion.Ptr) ; EM_EXGETSEL
        desde := NumGet(seleccion, 0, "Int"), hasta := NumGet(seleccion, 4, "Int")
        FinalizarTextoHistorial()
        antes := MensajeHistorial(h, 0x00BA)
        MensajeHistorial(h, 0x00B1, 0, reemplazo)
        MensajeHistorial(h, 0x00C2, 0, StrPtr(linea))
        ; RichEdit representa CRLF como un único carácter. Obtener la longitud real.
        MensajeHistorial(h, 0x0434, 0, seleccion.Ptr)
        longitud := NumGet(seleccion, 4, "Int")
        animar := optTypeReveal && !primera && !reemplazo && desde = hasta && visible
        RecolorRango(h, 0, longitud, animar ? colorFondoHistorial : color)
        objetivo := primera ? primera + MensajeHistorial(h, 0x00BA) - antes : 0
        operaciones += 1
        if operaciones >= 500 {
            operaciones := 0
            if (MensajeHistorial(h, 0x00BA) > 5000) {
                corte := MensajeHistorial(h, 0x00BB, 4000)
                if (corte > 0) {
                    MensajeHistorial(h, 0x00B1, corte, -1)
                    MensajeHistorial(h, 0x00C2, 0, StrPtr(""))
                }
            }
        }
        if (desde != hasta) {
            ajuste := longitud - reemplazo
            MensajeHistorial(h, 0x00B1, Max(0, desde + ajuste), Max(0, hasta + ajuste))
        } else
            MensajeHistorial(h, 0x00B1, 0, 0)
        delta := objetivo - MensajeHistorial(h, 0x00CE)
        if delta
            MensajeHistorial(h, 0x00B6, 0, delta)
        if animar {
            typeRevealHwnd := h
            typeRevealTotal := longitud
            typeRevealPos := 0
            typeRevealColor := color
            typeRevealActivo := true
            SetTimer(TickTypingReveal, -20)
        }
        return longitud
    } finally {
        if visible {
            MensajeHistorial(h, 0x000B, 1)
            DllCall("InvalidateRect", "Ptr", h, "Ptr", 0, "Int", 0)
        }
        Critical(previo)
    }
}

RecolorRango(h, desde, hasta, hexColor) {
    MensajeHistorial(h, 0x00B1, desde, hasta)
    cf := Buffer(92, 0) ; CHARFORMATW
    NumPut("UInt", cf.Size, "UInt", 0x40000000, cf)
    NumPut("UInt", HexToBGR(hexColor), cf, 20)
    MensajeHistorial(h, 0x0444, 1, cf.Ptr)
    MensajeHistorial(h, 0x00B1, 0, 0)
}

FinalizarTextoHistorial() {
    global typeRevealHwnd, typeRevealTotal, typeRevealPos, typeRevealColor, typeRevealActivo
    if !typeRevealActivo
        return
    typeRevealActivo := false
    SetTimer(TickTypingReveal, 0)
    if (typeRevealPos < typeRevealTotal)
        RecolorRango(typeRevealHwnd, typeRevealPos, typeRevealTotal, typeRevealColor)
}

TickTypingReveal() {
    global typeRevealHwnd, typeRevealTotal, typeRevealPos, typeRevealColor, typeRevealActivo
    Critical("On")
    if !typeRevealActivo
        return
    newPos := Min(typeRevealPos + 4, typeRevealTotal)
    RecolorRango(typeRevealHwnd, typeRevealPos, newPos, typeRevealColor)
    typeRevealPos := newPos
    if (typeRevealPos >= typeRevealTotal)
        typeRevealActivo := false
    else
        SetTimer(TickTypingReveal, -20)
}

MensajeHistorial(h, msg, w := 0, l := 0) {
    return DllCall("SendMessageW", "Ptr", h, "UInt", msg, "Ptr", w, "Ptr", l, "Ptr")
}

OcultarBarrasHistorial(h) {
    ; EM_SHOWSCROLLBAR mantiene el desplazamiento del RichEdit sin reservar espacio.
    MensajeHistorial(h, 0x0460, 1, 0)
    MensajeHistorial(h, 0x0460, 0, 0)
}

RatonSobreHistorial(x?, y?) {
    global historialVisible, historialGui, modoMini
    if (!historialVisible || modoMini || !IsObject(historialGui))
        return false
    if !IsSet(x) {
        pt := Buffer(8)
        if !DllCall("GetCursorPos", "Ptr", pt)
            return false
        x := NumGet(pt, 0, "Int"), y := NumGet(pt, 4, "Int")
    }
    ; Ignorar capas transparentes y respetar cualquier panel superpuesto.
    return TrailVentanaBajoCursor(x, y) = historialGui.Hwnd
}

RuedaHistorial(wParam, lParam, msg, hwnd) {
    static resto := 0
    x := (lParam << 48) >> 48
    y := (lParam << 32) >> 48
    if !RatonSobreHistorial(x, y)
        return
    ; Las ruedas de precisión pueden enviar fracciones de un paso de 120.
    delta := (wParam << 32) >> 48
    resto -= delta * 3
    lineas := Integer(resto / 120)
    if lineas {
        resto -= lineas * 120
        ScrollHistorial(lineas)
    }
    return 0
}

ScrollHistorial(lineas) {
    global historialBox
    if (!IsObject(historialBox) || !lineas)
        return
    h := historialBox.Hwnd
    ; La animación de escritura usa EM_SETSEL. Terminarla antes de mover la vista.
    FinalizarTextoHistorial()
    MensajeHistorial(h, 0x00B6, 0, lineas)
}

; Si otra aplicación tiene el foco y Windows dirige la rueda a esa aplicación,
; interceptar solo el giro sobre el historial. Sin ~, el giro se consume una vez.
#HotIf RatonSobreHistorial() && !WinActive("ahk_id " historialGui.Hwnd)
WheelUp::ScrollHistorial(-3 * Max(1, A_EventInfo))
WheelDown::ScrollHistorial(3 * Max(1, A_EventInfo))
#HotIf
