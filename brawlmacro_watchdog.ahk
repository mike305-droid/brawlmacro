; ─────────────────────────────────────────────────────────────
; BrawlMacro Watchdog Externo
; ─────────────────────────────────────────────────────────────
; Vigila el macro principal (brawlmacro.ahk) leyendo el archivo
; brawlmacro_heartbeat.txt que el macro actualiza cada 5 segundos.
;
; Si el heartbeat lleva >90s sin actualizarse Y el PID sigue vivo
; (= proceso colgado de verdad), mata el proceso y arranca de nuevo.
;
; Si el heartbeat no existe → el macro está cerrado intencionadamente,
; no hace nada.
;
; USO: ejecútalo en paralelo con el macro. Puedes ponerlo en el
; arranque de Windows para que siempre vigile.
; ─────────────────────────────────────────────────────────────

#Requires AutoHotkey v2.0
#SingleInstance Force

global scriptDir    := A_ScriptDir
global heartbeatPath := scriptDir "\brawlmacro_heartbeat.txt"
global historialLogPath := scriptDir "\brawlmacro_historial.log"
global macroPath    := scriptDir "\brawlmacro.ahk"
global logPath      := scriptDir "\brawlmacro_watchdog.log"
global pidPath      := scriptDir "\brawlmacro_watchdog.pid"
global configPath   := scriptDir "\brawlmacro_config.ini"

global ultimoArranque := 0  ; timestamp del último restart automático (anti-loop)
global MAX_REINTENTOS_ARRANQUE := 3  ; intentos antes de rendirse y avisar

; Escribir nuestro PID para que el macro principal sepa que estamos vivos
try {
    f := FileOpen(pidPath, "w", "UTF-8")
    if (f) {
        f.Write(ProcessExist())
        f.Close()
    }
}
; Limpiar al salir
OnExit(LimpiarPidAlSalir)
LimpiarPidAlSalir(*) {
    global pidPath
    if (FileExist(pidPath))
        try FileDelete(pidPath)
}

; ── Tray ─────────────────────────────────────────────
try TraySetIcon("imageres.dll", -159)  ; engranaje
A_IconTip := "BrawlMacro Watchdog (vigilando)"

A_TrayMenu.Delete()
A_TrayMenu.Add("Reiniciar macro AHORA", (*) => ForzarReinicio())
A_TrayMenu.Add("Ver log", (*) => Run("notepad.exe " . '"' logPath '"'))
A_TrayMenu.Add()
A_TrayMenu.Add("Salir del watchdog", (*) => ExitApp())

Log("Watchdog iniciado. Vigilando " heartbeatPath)

; ── Loop principal ───────────────────────────────────
SetTimer(VerificarMacro, 15000)
VerificarMacro()  ; primera verificación inmediata
Persistent

; ─────────────────────────────────────────────────────

VerificarMacro() {
    global heartbeatPath, macroPath, ultimoArranque

    if (!FileExist(heartbeatPath)) {
        ; Macro no está corriendo (cerrado intencionadamente o nunca arrancado).
        ; No hacer nada — el watchdog solo actúa si había un macro vivo que se colgó.
        return
    }

    try {
        content := FileRead(heartbeatPath, "UTF-8")
    } catch {
        ; Archivo bloqueado mientras se escribía, ignorar este tick
        return
    }

    parts := StrSplit(content, "|")
    if (parts.Length < 2) {
        Log("Heartbeat malformado, ignorando este tick")
        return
    }

    macroPid := LeerPid(parts[2])
    if (!macroPid) {
        Log("PID inválido en el heartbeat")
        return
    }

    ; Edad del archivo (segundos desde último mtime)
    try {
        mtime := FileGetTime(heartbeatPath, "M")
        edad := DateDiff(A_Now, mtime, "Seconds")
    } catch {
        Log("No se pudo leer mtime del heartbeat")
        return
    }

    ; Verifica si el proceso del macro sigue vivo
    procVivo := ProcessExist(macroPid)

    if (!procVivo) {
        ; El proceso ya está muerto pero el heartbeat existe (terminó abruptamente).
        Log("Proceso PID " macroPid " no existe — relanzando macro")
        Relanzar("proceso muerto")
        return
    }

    if (edad > 90) {
        ; Antes de matar el proceso: comprobar si el HISTORIAL sigue actualizándose.
        ; Se descubrió que a veces SOLO la escritura del heartbeat.txt se traba
        ; (posiblemente un antivirus vigilando ese archivo en concreto por su patrón
        ; de reescritura cada 5s) mientras el macro sigue jugando con normalidad:
        ; detectando, haciendo clicks y escribiendo en el historial sin problema.
        ; Matarlo en ese caso interrumpe una partida que iba bien por una falsa alarma.
        historialVivo := false
        try {
            if (FileExist(historialLogPath)) {
                edadHist := DateDiff(A_Now, FileGetTime(historialLogPath, "M"), "Seconds")
                historialVivo := (edadHist < 90)
            }
        }
        if (historialVivo) {
            Log("Heartbeat congelado (" edad "s) pero el historial sigue vivo — el macro"
                . " funciona, NO se mata (probable bloqueo puntual solo del heartbeat.txt)")
            return
        }
        ; Heartbeat con >90s sin actualizar, proceso vivo Y sin actividad en el
        ; historial tampoco = colgado de verdad.
        Log("Heartbeat congelado (" edad "s) con PID " macroPid " vivo — matando y relanzando")
        if (ultimoArranque && A_TickCount - ultimoArranque < 30000)
            return
        if !CerrarMacroVerificado(macroPid) {
            Log("Reinicio omitido: no se pudo verificar o cerrar el proceso del macro")
            return
        }
        Relanzar("congelamiento detectado (" edad "s sin heartbeat)")
        return
    }

    ; Todo bien, log mínimo cada cierto tiempo (opcional, descomenta si quieres ruido)
    ; Log("OK — heartbeat hace " edad "s, PID " macroPid)
}

; Lee el 4º campo del heartbeat (estado activo). Devuelve 1 (activo), 0 (parado)
; o -1 (desconocido / formato viejo). Debe llamarse ANTES de borrar el heartbeat.
LeerActivoHeartbeat() {
    global heartbeatPath
    if (!FileExist(heartbeatPath))
        return -1
    try {
        content := FileRead(heartbeatPath, "UTF-8")
        parts := StrSplit(content, "|")
        if (parts.Length >= 4)
            return Integer(Trim(parts[4]))
    }
    return -1
}

LeerPid(texto) {
    texto := Trim(texto)
    return RegExMatch(texto, "^[1-9]\d{0,9}$") && Integer(texto) <= 0xFFFFFFFF ? Integer(texto) : 0
}

CerrarMacroVerificado(pid) {
    global macroPath
    ; Conserva el handle durante la identificación y el cierre. Un PID reciclado
    ; no autoriza a terminar otro proceso.
    h := DllCall("OpenProcess", "UInt", 0x100001, "Int", 0, "UInt", pid, "Ptr")
    if !h
        return !ProcessExist(pid)
    oculta := A_DetectHiddenWindows
    try {
        DetectHiddenWindows(true)
        prefijo := macroPath " - AutoHotkey v"
        for ventana in WinGetList("ahk_class AutoHotkey ahk_pid " pid) {
            if (InStr(WinGetTitle("ahk_id " ventana), prefijo) != 1)
                continue
            if !DllCall("TerminateProcess", "Ptr", h, "UInt", 1)
                break
            return DllCall("WaitForSingleObject", "Ptr", h, "UInt", 3000) = 0
        }
        return !ProcessExist(pid)
    } finally {
        DetectHiddenWindows(oculta)
        DllCall("CloseHandle", "Ptr", h)
    }
}

Relanzar(razon) {
    global macroPath, ultimoArranque, heartbeatPath, configPath

    ; Anti-bucle: si acabamos de reiniciar hace <30s, no insistir
    if (ultimoArranque && (A_TickCount - ultimoArranque < 30000)) {
        Log("Anti-bucle: salté reinicio porque acabamos de relanzar")
        return
    }

    ; ── CLAVE: leer si el macro estaba DETECTANDO antes de morir/colgarse ──
    ; Si estaba activo (o no podemos saberlo), pedimos auto-arranque vía el
    ; flag Watchdog/AutoStart del config — así el macro relanzado vuelve a
    ; detectar en vez de quedarse parado (el bug de "lo encuentro desactivado").
    activoPrev := LeerActivoHeartbeat()
    if (activoPrev != 0) {
        try {
            IniWrite(1, configPath, "Watchdog", "AutoStart")
            Log("AutoStart=1 escrito (macro estaba activo o estado desconocido: " activoPrev ")")
        } catch as e {
            Log("ERROR escribiendo AutoStart: " e.Message)
        }
    } else {
        Log("Macro estaba parado intencionadamente (activo=0) — relanzo sin auto-arranque")
    }

    ; Borrar heartbeat viejo para que cuando arranque el nuevo proceso, el archivo sea fresco
    try FileDelete(heartbeatPath)

    IntentarLanzar(razon, 1)
}

; Lanza el proceso y se programa para comprobar, 15s después, que de verdad
; escribió su primer heartbeat. Antes confiábamos ciegamente en Run() — si la
; instancia nueva moría al nacer (sin heartbeat y sin tirar nada a errores.log),
; el watchdog se quedaba mudo para siempre porque VerificarMacro() interpreta
; "no existe heartbeat" como "cerrado a propósito, no tocar".
IntentarLanzar(razon, intento) {
    global macroPath, ultimoArranque

    if (!FileExist(macroPath)) {
        Log("ERROR: no encuentro el script " macroPath)
        return
    }

    try {
        Run('"' A_AhkPath '" "' macroPath '"', scriptDir)
        ultimoArranque := A_TickCount
        Log("Macro relanzado (intento " intento "). Razón: " razon)
    } catch as e {
        Log("ERROR al relanzar (intento " intento "): " e.Message)
        ; Run() en sí falló (p. ej. ruta inválida) — reintentar igual que un
        ; arranque silencioso fallido, sin esperar los 15s de verificación.
        ReintentarOAvisar(razon, intento)
        return
    }

    SetTimer(() => VerificarArranque(razon, intento), -15000)
}

; A los 15s del Run(): si el heartbeat sigue sin existir, la instancia murió
; antes de llegar a EscribirHeartbeat() (brawlmacro.ahk la escribe recién
; tras montar toda la GUI). Reintentamos hasta MAX_REINTENTOS_ARRANQUE veces.
VerificarArranque(razon, intento) {
    global heartbeatPath
    if (FileExist(heartbeatPath)) {
        Log("Arranque confirmado (intento " intento ") — heartbeat presente")
        return
    }
    Log("Arranque silencioso: el macro no escribió heartbeat tras 15s (intento " intento ")")
    ReintentarOAvisar(razon, intento)
}

ReintentarOAvisar(razon, intento) {
    global heartbeatPath, MAX_REINTENTOS_ARRANQUE
    if (intento < MAX_REINTENTOS_ARRANQUE) {
        try FileDelete(heartbeatPath)
        IntentarLanzar(razon, intento + 1)
        return
    }
    Log("⚠ FALLO CRÍTICO: el macro no arrancó tras " intento " intentos. Avisando y dejando de insistir.")
    try TrayTip("BrawlMacro Watchdog", "El macro no logró arrancar tras " intento " intentos. Revisa brawlmacro_errores.log o ábrelo a mano.", 0x3)
}

ForzarReinicio() {
    global heartbeatPath, macroPath
    global ultimoArranque
    if (ultimoArranque && A_TickCount - ultimoArranque < 30000)
        return
    Log("Reinicio manual solicitado desde el menú")
    ; Leer el PID actual e intentar matarlo limpiamente
    if (FileExist(heartbeatPath)) {
        try {
            content := FileRead(heartbeatPath, "UTF-8")
            parts := StrSplit(content, "|")
            if (parts.Length >= 2) {
                pid := LeerPid(parts[2])
                if (pid && ProcessExist(pid) && !CerrarMacroVerificado(pid)) {
                    Log("Reinicio manual omitido: no se pudo verificar o cerrar el macro")
                    return
                }
            }
        }
    }
    Relanzar("reinicio manual desde tray")
}

Log(msg) {
    global logPath
    try {
        ts := FormatTime(, "yyyy-MM-dd HH:mm:ss")
        FileAppend(ts " | " msg "`n", logPath, "UTF-8")
    }
}
