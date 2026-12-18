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

temas := [
    ; ─────────── CLAROS (ordenados por color de boton) ───────────
    { nombre:"Monocromo",  fondo:"F0F0F0", texto:"1A1A1A", barra:"808080", textoBarra:"FFFFFF", historial:"F5F5F5", panel:"E0E0E0", cooldown:"404040", afk:"606060", boton:"808080", hover:"A0A0A0", logo:"1A1A1A", luzOn:"606060", luzAccion:"808080", luzOff:"1A1A1A",  btnTexto:"FFFFFF", histColor1:"1A1A1A", histColor2:"606060", histColor3:"808080" },
    { nombre:"Atardecer",  fondo:"FFE5D4", texto:"6B2F4A", barra:"E0735C", textoBarra:"FFF5EE", historial:"FFF2E8", panel:"F8C9A3", cooldown:"B91744", afk:"D4326B", boton:"E0735C", hover:"F08A6F", logo:"6B2F4A", luzOn:"A03A6E", luzAccion:"D4326B", luzOff:"6B2F4A",  btnTexto:"FFF5EE", histColor1:"6B2F4A", histColor2:"D4326B", histColor3:"F08A6F" },
    { nombre:"Melocotón",  fondo:"FFF5EC", texto:"7A2E2E", barra:"FFAB91", textoBarra:"FFFFFF", historial:"FFFAF3", panel:"FFD7BD", cooldown:"E63946", afk:"D86E3C", boton:"FFAB91", hover:"FFBFA8", logo:"7A2E2E", luzOn:"D86E3C", luzAccion:"FFAB91", luzOff:"7A2E2E",  btnTexto:"FFFFFF", histColor1:"7A2E2E", histColor2:"D86E3C", histColor3:"FFAB91" },
    { nombre:"Desierto",   fondo:"F8E8C9", texto:"522C1B", barra:"884320", textoBarra:"FFF1D7", historial:"FFF3DA", panel:"EED6A9", cooldown:"842F23", afk:"155361", boton:"93461F", hover:"7A351F", logo:"763C20", luzOn:"155361", luzAccion:"842F23", luzOff:"EED6A9",  btnTexto:"FFF1D7", histColor1:"522C1B", histColor2:"842F23", histColor3:"155361" },
    { nombre:"Tropical",   fondo:"E0F7FA", texto:"006064", barra:"FF6F00", textoBarra:"FFFFFF", historial:"E8FAFC", panel:"B2EBF2", cooldown:"D81B60", afk:"00897B", boton:"FF6F00", hover:"FF9100", logo:"006064", luzOn:"00ACC1", luzAccion:"FF6F00", luzOff:"006064",  btnTexto:"FFFFFF", histColor1:"006064", histColor2:"FF6F00", histColor3:"00ACC1" },
    { nombre:"Naranja",    fondo:"FFE7CC", texto:"7A3B00", barra:"F28C28", textoBarra:"FFFFFF", historial:"FFF2E6", panel:"FFD9AD", cooldown:"CC3333", afk:"1D5BD7", boton:"F28C28", hover:"FFAA4D", logo:"4A2100", luzOn:"7A3600", luzAccion:"994700", luzOff:"4A2100",  btnTexto:"FFFFFF", histColor1:"7A3B00", histColor2:"994700", histColor3:"CC6600" },
    { nombre:"Mostaza",    fondo:"FFFDE7", texto:"5D4037", barra:"D4A017", textoBarra:"2C1810", historial:"FFFEF3", panel:"FFF59D", cooldown:"BF360C", afk:"6D4C41", boton:"D4A017", hover:"E5B82C", logo:"5D4037", luzOn:"795548", luzAccion:"D4A017", luzOff:"5D4037",  btnTexto:"2C1810", histColor1:"5D4037", histColor2:"795548", histColor3:"D4A017" },
    { nombre:"Miel",       fondo:"FFF8E7", texto:"6B4D10", barra:"F0C040", textoBarra:"4A3500", historial:"FFFCF0", panel:"FFEEBB", cooldown:"D04030", afk:"C08520", boton:"F0C040", hover:"F5D060", logo:"6B4D10", luzOn:"C08520", luzAccion:"F0C040", luzOff:"6B4D10",  btnTexto:"4A3500", histColor1:"6B4D10", histColor2:"C08520", histColor3:"F0C040" },
    { nombre:"Vainilla",   fondo:"FFFCF2", texto:"6B5435", barra:"F4E1A6", textoBarra:"4A3A20", historial:"FFFEF7", panel:"F8EDC8", cooldown:"D87333", afk:"B89464", boton:"F4E1A6", hover:"F8E9BD", logo:"6B5435", luzOn:"B89464", luzAccion:"D8B470", luzOff:"6B5435",  btnTexto:"4A3A20", histColor1:"6B5435", histColor2:"B89464", histColor3:"D8B470" },
    { nombre:"Bambú",      fondo:"F5F5E8", texto:"3D4A2C", barra:"98C46A", textoBarra:"FFFFFF", historial:"F8F8F0", panel:"E8ECD8", cooldown:"D05040", afk:"6D9840", boton:"98C46A", hover:"AAD080", logo:"3D4A2C", luzOn:"6D9840", luzAccion:"98C46A", luzOff:"3D4A2C",  btnTexto:"FFFFFF", histColor1:"3D4A2C", histColor2:"6D9840", histColor3:"98C46A" },
    { nombre:"Verde",      fondo:"F0FFF4", texto:"1B5E20", barra:"66BB6A", textoBarra:"FFFFFF", historial:"E8F5E9", panel:"C8E6C9", cooldown:"E53935", afk:"2E7D32", boton:"66BB6A", hover:"81C784", logo:"1B5E20", luzOn:"388E3C", luzAccion:"66BB6A", luzOff:"1B5E20",  btnTexto:"FFFFFF", histColor1:"1B5E20", histColor2:"388E3C", histColor3:"66BB6A" },
    { nombre:"Menta",      fondo:"FAF8F2", texto:"2C4A3E", barra:"A8E6CF", textoBarra:"1B3A2E", historial:"FEFDF8", panel:"D4F1E0", cooldown:"E07A5F", afk:"81B29A", boton:"A8E6CF", hover:"BBEFD9", logo:"2C4A3E", luzOn:"81B29A", luzAccion:"A8E6CF", luzOff:"2C4A3E",  btnTexto:"1B3A2E", histColor1:"2C4A3E", histColor2:"81B29A", histColor3:"A8E6CF" },
    { nombre:"Agua",       fondo:"DDF8F6", texto:"133F4B", barra:"8DDAD8", textoBarra:"0A3544", historial:"E2F9F7", panel:"BBEDEC", cooldown:"006479", afk:"176681", boton:"AAE8E7", hover:"87D7D5", logo:"006479", luzOn:"176681", luzAccion:"006479", luzOff:"C3EEEC",  btnTexto:"133F4B", histColor1:"133F4B", histColor2:"006479", histColor3:"176681" },
    { nombre:"Polar",      fondo:"F0F8FF", texto:"0B2545", barra:"8ECAE6", textoBarra:"0B2545", historial:"F8FCFF", panel:"D1E5F2", cooldown:"E63946", afk:"219EBC", boton:"8ECAE6", hover:"ADD8E6", logo:"0B2545", luzOn:"219EBC", luzAccion:"95D5B2", luzOff:"5E8AAE",  btnTexto:"0B2545", histColor1:"0B2545", histColor2:"219EBC", histColor3:"95D5B2" },
    { nombre:"Nube",       fondo:"EEF6FF", texto:"203C5B", barra:"B8D6F0", textoBarra:"1B3855", historial:"F1F7FF", panel:"DFEDFD", cooldown:"245984", afk:"855514", boton:"D8E9FC", hover:"BCD9F2", logo:"245984", luzOn:"855514", luzAccion:"245984", luzOff:"DCEBFA",  btnTexto:"203C5B", histColor1:"203C5B", histColor2:"245984", histColor3:"855514" },
    { nombre:"Hielo",      fondo:"E8F4FD", texto:"1A5276", barra:"85C1E9", textoBarra:"FFFFFF", historial:"F0F9FF", panel:"D6EAF8", cooldown:"E74C3C", afk:"2980B9", boton:"85C1E9", hover:"AED6F1", logo:"1A5276", luzOn:"2471A3", luzAccion:"2E86C1", luzOff:"1A5276",  btnTexto:"FFFFFF", histColor1:"1A5276", histColor2:"2E86C1", histColor3:"85C1E9" },
    { nombre:"Lila",       fondo:"F2E9FF", texto:"43205D", barra:"674296", textoBarra:"FFF8FE", historial:"F9F4FF", panel:"E0CFF5", cooldown:"84295E", afk:"493292", boton:"6C49A1", hover:"563387", logo:"502076", luzOn:"493292", luzAccion:"84295E", luzOff:"E0CFF5",  btnTexto:"FFF8FE", histColor1:"43205D", histColor2:"84295E", histColor3:"493292" },
    { nombre:"Lavanda",    fondo:"F8F4FF", texto:"5E3A8C", barra:"C8B6E2", textoBarra:"FFFFFF", historial:"FCFAFF", panel:"E8DEFC", cooldown:"D87093", afk:"9370DB", boton:"C8B6E2", hover:"D4C5E8", logo:"5E3A8C", luzOn:"9370DB", luzAccion:"BA9CDB", luzOff:"5E3A8C",  btnTexto:"FFFFFF", histColor1:"5E3A8C", histColor2:"9370DB", histColor3:"BA9CDB" },
    { nombre:"Sakura",     fondo:"FFF5F8", texto:"8B2252", barra:"F48FB1", textoBarra:"5D0030", historial:"FFF0F5", panel:"FCDDE8", cooldown:"C0392B", afk:"AD1457", boton:"F8BBD9", hover:"F48FB1", logo:"8B2252", luzOn:"C2185B", luzAccion:"E91E8C", luzOff:"8B2252",  btnTexto:"5D0030", histColor1:"8B2252", histColor2:"C2185B", histColor3:"F06292" },
    { nombre:"Rosa",       fondo:"FFE8F0", texto:"7A1040", barra:"E8528A", textoBarra:"FFFFFF", historial:"FFF0F5", panel:"FFDCEA", cooldown:"CC2244", afk:"D42070", boton:"E8528A", hover:"F07AAA", logo:"5A0028", luzOn:"C03060", luzAccion:"E04080", luzOff:"5A0028",  btnTexto:"FFFFFF", histColor1:"7A1040", histColor2:"E04080", histColor3:"CC3366" },
    { nombre:"Chicle",     fondo:"FFE0F5", texto:"4B0046", barra:"E91E63", textoBarra:"FFFFFF", historial:"FFEEF8", panel:"FFC1E0", cooldown:"00BFA5", afk:"7B1FA2", boton:"E91E63", hover:"F06292", logo:"4B0046", luzOn:"AD1457", luzAccion:"00BFA5", luzOff:"4B0046",  btnTexto:"FFFFFF", histColor1:"4B0046", histColor2:"00BFA5", histColor3:"E91E63" },
    ; ─────────── OSCUROS (ordenados por color de boton) ───────────
    { nombre:"Noche",      fondo:"0D0D0D", texto:"E8E8E8", barra:"222222", textoBarra:"FFFFFF", historial:"111111", panel:"1A1A1A", cooldown:"FF5555", afk:"7EB8FF", boton:"1E1E1E", hover:"2E2E2E", logo:"FFFFFF", luzOn:"AAAAAA", luzAccion:"FFFFFF", luzOff:"333333",  btnTexto:"CCCCCC", histColor1:"E8E8E8", histColor2:"AAAAAA", histColor3:"FFFFFF" },
    { nombre:"Ceniza",     fondo:"2C2C2C", texto:"BDBDBD", barra:"424242", textoBarra:"EEEEEE", historial:"242424", panel:"333333", cooldown:"EF5350", afk:"90A4AE", boton:"424242", hover:"555555", logo:"EEEEEE", luzOn:"9E9E9E", luzAccion:"BDBDBD", luzOff:"212121",  btnTexto:"EEEEEE", histColor1:"BDBDBD", histColor2:"9E9E9E", histColor3:"EEEEEE" },
    { nombre:"Sangre",     fondo:"0A0000", texto:"F5DDD0", barra:"2A0000", textoBarra:"FFD0C0", historial:"060000", panel:"160000", cooldown:"FF0000", afk:"FF6644", boton:"1A0000", hover:"3A0000", logo:"FF2222", luzOn:"CC0000", luzAccion:"FF3322", luzOff:"0A0000",  btnTexto:"FFD0C0", histColor1:"F5DDD0", histColor2:"CC0000", histColor3:"FF3322" },
    { nombre:"Rojo",       fondo:"2A0000", texto:"FFFFFF", barra:"DD0000", textoBarra:"FFFFFF", historial:"1A0000", panel:"3A0000", cooldown:"FF8888", afk:"FF4444", boton:"DD0000", hover:"FF2222", logo:"FF4444", luzOn:"FF4444", luzAccion:"FF4444", luzOff:"1A0000",  btnTexto:"FFFFFF", histColor1:"FFFFFF", histColor2:"FF4444", histColor3:"DD0000", deco:"rojo" },
    { nombre:"Magma",      fondo:"180B12", texto:"FFE4C3", barra:"67252B", textoBarra:"FFF0CE", historial:"10070F", panel:"32121C", cooldown:"FFD05F", afk:"FF8050", boton:"471922", hover:"7A2B23", logo:"FF9253", luzOn:"FF8050", luzAccion:"FFD05F", luzOff:"32121C",  btnTexto:"FFF0CE", histColor1:"FFE4C3", histColor2:"FFD05F", histColor3:"FF8050" },
    { nombre:"Cobre",      fondo:"180F0A", texto:"D97849", barra:"4A2818", textoBarra:"F2A878", historial:"100A08", panel:"261810", cooldown:"FFD700", afk:"B85C2E", boton:"4A2818", hover:"6B3A22", logo:"D97849", luzOn:"B85C2E", luzAccion:"FFD700", luzOff:"180F0A",  btnTexto:"F2A878", histColor1:"D97849", histColor2:"B85C2E", histColor3:"FFD700" },
    { nombre:"Cafe",       fondo:"1A1008", texto:"DEB887", barra:"3D2010", textoBarra:"F5D5A0", historial:"120B04", panel:"251508", cooldown:"FF5533", afk:"C8963C", boton:"3D2010", hover:"5A3018", logo:"F5D5A0", luzOn:"C8963C", luzAccion:"F5D5A0", luzOff:"3D2010",  btnTexto:"F5D5A0", histColor1:"DEB887", histColor2:"C8963C", histColor3:"F5D5A0" },
    { nombre:"Bosque",     fondo:"1C1208", texto:"C8A96E", barra:"2D1E0A", textoBarra:"E8C97A", historial:"140E06", panel:"231508", cooldown:"FF5533", afk:"8BC34A", boton:"3B2610", hover:"5A3D18", logo:"8BC34A", luzOn:"6D9B2A", luzAccion:"C8A96E", luzOff:"1C1208",  btnTexto:"E8C97A", histColor1:"C8A96E", histColor2:"8BC34A", histColor3:"D4944A" },
    { nombre:"Dorado",     fondo:"0A0800", texto:"FFD700", barra:"1E0F00", textoBarra:"FFE55C", historial:"070500", panel:"140C00", cooldown:"FF4422", afk:"FFA500", boton:"1A0F00", hover:"2E1A00", logo:"FFD700", luzOn:"CC8800", luzAccion:"FF6600", luzOff:"0A0800",  btnTexto:"FFE55C", histColor1:"FFD700", histColor2:"FF6600", histColor3:"FFA500" },
    { nombre:"Veneno",     fondo:"0A1208", texto:"C8FF00", barra:"2A4505", textoBarra:"E5FF7A", historial:"060A04", panel:"131F0A", cooldown:"FF1493", afk:"00FF7F", boton:"2A4505", hover:"3D6010", logo:"C8FF00", luzOn:"7FFF00", luzAccion:"C8FF00", luzOff:"0A1208",  btnTexto:"E5FF7A", histColor1:"C8FF00", histColor2:"7FFF00", histColor3:"00FF7F" },
    { nombre:"Neon",       efecto:"multi", fondo:"050F03", texto:"39FF14", barra:"0A1F06", textoBarra:"39FF14", historial:"030A02", panel:"081A04", cooldown:"FF003C", afk:"CCFF00", boton:"0A1F06", hover:"133D0A", logo:"39FF14", luzOn:"39FF14", luzAccion:"CCFF00", luzOff:"0A1F06",  btnTexto:"39FF14", histColor1:"39FF14", histColor2:"CCFF00", histColor3:"00FF66" },
    { nombre:"Jungla",     fondo:"071D1C", texto:"DFFCDD", barra:"154940", textoBarra:"F0FFDF", historial:"061714", panel:"0E302A", cooldown:"FFD36D", afk:"69E2C3", boton:"153B32", hover:"235946", logo:"B7EA86", luzOn:"69E2C3", luzAccion:"FFD36D", luzOff:"0E302A",  btnTexto:"F0FFDF", histColor1:"DFFCDD", histColor2:"FFD36D", histColor3:"69E2C3" },
    { nombre:"Cyber",      efecto:"multi", fondo:"030D06", texto:"00FF88", barra:"001A0D", textoBarra:"00FF88", historial:"020B05", panel:"041208", cooldown:"FF3355", afk:"00FFCC", boton:"002211", hover:"004422", logo:"00FF88", luzOn:"00CC66", luzAccion:"00FF88", luzOff:"001A0D",  btnTexto:"00FF88", histColor1:"00FF88", histColor2:"00CC66", histColor3:"00FFCC" },
    { nombre:"Esmeralda",  fondo:"010F08", texto:"A8FFD0", barra:"003320", textoBarra:"C8FFE8", historial:"000A05", panel:"001A0F", cooldown:"FF4444", afk:"00FF88", boton:"002218", hover:"004430", logo:"FFD700", luzOn:"00CC66", luzAccion:"FFD700", luzOff:"010F08",  btnTexto:"C8FFE8", histColor1:"00FF88", histColor2:"FFD700", histColor3:"00CC66" },
    { nombre:"Tundra",     fondo:"0C1A22", texto:"AED9E0", barra:"4F8A8B", textoBarra:"E0F4F5", historial:"081218", panel:"152A35", cooldown:"FF6B6B", afk:"79EAD0", boton:"4F8A8B", hover:"6BA8A9", logo:"FBD46D", luzOn:"79EAD0", luzAccion:"FBD46D", luzOff:"0C1A22",  btnTexto:"E0F4F5", histColor1:"AED9E0", histColor2:"FBD46D", histColor3:"79EAD0" },
    { nombre:"Submarino",  fondo:"001A26", texto:"7DE2D1", barra:"023E5C", textoBarra:"B3F0E8", historial:"00121A", panel:"002838", cooldown:"FF6B35", afk:"FFA600", boton:"023E5C", hover:"045A82", logo:"FFA600", luzOn:"00BCD4", luzAccion:"FFA600", luzOff:"001A26",  btnTexto:"B3F0E8", histColor1:"7DE2D1", histColor2:"FFA600", histColor3:"00BCD4" },
    { nombre:"Profundo",   fondo:"051327", texto:"DBF3FF", barra:"103453", textoBarra:"CAFBFF", historial:"041021", panel:"0B223C", cooldown:"6BEBD8", afk:"A6BCFC", boton:"0E2A47", hover:"184965", logo:"6BEBD8", luzOn:"A6BCFC", luzAccion:"6BEBD8", luzOff:"091E36",  btnTexto:"DBF3FF", histColor1:"DBF3FF", histColor2:"6BEBD8", histColor3:"A6BCFC" },
    { nombre:"Océano",     fondo:"0A1929", texto:"9CDCEB", barra:"1B4D6B", textoBarra:"E0F7FF", historial:"050D1A", panel:"0F2438", cooldown:"FF6B6B", afk:"FFB347", boton:"1B4D6B", hover:"2C6E92", logo:"5EE5D6", luzOn:"00B4D8", luzAccion:"90E0EF", luzOff:"03455A",  btnTexto:"E0F7FF", histColor1:"9CDCEB", histColor2:"5EE5D6", histColor3:"00B4D8" },
    { nombre:"Aurora",     fondo:"0D162C", texto:"E0EEFD", barra:"253858", textoBarra:"E5FFF9", historial:"0B1225", panel:"1A2844", cooldown:"79F2C2", afk:"C8B2FF", boton:"203250", hover:"334B6C", logo:"79F2C2", luzOn:"C8B2FF", luzAccion:"79F2C2", luzOff:"15213B",  btnTexto:"E0EEFD", histColor1:"E0EEFD", histColor2:"79F2C2", histColor3:"C8B2FF" },
    { nombre:"Grafito",    fondo:"26313D", texto:"EAF2FC", barra:"3E78B2", textoBarra:"FFFFFF", historial:"1E2730", panel:"303D4A", cooldown:"FF6B6B", afk:"73A7FF", boton:"3E78B2", hover:"5591CC", logo:"FFFFFF", luzOn:"9DD2FF", luzAccion:"C7E6FF", luzOff:"FFFFFF",  btnTexto:"FFFFFF", histColor1:"EAF2FC", histColor2:"9DD2FF", histColor3:"5591CC" },
    { nombre:"Azul",       fondo:"000A2E", texto:"FFFFFF", barra:"0050D5", textoBarra:"FFFFFF", historial:"000510", panel:"001A4D", cooldown:"FF6B6B", afk:"00BFFF", boton:"0050D5", hover:"1976D2", logo:"00BFFF", luzOn:"00BFFF", luzAccion:"00BFFF", luzOff:"000A2E",  btnTexto:"FFFFFF", histColor1:"FFFFFF", histColor2:"00BFFF", histColor3:"0050D5", deco:"azul" },
    { nombre:"Glitch",     efecto:"multi", fondo:"09091D", texto:"F2F2FF", barra:"471C57", textoBarra:"C0FFF7", historial:"070716", panel:"18102A", cooldown:"FF689F", afk:"7EF6ED", boton:"291940", hover:"52225B", logo:"45F5DD", luzOn:"7EF6ED", luzAccion:"FF689F", luzOff:"18102A",  btnTexto:"C0FFF7", histColor1:"F2F2FF", histColor2:"FF689F", histColor3:"7EF6ED" },
    { nombre:"Electrico",  efecto:"multi", fondo:"080F25", texto:"E2F4FF", barra:"1A3972", textoBarra:"F6FDFF", historial:"070B1F", panel:"102149", cooldown:"FFE580", afk:"87BCFF", boton:"182D5D", hover:"29488A", logo:"64E5FF", luzOn:"87BCFF", luzAccion:"FFE580", luzOff:"102149",  btnTexto:"F6FDFF", histColor1:"E2F4FF", histColor2:"FFE580", histColor3:"87BCFF" },
    { nombre:"Abismo",     fondo:"100B22", texto:"F0E9FF", barra:"322250", textoBarra:"EFE3FF", historial:"0D091D", panel:"201538", cooldown:"CCB5FF", afk:"B19AF3", boton:"281A44", hover:"493262", logo:"CCB5FF", luzOn:"B19AF3", luzAccion:"CCB5FF", luzOff:"1B1331",  btnTexto:"F0E9FF", histColor1:"F0E9FF", histColor2:"CCB5FF", histColor3:"B19AF3" },
    { nombre:"Vino",       fondo:"1C0916", texto:"FDE6EE", barra:"63223E", textoBarra:"FFEBD1", historial:"150811", panel:"361425", cooldown:"F8CC85", afk:"FFA9AF", boton:"49192D", hover:"752947", logo:"F19BB6", luzOn:"FFA9AF", luzAccion:"F8CC85", luzOff:"361425",  btnTexto:"FFEBD1", histColor1:"FDE6EE", histColor2:"F8CC85", histColor3:"FFA9AF" },
    ; ─────────── SECRETOS (índices guardados) ───────────
    { nombre:"⚡ V O I D ⚡",      secreto:true, unlock:"void",    efecto:"cross", fondo:"030102", texto:"FFECEC", barra:"28080D", textoBarra:"FF9993", historial:"030102", panel:"120507", cooldown:"FF6059", afk:"FF8D7D", boton:"19070A", hover:"461016", logo:"FF6059", luzOn:"FF8D7D", luzAccion:"FF6059", luzOff:"0F0306",  btnTexto:"FFECEC", histColor1:"FFECEC", histColor2:"FF6059", histColor3:"FF8D7D" },
    { nombre:"♪ Spotify",    secreto:true, unlock:"gamer", fondo:"0C1613", texto:"E5F6ED", barra:"13633D", textoBarra:"F0FFF7", historial:"0A1210", panel:"142E23", cooldown:"48E487", afk:"9CEFBD", boton:"183B2B", hover:"23553B", logo:"48E487", luzOn:"9CEFBD", luzAccion:"48E487", luzOff:"0E2F21",  btnTexto:"E5F6ED", histColor1:"E5F6ED", histColor2:"48E487", histColor3:"9CEFBD" },
    { nombre:"☆ Sky",         secreto:true, unlock:"leyendas", fondo:"E6F5FF", texto:"154E72", barra:"BDE1F7", textoBarra:"144466", historial:"EAF7FF", panel:"D6EEFD", cooldown:"13618A", afk:"934462", boton:"CDEBFC", hover:"A6D8F3", logo:"13618A", luzOn:"934462", luzAccion:"13618A", luzOff:"D8EEFC",  btnTexto:"154E72", histColor1:"154E72", histColor2:"13618A", histColor3:"934462" },
    { nombre:"✦ N I K A ✦",       secreto:true, unlock:"blanco",  fondo:"FFFCF5", texto:"772A22", barra:"A82924", textoBarra:"FFFFFF", historial:"FFFCF7", panel:"FCEDDE", cooldown:"AA3024", afk:"875017", boton:"FAE5D2", hover:"F7CEB1", logo:"AA3024", luzOn:"875017", luzAccion:"AA3024", luzOff:"E2B6B0",  btnTexto:"772A22", histColor1:"772A22", histColor2:"AA3024", histColor3:"875017" },
    { nombre:"◓ Pokémon",     secreto:true, unlock:"leyendas", fondo:"FFFAEB", texto:"23395D", barra:"B52838", textoBarra:"FFFFFF", historial:"FFFBEE", panel:"FAEDCC", cooldown:"A33529", afk:"284D94", boton:"F7E6BC", hover:"F2D289", logo:"A33529", luzOn:"284D94", luzAccion:"A33529", luzOff:"E7B5B0",  btnTexto:"23395D", histColor1:"23395D", histColor2:"A33529", histColor3:"284D94" },
    { nombre:"⚓ One Piece",   secreto:true, unlock:"leyendas", fondo:"09233D", texto:"FFF0CB", barra:"254969", textoBarra:"FFE4A3", historial:"081D33", panel:"12324C", cooldown:"FFD06B", afk:"F5A174", boton:"173953", hover:"285370", logo:"FFD06B", luzOn:"F5A174", luzAccion:"FFD06B", luzOff:"12304C",  btnTexto:"FFF0CB", histColor1:"FFF0CB", histColor2:"FFD06B", histColor3:"F5A174" },
    { nombre:"➰ Naruto",      secreto:true, unlock:"leyendas", efecto:"multi", fondo:"21191D", texto:"FFEDD8", barra:"723717", textoBarra:"FFE9D3", historial:"1C1518", panel:"37251F", cooldown:"FFA34F", afk:"90BEFF", boton:"432B20", hover:"65422B", logo:"FFA34F", luzOn:"90BEFF", luzAccion:"FFA34F", luzOff:"3C231B",  btnTexto:"FFEDD8", histColor1:"FFEDD8", histColor2:"FFA34F", histColor3:"90BEFF" },
    { nombre:"☀ F E N I X ☀",   secreto:true, unlock:"solar",   fondo:"FFF3DC", texto:"692C22", barra:"F4AD62", textoBarra:"501B15", historial:"FFF5E2", panel:"FCE2B9", cooldown:"A6361C", afk:"833922", boton:"FAD9A7", hover:"F6BE82", logo:"A6361C", luzOn:"833922", luzAccion:"A6361C", luzOff:"FBDCB4",  btnTexto:"692C22", histColor1:"692C22", histColor2:"A6361C", histColor3:"833922" },
    { nombre:"⛏ Minecraft",   secreto:true, unlock:"gamer", fondo:"1C251A", texto:"E3F6CF", barra:"365731", textoBarra:"F1FFDB", historial:"181F16", panel:"2C3B27", cooldown:"B8E783", afk:"E4BD8A", boton:"34462E", hover:"4D643C", logo:"B8E783", luzOn:"E4BD8A", luzAccion:"B8E783", luzOff:"253622",  btnTexto:"E3F6CF", histColor1:"E3F6CF", histColor2:"B8E783", histColor3:"E4BD8A" },
    { nombre:"▣ Matrix",      secreto:true, unlock:"leyendas", efecto:"scan", fondo:"030F0C", texto:"CFFFF1", barra:"0D3929", textoBarra:"DDFFEA", historial:"020B09", panel:"072218", cooldown:"96FFD4", afk:"59E493", boton:"0B2C20", hover:"155139", logo:"4DF595", luzOn:"59E493", luzAccion:"96FFD4", luzOff:"072218",  btnTexto:"DDFFEA", histColor1:"CFFFF1", histColor2:"96FFD4", histColor3:"59E493" },
    { nombre:"⌖ Valorant",    secreto:true, unlock:"gamer", fondo:"101B28", texto:"F5F1EC", barra:"932D45", textoBarra:"FFF5F0", historial:"0D1722", panel:"1B2B3C", cooldown:"FF7A86", afk:"8FDECC", boton:"203346", hover:"364B61", logo:"FF7A86", luzOn:"8FDECC", luzAccion:"FF7A86", luzOff:"3B2132",  btnTexto:"F5F1EC", histColor1:"F5F1EC", histColor2:"FF7A86", histColor3:"8FDECC" },
    { nombre:"★ Brawl",       secreto:true, unlock:"gamer", fondo:"0C1834", texto:"FCF2DA", barra:"2152A0", textoBarra:"FFF7DC", historial:"0A142C", panel:"152E57", cooldown:"FFCD5D", afk:"88D9FC", boton:"193969", hover:"2C528A", logo:"FFCD5D", luzOn:"88D9FC", luzAccion:"FFCD5D", luzOff:"132B58",  btnTexto:"FCF2DA", histColor1:"FCF2DA", histColor2:"FFCD5D", histColor3:"88D9FC" },
    { nombre:"✦ Discord",    secreto:true, unlock:"gamer", fondo:"20243A", texto:"F1F2FF", barra:"464EAA", textoBarra:"FFFFFF", historial:"1B1E31", panel:"2D3353", cooldown:"A8B5FF", afk:"78E5BF", boton:"343A60", hover:"4B5286", logo:"A8B5FF", luzOn:"78E5BF", luzAccion:"A8B5FF", luzOff:"2D325F",  btnTexto:"F1F2FF", histColor1:"F1F2FF", histColor2:"A8B5FF", histColor3:"78E5BF" },
    { nombre:"✦ E C L I P S E ✦", secreto:true, unlock:"shadow",  efecto:"nova", fondo:"0D0C1A", texto:"FFF0D7", barra:"382943", textoBarra:"FFE4AB", historial:"0B0A16", panel:"1F1B2D", cooldown:"FFB35F", afk:"E5C1F8", boton:"292237", hover:"45384E", logo:"FFB35F", luzOn:"E5C1F8", luzAccion:"FFB35F", luzOff:"1B1628",  btnTexto:"FFF0D7", histColor1:"FFF0D7", histColor2:"FFB35F", histColor3:"E5C1F8" },
    { nombre:"✦ C O S M O S ✦",   secreto:true, unlock:"cosmos",  efecto:"pulse", fondo:"0E0A25", texto:"ECE6FF", barra:"36235D", textoBarra:"F3D9FF", historial:"0C081F", panel:"1F173E", cooldown:"DAB0FF", afk:"8BE5FC", boton:"281D4B", hover:"48316D", logo:"DAB0FF", luzOn:"8BE5FC", luzAccion:"DAB0FF", luzOff:"1B1237",  btnTexto:"ECE6FF", histColor1:"ECE6FF", histColor2:"DAB0FF", histColor3:"8BE5FC" },
    { nombre:"♦ P R E M I U M ♦", secreto:true, unlock:"premium", fondo:"080811", texto:"F4F2FF", barra:"241B3B", textoBarra:"FFF5DB", historial:"07070E", panel:"191528", cooldown:"FFA2DE", afk:"8EEBEE", boton:"211C34", hover:"413251", logo:"FFFFFF", luzOn:"8EEBEE", luzAccion:"FFFFFF", luzOff:"110E1F",  btnTexto:"F4F2FF", histColor1:"F4F2FF", histColor2:"FFA2DE", histColor3:"8EEBEE" },
    { nombre:"☀ Retrowave",   secreto:true, unlock:"gamer", efecto:"nova", fondo:"150C2D", texto:"FFE9FD", barra:"522152", textoBarra:"FFE8FE", historial:"0F0921", panel:"2B1544", cooldown:"FF996C", afk:"62E9FF", boton:"391C50", hover:"613269", logo:"FF87C5", luzOn:"62E9FF", luzAccion:"FF996C", luzOff:"2B1544",  btnTexto:"FFE8FE", histColor1:"FFE9FD", histColor2:"FF996C", histColor3:"62E9FF" },
    { nombre:"◆ Cyberpunk",   secreto:true, unlock:"gamer", efecto:"multi", fondo:"110D22", texto:"F9F1FF", barra:"542153", textoBarra:"FFEA83", historial:"0C0D20", panel:"291535", cooldown:"FF72AF", afk:"5DEAFA", boton:"332249", hover:"52325E", logo:"FFDE48", luzOn:"5DEAFA", luzAccion:"FF72AF", luzOff:"291535",  btnTexto:"FFEA83", histColor1:"F9F1FF", histColor2:"FF72AF", histColor3:"5DEAFA" },
    ; ── GOJO y SUKUNA fijos al final de los secretos (no por color): son los
    ;    unlocks más especiales, así que van siempre los últimos antes del custom.
    ; ── SUKUNA: Rey de las Maldiciones. Negro + rojos + gris rojizo + blanco hueso ──
    ; Acentos en BLANCO (los huesos visibles del Rey). Paleta de alto contraste.
    { nombre:"⛩ King of Curses", secreto:true, unlock:"sukuna", logoChar:Chr(0x26E9), efecto:"cross",
      fondo:"11080D", texto:"FBE8DF", barra:"4A101B", textoBarra:"FFECE3",
      historial:"0E070B", panel:"270F16", cooldown:"FF6C70", afk:"E5AAA4",
      boton:"33121B", hover:"551D29", logo:"FF6C70",
      luzOn:"E5AAA4", luzAccion:"FF6C70", luzOff:"240B12",
      btnTexto:"FBE8DF", histColor1:"FBE8DF", histColor2:"FF6C70", histColor3:"E5AAA4" },
    ; Gojo. El infinito blanco atraviesa el iris en las tres vistas.
    { nombre:"♾ The Honored One", secreto:true, unlock:"gojo", logoChar:Chr(0x221E), efecto:"pulse",
      fondo:"050E1D", texto:"E5F6FF", barra:"113963", textoBarra:"E9FAFF",
      historial:"040C19", panel:"0A2039", cooldown:"76DEFF", afk:"83AEFF",
      boton:"102846", hover:"1B4E7C", logo:"FFFFFF",
      luzOn:"83AEFF", luzAccion:"76DEFF", luzOff:"0A2039",
      btnTexto:"E9FAFF", histColor1:"E5F6FF", histColor2:"76DEFF", histColor3:"83AEFF" },
]

; ── TEMA PERSONALIZABLE (v31.2): editable por el usuario y guardado en [TemaCustom] ──
; Conserva su índice original y se muestra al final de ordenVisualTemas. Los valores por
; defecto son una base neutra; el editor de tema los sobrescribe y CargarTemaCustom()
; restaura los guardados antes de aplicar el tema inicial.
temas.Push({ nombre:Chr(0x270E) " Personalizado", custom:true,
    fondo:"161A24", texto:"E6E6E6", barra:"3D7EBE", textoBarra:"FFFFFF",
    historial:"10131B", panel:"222838", cooldown:"FF6B6B", afk:"6FB0E0",
    boton:"2A3142", hover:"3A4459", logo:"FFFFFF",
    luzOn:"6FB0E0", luzAccion:"3D7EBE", luzOff:"161A24",
    btnTexto:"FFFFFF", histColor1:"E6E6E6", histColor2:"6FB0E0", histColor3:"3D7EBE" })
global temaCustomIdx := temas.Length
temas.Push({nombre:"Kitsune", secreto:true, unlock:"kitsune",
    fondo:"211025", texto:"FFF1DA", barra:"752637", textoBarra:"FFF1DA", historial:"1C0D1F",
    panel:"3B1D32", cooldown:"FFBD71", afk:"E1ADFF", boton:"482339", hover:"6A3244",
    logo:"FFBD71", luzOn:"E1ADFF", luzAccion:"FFBD71", luzOff:"3D172B", btnTexto:"FFF1DA",
    histColor1:"FFF1DA", histColor2:"FFBD71", histColor3:"E1ADFF"})
temas.Push({nombre:"Jardín de Jade",
    fondo:"10241F", texto:"E4FFEC", barra:"215143", textoBarra:"E4FFEC", historial:"10241F",
    panel:"265348", cooldown:"92E4AF", afk:"92E4AF", boton:"265348", hover:"215143",
    logo:"92E4AF", luzOn:"92E4AF", luzAccion:"E4FFEC", luzOff:"10241F", btnTexto:"E4FFEC",
    histColor1:"E4FFEC", histColor2:"92E4AF", histColor3:"93E9AE"})
temas.Push({nombre:"Cobre Orbital",
    fondo:"21171B", texto:"FFE4CF", barra:"593831", textoBarra:"FFE4CF", historial:"21171B",
    panel:"6B4135", cooldown:"F1A975", afk:"F1A975", boton:"6B4135", hover:"593831",
    logo:"F1A975", luzOn:"F1A975", luzAccion:"FFE4CF", luzOff:"21171B", btnTexto:"FFE4CF",
    histColor1:"FFE4CF", histColor2:"F1A975", histColor3:"EF9C6A"})
temas.Push({nombre:"Tinta Lunar", secreto:true, unlock:"tintaLunar",
    fondo:"101529", texto:"E7EDFF", barra:"2E3962", textoBarra:"F3ECFF", historial:"0D1222",
    panel:"1B2543", cooldown:"B7D6FF", afk:"D8B8FF", boton:"202D51", hover:"364675",
    logo:"B7D6FF", luzOn:"D8B8FF", luzAccion:"B7D6FF", luzOff:"1A213C", btnTexto:"E7EDFF",
    histColor1:"E7EDFF", histColor2:"B7D6FF", histColor3:"D8B8FF"})
temas.Push({nombre:"Faro de Sal",
    fondo:"0E2027", texto:"E4FBF9", barra:"214958", textoBarra:"E4FBF9", historial:"0E2027",
    panel:"214958", cooldown:"7FDBD6", afk:"70A7BD", boton:"214958", hover:"386C76",
    logo:"7FDBD6", luzOn:"7FDBD6", luzAccion:"E4FBF9", luzOff:"0E2027", btnTexto:"E4FBF9",
    histColor1:"E4FBF9", histColor2:"7FDBD6", histColor3:"70A7BD"})
temas.Push({nombre:"Estación Niebla",
    fondo:"1A1D29", texto:"E5EFFF", barra:"3B465D", textoBarra:"E5EFFF", historial:"1A1D29",
    panel:"3B465D", cooldown:"B8C8FD", afk:"8093BB", boton:"3B465D", hover:"596583",
    logo:"B8C8FD", luzOn:"B8C8FD", luzAccion:"E5EFFF", luzOff:"1A1D29", btnTexto:"E5EFFF",
    histColor1:"E5EFFF", histColor2:"B8C8FD", histColor3:"8093BB"})
temas.Push({nombre:"Vitral Ámbar",
    fondo:"241B22", texto:"FFF0D7", barra:"65403F", textoBarra:"FFF0D7", historial:"241B22",
    panel:"65403F", cooldown:"FFC475", afk:"C98376", boton:"65403F", hover:"8A604C",
    logo:"FFC475", luzOn:"FFC475", luzAccion:"FFF0D7", luzOff:"241B22", btnTexto:"FFF0D7",
    histColor1:"FFF0D7", histColor2:"FFC475", histColor3:"C98376"})
temas.Push({nombre:"Mandarina",
    fondo:"29202A", texto:"FFECD8", barra:"6E4135", textoBarra:"FFECD8", historial:"29202A",
    panel:"6E4135", cooldown:"FFB47A", afk:"B96851", boton:"6E4135", hover:"915D46",
    logo:"FFB47A", luzOn:"FFB47A", luzAccion:"FFECD8", luzOff:"29202A", btnTexto:"FFECD8",
    histColor1:"FFECD8", histColor2:"FFB47A", histColor3:"B96851"})
temas.Push({nombre:"Barranco Índigo",
    fondo:"141A30", texto:"EBECFF", barra:"34385E", textoBarra:"EBECFF", historial:"141A30",
    panel:"34385E", cooldown:"B6AEFF", afk:"7F77BC", boton:"34385E", hover:"535485",
    logo:"B6AEFF", luzOn:"B6AEFF", luzAccion:"EBECFF", luzOff:"141A30", btnTexto:"EBECFF",
    histColor1:"EBECFF", histColor2:"B6AEFF", histColor3:"7F77BC"})
temas.Push({nombre:"Invernadero",
    fondo:"102625", texto:"E3F5E9", barra:"29594F", textoBarra:"ECFFF6", historial:"0D201F",
    panel:"1B3C36", cooldown:"9BE3BB", afk:"EACE8B", boton:"21483F", hover:"38634F",
    logo:"9BE3BB", luzOn:"EACE8B", luzAccion:"9BE3BB", luzOff:"183733", btnTexto:"E3F5E9",
    histColor1:"E3F5E9", histColor2:"9BE3BB", histColor3:"EACE8B"})
temas.Push({nombre:"Arcilla Rosa",
    fondo:"2B1D29", texto:"FFEAF0", barra:"653E54", textoBarra:"FFEAF0", historial:"2B1D29",
    panel:"653E54", cooldown:"F5A6B8", afk:"BC778A", boton:"653E54", hover:"88576C",
    logo:"F5A6B8", luzOn:"F5A6B8", luzAccion:"FFEAF0", luzOff:"2B1D29", btnTexto:"FFEAF0",
    histColor1:"FFEAF0", histColor2:"F5A6B8", histColor3:"BC778A"})
temas.Push({nombre:"Brújula Polar",
    fondo:"11202E", texto:"E6F9FF", barra:"2F5170", textoBarra:"E6F9FF", historial:"11202E",
    panel:"2F5170", cooldown:"8DDCF8", afk:"587EA4", boton:"2F5170", hover:"467291",
    logo:"8DDCF8", luzOn:"8DDCF8", luzAccion:"E6F9FF", luzOff:"11202E", btnTexto:"E6F9FF",
    histColor1:"E6F9FF", histColor2:"8DDCF8", histColor3:"587EA4"})
temas.Push({nombre:"Luciérnaga",
    fondo:"0E211F", texto:"E3F7D6", barra:"254439", textoBarra:"F5FDD9", historial:"0C1C1A",
    panel:"17332E", cooldown:"F5E677", afk:"A3D896", boton:"1C3C36", hover:"315747",
    logo:"F5E677", luzOn:"A3D896", luzAccion:"F5E677", luzOff:"162D28", btnTexto:"E3F7D6",
    histColor1:"E3F7D6", histColor2:"F5E677", histColor3:"A3D896"})
temas.Push({nombre:"Laca Turquesa",
    fondo:"14282E", texto:"E5FFF8", barra:"225F64", textoBarra:"E5FFF8", historial:"14282E",
    panel:"225F64", cooldown:"7BDED0", afk:"46A6A1", boton:"225F64", hover:"377D7E",
    logo:"7BDED0", luzOn:"7BDED0", luzAccion:"E5FFF8", luzOff:"14282E", btnTexto:"E5FFF8",
    histColor1:"E5FFF8", histColor2:"7BDED0", histColor3:"46A6A1"})
temas.Push({nombre:"Hotel Umbral", secreto:true, unlock:"hotelUmbral",
    fondo:"201123", texto:"FDEDE4", barra:"5B2C4A", textoBarra:"FFE6C1", historial:"1B0E1D",
    panel:"351C30", cooldown:"F7C979", afk:"E9A1BF", boton:"402236", hover:"65324F",
    logo:"F7C979", luzOn:"E9A1BF", luzAccion:"F7C979", luzOff:"331A30", btnTexto:"FDEDE4",
    histColor1:"FDEDE4", histColor2:"F7C979", histColor3:"E9A1BF"})
temas.Push({nombre:"Atlas Hundido", secreto:true, unlock:"atlasHundido",
    fondo:"0B1C32", texto:"E3F5FC", barra:"1A4962", textoBarra:"D8FBFA", historial:"09182A",
    panel:"102C48", cooldown:"8DF1DA", afk:"FEE1A6", boton:"133453", hover:"255471",
    logo:"8DF1DA", luzOn:"FEE1A6", luzAccion:"8DF1DA", luzOff:"102B42", btnTexto:"E3F5FC",
    histColor1:"E3F5FC", histColor2:"8DF1DA", histColor3:"FEE1A6"})
temas.Push({nombre:"Corona de Polen", secreto:true, unlock:"coronaPolen",
    fondo:"1B2417", texto:"FFF6CC", barra:"454D26", textoBarra:"FFF5BC", historial:"171E13",
    panel:"2B361D", cooldown:"FFDA76", afk:"C8EA99", boton:"333F20", hover:"54592D",
    logo:"FFDA76", luzOn:"C8EA99", luzAccion:"FFDA76", luzOff:"29321C", btnTexto:"FFF6CC",
    histColor1:"FFF6CC", histColor2:"FFDA76", histColor3:"C8EA99"})
temas.Push({nombre:"Pergamino",
    fondo:"F8F3E9", texto:"34251E", barra:"E8DEC9", textoBarra:"34251E", historial:"F8F3E9",
    panel:"ECE0CB", cooldown:"8A3F2B", afk:"694A31", boton:"ECE0CB", hover:"E3CCB2",
    logo:"8A3F2B", luzOn:"8A3F2B", luzAccion:"694A31", luzOff:"ECE0CB", btnTexto:"34251E",
    histColor1:"34251E", histColor2:"8A3F2B", histColor3:"694A31"})
temas.Push({nombre:"Limón",
    fondo:"FAF6DF", texto:"333318", barra:"EDE5B6", textoBarra:"333318", historial:"FAF6DF",
    panel:"F0E9BE", cooldown:"66491A", afk:"436047", boton:"F0E9BE", hover:"E5DA9B",
    logo:"66491A", luzOn:"66491A", luzAccion:"436047", luzOff:"F0E9BE", btnTexto:"333318",
    histColor1:"333318", histColor2:"66491A", histColor3:"436047"})
temas.Push({nombre:"Porcelana",
    fondo:"EFF5F8", texto:"213B50", barra:"D9E9F4", textoBarra:"213B50", historial:"EFF5F8",
    panel:"DCEBF5", cooldown:"2E5A80", afk:"456884", boton:"DCEBF5", hover:"CCDFEB",
    logo:"2E5A80", luzOn:"2E5A80", luzAccion:"456884", luzOff:"DCEBF5", btnTexto:"213B50",
    histColor1:"213B50", histColor2:"2E5A80", histColor3:"456884"})
temas.Push({nombre:"Escarcha",
    fondo:"ECF8FD", texto:"224458", barra:"B8E2EE", textoBarra:"16394C", historial:"EFF9FD",
    panel:"D9EFF8", cooldown:"23627B", afk:"335986", boton:"CFEAF6", hover:"ADD9EB",
    logo:"23627B", luzOn:"335986", luzAccion:"23627B", luzOff:"DBF1F8", btnTexto:"224458",
    histColor1:"224458", histColor2:"23627B", histColor3:"335986"})
temas.Push({nombre:"Malva",
    fondo:"F5EEF7", texto:"402C48", barra:"EADDF0", textoBarra:"402C48", historial:"F5EEF7",
    panel:"EDDEF1", cooldown:"774580", afk:"584168", boton:"EDDEF1", hover:"E1C9E9",
    logo:"774580", luzOn:"774580", luzAccion:"584168", luzOff:"EDDEF1", btnTexto:"402C48",
    histColor1:"402C48", histColor2:"774580", histColor3:"584168"})
temas.Push({nombre:"Nácar",
    fondo:"FCF0E7", texto:"422C2E", barra:"F2DCD2", textoBarra:"422C2E", historial:"FCF0E7",
    panel:"F4E0D6", cooldown:"854E51", afk:"6F4942", boton:"F4E0D6", hover:"EBCFC1",
    logo:"854E51", luzOn:"854E51", luzAccion:"6F4942", luzOff:"F4E0D6", btnTexto:"422C2E",
    histColor1:"422C2E", histColor2:"854E51", histColor3:"6F4942"})
; Orden visual del selector. El catálogo conserva sus índices guardados.
temas.Push({nombre:"Sal Marina",fondo:"F2F9F8",texto:"234950",barra:"D2EBE9",textoBarra:"234950",historial:"F2F9F8",panel:"DFF1EF",cooldown:"4E8B94",afk:"234950",boton:"DFF1EF",hover:"BCD9D9",logo:"4E8B94",luzOn:"4E8B94",luzAccion:"DFF8EF",luzOff:"F2F9F8",btnTexto:"234950",histColor1:"234950",histColor2:"4E8B94",histColor3:"8BD1C9"})
temas.Push({nombre:"Alba",fondo:"FFF6E7",texto:"623D38",barra:"F5DDC5",textoBarra:"623D38",historial:"FFF6E7",panel:"F9E8D3",cooldown:"AE5C4F",afk:"623D38",boton:"F9E8D3",hover:"E7C6B3",logo:"AE5C4F",luzOn:"AE5C4F",luzAccion:"FFCF8B",luzOff:"FFF6E7",btnTexto:"623D38",histColor1:"623D38",histColor2:"AE5C4F",histColor3:"E69868"})
temas.Push({nombre:"Caliza",fondo:"F0EEE8",texto:"453E38",barra:"DBD4C4",textoBarra:"453E38",historial:"F0EEE8",panel:"E4DFD3",cooldown:"827367",afk:"453E38",boton:"E4DFD3",hover:"CCC5B9",logo:"827367",luzOn:"827367",luzAccion:"E2D6C1",luzOff:"F0EEE8",btnTexto:"453E38",histColor1:"453E38",histColor2:"827367",histColor3:"B1A296"})
temas.Push({nombre:"Nenúfar",fondo:"E7F3E2",texto:"324F40",barra:"CBDCCF",textoBarra:"324F40",historial:"E7F3E2",panel:"D7E6D7",cooldown:"43826D",afk:"324F40",boton:"D7E6D7",hover:"B3CEBE",logo:"43826D",luzOn:"43826D",luzAccion:"C3758E",luzOff:"E7F3E2",btnTexto:"324F40",histColor1:"324F40",histColor2:"43826D",histColor3:"87B37C"})
temas.Push({nombre:"Pizarra",fondo:"536471",texto:"F1F7F9",barra:"354857",textoBarra:"F1F7F9",historial:"536471",panel:"3A4D5C",cooldown:"C0D4D9",afk:"F1F7F9",boton:"3A4D5C",hover:"5A6D7A",logo:"C0D4D9",luzOn:"C0D4D9",luzAccion:"C0D4D9",luzOff:"536471",btnTexto:"F1F7F9",histColor1:"F1F7F9",histColor2:"C0D4D9",histColor3:"8098A5"})
temas.Push({nombre:"Cobre Verde",fondo:"364342",texto:"EDF7E8",barra:"25322F",textoBarra:"EDF7E8",historial:"364342",panel:"283532",cooldown:"CC8F60",afk:"EDF7E8",boton:"283532",hover:"4F4B3D",logo:"CC8F60",luzOn:"CC8F60",luzAccion:"CC8F60",luzOff:"364342",btnTexto:"EDF7E8",histColor1:"EDF7E8",histColor2:"CC8F60",histColor3:"76BA9B"})
temas.Push({nombre:"Siroco",fondo:"624039",texto:"FFF1DA",barra:"492820",textoBarra:"FFF1DA",historial:"624039",panel:"4E2C24",cooldown:"EEB982",afk:"FFF1DA",boton:"4E2C24",hover:"744E3B",logo:"EEB982",luzOn:"EEB982",luzAccion:"EEB982",luzOff:"624039",btnTexto:"FFF1DA",histColor1:"FFF1DA",histColor2:"EEB982",histColor3:"CE794E"})
temas.Push({nombre:"Tinta Azul",fondo:"101B2D",texto:"E8F0FF",barra:"293B65",textoBarra:"E8F0FF",historial:"101B2D",panel:"24355B",cooldown:"A7C0EB",afk:"E8F0FF",boton:"24355B",hover:"43567E",logo:"A7C0EB",luzOn:"A7C0EB",luzAccion:"A7C0EB",luzOff:"101B2D",btnTexto:"E8F0FF",histColor1:"E8F0FF",histColor2:"A7C0EB",histColor3:"6F84BC"})
temas.Push({nombre:"Ascua",fondo:"210C11",texto:"FFE9D8",barra:"4B2029",textoBarra:"FFE9D8",historial:"210C11",panel:"431C25",cooldown:"F47B44",afk:"FFE9D8",boton:"431C25",hover:"6D332C",logo:"F47B44",luzOn:"F47B44",luzAccion:"F47B44",luzOff:"210C11",btnTexto:"FFE9D8",histColor1:"FFE9D8",histColor2:"F47B44",histColor3:"C6493F"})
temas.Push({nombre:"Obsidiana",fondo:"15151C",texto:"EFEFF8",barra:"2B2C39",textoBarra:"EFEFF8",historial:"15151C",panel:"272834",cooldown:"91ACCC",afk:"EFEFF8",boton:"272834",hover:"404858",logo:"91ACCC",luzOn:"91ACCC",luzAccion:"91ACCC",luzOff:"15151C",btnTexto:"EFEFF8",histColor1:"EFEFF8",histColor2:"91ACCC",histColor3:"4C6687"})
temas.Push({nombre:"Sol Negro",secreto:true,unlock:"solNegro",fondo:"160A12",texto:"FFEFDD",barra:"531C27",textoBarra:"FFE0B6",historial:"12080F",panel:"2D131D",cooldown:"FFA662",afk:"F9D29A",boton:"391823",hover:"612F36",logo:"FFA662",luzOn:"F9D29A",luzAccion:"FFA662",luzOff:"2A1019",btnTexto:"FFEFDD",histColor1:"FFEFDD",histColor2:"FFA662",histColor3:"F9D29A"})
temas.Push({nombre:"Leviatán",secreto:true,unlock:"leviatan",fondo:"041923",texto:"DDFFF8",barra:"104552",textoBarra:"D4FFF7",historial:"03151D",panel:"0C2A38",cooldown:"75F1D2",afk:"83CDFF",boton:"103343",hover:"165465",logo:"75F1D2",luzOn:"83CDFF",luzAccion:"75F1D2",luzOff:"082833",btnTexto:"DDFFF8",histColor1:"DDFFF8",histColor2:"75F1D2",histColor3:"83CDFF"})
temas.Push({nombre:"Estrella Rota",secreto:true,unlock:"estrellaRota",fondo:"160F2C",texto:"F8ECFF",barra:"442969",textoBarra:"FFEBFF",historial:"120D25",panel:"2A1A44",cooldown:"FFA4DA",afk:"C5ACFF",boton:"342050",hover:"543475",logo:"FFA4DA",luzOn:"C5ACFF",luzAccion:"FFA4DA",luzOff:"251840",btnTexto:"F8ECFF",histColor1:"F8ECFF",histColor2:"FFA4DA",histColor3:"C5ACFF"})
temas.Push({nombre:"Plantas vs Zombis",secreto:true,unlock:"plantasZombis",fondo:"13271E",texto:"EDF6D5",barra:"325337",textoBarra:"F9FFDB",historial:"102119",panel:"1E3B27",boton:"24452B",hover:"3C6038",logo:"FFD367",btnTexto:"EDF6D5",cooldown:"FFD367",afk:"A8D877",luzOn:"A8D877",luzAccion:"FFD367",luzOff:"1D3626",histColor1:"EDF6D5",histColor2:"FFD367",histColor3:"A8D877"})
temas.Push({nombre:"TikTok",secreto:true,unlock:"tiktok",fondo:"090B13",texto:"F4F4F9",barra:"202439",textoBarra:"C5FEFC",historial:"080910",panel:"181927",boton:"202032",hover:"37354C",logo:"31E7EB",btnTexto:"F4F4F9",cooldown:"31E7EB",afk:"FF7393",luzOn:"FF7393",luzAccion:"31E7EB",luzOff:"111320",histColor1:"F4F4F9",histColor2:"31E7EB",histColor3:"FF7393"})
; Solo presentación. Públicos, secretos por color y Personalizado al final.

global optPulsoBarra := false, presetPulsoBar := 33, barraOndaOffset := 0
global optHoverBreath := false, temaPanel := 0
global gdipInited := false, temaPremiumActivo := true, temaEnTransicion := false, logoTemaOrigen := 0, logoTemaDestino := 0, logoFundidoT := 0
global hoverActual := "", faseEspectro := .21, barraGradPhase := 0, colorBarra := "241B3B", colorTextoBarra := "FFF5DB", barraExtraBrillo := 0, colorBarraOverride := ""
global barraSubclassCbH := 0, barraSubclassCbM := 0, barraMini := "", activo := false, optShimmerBarra := false
global barra := "", barraHistorial := historialGui.Add("Text", "x0 y0 w270 h25 Center", "Historial MacroSmart")
global btnTutorial := historialGui.Add("Text","x6 y3 w22 h19 +0x201", Chr(0x1F4D6))
global btnParches := historialGui.Add("Text","x242 y3 w22 h19 +0x201", Chr(0x1F4CB))
ManejarErrorGlobal(err,modo) {
    FalloPrueba(err, modo)
}
DllCall("LoadLibrary","Str","gdiplus.dll","Ptr")
si := Buffer(24,0), token := 0
NumPut("UInt",1,si)
gdipInited := !DllCall("gdiplus\GdiplusStartup","Ptr*",&token,"Ptr",si,"Ptr",0)
Comprobar(gdipInited,"GDI+")
InstalarSubclassBarras()
AnimarBarras()
Sleep(100)
PruebaPixel(dc,x,y) {
    return DllCall("GetPixel","Ptr",dc,"Int",x,"Int",y,"UInt")
}
dcPrueba := DllCall("GetDC","Ptr",0,"Ptr")
muestra := DllCall("CreateCompatibleDC","Ptr",dcPrueba,"Ptr")
mapaPrueba := DllCall("CreateCompatibleBitmap","Ptr",dcPrueba,"Int",460,"Int",60,"Ptr")
anteriorPrueba := DllCall("SelectObject","Ptr",muestra,"Ptr",mapaPrueba,"Ptr")
; Validar el rectángulo completo de cada botón contra la barra compartida.
ControlarRecorte(cab, boton, destino) {
    rc := boton.rect
    x := NumGet(rc,0,"Int"), y := NumGet(rc,4,"Int")
    w := NumGet(rc,8,"Int")-x, h := NumGet(rc,12,"Int")-y
    DllCall("PatBlt","Ptr",destino,"Int",0,"Int",0,"Int",w,"Int",h,"UInt",0xFF0062)
    DllCall("SendMessageW","Ptr",boton.hwnd,"UInt",0x318,"Ptr",destino,"Ptr",4)
    if (w<=0 || h<=0)
        throw Error("Tamaño del botón")
    for p in [[0,0],[1,h//2],[w//2,1],[w//2,h//2],[w-1,h-1],[w-2,h//2],[w//2,h-1]] {
        if (PruebaPixel(cab.lienzo.hdc,x+p[1],y+p[2]) != PruebaPixel(destino,p[1],p[2]))
            throw Error("Recorte discontinuo en " p[1] ", " p[2])
    }
}
cab := BarraIluminada.vivas[barraHistorial.Hwnd]
Comprobar(cab.mandos.Length=2,"ambos botones usan la misma imagen")
optShimmerBarra := true
optHoverBreath := true
totalPruebas := 0
for escala in [1,1.25,1.5,2] {
    barraHistorial.Move(0,0,Round(270*escala),Round(25*escala))
    btnTutorial.Move(Round(6*escala),Round(3*escala),Round(22*escala),Round(19*escala))
    btnParches.Move(Round(242*escala),Round(3*escala),Round(22*escala),Round(19*escala))
    for tema in temas {
        colorBarra := tema.barra, colorTextoBarra := tema.textoBarra
        temaPremiumActivo := InStr(tema.nombre,"P R E M I U M") != 0
        faseEspectro := .25
        for paso in [0,.224,.5,.776,.999] {
            barraGradPhase := paso
            BarraIluminada.puntero := paso=.224 ? btnTutorial.Hwnd : (paso=.776 ? btnParches.Hwnd : 0)
            cab.Hover(190,1000)
            cab.Invalidar()
            if !cab.Preparar()
                throw Error("Sin lienzo")
            for boton in cab.mandos
                ControlarRecorte(cab,boton,muestra)
            totalPruebas += 2
        }
    }
}
Comprobar(totalPruebas=4200, "4200 recortes con los 105 temas al 100, 125, 150 y 200 por ciento")
temaPremiumActivo := false
colorBarra := "1C3348", colorTextoBarra := "E8EDFC"
optHoverBreath := false
optShimmerBarra := false
barraGradPhase := 0
cab.Invalidar()
cab.Preparar()
basePixel := PruebaPixel(cab.lienzo.hdc,85,12)
barraGradPhase := .3
cab.Invalidar()
cab.Preparar()
Comprobar(basePixel=PruebaPixel(cab.lienzo.hdc,85,12),"sin brillo residual al desactivar")
optShimmerBarra := true
cab.Invalidar()
cab.Preparar()
Comprobar(basePixel!=PruebaPixel(cab.lienzo.hdc,85,12),"barrido visible al activar")
BarraIluminada.puntero := btnTutorial.Hwnd
cab.Hover(60,0)
Comprobar(cab.mandos[1].luz>0 && cab.mandos[1].luz<1 && cab.mandos[2].luz=0,"entrada gradual independiente")
cab.Hover(100,0)
BarraIluminada.puntero := 0
cab.Hover(100,0)
Comprobar(cab.mandos[1].luz>0 && cab.mandos[1].luz<1,"salida gradual")
cab.Hover(100,0)
Comprobar(!cab.mandos[1].luz,"sin luz fija al retirar el ratón")
temaEnTransicion := true
logoTemaOrigen := {nombre:"Noche"}, logoTemaDestino := {nombre:"♦ P R E M I U M ♦"}
Loop 31 {
    logoFundidoT := (A_Index-1)/30
    faseEspectro := A_Index/32
    RepintarBarras()
    cab.Preparar()
    for boton in cab.mandos
        ControlarRecorte(cab,boton,muestra)
}
temaEnTransicion := false
Comprobar(true,"31 fotogramas de transición a Premium")
nInicial := BarraIluminada.vivas.Count
procesogdi := DllCall("GetCurrentProcess","Ptr")
gdiInicio := DllCall("GetGuiResources","Ptr",procesogdi,"UInt",0)
Loop 40 {
    panelTmp := Gui("-Caption +ToolWindow")
    tituloTmp := panelTmp.Add("Text","x0 y0 w264 h28 Center","Temas")
    azarTmp := panelTmp.Add("Text","x8 y5 w39 h18 +0x201","Azar")
    filtroTmp := panelTmp.Add("Text","x209 y5 w47 h18 +0x201","Todos")
    temaPanel := {paleta:temas[A_Index]}
    BarraIluminada.Instalar(tituloTmp, "temas", azarTmp, filtroTmp)
    panelTmp.Show("w264 h60 Hide")
    cicloTmp := BarraIluminada.vivas[tituloTmp.Hwnd]
    cicloTmp.Preparar()
    for boton in cicloTmp.mandos
        ControlarRecorte(cicloTmp,boton,muestra)
    filtroTmp.Text := "Fav."
    if !cicloTmp.sucia
        throw Error("El cambio de filtro no ha actualizado el lienzo")
    cicloTmp.Preparar()
    for boton in cicloTmp.mandos
        ControlarRecorte(cicloTmp,boton,muestra)
    panelTmp.Destroy()
    cicloTmp := 0
    if BarraIluminada.vivas.Count != nInicial
        throw Error("Barra no liberada")
}
gdiFin := DllCall("GetGuiResources","Ptr",procesogdi,"UInt",0)
Comprobar(gdiFin-gdiInicio<10,"40 aperturas de Temas, variación GDI " (gdiFin-gdiInicio))

optShimmerBarra := false
optHoverBreath := false
colorBarra := "27364B"
colorBarraOverride := "A2BCF8"
temaEnTransicion := true
logoTemaOrigen := 0, logoTemaDestino := 0
for clase in ["principal", "mini", "panel"] {
    ventanaAux := Gui("-Caption +ToolWindow")
    tituloAux := ventanaAux.Add("Text","x0 y0 w230 h26 Center","Prueba")
    BarraIluminada.Instalar(tituloAux, clase)
    ventanaAux.Show("w230 h40 Hide")
    aux := BarraIluminada.vivas[tituloAux.Hwnd]
    aux.Preparar()
    if PruebaPixel(aux.lienzo.hdc,4,8) != HexToBGR(colorBarraOverride)
        throw Error("Color intermedio incorrecto en " clase)
    ventanaAux.Destroy()
    aux := 0
}
Comprobar(BarraIluminada.vivas.Count=nInicial,"transición compartida por el macro, el mini y los paneles")
temaEnTransicion := false
colorBarraOverride := ""
activo := true
optPulsoBarra := true
presetPulsoBar := 0
barraExtraBrillo := 45
barraOndaOffset := 25
AnimarBarras()
Comprobar(!barraExtraBrillo && !barraOndaOffset,"sin pulso congelado al activar Eco")
activo := false
DllCall("SelectObject","Ptr",muestra,"Ptr",anteriorPrueba)
DllCall("DeleteObject","Ptr",mapaPrueba)
DllCall("DeleteDC","Ptr",muestra)
DllCall("ReleaseDC","Ptr",0,"Ptr",dcPrueba)
lienzoPrueba := LienzoOverlay(384,256,true)
modeloLeviatan := ModeloEmblema("Leviatán")
dragon := EmblemaTema(modeloLeviatan, modeloLeviatan.paleta)
Comprobar(dragon.capas.Length = 51, "Leviatán, 51 capas")
for tam in [38,96,186] {
    Loop 60 {
        DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
        dragon.Pintar(lienzoPrueba.g,tam,tam,A_Index/10)
        DllCall("gdiplus\GdipFlush","Ptr",lienzoPrueba.g,"Int",1)
        colorMuestra := 0
        if DllCall("gdiplus\GdipBitmapGetPixel", "Ptr", lienzoPrueba.imagen, "Int", Round(tam*0.3), "Int", Round(tam*0.32), "UInt*", &colorMuestra) || !(colorMuestra >> 24)
            throw Error("Falta el emblema en el fotograma " A_Index)
    }
}
Comprobar(true, "Leviatán, 180 fotogramas a 38, 96 y 186 píxeles")
nArt := 0
for nombrePrueba in ["Monocromo","Caliza","Pergamino","Nácar","Atardecer","Limón","Menta","Nenúfar","Sal Marina","Porcelana","Polar","Malva","Rosa","Siroco","Pizarra","Cobre Verde","Mandarina","Cobre Orbital","Cobre","Cafe","Bosque","Jardín de Jade","Faro de Sal","Grafito","Estación Niebla","Ceniza","Barranco Índigo","Tinta Azul","Esmeralda","Veneno","Cyber","Ascua","Abismo","Obsidiana","☆ Sky","➰ Naruto","♦ P R E M I U M ♦"] {
    modeloPrueba := ModeloEmblema(nombrePrueba)
    artePrueba := EmblemaTema(modeloPrueba,modeloPrueba.paleta)
    for tPrueba in [0,1.3,4.7] {
        DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
        artePrueba.Pintar(lienzoPrueba.g,96,96,tPrueba)
    }
    nArt += 1
}
Comprobar(nArt=37,"37 emblemas actuales renderizados")
for nombrePrueba in ["☆ Sky","➰ Naruto","♦ P R E M I U M ♦"] {
    modeloPrueba := GenerarDatosVisualesTema(nombrePrueba).escena
    artePrueba := EmblemaTema(modeloPrueba,modeloPrueba.paleta,modeloPrueba.opacidades)
    if modeloPrueba.HasProp("prisma")
        Comprobar(artePrueba.prismas.Length>0,"pinceles del espectro")
    Loop 45 {
        DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
        artePrueba.Pintar(lienzoPrueba.g,384,256,A_Index/8)
    }
}
Comprobar(true,"135 fotogramas de las escenas")

nuevos := ["Alba","Tropical","Miel","Mostaza","Verde","Hielo","Lavanda","Sakura","Chicle","Tundra","Azul","Submarino","Aurora","Rojo","Sangre","Dorado","Abismo","Noche","✦ N I K A ✦","◓ Pokémon","⌖ Valorant","Sol Negro"]
for nombrePrueba in nuevos {
    modeloPrueba := ModeloEmblema(nombrePrueba)
    artePrueba := EmblemaTema(modeloPrueba,modeloPrueba.paleta)
    for k, capaNueva in modeloPrueba.capas {
        datosCapa := StrSplit(capaNueva, "|")
        if datosCapa.Length=6 && datosCapa[6]!="1" && artePrueba.capas[k].brocha=artePrueba.pinceles[Integer(datosCapa[1])+1]
            throw Error("Falta degradado " nombrePrueba " en " k)
    }
    for tam in [35,80,95,186] {
        for t in [0,.5,1.3,2.4,4.7] {
            DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
            artePrueba.Pintar(lienzoPrueba.g,tam,tam,t)
            DllCall("gdiplus\GdipFlush","Ptr",lienzoPrueba.g,"Int",1)
            if !HayTinta(lienzoPrueba.imagen,tam)
                throw Error("Falta el logo de " nombrePrueba " en " tam)
        }
    }
    visual := GenerarDatosVisualesTema(nombrePrueba)
    temporal := EmblemaTema.Trazado(visual.particula)
    DllCall("gdiplus\GdipDeletePath","Ptr",temporal)
    fondoPrueba := visual.escena
    paisaje := EmblemaTema(fondoPrueba,fondoPrueba.paleta,fondoPrueba.HasProp("opacidades") ? fondoPrueba.opacidades : [118,130,133,165,182])
    Loop 60 {
        DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
        paisaje.Pintar(lienzoPrueba.g,384,215,A_Index/8)
    }
    if fondoPrueba.HasProp("flujo") {
        if !paisaje.flujo
            throw Error("Pluma dinámica")
        ; Aislar el trazado móvil para saber si realmente avanza.
        Loop 2 {
            DllCall("gdiplus\GdipGraphicsClear","Ptr",lienzoPrueba.g,"UInt",0)
            paisaje.PintarFlujo(lienzoPrueba.g,A_Index/3)
            DllCall("gdiplus\GdipFlush","Ptr",lienzoPrueba.g,"Int",1)
            totalPx := 0
            Loop 96 {
                yy := A_Index-1
                Loop 96 {
                    px := 0
                    DllCall("gdiplus\GdipBitmapGetPixel","Ptr",lienzoPrueba.imagen,"Int",A_Index-1,"Int",yy,"UInt*",&px)
                    totalPx += (px>>24)*(yy+1)
                }
            }
            if A_Index=1
                antesPx := totalPx
        }
        Comprobar(antesPx && totalPx && antesPx!=totalPx,"movimiento real de " nombrePrueba)
    }
}
Comprobar(nuevos.Length=22,"22 emblemas a cuatro tamaños, 440 fotogramas de logos y 1320 de fondos")
HayTinta(img,tam) {
    Loop 7 {
        y := Round(tam*A_Index/8)
        Loop 7 {
            px := 0
            DllCall("gdiplus\GdipBitmapGetPixel","Ptr",img,"Int",Round(tam*A_Index/8),"Int",y,"UInt*",&px)
            if px>>24
                return true
        }
    }
    return false
}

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

PesoRGBBarra() {
    global temaPremiumActivo, temaEnTransicion, logoTemaOrigen, logoTemaDestino, logoFundidoT
    if (temaEnTransicion && IsObject(logoTemaOrigen) && IsObject(logoTemaDestino)) {
        inicio := InStr(logoTemaOrigen.nombre, "P R E M I U M") ? 1 : 0
        fin := InStr(logoTemaDestino.nombre, "P R E M I U M") ? 1 : 0
        return inicio + (fin - inicio) * logoFundidoT
    }
    return temaPremiumActivo ? 1 : 0
}

; Dos gradientes sincronizados para el fondo y el filo de Premium.
FondoBarraPremium(g, w, h, fuerza) {
    global faseEspectro
    static base := ["A72A61","985022","217650","107489","37459E","812FA3"]
    static filo := ["FF4E91","FFA54C","83E570","30E9E1","537CFF","B570FF"]
    for i, colores in [base, filo] {
        brocha := EmblemaTema.CrearBrochaRGB(colores, Round(255 * fuerza), w)
        if !brocha
            continue
        try {
            DllCall("gdiplus\GdipTranslateLineTransform", "Ptr", brocha, "Float", faseEspectro*w, "Float", 0, "Int", 0)
            DllCall("gdiplus\GdipFillRectangleI", "Ptr", g, "Ptr", brocha, "Int", 0,
                "Int", i = 1 ? 0 : h-2, "Int", w, "Int", i = 1 ? h : 2)
        } finally {
            DllCall("gdiplus\GdipDeleteBrush", "Ptr", brocha)
        }
    }
}

; El reflejo se extiende por toda la cabecera, también bajo los botones.
ReflejoBarra(g, ancho, alto, centro, tramo, rgb, alfa, sesgo := .42) {
    static posiciones := [0, .12, .26, .38, .46, .5, .54, .62, .74, .88, 1]
    static intensidades := [0, .025, .14, .43, .76, 1, .76, .43, .14, .025, 0]
    static paradas := Buffer(44), tonos := Buffer(44)
    if (alfa < 1 || tramo < 1)
        return
    margen := (tramo + alto * sesgo) / 2
    izq := Max(0, Floor(centro - margen)), der := Min(ancho, Ceil(centro + margen))
    if (der <= izq)
        return
    desde := Buffer(8), hasta := Buffer(8)
    x := centro - tramo/2, dx := tramo / (1 + sesgo*sesgo)
    NumPut("Float", x, "Float", alto/2, desde)
    NumPut("Float", x+dx, "Float", alto/2+dx*sesgo, hasta)
    for i, t in posiciones {
        NumPut("Float", t, paradas, (i-1)*4)
        NumPut("UInt", (Round(alfa*intensidades[i]) << 24) | rgb, tonos, (i-1)*4)
    }
    brocha := 0
    if DllCall("gdiplus\GdipCreateLineBrush", "Ptr", desde, "Ptr", hasta, "UInt", rgb, "UInt", rgb, "Int", 3, "Ptr*", &brocha)
        return
    try {
        if !DllCall("gdiplus\GdipSetLinePresetBlend", "Ptr", brocha, "Ptr", tonos, "Ptr", paradas, "Int", posiciones.Length)
            DllCall("gdiplus\GdipFillRectangleI", "Ptr", g, "Ptr", brocha, "Int", izq, "Int", 0, "Int", der-izq, "Int", alto)
    } finally {
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", brocha)
    }
}

DibujarBarraGradiente(dc, w, h, fondo, tinta, fase, brillo, peso, mandos, animada) {
    global gdipInited
    luminoso := LuminanciaHex(fondo) > 160
    if brillo > 0
        fondo := LerpHex(fondo, "FFFFFF", Min(luminoso ? .26 : .16, brillo/290))
    g := 0
    if (!gdipInited || DllCall("gdiplus\GdipCreateFromHDC", "Ptr", dc, "Ptr*", &g)) {
        rc := Buffer(16, 0)
        NumPut("Int", w, "Int", h, rc, 8)
        DllCall("SetDCBrushColor", "Ptr", dc, "UInt", HexToBGR(fondo))
        DllCall("FillRect", "Ptr", dc, "Ptr", rc, "Ptr", DllCall("GetStockObject", "Int", 18, "Ptr"))
        return
    }
    try {
        DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0xFF000000 | Integer("0x" fondo))
        if (peso < 1) {
            borde := 0
            if !DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0x35000000, "Ptr*", &borde) {
                DllCall("gdiplus\GdipFillRectangleI", "Ptr", g, "Ptr", borde, "Int", 0, "Int", h-1, "Int", w, "Int", 1)
                DllCall("gdiplus\GdipDeleteBrush", "Ptr", borde)
            }
        }
        if (peso > 0)
            FondoBarraPremium(g, w, h, peso)
        if animada {
            tramo := Max(h*3.1, w*.62)
            recorrido := w + tramo + h*.42
            centro := (w-recorrido)/2 + recorrido*fase
            color := Integer("0x" LerpHex(fondo, "FFFFFF", .84 + .16*peso))
            ReflejoBarra(g, w, h, centro, tramo, color, (luminoso ? 100 : 48) * (1-.32*peso))
        }
        if (animada && BarraIluminada.destello >= 0) {
            centro := (w + h*4) * BarraIluminada.destello - h*2
            ReflejoBarra(g, w, h, centro, h*3.4, 0xFFFFFF, 62)
        }
        for item in mandos {
            if (item.luz <= 0)
                continue
            rc := item.rect
            x := (NumGet(rc, 0, "Int") + NumGet(rc, 8, "Int")) / 2
            ReflejoBarra(g, w, h, x, h*3.5, Integer("0x" tinta), 33*item.luz, 0)
        }
    } finally {
        DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    }
}

; Texto e iconos en el mismo lienzo, con la fuente real de cada control.
RotuloBarra(dc, hwnd, rc, tinta, peso, esTitulo, luz := 0) {
    global faseEspectro
    len := DllCall("GetWindowTextLengthW", "Ptr", hwnd, "Int")
    if !len
        return
    buf := Buffer((len+1)*2, 0)
    DllCall("GetWindowTextW", "Ptr", hwnd, "Ptr", buf, "Int", len+1)
    texto := StrGet(buf)
    fuente := DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x31, "Ptr", 0, "Ptr", 0, "Ptr")
    vieja := fuente ? DllCall("SelectObject", "Ptr", dc, "Ptr", fuente, "Ptr") : 0
    DllCall("SetBkMode", "Ptr", dc, "Int", 1)
    try {
        if (esTitulo && peso > 0) {
            sz := Buffer(8)
            DllCall("GetTextExtentPoint32W", "Ptr", dc, "Str", texto, "Int", len, "Ptr", sz)
            x := (NumGet(rc, 8, "Int") - NumGet(sz, 0, "Int")) // 2
            y := (NumGet(rc, 12, "Int") - NumGet(sz, 4, "Int")) // 2
            for i, letra in StrSplit(texto) {
                matiz := Mod((1-faseEspectro)*360 + (i-1)*22, 360)
                color := LerpHex(tinta, HSVaHex(matiz, .19, 1), peso)
                DllCall("SetTextColor", "Ptr", dc, "UInt", HexToBGR(color))
                DllCall("TextOutW", "Ptr", dc, "Int", x, "Int", y, "Str", letra, "Int", StrLen(letra))
                DllCall("GetTextExtentPoint32W", "Ptr", dc, "Str", letra, "Int", StrLen(letra), "Ptr", sz)
                x += NumGet(sz, 0, "Int")
            }
            return
        }
        if !esTitulo {
            tinta := LerpHex(tinta, "FAFCFF", peso)
            clara := LuminanciaHex(tinta) > 140
            tinta := LerpHex(tinta, clara ? "FFFFFF" : "071020", luz)
            rcTexto := Buffer(16)
            DllCall("CopyRect", "Ptr", rcTexto, "Ptr", rc)
            ; El pulso solo varía la luz cuando el icono ya está arriba.
            alza := Round(Min(1, luz/.76)*(NumGet(rc,12,"Int")-NumGet(rc,4,"Int"))/19)
            DllCall("OffsetRect", "Ptr", rcTexto, "Int", 0, "Int", -alza)
            rc := rcTexto
            if (clara && peso > 0) {
                DllCall("OffsetRect", "Ptr", rc, "Int", 0, "Int", 1)
                DllCall("SetTextColor", "Ptr", dc, "UInt", 0x281306)
                DllCall("DrawTextW", "Ptr", dc, "Str", texto, "Int", -1, "Ptr", rc, "UInt", 0x825)
                DllCall("OffsetRect", "Ptr", rc, "Int", 0, "Int", -1)
            }
        }
        DllCall("SetTextColor", "Ptr", dc, "UInt", HexToBGR(tinta))
        DllCall("DrawTextW", "Ptr", dc, "Str", texto, "Int", -1, "Ptr", rc, "UInt", 0x825)
    } finally {
        if vieja
            DllCall("SelectObject", "Ptr", dc, "Ptr", vieja)
    }
}

; Cada barra tiene un único lienzo. Los botones copian su zona del mismo
; fotograma, independientemente del orden de WM_PAINT o de la escala DPI.
class BarraIluminada {
    static vivas := Map()
    static puntero := 0
    static inicioDestello := -1
    static destello := -1
    static callback := 0

    static Instalar(ctrl, tipo, botones*) {
        if !IsObject(ctrl) || this.vivas.Has(ctrl.Hwnd)
            return
        if !this.callback
            this.callback := CallbackCreate(BarraSubclassProc, "F", 6)
        cab := BarraIluminada(ctrl.Hwnd, tipo)
        this.vivas[cab.hwnd] := cab
        if !DllCall("Comctl32.dll\SetWindowSubclass", "Ptr", cab.hwnd, "Ptr", this.callback, "Ptr", 10, "Ptr", cab.hwnd) {
            this.vivas.Delete(cab.hwnd)
            return
        }
        for boton in botones {
            if DllCall("Comctl32.dll\SetWindowSubclass", "Ptr", boton.Hwnd, "Ptr", this.callback, "Ptr", 11, "Ptr", cab.hwnd)
                cab.mandos.Push({hwnd:boton.Hwnd, rect:Buffer(16, 0), t:0.0, luz:0.0})
        }
        cab.Invalidar()
    }

    __New(hwnd, tipo) {
        this.hwnd := hwnd
        this.tipo := tipo
        this.mandos := []
        this.sucia := true
        this.lienzo := 0
    }

    Invalidar() {
        this.sucia := true
        DllCall("InvalidateRect", "Ptr", this.hwnd, "Ptr", 0, "Int", 0)
        for item in this.mandos
            DllCall("InvalidateRect", "Ptr", item.hwnd, "Ptr", 0, "Int", 0)
    }

    Hover(dt, ahora) {
        global optHoverBreath
        cambio := false
        for item in this.mandos {
            entra := BarraIluminada.puntero = item.hwnd
            item.t := Max(0, Min(1, item.t + dt * (entra ? 1/135 : -1/185)))
            intensidad := item.t * item.t * (3 - 2*item.t)
            if (intensidad && optHoverBreath)
                intensidad *= .88 + .12*Sin(ahora/420)
            if (item.luz != intensidad) {
                item.luz := intensidad
                cambio := true
            }
        }
        return cambio
    }

    Preparar() {
        global colorBarraOverride, colorBarra, colorTextoBarra, barraGradPhase, barraExtraBrillo
        global optShimmerBarra, temaPanel, gdipInited, temaEnTransicion
        rc := Buffer(16, 0)
        if !DllCall("GetClientRect", "Ptr", this.hwnd, "Ptr", rc)
            return false
        w := NumGet(rc, 8, "Int"), h := NumGet(rc, 12, "Int")
        if (w <= 0 || h <= 0)
            return false
        if (!this.lienzo || this.lienzo.w != w || this.lienzo.h != h) {
            nuevo := LienzoOverlay(w, h, false)
            if (!nuevo.hdc || !nuevo.anterior)
                return false
            this.lienzo := nuevo
            this.sucia := true
        }
        if !this.sucia
            return true
        propia := this.tipo = "temas" && IsObject(temaPanel) && temaPanel.HasProp("paleta")
        principal := this.tipo != "temas" && this.tipo != "panel"
        cambiar := (principal || temaEnTransicion) && colorBarraOverride != ""
        fondo := propia ? temaPanel.paleta.barra : (cambiar ? colorBarraOverride : colorBarra)
        tinta := propia ? temaPanel.paleta.textoBarra : colorTextoBarra
        peso := principal && gdipInited ? PesoRGBBarra() : 0
        dc := this.lienzo.hdc
        for item in this.mandos {
            DllCall("GetClientRect", "Ptr", item.hwnd, "Ptr", item.rect)
            DllCall("MapWindowPoints", "Ptr", item.hwnd, "Ptr", this.hwnd, "Ptr", item.rect, "UInt", 2)
        }
        DibujarBarraGradiente(dc, w, h, fondo, tinta, barraGradPhase, principal ? barraExtraBrillo : 0, peso, this.mandos, optShimmerBarra)
        RotuloBarra(dc, this.hwnd, rc, tinta, peso, true)
        for item in this.mandos
            RotuloBarra(dc, item.hwnd, item.rect, tinta, peso, false, item.luz)
        this.sucia := false
        return true
    }

    Pintar(hwnd, dc) {
        if !this.Preparar()
            return
        x := 0, y := 0, w := this.lienzo.w, h := this.lienzo.h
        if (hwnd != this.hwnd) {
            for item in this.mandos {
                if (item.hwnd != hwnd)
                    continue
                x := NumGet(item.rect, 0, "Int"), y := NumGet(item.rect, 4, "Int")
                w := NumGet(item.rect, 8, "Int") - x, h := NumGet(item.rect, 12, "Int") - y
                break
            }
        }
        DllCall("BitBlt", "Ptr", dc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", this.lienzo.hdc, "Int", x, "Int", y, "UInt", 0x00CC0020)
    }
}

BarraSubclassProc(hWnd, uMsg, wParam, lParam, idSubclass, refData) {
    static WM_PAINT := 0x000F, WM_ERASEBKGND := 0x0014, WM_PRINTCLIENT := 0x0318
    registro := BarraIluminada.vivas
    if (uMsg = 0x0082) { ; WM_NCDESTROY
        if (hWnd = refData && registro.Has(refData))
            registro.Delete(refData)
        DllCall("Comctl32.dll\RemoveWindowSubclass", "Ptr", hWnd, "Ptr", BarraIluminada.callback, "Ptr", idSubclass)
    } else if registro.Has(refData) {
        if (uMsg = WM_ERASEBKGND)
            return 1
        if (uMsg = WM_PAINT || uMsg = WM_PRINTCLIENT) {
            ps := Buffer(72, 0)
            dc := uMsg = WM_PAINT ? DllCall("BeginPaint", "Ptr", hWnd, "Ptr", ps, "Ptr") : wParam
            if dc {
                try registro[refData].Pintar(hWnd, dc)
                catch Error as err
                    ManejarErrorGlobal(err, "Return")
                finally {
                    if (uMsg = WM_PAINT)
                        DllCall("EndPaint", "Ptr", hWnd, "Ptr", ps)
                }
            }
            return 0
        }
        if (uMsg = 0x0C || uMsg = 0x30 || uMsg = 0x47 || uMsg = 0x02E3) {
            ; Leer el texto, la fuente y el tamaño solo tras el cambio nativo.
            res := DllCall("Comctl32.dll\DefSubclassProc", "Ptr", hWnd, "UInt", uMsg, "Ptr", wParam, "Ptr", lParam, "Ptr")
            if registro.Has(refData)
                registro[refData].Invalidar()
            return res
        }
    }
    return DllCall("Comctl32.dll\DefSubclassProc", "Ptr", hWnd, "UInt", uMsg, "Ptr", wParam, "Ptr", lParam, "Ptr")
}

InstalarSubclassBarras() {
    global barra, barraHistorial, btnTutorial, btnParches
    BarraIluminada.Instalar(barra, "principal")
    BarraIluminada.Instalar(barraHistorial, "historial", btnTutorial, btnParches)
}

RepintarBarras() {
    for hwnd, cab in BarraIluminada.vivas
        cab.Invalidar()
}

AnimarBarras() {
    global barraGradPhase, activo, temaPremiumActivo, faseEspectro, optShimmerBarra
    global barraExtraBrillo, colorBarraOverride, barraOndaOffset, optPulsoBarra, presetPulsoBar
    static ultimo := 0, brilloPrevio := 0, colorPrevio := "", anterior := false
    ahora := A_TickCount
    dt := ultimo ? Min(150, Max(0, ahora - ultimo)) : 16
    ultimo := ahora
    if (BarraIluminada.inicioDestello >= 0) {
        avance := (ahora - BarraIluminada.inicioDestello) / 620
        if (!optShimmerBarra || avance >= 1 || avance < 0)
            BarraIluminada.inicioDestello := BarraIluminada.destello := -1
        else
            BarraIluminada.destello := avance * avance * (3 - 2*avance)
    }
    if optShimmerBarra
        barraGradPhase := Mod(barraGradPhase + dt / (activo ? 3200 : 4700), 1.0)
    if temaPremiumActivo
        faseEspectro := Mod(ahora, 16000) / 16000
    if (!activo || !optPulsoBarra || !presetPulsoBar)
        barraOndaOffset := barraExtraBrillo := 0
    cambio := brilloPrevio != barraExtraBrillo || colorPrevio != colorBarraOverride
    brilloPrevio := barraExtraBrillo, colorPrevio := colorBarraOverride
    barrido := optShimmerBarra || anterior
    anterior := optShimmerBarra
    for hwnd, cab in BarraIluminada.vivas {
        localHover := cab.Hover(dt, ahora)
        especial := cab.tipo != "panel" && cab.tipo != "temas" && (temaPremiumActivo || cambio)
        if (localHover || barrido || especial)
            cab.Invalidar()
    }
}


LuminanciaHex(hex) {
    r := Integer("0x" SubStr(hex, 1, 2))
    g := Integer("0x" SubStr(hex, 3, 2))
    b := Integer("0x" SubStr(hex, 5, 2))
    return (r * 299 + g * 587 + b * 114) / 1000
}

class EmblemaTema {
    __New(modelo, paleta, opacidades := 0) {
        this.capas := []
        this.pinceles := []
        this.plumas := Map()
        this.clave := modelo.nombre "|" paleta
        colores := StrSplit(paleta, " ")
        alfa := opacidades
        this.rgb := 0
        this.prismas := []
        this.PrepararFlujo(modelo)
        for i, hex in colores {
            brocha := 0
            tono := ((IsObject(alfa) ? alfa[i] : 255) << 24) | Integer("0x" hex)
            if DllCall("gdiplus\GdipCreateSolidFill", "UInt", tono, "Ptr*", &brocha)
                throw Error("No se pudo crear el pincel del tema")
            this.pinceles.Push(brocha)
        }
        if modelo.HasProp("engranajeRGB") {
            this.rgb := EmblemaTema.CrearBrochaRGB(colores)
            if this.rgb
                this.pinceles.Push(this.rgb)
        }
        for fila in modelo.capas {
            datos := StrSplit(fila, "|")
            pincel := Integer(datos[1])
            tinta := Integer(datos[2])
            grosor := Float(datos[3])
            pluma := 0
            if (tinta >= 0) {
                clave := tinta "/" grosor
                if !this.plumas.Has(clave) {
                    if DllCall("gdiplus\GdipCreatePen1", "UInt", (((IsObject(alfa) ? alfa[tinta+1] : 255) << 24) | Integer("0x" colores[tinta+1])), "Float", grosor, "Int", 2, "Ptr*", &pluma)
                        throw Error("No se pudo crear el trazo del tema")
                    this.plumas[clave] := pluma
                    if (modelo.HasProp("prisma") && tinta < 3) {
                        cristal := EmblemaTema.CrearBrochaRGB(colores, alfa[tinta+1])
                        if cristal {
                            this.pinceles.Push(cristal)
                            this.prismas.Push({pluma:pluma, cristal:cristal})
                        }
                    }
                    DllCall("gdiplus\GdipSetPenLineJoin", "Ptr", pluma, "Int", 2)
                    DllCall("gdiplus\GdipSetPenLineCap197819", "Ptr", pluma, "Int", 2, "Int", 2, "Int", 0)
                }
                pluma := this.plumas[clave]
            }
            mov := StrSplit(datos[4], " ")
            ruta := EmblemaTema.Trazado(datos[5])
            relleno := pincel < 0 ? 0 : (this.rgb ? this.rgb : this.pinceles[pincel+1])
            if (relleno && datos.Length >= 6) {
                opacidad := IsObject(alfa) ? alfa[pincel+1] : 255
                luz := datos[6] = "1" ? CrearLuzEmblema(ruta, colores[pincel+1], opacidad)
                    : EmblemaTema.Tinte(ruta, datos[6], colores, opacidad)
                if luz {
                    this.pinceles.Push(luz)
                    relleno := luz
                }
            }
            this.capas.Push({ruta:ruta, brocha:relleno,
                pluma: pluma, dx: Float(mov[1]), dy: Float(mov[2]), giro: Float(mov[3]),
                periodo: Float(mov[4]), cx: Float(mov[5]), cy: Float(mov[6]),
                escalaX: mov.Length >= 8 ? Float(mov[7]) : 0, escalaY: mov.Length >= 8 ? Float(mov[8]) : 0,
                vueltas: mov.Length >= 9 ? Float(mov[9]) : 0})
        }
    }

    ; Una pluma por escena animada, liberada junto a las demás plumas.
    PrepararFlujo(modelo) {
        this.flujo := modelo.HasProp("flujo") ? modelo.flujo : ""
        if (this.flujo != "") {
            pluma := 0
            if !DllCall("gdiplus\GdipCreatePen1", "UInt", 0xFFFFFFFF, "Float", .5, "Int", 2, "Ptr*", &pluma)
                this.plumas["flujo"] := pluma
            else
                this.flujo := ""
        }
    }

    PintarFlujo(g, tiempo) {
        p := this.plumas["flujo"]
        if (this.flujo = "carretera") {
            ; Aumentar la separación al acercarse a la cámara. Al reciclarse
            ; cada línea nace transparente y la fase se conserva al cambiar los FPS.
            Loop 10 {
                t := Mod(tiempo * .36 + (A_Index-1)/10, 1)
                z := t*t
                y := 57 + 39*z
                DllCall("gdiplus\GdipSetPenWidth", "Ptr", p, "Float", .2 + .61*z)
                DllCall("gdiplus\GdipSetPenColor", "Ptr", p, "UInt", (Round(125*t)<<24) | 0xFF53BB)
                DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", p, "Float", 0, "Float", y, "Float", 96, "Float", y)
                DllCall("gdiplus\GdipSetPenColor", "Ptr", p, "UInt", (Round(165*t)<<24) | 0x65DBFF)
                DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", p, "Float", 48-36*z, "Float", y, "Float", 48+36*z, "Float", y)
            }
        } else if (this.flujo = "lluvia") {
            ; Columnas de código con velocidades independientes y una cola corta.
            Loop 17 {
                col := A_Index - 1
                x := 2 + col*5.7
                y := Mod(tiempo*(12 + Mod(col*7,13)) + col*37, 116) - 4
                Loop 4 {
                    k := A_Index - 1
                    y0 := y - k*4
                    if (y0 < -3 || y0 > 96)
                        continue
                    color := k ? ((114-k*26)<<24) | 0x37FF89 : 0xA3C6FFE6
                    DllCall("gdiplus\GdipSetPenColor", "Ptr", p, "UInt", color)
                    DllCall("gdiplus\GdipDrawRectangle", "Ptr", g, "Ptr", p, "Float", x, "Float", y0, "Float", 1.15, "Float", 2.64)
                }
            }
        }
    }

    ; Cada trazado conserva su brocha durante toda la vida del emblema.
    static Tinte(ruta, indices, colores, alfa) {
        limites := Buffer(16, 0)
        if DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", ruta, "Ptr", limites, "Ptr", 0, "Ptr", 0)
            return 0
        y := NumGet(limites, 4, "Float"), h := NumGet(limites, 12, "Float")
        if h < .01
            return 0
        inicio := Buffer(8, 0), final := Buffer(8, 0)
        NumPut("Float", y, inicio, 4)
        NumPut("Float", y+h, final, 4)
        pasos := StrSplit(indices, " "), n := pasos.Length
        if n < 2
            return 0
        tonos := Buffer(n*4), paradas := Buffer(n*4)
        for i, indice in pasos {
            rgb := Integer("0x" colores[Integer(indice)+1])
            NumPut("UInt", (alfa << 24) | rgb, tonos, (i-1)*4)
            NumPut("Float", (i-1)/(n-1), paradas, (i-1)*4)
        }
        brocha := 0
        if DllCall("gdiplus\GdipCreateLineBrush", "Ptr", inicio, "Ptr", final, "UInt", NumGet(tonos, "UInt"), "UInt", NumGet(tonos, (n-1)*4, "UInt"), "Int", 3, "Ptr*", &brocha)
            return 0
        if DllCall("gdiplus\GdipSetLinePresetBlend", "Ptr", brocha, "Ptr", tonos, "Ptr", paradas, "Int", n) {
            DllCall("gdiplus\GdipDeleteBrush", "Ptr", brocha)
            return 0
        }
        return brocha
    }

    static CrearBrochaRGB(colores, alfa := 255, ancho := 96.0) {
        inicio := Buffer(8, 0), fin := Buffer(8, 0)
        NumPut("Float", ancho, fin)
        n := colores.Length + 1
        tonos := Buffer(n * 4), posiciones := Buffer(n * 4)
        Loop n {
            i := A_Index - 1
            hex := colores[Mod(i, colores.Length) + 1]
            NumPut("UInt", (alfa << 24) | Integer("0x" hex), tonos, i * 4)
            NumPut("Float", i / (n - 1), posiciones, i * 4)
        }
        brocha := 0
        if DllCall("gdiplus\GdipCreateLineBrush", "Ptr", inicio, "Ptr", fin, "UInt", NumGet(tonos, "UInt"), "UInt", NumGet(tonos, "UInt"), "Int", 0, "Ptr*", &brocha)
            return 0
        if DllCall("gdiplus\GdipSetLinePresetBlend", "Ptr", brocha, "Ptr", tonos, "Ptr", posiciones, "Int", n) {
            DllCall("gdiplus\GdipDeleteBrush", "Ptr", brocha)
            return 0
        }
        return brocha
    }

    static Trazado(cadena) {
        ruta := 0
        if DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &ruta)
            throw Error("No se pudo crear el trazado")
        tokens := StrSplit(cadena, " ")
        i := 1
        try {
            while i <= tokens.Length {
                op := tokens[i++]
                switch op {
                    case "M":
                        x := Float(tokens[i++]), y := Float(tokens[i++])
                        DllCall("gdiplus\GdipStartPathFigure", "Ptr", ruta)
                    case "L":
                        a := Float(tokens[i++]), b := Float(tokens[i++])
                        DllCall("gdiplus\GdipAddPathLine", "Ptr", ruta, "Float", x, "Float", y, "Float", a, "Float", b)
                        x := a, y := b
                    case "C":
                        a := Float(tokens[i++]), b := Float(tokens[i++]), c := Float(tokens[i++]), d := Float(tokens[i++])
                        ex := Float(tokens[i++]), ey := Float(tokens[i++])
                        DllCall("gdiplus\GdipAddPathBezier", "Ptr", ruta, "Float", x, "Float", y, "Float", a, "Float", b,
                            "Float", c, "Float", d, "Float", ex, "Float", ey)
                        x := ex, y := ey
                    case "Z":
                        DllCall("gdiplus\GdipClosePathFigure", "Ptr", ruta)
                    default:
                        throw Error("Comando de trazado desconocido", , op)
                }
            }
        } catch as err {
            DllCall("gdiplus\GdipDeletePath", "Ptr", ruta)
            throw err
        }
        return ruta
    }

    Pintar(g, w, h, tiempo) {
        estado := 0
        DllCall("gdiplus\GdipSaveGraphics", "Ptr", g, "UInt*", &estado)
        try {
            DllCall("gdiplus\GdipScaleWorldTransform", "Ptr", g, "Float", w/96, "Float", h/96, "Int", 0)
            if this.rgb {
                DllCall("gdiplus\GdipResetLineTransform", "Ptr", this.rgb)
                DllCall("gdiplus\GdipTranslateLineTransform", "Ptr", this.rgb, "Float", Mod(tiempo, 8) * 12, "Float", 0, "Int", 0)
                DllCall("gdiplus\GdipTranslateWorldTransform", "Ptr", g, "Float", 48, "Float", 48, "Int", 0)
                DllCall("gdiplus\GdipRotateWorldTransform", "Ptr", g, "Float", Mod(tiempo, 20) * 18, "Int", 0)
                DllCall("gdiplus\GdipTranslateWorldTransform", "Ptr", g, "Float", -48, "Float", -48, "Int", 0)
            }
            for luz in this.prismas {
                DllCall("gdiplus\GdipResetLineTransform", "Ptr", luz.cristal)
                DllCall("gdiplus\GdipTranslateLineTransform", "Ptr", luz.cristal, "Float", Mod(tiempo, 16) * 6, "Float", 0, "Int", 0)
                DllCall("gdiplus\GdipSetPenBrushFill", "Ptr", luz.pluma, "Ptr", luz.cristal)
            }
            for capa in this.capas {
                animada := capa.periodo > 0
                if animada {
                    localEstado := 0
                    DllCall("gdiplus\GdipSaveGraphics", "Ptr", g, "UInt*", &localEstado)
                    fase := Sin(tiempo * 6.283185307 / capa.periodo)
                    grados := fase*capa.giro
                    if capa.vueltas
                        grados += 360 * capa.vueltas * Mod(tiempo, capa.periodo) / capa.periodo
                    DllCall("gdiplus\GdipTranslateWorldTransform", "Ptr", g, "Float", capa.cx + fase*capa.dx,
                        "Float", capa.cy + fase*capa.dy, "Int", 0)
                    DllCall("gdiplus\GdipRotateWorldTransform", "Ptr", g, "Float", grados, "Int", 0)
                    if (capa.escalaX || capa.escalaY)
                        DllCall("gdiplus\GdipScaleWorldTransform", "Ptr", g, "Float", 1 + fase*capa.escalaX, "Float", 1 + fase*capa.escalaY, "Int", 0)
                    DllCall("gdiplus\GdipTranslateWorldTransform", "Ptr", g, "Float", -capa.cx, "Float", -capa.cy, "Int", 0)
                }
                if capa.brocha
                    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", capa.brocha, "Ptr", capa.ruta)
                if capa.pluma
                    DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", capa.pluma, "Ptr", capa.ruta)
                if animada
                    DllCall("gdiplus\GdipRestoreGraphics", "Ptr", g, "UInt", localEstado)
            }
            if this.flujo != ""
                this.PintarFlujo(g, tiempo)
        } finally {
            DllCall("gdiplus\GdipRestoreGraphics", "Ptr", g, "UInt", estado)
        }
    }

    __Delete() {
        for capa in this.capas
            DllCall("gdiplus\GdipDeletePath", "Ptr", capa.ruta)
        for brocha in this.pinceles
            DllCall("gdiplus\GdipDeleteBrush", "Ptr", brocha)
        for clave, pluma in this.plumas
            DllCall("gdiplus\GdipDeletePen", "Ptr", pluma)
    }
}


LerpHex(hexA, hexB, t) {
    rA := "0x" SubStr(hexA,1,2), gA := "0x" SubStr(hexA,3,2), bA := "0x" SubStr(hexA,5,2)
    rB := "0x" SubStr(hexB,1,2), gB := "0x" SubStr(hexB,3,2), bB := "0x" SubStr(hexB,5,2)
    return Format("{:02X}{:02X}{:02X}",
        Round(rA + (rB-rA)*t),
        Round(gA + (gB-gA)*t),
        Round(bA + (bB-bA)*t))
}

HSVaHex(h, s, v) {
    c := v * s
    x := c * (1 - Abs(Mod(h / 60, 2) - 1))
    m := v - c

    if (h < 60) {
        r := c, g := x, b := 0
    } else if (h < 120) {
        r := x, g := c, b := 0
    } else if (h < 180) {
        r := 0, g := c, b := x
    } else if (h < 240) {
        r := 0, g := x, b := c
    } else if (h < 300) {
        r := x, g := 0, b := c
    } else {
        r := c, g := 0, b := x
    }

    return Format("{:02X}{:02X}{:02X}", Round((r + m) * 255), Round((g + m) * 255), Round((b + m) * 255))
}

MezclarHex(hexA, hexB, factor := 0.5) {
    rA := Integer("0x" SubStr(hexA, 1, 2)), gA := Integer("0x" SubStr(hexA, 3, 2)), bA := Integer("0x" SubStr(hexA, 5, 2))
    rB := Integer("0x" SubStr(hexB, 1, 2)), gB := Integer("0x" SubStr(hexB, 3, 2)), bB := Integer("0x" SubStr(hexB, 5, 2))
    r := Round(rA + (rB - rA) * factor)
    g := Round(gA + (gB - gA) * factor)
    b := Round(bA + (bB - bA) * factor)
    return Format("{:02X}{:02X}{:02X}", r, g, b)
}

AclararHex(hex, factor := 0.18) {
    r := Integer("0x" SubStr(hex, 1, 2))
    g := Integer("0x" SubStr(hex, 3, 2))
    b := Integer("0x" SubStr(hex, 5, 2))
    r := Min(255, r + Round((255 - r) * factor))
    g := Min(255, g + Round((255 - g) * factor))
    b := Min(255, b + Round((255 - b) * factor))
    return Format("{:02X}{:02X}{:02X}", r, g, b)
}

CrearLuzEmblema(ruta, color, alfa := 255) {
    limites := Buffer(16, 0)
    if DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", ruta, "Ptr", limites, "Ptr", 0, "Ptr", 0)
        return 0
    altura := NumGet(limites, 12, "Float")
    if (altura < 1 || NumGet(limites, 8, "Float") < 1)
        return 0
    inicio := Buffer(8, 0), final := Buffer(8, 0)
    NumPut("Float", NumGet(limites, 4, "Float"), inicio, 4)
    NumPut("Float", NumGet(limites, 4, "Float") + altura, final, 4)
    luz := 0
    alto := (alfa << 24) | Integer("0x" MezclarHex(color, "FFFFFF", 0.18))
    bajo := (alfa << 24) | Integer("0x" MezclarHex(color, "000000", 0.16))
    DllCall("gdiplus\GdipCreateLineBrush", "Ptr", inicio, "Ptr", final, "UInt", alto, "UInt", bajo,
        "Int", 3, "Ptr*", &luz)
    return luz
}

ModeloEmblema(nombre) {
    switch nombre {
        case "♾ The Honored One":
            return {nombre:nombre, paleta:"030B19 092349 104A87 137FD0 2AC7FF 8BF2FF DFF9FF FFFFFF 578AE8", capas:[
                "-1|2|0.9|0 0 0 0 0 0|M 88 48 C 88 70.09 70.09 88 48 88 C 25.91 88 8 70.09 8 48 C 8 25.91 25.91 8 48 8 C 70.09 8 88 25.91 88 48 Z",
                "-1|3|0.6|0 0 0 0 0 0|M 85 48 C 85 68.44 68.44 85 48 85 C 27.56 85 11 68.44 11 48 C 11 27.56 27.56 11 48 11 C 68.44 11 85 27.56 85 48 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 54.26 8.49 L 58.8 9.49 L 63.2 11 L 67.39 13.02",
                "1|4|0.85|0 0 5 9 48 48|M 52.1 8 C 52.1 10.26 50.26 12.1 48 12.1 C 45.74 12.1 43.9 10.26 43.9 8 C 43.9 5.74 45.74 3.9 48 3.9 C 50.26 3.9 52.1 5.74 52.1 8 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 49.95 8 C 49.95 9.08 49.08 9.95 48 9.95 C 46.92 9.95 46.05 9.08 46.05 8 C 46.05 6.92 46.92 6.05 48 6.05 C 49.08 6.05 49.95 6.92 49.95 8 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 85.34 33.67 L 86.75 38.1 L 87.64 42.66 L 87.99 47.3",
                "1|4|0.85|0 0 5 9 48 48|M 86.74 28 C 86.74 30.26 84.91 32.1 82.64 32.1 C 80.38 32.1 78.54 30.26 78.54 28 C 78.54 25.74 80.38 23.9 82.64 23.9 C 84.91 23.9 86.74 25.74 86.74 28 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 84.59 28 C 84.59 29.08 83.72 29.95 82.64 29.95 C 81.56 29.95 80.69 29.08 80.69 28 C 80.69 26.92 81.56 26.05 82.64 26.05 C 83.72 26.05 84.59 26.92 84.59 28 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 79.09 73.17 L 75.95 76.61 L 72.44 79.66 L 68.6 82.29",
                "1|4|0.85|0 0 5 9 48 48|M 86.74 68 C 86.74 70.26 84.91 72.1 82.64 72.1 C 80.38 72.1 78.54 70.26 78.54 68 C 78.54 65.74 80.38 63.9 82.64 63.9 C 84.91 63.9 86.74 65.74 86.74 68 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 84.59 68 C 84.59 69.08 83.72 69.95 82.64 69.95 C 81.56 69.95 80.69 69.08 80.69 68 C 80.69 66.92 81.56 66.05 82.64 66.05 C 83.72 66.05 84.59 66.92 84.59 68 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 41.74 87.51 L 37.2 86.51 L 32.8 85 L 28.61 82.98",
                "1|4|0.85|0 0 5 9 48 48|M 52.1 88 C 52.1 90.26 50.26 92.1 48 92.1 C 45.74 92.1 43.9 90.26 43.9 88 C 43.9 85.74 45.74 83.9 48 83.9 C 50.26 83.9 52.1 85.74 52.1 88 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 49.95 88 C 49.95 89.08 49.08 89.95 48 89.95 C 46.92 89.95 46.05 89.08 46.05 88 C 46.05 86.92 46.92 86.05 48 86.05 C 49.08 86.05 49.95 86.92 49.95 88 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 10.66 62.33 L 9.25 57.9 L 8.36 53.34 L 8.01 48.7",
                "1|4|0.85|0 0 5 9 48 48|M 17.46 68 C 17.46 70.26 15.62 72.1 13.36 72.1 C 11.09 72.1 9.26 70.26 9.26 68 C 9.26 65.74 11.09 63.9 13.36 63.9 C 15.62 63.9 17.46 65.74 17.46 68 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 15.31 68 C 15.31 69.08 14.44 69.95 13.36 69.95 C 12.28 69.95 11.41 69.08 11.41 68 C 11.41 66.92 12.28 66.05 13.36 66.05 C 14.44 66.05 15.31 66.92 15.31 68 Z",
                "-1|5|1.35|0 0 5 9 48 48|M 16.91 22.83 L 20.05 19.39 L 23.56 16.34 L 27.4 13.71",
                "1|4|0.85|0 0 5 9 48 48|M 17.46 28 C 17.46 30.26 15.62 32.1 13.36 32.1 C 11.09 32.1 9.26 30.26 9.26 28 C 9.26 25.74 11.09 23.9 13.36 23.9 C 15.62 23.9 17.46 25.74 17.46 28 Z|1",
                "6|-1|1|0 0 5 9 48 48|M 15.31 28 C 15.31 29.08 14.44 29.95 13.36 29.95 C 12.28 29.95 11.41 29.08 11.41 28 C 11.41 26.92 12.28 26.05 13.36 26.05 C 14.44 26.05 15.31 26.92 15.31 28 Z",
                "1|-1|1|0 0 0 0 0 0|M 48 22 C 26 22 17 42 4 41 C 12 56 24 72 48 72 Z M 48 22 C 70 22 79 42 92 41 C 84 56 72 72 48 72 Z|1",
                "6|4|1.4|0 0 0 0 0 0|M 6 45 C 21 42 27 24 48 24 C 67 24 76 41 90 45 C 72 57 71 70 48 70 C 27 70 20 57 6 45 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 9 46 C 28 42 31 29 48 29 C 66 29 73 43 86 46 C 70 43 65 34 48 34 C 31 34 25 43 9 46 Z",
                "3|0|2|0 0 0 0 0 0|M 72 47 C 72 60.26 61.26 71 48 71 C 34.74 71 24 60.26 24 47 C 24 33.74 34.74 23 48 23 C 61.26 23 72 33.74 72 47 Z|1",
                "4|5|1|0 0 0 5.6 48 48 0.04 0.04|M 68 47 C 68 58.05 59.05 67 48 67 C 36.95 67 28 58.05 28 47 C 28 35.95 36.95 27 48 27 C 59.05 27 68 35.95 68 47 Z|1",
                "-1|2|0.95|0 0 0 5.6 48 48 0.04 0.04|M 60 47 L 66 47 M 59.71 52.64 L 65.12 55.24 M 56.73 57.95 L 60.47 62.64 M 50.67 58.7 L 52.67 67.47 M 45.11 59.67 L 43.99 64.55 M 39.27 57.95 L 36.15 61.85 M 37.19 52.21 L 29.98 55.68 M 35 47 L 27 47 M 35.39 40.93 L 31.78 39.19 M 40.52 37.62 L 36.15 32.15 M 45.11 34.33 L 43.55 27.5 M 51.12 33.35 L 52.67 26.53 M 55.48 37.62 L 59.22 32.93 M 59.71 41.36 L 65.12 38.76",
                "-1|5|0.95|0 0 0 5.6 48 48 0.04 0.04|M 59.87 48.78 L 65.8 49.68 M 58.74 54.32 L 63.7 57.7 M 55 59.12 L 58.01 64.32 M 48.9 58.97 L 49.58 67.94 M 43.26 59.1 L 41.43 63.76 M 37.74 56.53 L 34.08 59.93 M 36.53 50.54 L 28.89 52.9 M 35.14 45.07 L 27.23 43.88 M 36.43 39.12 L 33.12 36.87 M 42 36.61 L 38.49 30.55 M 47.02 34.04 L 46.5 27.06 M 53.11 33.97 L 55.66 27.45 M 56.79 38.83 L 61.19 34.75 M 60.42 43.16 L 66.15 41.39",
                "-1|6|0.95|0 0 0 5.6 48 48 0.04 0.04|M 59.47 50.53 L 65.2 52.29 M 57.54 55.84 L 61.94 59.91 M 53.12 60.03 L 55.32 65.61 M 47.11 58.97 L 46.45 67.94 M 41.51 58.26 L 39.01 62.6 M 36.44 54.9 L 32.31 57.71 M 36.14 48.8 L 28.23 50 M 35.57 43.18 L 27.93 40.83 M 37.73 37.49 L 34.8 34.77 M 43.61 35.83 L 41.05 29.32 M 48.96 34.04 L 49.48 27.05 M 54.99 34.87 L 58.49 28.81 M 57.91 40.23 L 62.86 36.85 M 60.85 45.05 L 66.79 44.15",
                "1|6|1.15|0 0 0 5.6 48 48 0.04 0.04|M 59 47 C 59 53.08 54.08 58 48 58 C 41.92 58 37 53.08 37 47 C 37 40.92 41.92 36 48 36 C 54.08 36 59 40.92 59 47 Z|1",
                "0|3|1|0 0 0 5.6 48 48 0.04 0.04|M 55 47 C 55 50.87 51.87 54 48 54 C 44.13 54 41 50.87 41 47 C 41 43.13 44.13 40 48 40 C 51.87 40 55 43.13 55 47 Z|1",
                "0|-1|1|0 0 0 0 0 0|M 4 42 C 19 43 27 19 48 20 C 68 20 80 40 93 41 L 85 47 C 71 40 63 26 48 26 C 30 26 23 43 11 47 Z",
                "-1|5|1.35|0 0 0 0 0 0|M 17 33 C 30 19 39 17 48 17 C 62 17 73 26 78 30",
                "-1|1|7|0 0 0 0 0 0|M 48 50 C 38 38 32 37 26 37 C 8 37 8 63 26 63 C 42 63 54 37 70 37 C 88 37 88 63 70 63 C 63 63 58 62 48 50 Z",
                "-1|7|3.9|0 0 0 0 0 0|M 48 50 C 38 38 32 37 26 37 C 8 37 8 63 26 63 C 42 63 54 37 70 37 C 88 37 88 63 70 63 C 63 63 58 62 48 50 Z",
                "-1|1|7|0 0 0 0 0 0|M 42 56 C 45 53 51 47 54 44",
                "-1|7|3.9|0 0 0 0 0 0|M 39 58.55 C 44 55 51 47 57 42",
                "7|-1|1|0 0 0 3.7 39 32 0.23 0.23|M 39 27 C 39.6 30.85 39.9 31.4 43.1 32 C 39.9 32.6 39.6 33.15 39 37 C 38.4 33.15 38.1 32.6 34.9 32 C 38.1 31.4 38.4 30.85 39 27 Z",
                "6|-1|1|0 0 0 4.4 65 58 0.23 0.23|M 65 54.5 C 65.42 57.2 65.63 57.58 67.87 58 C 65.63 58.42 65.42 58.8 65 61.5 C 64.58 58.8 64.37 58.42 62.13 58 C 64.37 57.58 64.58 57.2 65 54.5 Z"
            ]}
        case "Plantas vs Zombis":
            return {nombre:nombre, paleta:"173A2B 41794A 9BC86A F4BE55 FFF1AB 736D81 B2B2A2", capas:[
                "0|1|1.4|0 0 0 0 0 0|M 6 72 L 34 60 L 70 61 L 91 75 L 49 91 L 7 84 Z|1",
                "1|0|1.2|0 0 0 0 0 0|M 6 72 L 34 60 L 70 61 L 91 75 L 49 86 Z|1",
                "2|1|1.05|0 0 0 0 0 0|M 12 72 L 35 64 L 60 65 L 84 75 L 49 84 Z|1",
                "-1|0|1.15|0 0 0 0 0 0|M 20 69 L 61 81 M 31 65 L 72 77 M 21 78 L 49 69 M 38 83 L 71 72",
                "5|0|1.5|0 0 0 0 0 0|M 53 68 L 53 42 C 53 29 64 21 73 26 C 82 27 86 36 86 45 L 86 76 L 74 81 L 58 76 Z|1",
                "6|5|1.15|0 0 0 0 0 0|M 53 68 L 53 42 C 53 29 64 21 73 26 C 80 29 80 39 80 45 L 80 73 L 66 77 Z|1",
                "5|0|1.05|0 0 0 0 0 0|M 60 66 L 60 44 C 60 36 66 33 70 35 C 75 36 77 41 77 45 L 77 70 L 66 73 Z|1",
                "-1|6|1.45|0 0 0 0 0 0|M 62 48 L 72 47 M 66 43 L 66 56 M 61 61 L 73 63",
                "0|1|1.25|0 0 0 0 0 0|M 69 79 C 71 71 73 67 78 66 C 80 65 80 61 79 57 L 82 51 L 85 57 L 84 62 L 87 60 L 88 63 L 86 69 L 83 75 L 82 82 Z|1",
                "2|0|1.1|0 0 0 0 0 0|M 72 76 C 74 68 78 69 80 65 L 80 58 L 82 55 L 83 61 L 82 66 L 85 63 L 86 66 L 83 74 L 81 79 Z|1",
                "1|0|1.25|0.5 -0.3 3 4.4 31 73|M 28 79 C 22 61 29 42 30 31 L 36 31 C 31 48 28 62 34 78 Z|1",
                "2|0|1.2|0.5 -0.3 3 4.4 31 73|M 31 64 C 19 64 13 56 11 45 C 23 45 31 52 31 64 Z M 31 55 C 37 43 47 43 54 44 C 48 56 41 59 31 55 Z|1",
                "-1|1|1.2|0.5 -0.3 3 4.4 31 73|M 14 48 L 28 60 M 35 53 L 49 46",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 28.62 20.29 C 22.85 15.08 25.76 7.61 31 6 C 36.24 7.61 39.15 15.08 33.38 20.29 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 34.79 20.74 C 33.18 13.14 39.92 8.8 45.11 10.58 C 48.41 14.96 46.36 22.72 38.63 23.54 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 39.5 24.74 C 42.67 17.64 50.68 18.09 53.83 22.58 C 53.92 28.07 47.71 33.14 40.97 29.26 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 40.97 30.74 C 47.71 26.86 53.92 31.93 53.83 37.42 C 50.68 41.91 42.67 42.36 39.5 35.26 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 38.63 36.46 C 46.36 37.28 48.41 45.04 45.11 49.42 C 39.92 51.2 33.18 46.86 34.79 39.26 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 33.38 39.71 C 39.15 44.92 36.24 52.39 31 54 C 25.76 52.39 22.85 44.92 28.62 39.71 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 27.21 39.26 C 28.82 46.86 22.08 51.2 16.89 49.42 C 13.59 45.04 15.64 37.28 23.37 36.46 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 22.5 35.26 C 19.33 42.36 11.32 41.91 8.17 37.42 C 8.08 31.93 14.29 26.86 21.03 30.74 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 21.03 29.26 C 14.29 33.14 8.08 28.07 8.17 22.58 C 11.32 18.09 19.33 17.64 22.5 24.74 Z|1",
                "3|0|0.85|0.5 -0.3 3 4.4 31 73|M 23.37 23.54 C 15.64 22.72 13.59 14.96 16.89 10.58 C 22.08 8.8 28.82 13.14 27.21 20.74 Z|1",
                "4|3|1.05|0.5 -0.3 3 4.4 31 73|M 43.2 30 C 43.2 36.74 37.74 42.2 31 42.2 C 24.26 42.2 18.8 36.74 18.8 30 C 18.8 23.26 24.26 17.8 31 17.8 C 37.74 17.8 43.2 23.26 43.2 30 Z|1",
                "3|1|1|0.5 -0.3 3 4.4 31 73|M 40 30 C 40 34.97 35.97 39 31 39 C 26.03 39 22 34.97 22 30 C 22 25.03 26.03 21 31 21 C 35.97 21 40 25.03 40 30 Z|1",
                "-1|0|1.1|0.5 -0.3 3 4.4 31 73|M 26 27 L 27 27 M 33 25 L 34 25 M 30 31 L 31 31 M 35 33 L 36 33 M 25 34 L 26 34",
                "-1|4|1.35|0.5 -0.3 3 4.4 31 73|M 24 25 C 27 22 31 21 34 23",
                "4|-1|1|0.4 -0.5 5 4.8 54 10|M 54 6.4 L 54.9 9.1 L 57.6 10 L 54.9 10.9 L 54 13.6 L 53.1 10.9 L 50.4 10 L 53.1 9.1 Z M 14 7.9 L 14.53 9.48 L 16.1 10 L 14.53 10.53 L 14 12.1 L 13.48 10.53 L 11.9 10 L 13.48 9.48 Z"
            ]}
        case "TikTok":
            return {nombre:nombre, paleta:"080C1C 18233C 3B3058 02DDE1 FF325B F9FAFF 99E8F8", capas:[
                "4|-1|1|0 -1.1 2.4 3 48 48 0.025 0.025|M 52 16 L 63 16 C 64 29 72 37 84 37 L 84 49 C 76 49 69 47 63 42 L 63 66 C 63 87 36 94 25 78 C 14 63 26 45 46 47 L 46 59 C 34 57 29 69 38 74 C 45 77 52 72 52 64 Z",
                "3|-1|1|0 -1.1 2.4 3 48 48 0.025 0.025|M 44 10 L 55 10 C 56 23 64 31 76 31 L 76 43 C 68 43 61 41 55 36 L 55 60 C 55 81 28 88 17 72 C 6 57 18 39 38 41 L 38 53 C 26 51 21 63 30 68 C 37 71 44 66 44 58 Z",
                "5|0|0.7|0 -1.1 2.4 3 48 48 0.025 0.025|M 48 13 L 59 13 C 60 26 68 34 80 34 L 80 46 C 72 46 65 44 59 39 L 59 63 C 59 84 32 91 21 75 C 10 60 22 42 42 44 L 42 56 C 30 54 25 66 34 71 C 41 74 48 69 48 61 Z",
                "6|-1|1|0 -1.1 2.4 3 48 48 0.025 0.025|M 48 13 L 59 13 L 59 17 L 51 18 L 51 60 C 51 67 48 71 44 72 C 50 68 48 59 48 55 Z|1",
                "-1|5|1.35|0 -1.1 2.4 3 48 48 0.025 0.025|M 30 49 C 32 47 35 47 39 47 M 63 29 C 66 34 73 37 77 37",
                "-1|3|2.1|0 0 0 1.2 11 30 0 0.34|M 11 27 L 11 33",
                "-1|3|2.1|0 0 0 1.42 16 30 0 0.34|M 16 21 L 16 39",
                "-1|3|2.1|0 0 0 1.64 21 30 0 0.34|M 21 25 L 21 35",
                "-1|3|2.1|0 0 0 1.8599999999999999 26 30 0 0.34|M 26 28 L 26 32",
                "-1|4|2.1|0 0 0 1.2 69 66 0 0.34|M 69 63 L 69 69",
                "-1|4|2.1|0 0 0 1.42 74 66 0 0.34|M 74 57 L 74 75",
                "-1|4|2.1|0 0 0 1.64 79 66 0 0.34|M 79 61 L 79 71",
                "-1|4|2.1|0 0 0 1.8599999999999999 84 66 0 0.34|M 84 64 L 84 68",
                "5|-1|1|0 0 0 2.3 48 48 0.06 0.06|M 33 11 L 33.66 13.34 L 36 14 L 33.66 14.66 L 33 17 L 32.34 14.66 L 30 14 L 32.34 13.34 Z M 68 78 L 68.66 80.34 L 71 81 L 68.66 81.66 L 68 84 L 67.34 81.66 L 65 81 L 67.34 80.34 Z"
            ]}
        case "Sal Marina":
            return {nombre:nombre, paleta:"143F58 116985 109CA3 5ED7CA B7F4E4 FFFFFB 88B7CE", capas:[
                "1|0|1.6|0 -0.8 0 6 48 48|M 8 64 C 34 68 27 15 62 17 C 75 17 85 28 83 41 C 72 24 55 38 60 51 C 64 62 75 60 85 57 C 71 80 28 85 8 64 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 11 64 C 41 72 35 16 68 23 C 46 27 34 81 80 62 C 69 77 30 80 11 64 Z|1",
                "4|0|1.05|0 -0.8 0 6 48 48|M 10 64 C 33 69 30 28 53 18 C 70 10 84 23 84 39 C 81 35 78 35 76 37 C 76 30 70 29 65 34 C 65 29 57 30 56 36 C 49 34 46 39 44 43 C 40 42 33 74 10 64 Z|1",
                "-1|5|2|0 -0.8 0 6 48 48|M 33 58 C 42 47 42 32 57 25 M 37 70 C 50 66 44 48 54 41",
                "-1|2|1.4|0 0 0 0 48 48|M 22 77 C 34 76 58 78 70 77 M 31.6 81 L 48.4 81 M 52.24 81 L 60.4 81 M 38.8 85 L 53.2 85",
                "5|1|1.4|0 -0.8 0 6 48 48|M 22 31 L 28 37 L 22 43 L 16 37 Z|1",
                "5|1|1.4|0 -0.8 0 6 48 48|M 34 19 L 38 23 L 34 27 L 30 23 Z|1",
                "5|1|1.4|0 -0.8 0 6 48 48|M 73 43 L 78 48 L 73 53 L 68 48 Z|1",
                "3|-1|1|0 0 7 3.8 17 21 0.25 0.25|M 17 16.38 C 17.37 19.7 17.89 20.45 20.7 21 C 18 21.46 17.37 22.25 17 25.63 C 16.63 22.25 16 21.46 13.3 21 C 16 20.54 16.63 19.75 17 16.38 Z"
            ]}
        case "Alba":
            return {nombre:nombre, paleta:"452041 733051 B04450 E4654A F59A56 FFD479 FFF1B1 FFFFE7 344266 167688 56B7AE", capas:[
                "-1|3|1.55|0 0 0 0 0 0|M 16.31 41.55 L 7.4 40.29",
                "-1|4|1|0 0 0 0 0 0|M 17.87 35.21 L 14.11 33.86",
                "-1|3|1.55|0 0 0 0 0 0|M 20.69 29.33 L 13 24.64",
                "-1|4|1|0 0 0 0 0 0|M 24.63 24.14 L 21.71 21.4",
                "-1|3|1.55|0 0 0 0 0 0|M 29.55 19.85 L 24.37 12.5",
                "-1|4|1|0 0 0 0 0 0|M 35.24 16.65 L 33.65 12.99",
                "-1|3|1.55|0 0 0 0 0 0|M 41.46 14.68 L 39.62 5.87",
                "-1|4|1|0 0 0 0 0 0|M 47.94 14 L 47.94 10",
                "-1|3|1.55|0 0 0 0 0 0|M 54.43 14.65 L 56.24 5.84",
                "-1|4|1|0 0 0 0 0 0|M 60.66 16.61 L 62.24 12.94",
                "-1|3|1.55|0 0 0 0 0 0|M 66.35 19.79 L 71.52 12.41",
                "-1|4|1|0 0 0 0 0 0|M 71.29 24.05 L 74.2 21.31",
                "-1|3|1.55|0 0 0 0 0 0|M 75.26 29.23 L 82.92 24.52",
                "-1|4|1|0 0 0 0 0 0|M 78.09 35.11 L 81.85 33.75",
                "-1|3|1.55|0 0 0 0 0 0|M 79.67 41.44 L 88.58 40.15",
                "5|3|1.3|0 0 0 0 0 0|M 77 46 C 77 62.02 64.02 75 48 75 C 31.98 75 19 62.02 19 46 C 19 29.98 31.98 17 48 17 C 64.02 17 77 29.98 77 46 Z|6 5 4 3",
                "6|-1|1|0 -1.15 0 12 48 46|M 70 46 C 70 58.15 60.15 68 48 68 C 35.85 68 26 58.15 26 46 C 26 33.85 35.85 24 48 24 C 60.15 24 70 33.85 70 46 Z|7 6 5",
                "7|4|0.64|0 0 0 0 0 0|M 7 39 C 16 39 15 34 21 35 C 25 31 30 33 32 37 L 43 39 Z M 60 32 C 66 31 67 27 72 29 C 76 26 81 30 83 32 Z",
                "-1|6|1|0 0 0 0 0 0|M 15 42 L 35 42 M 53 36 L 79 36",
                "3|2|0.94|0 0 0 0 0 0|M 8 61 L 31 36 L 42 46 L 49 40 L 56 48 L 69 34 L 90 61 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 24 45 L 31 36 L 39 44 L 31 41 L 29 44 L 29 41 Z M 60 44 L 69 34 L 76 43 L 68 39 L 67 43 L 66 40 Z",
                "1|0|1.15|0 0 0 0 0 0|M 4 62 L 18 47 L 24 51 L 30 45 L 45 59 L 58 55 L 73 42 L 80 50 L 85 47 L 93 62 Z|2 1 0",
                "3|-1|1|0 0 0 0 0 0|M 5 61 L 18 47 L 17 53 L 24 52 L 16 55 Z M 46 60 L 59 55 L 73 42 L 68 54 L 62 54 L 60 58 Z",
                "3|0|1.55|0 0 0 0 0 0|M 5 61 L 91 61 C 77 99 19 99 5 61 Z|4 3 2 1",
                "5|-1|1|0 0 0 0 0 0|M 26 61 L 72 61 L 46 65 L 61 67 L 38 71 L 55 74 L 42 77 L 50 81 L 35 85 L 41 80 L 29 77 L 47 73 L 28 70 L 50 67 L 31 65 L 39 64 Z",
                "-1|7|1.35|0 0 0 0 0 0|M 34 62 L 62 62 M 41 65 L 55 65 M 33 70 L 47 70 M 40 75 L 47 75",
                "8|0|1|0 0 0 0 0 0|M 5 62 L 26 65 L 19 68 L 40 77 L 26 80 L 14 74 Z M 89 63 L 71 67 L 73 69 L 54 78 L 71 80 L 81 72 Z",
                "0|-1|1|0 0 0 0 0 0|M 11 55 L 8.9 62 L 13.1 62 Z",
                "0|-1|1|0 0 0 0 0 0|M 16 52 L 12.7 63 L 19.3 63 Z",
                "0|-1|1|0 0 0 0 0 0|M 21 59 L 19.5 64 L 22.5 64 Z",
                "0|-1|1|0 0 0 0 0 0|M 79 57 L 76.6 65 L 81.4 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 84 51 L 80.1 64 L 87.9 64 Z",
                "-1|0|1.3|0 0 0 0 0 0|M 47 24 C 50 23 52 24 54 26 C 55 23 57 22 60 22 M 58 17 L 61 19 L 65 16",
                "7|-1|1|0 0 0 3.7 48 63 0.23 0.23|M 48 60 C 48.36 62.31 48.54 62.64 50.46 63 C 48.54 63.36 48.36 63.69 48 66 C 47.64 63.69 47.46 63.36 45.54 63 C 47.46 62.64 47.64 62.31 48 60 Z",
                "-1|6|0.72|1.2 0.3 0 7 54 72|M 49 72 L 59 72 M 52 74.2 L 57 74.2"
            ]}
        case "Caliza":
            return {nombre:nombre, paleta:"483D38 826B5F AD9280 CBB6A0 EBD9BF FFF8E6 6D584D", capas:[
                "2|0|2|0 -0.8 0 6 48 48|M 66 78 C 43 90 14 75 13 48 C 11 15 53 1 74 25 C 87 40 79 60 65 65 L 72 73 Z|1",
                "4|1|1.3|0 -0.8 0 6 48 48|M 69 73 C 47 86 18 73 17 47 C 16 19 51 6 70 26 C 85 43 68 63 51 58 C 33 53 37 33 50 33 C 58 33 63 43 55 46 C 51 48 46 44 49 40 C 43 45 50 55 58 51 C 72 45 61 24 45 29 C 19 37 33 75 59 66 L 64 63 Z|1",
                "-1|1|1.6|0 -0.8 0 6 48 48|M 50 40 C 46 47 57 50 59 43 C 63 31 41 28 40 43 C 39 61 68 66 76 43 C 81 20 49 6 28 24 M 26 26 C 5 54 31 86 60 75",
                "-1|2|1.5|0 -0.8 0 6 48 48|M 64 75 L 59 66 M 51 78 L 50 68 M 38 76 L 41 66 M 25 67 L 35 61 M 18 55 L 32 52 M 17 42 L 32 44 M 22 30 L 36 37 M 34 20 L 41 31 M 46 16 L 46 28 M 58 18 L 54 29 M 70 25 L 60 32 M 76 35 L 65 38 M 75 47 L 64 44 M 68 55 L 60 51",
                "-1|5|2|0 -0.8 0 6 48 48|M 25 29 C 38 12 60 16 68 25 M 22 59 C 27 72 46 79 58 74",
                "1|-1|1|0 0 7 3.8 79 64 0.25 0.25|M 79 60.25 C 79.3 62.95 79.72 63.55 82 64 C 79.81 64.38 79.3 65.01 79 67.75 C 78.7 65.01 78.19 64.38 76 64 C 78.19 63.63 78.7 62.99 79 60.25 Z"
            ]}
        case "Nenúfar":
            return {nombre:nombre, paleta:"183F46 267367 6FA977 9CD593 8F335B D85887 FFA5BA FFF4ED", capas:[
                "1|0|1.5|0 -0.8 0 6 48 48|M 48 64 L 16 56 C 33 46 79 48 86 63 C 94 82 22 89 9 70 C 5 64 8 61 12 60 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 13 63 L 45 67 L 78 59 C 86 79 28 82 13 63 Z|1",
                "-1|1|1.4|0 0 0 0 48 48|M 25 82 C 36 81 58 83 69 82 M 33.8 86 L 49.2 86 M 52.72 86 L 60.2 86 M 40.4 90 L 53.6 90",
                "5|4|1|0 -0.8 0 6 48 48|M 48 64 C 36.43 74.62 20.96 69.47 12.1 48.76 C 33.15 40.75 47.6 48.3 48 64 Z|1",
                "5|4|1|0 -0.8 0 6 48 48|M 48 64 C 48.4 48.3 62.85 40.75 83.9 48.76 C 75.04 69.47 59.57 74.62 48 64 Z|1",
                "6|4|1|0 -0.8 0 6 48 48|M 48 64 C 32.35 67.99 18.84 54.93 17.89 30.56 C 42.03 34.05 53.61 48.86 48 64 Z|1",
                "6|4|1|0 -0.8 0 6 48 48|M 48 64 C 42.39 48.86 53.97 34.05 78.11 30.56 C 77.16 54.93 63.65 67.99 48 64 Z|1",
                "7|4|1|0 -0.8 0 6 48 48|M 48 64 C 31.88 61.53 23.96 43.57 31.93 19.83 C 53.28 32.9 58.76 51.75 48 64 Z|1",
                "7|4|1|0 -0.8 0 6 48 48|M 48 64 C 37.24 51.75 42.72 32.9 64.07 19.83 C 72.04 43.57 64.12 61.53 48 64 Z|1",
                "6|4|1|0 -0.8 0 6 48 48|M 48 64 C 33.7 55.17 32.4 33.08 48 11 C 63.6 33.08 62.3 55.17 48 64 Z|1",
                "6|4|1|0 -0.8 0 6 48 48|M 48 66 C 35.06 72.24 23.58 63.86 22.34 43.69 C 42.48 42.12 52.38 52.32 48 66 Z|1",
                "6|4|1|0 -0.8 0 6 48 48|M 48 66 C 43.62 52.32 53.52 42.12 73.66 43.69 C 72.42 63.86 60.94 72.24 48 66 Z|1",
                "7|4|1|0 -0.8 0 6 48 48|M 48 67 C 32.6 61.17 31.2 46.58 48 32 C 64.8 46.58 63.4 61.17 48 67 Z|1",
                "-1|5|1.25|0 -0.8 0 6 48 48|M 48 66 C 48 59 46 50 42 46 M 48 66 C 48 59 50 50 54 46",
                "7|-1|1|0 0 7 3.8 28 37 0.25 0.25|M 28 34 C 28.24 36.16 28.58 36.64 30.4 37 C 28.65 37.3 28.24 37.81 28 40 C 27.76 37.81 27.35 37.3 25.6 37 C 27.35 36.7 27.76 36.19 28 34 Z",
                "7|-1|1|0 0 7 3.8 71 60 0.25 0.25|M 71 55.25 C 71.38 58.67 71.91 59.43 74.8 60 C 72.03 60.48 71.38 61.28 71 64.75 C 70.62 61.28 69.97 60.48 67.2 60 C 69.97 59.52 70.62 58.72 71 55.25 Z"
            ]}
        case "Pizarra":
            return {nombre:nombre, paleta:"0D1C2A 183146 29485D 558095 9CCAD2 E3F7F1 FDD48A", capas:[
                "1|5|2|0 -0.8 0 6 48 48|M 15 17 L 81 17 C 85 17 86 20 86 24 L 86 69 C 86 74 84 75 80 75 L 16 75 C 12 75 10 73 10 69 L 10 23 C 10 19 11 17 15 17 Z|1",
                "2|3|1.2|0 -0.8 0 6 48 48|M 16 23 L 80 23 L 80 68 L 16 68 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 62 27 C 57 34 63 43 72 39 C 68 48 54 44 54 35 C 54 31 58 27 62 27 Z",
                "3|5|1.8|0 -0.8 0 6 48 48|M 17 62 L 39 32 L 55 55 L 62 47 L 79 65 L 17 65 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 28 48 L 39 32 L 49 47 L 40 43 L 38 47 L 35 43 Z",
                "1|-1|1|0 -0.8 0 6 48 48|M 39 44 L 54 57 L 60 64 L 43 64 Z|1",
                "-1|5|1.55|0 -0.8 0 6 48 48|M 18 62 L 39 32 L 56 56 M 46 65 L 62 47 L 78 64 M 23 61 L 30 55 M 30 62 L 37 56",
                "6|0|1.3|0 -0.8 0 6 48 48|M 26 78 L 67 78 L 67 82 L 26 82 Z",
                "-1|5|4.2|0 -0.8 0 6 48 48|M 62 71 L 76 71",
                "5|-1|1|0 0 7 3.8 25 33 0.25 0.25|M 25 29.25 C 25.3 31.95 25.72 32.55 28 33 C 25.81 33.38 25.3 34.01 25 36.75 C 24.7 34.01 24.19 33.38 22 33 C 24.19 32.63 24.7 31.99 25 29.25 Z",
                "5|-1|1|0 0 7 3.8 47 29 0.25 0.25|M 47 26.88 C 47.17 28.41 47.41 28.75 48.7 29 C 47.46 29.21 47.17 29.57 47 31.13 C 46.83 29.57 46.54 29.21 45.3 29 C 46.54 28.79 46.83 28.43 47 26.88 Z"
            ]}
        case "Cobre Verde":
            return {nombre:nombre, paleta:"0B2932 134D53 1E8279 48BBA0 90E4C6 C17549 F3BF83 FFEBC7", capas:[
                "5|7|1.2|0 -0.8 0 6 48 48|M 55 14 C 55 17.87 51.87 21 48 21 C 44.13 21 41 17.87 41 14 C 41 10.13 44.13 7 48 7 C 51.87 7 55 10.13 55 14 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 51.8 14 C 51.8 16.1 50.1 17.8 48 17.8 C 45.9 17.8 44.2 16.1 44.2 14 C 44.2 11.9 45.9 10.2 48 10.2 C 50.1 10.2 51.8 11.9 51.8 14 Z|1",
                "5|6|1.7|0 -0.8 0 6 48 48|M 83 52 C 83 71.33 67.33 87 48 87 C 28.67 87 13 71.33 13 52 C 13 32.67 28.67 17 48 17 C 67.33 17 83 32.67 83 52 Z|1",
                "1|0|1.7|0 -0.8 0 6 48 48|M 78 52 C 78 68.57 64.57 82 48 82 C 31.43 82 18 68.57 18 52 C 18 35.43 31.43 22 48 22 C 64.57 22 78 35.43 78 52 Z|1",
                "-1|3|1.2|0 -0.8 0 6 48 48|M 76 52 C 76 67.46 63.46 80 48 80 C 32.54 80 20 67.46 20 52 C 20 36.54 32.54 24 48 24 C 63.46 24 76 36.54 76 52 Z",
                "-1|7|2.4|0 -0.8 0 6 48 48|M 48 26 L 48 29",
                "-1|4|1|0 -0.8 0 6 48 48|M 57.95 27.98 L 56.8 30.75",
                "-1|4|1|0 -0.8 0 6 48 48|M 66.38 33.62 L 64.26 35.74",
                "-1|4|1|0 -0.8 0 6 48 48|M 72.02 42.05 L 69.25 43.2",
                "-1|7|2.4|0 -0.8 0 6 48 48|M 74 52 L 71 52",
                "-1|4|1|0 -0.8 0 6 48 48|M 72.02 61.95 L 69.25 60.8",
                "-1|4|1|0 -0.8 0 6 48 48|M 66.38 70.38 L 64.26 68.26",
                "-1|4|1|0 -0.8 0 6 48 48|M 57.95 76.02 L 56.8 73.25",
                "-1|7|2.4|0 -0.8 0 6 48 48|M 48 78 L 48 75",
                "-1|4|1|0 -0.8 0 6 48 48|M 38.05 76.02 L 39.2 73.25",
                "-1|4|1|0 -0.8 0 6 48 48|M 29.62 70.38 L 31.74 68.26",
                "-1|4|1|0 -0.8 0 6 48 48|M 23.98 61.95 L 26.75 60.8",
                "-1|7|2.4|0 -0.8 0 6 48 48|M 22 52 L 25 52",
                "-1|4|1|0 -0.8 0 6 48 48|M 23.98 42.05 L 26.75 43.2",
                "-1|4|1|0 -0.8 0 6 48 48|M 29.62 33.62 L 31.74 35.74",
                "-1|4|1|0 -0.8 0 6 48 48|M 38.05 27.98 L 39.2 30.75",
                "6|0|1|0 -0.8 0 6 48 48|M 60.88 30.57 L 54 55.61 L 42 48.39 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 60.88 30.57 L 54 55.61 L 48 52 Z",
                "3|0|1|0 -0.8 0 6 48 48|M 62.57 60.76 L 44.39 58 L 51.61 46 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 62.57 60.76 L 44.39 58 L 48 52 Z",
                "3|0|1|0 -0.8 0 6 48 48|M 35.12 73.43 L 42 48.39 L 54 55.61 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 35.12 73.43 L 42 48.39 L 48 52 Z",
                "3|0|1|0 -0.8 0 6 48 48|M 33.43 43.24 L 51.61 46 L 44.39 58 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 33.43 43.24 L 51.61 46 L 48 52 Z",
                "6|0|1.3|0 -0.8 0 6 48 48|M 54 52 C 54 55.31 51.31 58 48 58 C 44.69 58 42 55.31 42 52 C 42 48.69 44.69 46 48 46 C 51.31 46 54 48.69 54 52 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 50.8 52 C 50.8 53.55 49.55 54.8 48 54.8 C 46.45 54.8 45.2 53.55 45.2 52 C 45.2 50.45 46.45 49.2 48 49.2 C 49.55 49.2 50.8 50.45 50.8 52 Z|1",
                "-1|7|1.8|0 -0.8 0 6 48 48|M 19 40 C 23 29 33 22 44 21 M 75 70 C 70 77 63 81 58 81",
                "7|-1|1|0 0 7 3.8 74 31 0.25 0.25|M 74 26 C 74.4 29.6 74.96 30.4 78 31 C 75.08 31.5 74.4 32.35 74 36 C 73.6 32.35 72.92 31.5 70 31 C 72.92 30.5 73.6 29.65 74 26 Z"
            ]}
        case "Siroco":
            return {nombre:nombre, paleta:"391B21 742E2E B55436 EA8953 F8C078 FFF1B9 B96F60", capas:[
                "4|5|1.1|0 0 0 0 48 48|M 78 31 C 78 39.84 70.84 47 62 47 C 53.16 47 46 39.84 46 31 C 46 22.16 53.16 15 62 15 C 70.84 15 78 22.16 78 31 Z|1",
                "2|4|1.15|0 -0.8 0 6 48 48|M 9 58 C 28 57 45 34 63 44 C 70 48 73 52 87 50 L 87 69 L 9 69 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 9 58 C 30 55 42 39 58 43 C 35 46 49 59 12 66 Z|1",
                "3|4|1|0 -0.8 0 6 48 48|M 10 69 C 34 58 49 65 67 54 C 75 50 80 50 87 51 C 75 62 77 73 42 77 C 30 77 17 74 10 69 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 12 69 C 46 84 73 52 86 52 C 67 63 50 87 12 69 Z|1",
                "-1|5|1.6|0 -0.8 0 6 48 48|M 21 66 C 42 60 51 66 70 54 M 34 80 C 49 83 63 78 71 74",
                "-1|5|2|2 -0.4 0 5 41 38|M 9 39 C 22 42 38 38 39 29 C 41 19 26 19 29 28 C 30 31 34 30 34 27 M 17 46 C 43 48 48 29 57 31 C 67 33 61 41 57 37",
                "-1|4|1.55|0 -0.8 0 6 48 48|M 8 33 L 23 33 M 15 27 L 21 27",
                "5|-1|1|0 0 7 3.8 44 15 0.25 0.25|M 44 11.63 C 44.27 14.05 44.65 14.6 46.7 15 C 44.73 15.34 44.27 15.91 44 18.38 C 43.73 15.91 43.27 15.34 41.3 15 C 43.27 14.66 43.73 14.09 44 11.63 Z"
            ]}
        case "Tinta Azul":
            return {nombre:nombre, paleta:"08142B 142F66 26549B 527FCC 98C8F8 EDF7FF DAB977", capas:[
                "2|4|1.8|0 -0.8 0 6 48 48|M 19 43 L 57 43 L 68 55 L 65 75 L 58 82 L 18 82 L 11 75 L 8 55 Z|1",
                "0|3|1.1|0 -0.8 0 6 48 48|M 13 59 L 63 59 L 60 74 L 55 78 L 21 78 L 16 74 Z|1",
                "1|4|1.6|0 -0.8 0 6 48 48|M 19 34 L 57 34 L 57 46 L 19 46 Z|1",
                "0|4|1.6|0 -0.8 0 6 48 48|M 57 34 C 57 36.76 48.49 39 38 39 C 27.51 39 19 36.76 19 34 C 19 31.24 27.51 29 38 29 C 48.49 29 57 31.24 57 34 Z|1",
                "-1|6|2.4|0 -0.8 0 6 48 48|M 21 41 L 55 41",
                "-1|5|2|0 -0.8 0 6 48 48|M 15 54 L 21 49 L 27 49 M 18 62 L 20 70",
                "4|0|2|0 -0.8 0 6 48 48|M 37 61 C 38 43 47 20 62 17 L 59 23 C 68 15 75 13 87 10 C 84 32 77 36 68 39 L 77 39 C 69 51 59 50 53 53 L 60 54 C 54 60 49 61 37 61 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 39 61 C 55 41 74 28 84 15 C 76 41 51 43 39 61 Z|1",
                "-1|5|1.55|0 -0.8 0 6 48 48|M 38 60 C 50 45 70 30 81 17 M 49 47 L 56 31 M 53 43 L 64 41",
                "-1|6|2.7|0 -0.8 0 6 48 48|M 29 73 L 44 54",
                "5|-1|1|0 0 7 3.8 72 17 0.25 0.25|M 72 12.25 C 72.38 15.67 72.91 16.43 75.8 17 C 73.03 17.48 72.38 18.28 72 21.75 C 71.62 18.28 70.97 17.48 68.2 17 C 70.97 16.52 71.62 15.72 72 12.25 Z"
            ]}
        case "Ascua":
            return {nombre:nombre, paleta:"511025 901838 CD2A2B FB5726 FF9C24 FFDC59 FFF7BE", capas:[
                "2|3|1.4|0 -0.8 0 6 48 48|M 47 86 C 16 84 7 57 26 31 C 25 41 29 45 32 45 C 27 23 49 25 46 7 C 65 15 56 31 69 37 L 71 26 C 96 62 71 87 47 86 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 48 86 C 24 83 14 67 26 47 C 29 57 35 57 35 57 C 30 36 52 34 49 17 C 60 27 53 46 66 47 L 72 41 C 80 66 67 83 48 86 Z|1",
                "4|-1|1|0.65 -1.2 2 2.4 48 78|M 47 84 C 24 80 28 61 38 51 C 39 56 42 58 44 59 C 41 46 54 43 51 32 C 74 51 64 82 47 84 Z|1",
                "6|-1|1|0 0 -3 1.9 48 81 0.06 0.12|M 47 83 C 30 77 52 62 49 53 C 63 64 57 78 47 83 Z|1",
                "5|-1|1|1.1 -3 5 2.8 20 25 0.2 0.3|M 20 21.75 C 20.26 24.09 20.62 24.61 22.6 25 C 20.7 25.32 20.26 25.88 20 28.25 C 19.74 25.88 19.3 25.32 17.4 25 C 19.3 24.68 19.74 24.12 20 21.75 Z",
                "5|-1|1|1.1 -3 5 4.76 69 16 0.2 0.3|M 69 13.5 C 69.2 15.3 69.48 15.7 71 16 C 69.54 16.25 69.2 16.68 69 18.5 C 68.8 16.68 68.46 16.25 67 16 C 68.46 15.75 68.8 15.32 69 13.5 Z",
                "5|-1|1|1.1 -3 5 2.48 12 45 0.2 0.3|M 12 42.5 C 12.2 44.3 12.48 44.7 14 45 C 12.54 45.25 12.2 45.67 12 47.5 C 11.8 45.67 11.46 45.25 10 45 C 11.46 44.75 11.8 44.33 12 42.5 Z",
                "5|-1|1|1.1 -3 5 5.24 81 30 0.2 0.3|M 81 28.13 C 81.15 29.48 81.36 29.77 82.5 30 C 81.41 30.19 81.15 30.51 81 31.88 C 80.85 30.51 80.59 30.19 79.5 30 C 80.59 29.81 80.85 29.49 81 28.13 Z"
            ]}
        case "Obsidiana":
            return {nombre:nombre, paleta:"050714 111626 243350 44638E 86B6E0 D8EEFF 9089D9", capas:[
                "6|-1|1|0 -0.8 0 6 48 48|M 77 37 C 53 36 51 9 73 7 C 61 15 66 29 80 27 Z",
                "1|4|1.5|0 -0.8 0 6 48 48|M 13.3 49.56 L 16.25 27.88 L 31.66 34.17 L 45.66 60.5 L 42.51 74.23 L 26.64 74.63 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 13.3 49.56 L 16.25 27.88 L 23.71 46.44 L 27.52 71.75 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 16.25 27.88 L 31.66 34.17 L 23.71 46.44 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 23.71 46.44 L 31.66 34.17 L 41.72 68.22 L 37.12 74.69 Z",
                "3|-1|1|0 -0.8 0 6 48 48|M 27.89 73.97 L 30.75 61.19 L 42.13 72.02 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 41.72 68.22 L 35.99 42.32 L 45.66 60.5 L 42.47 72.65 Z",
                "-1|5|1.55|0 -0.8 0 6 48 48|M 15.22 50.14 L 16.63 30.1 L 22.41 45.52 M 24.33 46.1 L 30.44 36.42",
                "-1|6|1|0 -0.8 0 6 48 48|M 26.48 68.28 L 23.12 48.36 M 40.68 64.75 L 37.82 51.8",
                "1|4|1.5|0 -0.8 0 6 48 48|M 64.95 47.13 L 81.53 39.66 L 83.88 53.28 L 71.49 74.75 L 60.42 78.57 L 53.15 67.56 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 64.95 47.13 L 81.53 39.66 L 71.73 53.08 L 55.57 66.92 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 81.53 39.66 L 83.88 53.28 L 71.73 53.08 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 71.73 53.08 L 83.88 53.28 L 64.32 75.37 L 57.73 74.98 Z",
                "3|-1|1|0 -0.8 0 6 48 48|M 54.18 68.15 L 64.44 64.54 L 61.82 77.34 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 64.32 75.37 L 80.05 59.93 L 71.49 74.75 L 61.52 77.85 Z",
                "-1|5|1.55|0 -0.8 0 6 48 48|M 65.39 48.74 L 80.13 40.9 L 71.81 51.77 M 72.25 53.38 L 81.76 53.42",
                "-1|6|1|0 -0.8 0 6 48 48|M 57.56 64.66 L 70.12 53.52 M 66.3 73.11 L 74.17 65.39",
                "1|4|1.5|0 -0.8 0 6 48 48|M 32.1 29.91 L 53.41 7.66 L 65.76 27.57 L 59.91 69.16 L 44.95 82.21 L 26.54 69.52 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 32.1 29.91 L 53.41 7.66 L 46.54 34.97 L 29.93 66.97 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 53.41 7.66 L 65.76 27.57 L 46.54 34.97 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 46.54 34.97 L 65.76 27.57 L 49.04 74.7 L 38.44 78.26 Z",
                "3|-1|1|0 -0.8 0 6 48 48|M 28.52 69.8 L 42.35 57.6 L 46.36 79.37 Z",
                "2|-1|1|0 -0.8 0 6 48 48|M 49.04 74.7 L 63.95 40.44 L 59.91 69.16 L 46.22 80.36 Z",
                "-1|5|1.55|0 -0.8 0 6 48 48|M 33.81 32.17 L 52 10.49 L 45.83 32.85 M 47.53 35.11 L 62.51 29.13",
                "-1|6|1|0 -0.8 0 6 48 48|M 31.61 62.15 L 44.28 36.67 M 50.72 69.89 L 58.18 52.76",
                "5|-1|1|0 0 7 3.8 22 25 0.25 0.25|M 22 21.25 C 22.3 23.95 22.72 24.55 25 25 C 22.81 25.38 22.3 26.01 22 28.75 C 21.7 26.01 21.19 25.38 19 25 C 21.19 24.63 21.7 23.99 22 21.25 Z",
                "5|-1|1|0 0 7 3.8 66 42 0.25 0.25|M 66 39.13 C 66.23 41.2 66.55 41.66 68.3 42 C 66.62 42.29 66.23 42.78 66 44.88 C 65.77 42.78 65.38 42.29 63.7 42 C 65.38 41.71 65.77 41.22 66 39.13 Z",
                "4|-1|1|0 0 7 3.8 81 68 0.25 0.25|M 81 65 C 81.24 67.16 81.58 67.64 83.4 68 C 81.65 68.3 81.24 68.81 81 71 C 80.76 68.81 80.35 68.3 78.6 68 C 80.35 67.7 80.76 67.19 81 65 Z"
            ]}
        case "Sol Negro":
            return {nombre:nombre, paleta:"080610 140616 350A23 73112A C63225 F46016 FFA636 FFDE83 FFF5C6 FFFFFF", capas:[
                "3|4|0.89|0 0 0 48 48 43 0 0 1|M 37.38 14.31 C 34.47 8.69 43.2 6.3 44.86 4.01 C 46.48 7.81 47.93 10.61 52.2 11.96 Z M 53.15 12.84 C 53.43 6.52 62.19 8.82 64.78 7.67 C 64.28 11.76 64.14 14.92 67.15 18.22 Z M 67.54 19.46 C 70.94 14.13 77.38 20.49 80.2 20.79 C 77.72 24.08 76.02 26.75 76.98 31.11 Z M 76.69 32.38 C 82.31 29.47 84.7 38.2 86.99 39.86 C 83.19 41.48 80.39 42.93 79.04 47.2 Z M 78.16 48.15 C 84.48 48.43 82.18 57.19 83.33 59.78 C 79.24 59.28 76.08 59.14 72.78 62.15 Z M 71.54 62.54 C 76.87 65.94 70.51 72.38 70.21 75.2 C 66.92 72.72 64.25 71.02 59.89 71.98 Z M 58.62 71.69 C 61.53 77.31 52.8 79.7 51.14 81.99 C 49.52 78.19 48.07 75.39 43.8 74.04 Z M 42.85 73.16 C 42.57 79.48 33.81 77.18 31.22 78.33 C 31.72 74.24 31.86 71.08 28.85 67.78 Z M 28.46 66.54 C 25.06 71.87 18.62 65.51 15.8 65.21 C 18.28 61.92 19.98 59.25 19.02 54.89 Z M 19.31 53.62 C 13.69 56.53 11.3 47.8 9.01 46.14 C 12.81 44.52 15.61 43.07 16.96 38.8 Z M 17.84 37.85 C 11.52 37.57 13.82 28.81 12.67 26.22 C 16.76 26.72 19.92 26.86 23.22 23.85 Z M 24.46 23.46 C 19.13 20.06 25.49 13.62 25.79 10.8 C 29.08 13.28 31.75 14.98 36.11 14.02 Z|5 3 2 3 5",
                "6|-1|1|0 0 0 48 48 43 0 0 1|M 38.37 14.15 C 39.56 8.9 43.67 9.26 44.19 6.14 C 43.83 10.25 44.81 10.09 46.27 12.9 Z M 54.08 13.2 C 57.74 9.25 61.12 11.62 63.13 9.17 C 60.76 12.55 61.69 12.91 61.55 16.07 Z M 68.17 20.23 C 73.31 18.64 75.05 22.38 78.01 21.27 C 74.28 23.01 74.9 23.79 73.2 26.45 Z M 76.85 33.37 C 82.1 34.56 81.74 38.67 84.86 39.19 C 80.75 38.83 80.91 39.81 78.1 41.27 Z M 77.8 49.08 C 81.75 52.74 79.38 56.12 81.83 58.13 C 78.45 55.76 78.09 56.69 74.93 56.55 Z M 70.77 63.17 C 72.36 68.31 68.62 70.05 69.73 73.01 C 67.99 69.28 67.21 69.9 64.55 68.2 Z M 57.63 71.85 C 56.44 77.1 52.33 76.74 51.81 79.86 C 52.17 75.75 51.19 75.91 49.73 73.1 Z M 41.92 72.8 C 38.26 76.75 34.88 74.38 32.87 76.83 C 35.24 73.45 34.31 73.09 34.45 69.93 Z M 27.83 65.77 C 22.69 67.36 20.95 63.62 17.99 64.73 C 21.72 62.99 21.1 62.21 22.8 59.55 Z M 19.15 52.63 C 13.9 51.44 14.26 47.33 11.14 46.81 C 15.25 47.17 15.09 46.19 17.9 44.73 Z M 18.2 36.92 C 14.25 33.26 16.62 29.88 14.17 27.87 C 17.55 30.24 17.91 29.31 21.07 29.45 Z M 25.23 22.83 C 23.64 17.69 27.38 15.95 26.27 12.99 C 28.01 16.72 28.79 16.1 31.45 17.8 Z",
                "-1|4|1.4|0 0 0 0 0 0|M 20 60 C -3 55 7 28 16 30 C 27 32 12 42 12 34 M 58 14 C 71 14 77 8 74 5 C 86 15 78 25 70 24 M 79 54 C 93 58 93 37 87 36",
                "-1|6|0.9|0 0 0 0 0 0|M 16 58 C 7 54 3 36 13 31 M 67 14 C 73 12 76 11 76 8 M 86 53 C 91 51 92 44 90 41",
                "3|-1|1|0 0 0 0 0 0|M 80 43 C 80 60.67 65.67 75 48 75 C 30.33 75 16 60.67 16 43 C 16 25.33 30.33 11 48 11 C 65.67 11 80 25.33 80 43 Z",
                "4|-1|1|0 0 0 0 0 0|M 79 43 C 79 60.12 65.12 74 48 74 C 30.88 74 17 60.12 17 43 C 17 25.88 30.88 12 48 12 C 65.12 12 79 25.88 79 43 Z",
                "5|-1|1|0 0 0 0 0 0|M 78 43 C 78 59.57 64.57 73 48 73 C 31.43 73 18 59.57 18 43 C 18 26.43 31.43 13 48 13 C 64.57 13 78 26.43 78 43 Z",
                "6|-1|1|0 0 0 0 0 0|M 77 43 C 77 59.02 64.02 72 48 72 C 31.98 72 19 59.02 19 43 C 19 26.98 31.98 14 48 14 C 64.02 14 77 26.98 77 43 Z",
                "7|-1|1|0 0 0 0 0 0|M 76 43 C 76 58.46 63.46 71 48 71 C 32.54 71 20 58.46 20 43 C 20 27.54 32.54 15 48 15 C 63.46 15 76 27.54 76 43 Z",
                "0|-1|1|0 0 0 0 0 0|M 75.7 42 C 75.7 57.3 63.3 69.7 48 69.7 C 32.7 69.7 20.3 57.3 20.3 42 C 20.3 26.7 32.7 14.3 48 14.3 C 63.3 14.3 75.7 26.7 75.7 42 Z|0 0 1",
                "-1|8|1.9|0 0 0 0 0 0|M 69.51 61.7 C 63.18 68.98 53.59 72.57 44.03 71.22 C 34.48 69.88 26.25 63.79 22.17 55.04",
                "-1|9|1.5|0 0 0 0 0 0|M 43.92 72.01 C 37.45 71.11 31.46 68.06 26.92 63.35",
                "-1|5|0.72|0 0 0 0 0 0|M 22.5 35.17 C 24.9 26.22 31.81 19.18 40.72 16.62",
                "1|5|1.25|0 0 0 0 0 0|M 11 63 C 27 85 69 85 85 63 L 77 82 L 48 92 L 19 82 Z|3 1 2",
                "3|-1|1|0 0 0 0 0 0|M 14 69 L 22 80 L 38 85 L 28 79 Z M 82 69 L 74 80 L 58 85 L 68 79 Z",
                "-1|7|0.98|0 0 0 0 0 0|M 15 69 L 21 80 L 38 86 M 21 74 L 34 80 M 81 69 L 75 80 L 58 86 M 75 74 L 62 80",
                "5|7|1.13|0 0 0 0 0 0|M 39 84 L 48 77 L 57 84 L 48 92 Z|8 5 3",
                "6|-1|1|0 0 0 0 0 0|M 40 84 L 48 77 L 48 85 Z",
                "9|-1|1|0 0 0 3.8 34 68 0.23 0.23|M 34 61.5 C 34.78 66.5 35.17 67.22 39.33 68 C 35.17 68.78 34.78 69.5 34 74.5 C 33.22 69.5 32.83 68.78 28.67 68 C 32.83 67.22 33.22 66.5 34 61.5 Z",
                "9|-1|1|0 0 0 4.43 65 20 0.23 0.23|M 65 17.4 C 65.31 19.4 65.47 19.69 67.13 20 C 65.47 20.31 65.31 20.6 65 22.6 C 64.69 20.6 64.53 20.31 62.87 20 C 64.53 19.69 64.69 19.4 65 17.4 Z",
                "9|-1|1|0 0 0 5.06 12 31 0.23 0.23|M 12 28.3 C 12.32 30.38 12.49 30.68 14.21 31 C 12.49 31.32 12.32 31.62 12 33.7 C 11.68 31.62 11.51 31.32 9.79 31 C 11.51 30.68 11.68 30.38 12 28.3 Z",
                "9|-1|1|0 0 0 5.69 83 58 0.23 0.23|M 83 55.6 C 83.29 57.45 83.43 57.71 84.97 58 C 83.43 58.29 83.29 58.55 83 60.4 C 82.71 58.55 82.57 58.29 81.03 58 C 82.57 57.71 82.71 57.45 83 55.6 Z",
                "6|-1|1|0 0 0 0 0 0|M 23 14 C 23 14.55 22.55 15 22 15 C 21.45 15 21 14.55 21 14 C 21 13.45 21.45 13 22 13 C 22.55 13 23 13.45 23 14 Z M 9.85 23 C 9.85 23.47 9.47 23.85 9 23.85 C 8.53 23.85 8.15 23.47 8.15 23 C 8.15 22.53 8.53 22.15 9 22.15 C 9.47 22.15 9.85 22.53 9.85 23 Z M 89 28 C 89 28.55 88.55 29 88 29 C 87.45 29 87 28.55 87 28 C 87 27.45 87.45 27 88 27 C 88.55 27 89 27.45 89 28 Z M 81.83 13 C 81.83 13.46 81.46 13.83 81 13.83 C 80.54 13.83 80.17 13.46 80.17 13 C 80.17 12.54 80.54 12.17 81 12.17 C 81.46 12.17 81.83 12.54 81.83 13 Z M 30.74 86 C 30.74 86.41 30.41 86.74 30 86.74 C 29.59 86.74 29.26 86.41 29.26 86 C 29.26 85.59 29.59 85.26 30 85.26 C 30.41 85.26 30.74 85.59 30.74 86 Z"
            ]}
        case "Leviatán":
            return {nombre:nombre, paleta:"041321 07283B 0C4255 125471 1F7993 42BEB6 72E5D2 B2F8DD E8FFF4 549EAA 215E77", capas:[
                "2|5|1.1|0 -0.52 0 5.6 48 48|M 16 41 C 11 55 18 68 33 72 C 28 67 28 60 33 56 C 25 58 22 48 25 41 Z|1",
                "4|-1|1|0 -0.52 0 5.6 48 48|M 17 45 C 14 53 21 65 28 68 C 24 61 19 58 21 48 Z|1",
                "3|6|1.05|0 -0.5 4 5.6 24 64|M 23 62 C 19 68 22 76 29 82 C 29 75 33 69 40 66 C 34 66 29 62 34 55 C 30 55 26 58 23 62 Z|1",
                "-1|6|0.9|0 -0.5 4 5.6 24 64|M 28 77 C 26 70 27 64 31 60 M 28 70 L 34 67",
                "3|5|1.15|0 -0.52 0 5.6 48 48|M 38 20 C 50 14 51 9 50 6 C 56 7 59 11 59 16 C 64 15 66 12 67 9 C 70 15 69 20 67 23 C 72 24 76 22 79 19 C 78 28 73 32 68 34 Z|1",
                "-1|6|0.9|0 -0.52 0 5.6 48 48|M 53 10 L 55 17 M 65 15 L 62 20 M 75 24 L 69 28",
                "3|6|1.3|0 -0.52 5.2 5.6 78 68|M 73 71 C 81 62 84 54 80 38 C 87 41 92 50 89 60 L 94 55 C 93 66 87 75 76 77 Z|1",
                "5|-1|1|0 -0.52 5.2 5.6 78 68|M 77 71 C 85 61 85 55 83 44 C 92 54 86 65 77 71 Z|1",
                "-1|7|1|0 -0.52 5.2 5.6 78 68|M 79 70 C 86 61 86 55 84 49 M 80 72 C 85 70 90 64 91 61",
                "3|6|1.75|0 -0.52 0 5.6 48 48|M 30 22 C 44 8 68 14 72 31 C 78 53 50 57 56 69 C 60 77 75 71 82 59 C 86 68 75 83 61 86 C 43 90 32 77 38 62 C 43 50 58 45 53 35 C 50 28 40 29 33 37 Z|1",
                "1|-1|1|0 -0.52 0 5.6 48 48|M 43 23 C 57 13 74 28 70 41 C 68 48 60 53 56 59 C 63 45 66 29 51 28 L 43 32 Z|1",
                "4|-1|1|0 -0.52 0 5.6 48 48|M 36 23 C 51 13 66 19 69 32 C 64 25 53 22 42 29 Z|1",
                "5|1|1.05|0 -0.52 0 5.6 48 48|M 38 31 C 50 21 65 30 63 41 C 61 53 42 60 44 72 C 46 86 66 86 78 72 C 70 89 42 92 38 76 C 33 55 59 48 53 35 C 49 29 42 31 38 34 Z|1",
                "7|-1|1|0 -0.52 0 5.6 48 48|M 45 28 C 55 25 63 36 58 44 C 54 52 41 57 39 68 C 38 57 57 46 54 36 C 53 32 50 29 45 28 Z|1",
                "-1|2|1.05|0 -0.52 0 5.6 48 48|M 55 36 C 58 34 60 34 61 34 M 54 42 C 57 41 60 42 62 44 M 50 48 C 52 47 56 49 56 52 M 44 54 C 47 53 50 56 50 58 M 40 61 C 42 60 44 61 45 64 M 38 69 C 39 67 42 67 44 69 M 39 76 C 40 74 42 73 45 74 M 46 82 C 46 80 47 79 49 79 M 54 85 L 54 82 M 62 85 L 60 82",
                "-1|6|1.15|0 -0.52 0 5.6 48 48|M 42 19 C 52 14 62 20 66 24 M 47 77 C 53 83 66 80 71 76",
                "2|5|1.15|0 -0.52 2.7 5.6 62 47|M 66 38 C 72 37 78 33 81 28 C 82 36 79 41 74 45 L 80 44 C 77 52 70 54 64 55 L 67 59 C 61 60 57 60 54 58 C 60 53 63 43 66 38 Z|1",
                "4|-1|1|0 -0.52 2.7 5.6 62 47|M 62 51 C 67 41 73 42 79 34 C 76 44 67 47 62 51 Z|1",
                "-1|6|0.9|0 -0.52 2.7 5.6 62 47|M 59 55 C 65 50 70 51 74 48 M 65 46 L 75 38",
                "2|-1|1|0 -0.52 0 5.6 48 48|M 51 59 C 44 68 45 77 57 79 C 69 81 80 71 81 62 C 75 77 50 82 51 59 Z|1",
                "-1|5|1.1|0 -0.52 0 5.6 48 48|M 51 59 C 48 60 48 64 51 65 M 49 66 C 47 69 48 72 51 72 M 52 73 C 52 76 55 77 57 76 M 58 76 C 60 79 63 78 64 76 M 66 75 C 67 76 71 75 71 73",
                "7|-1|1|0 -0.52 0 5.6 48 48|M 54 59 C 51 62 52 65 54 66 C 53.5 63.5 54 61 54 59 Z M 51 69 C 51 72 53 74 55 73 C 53 72 52 71 51 69 Z M 57 74 C 59 76 61 76 62 74 C 60 74.4 59 74.4 57 74 Z M 73 71 C 77 69 78 68 79 65 Z",
                "-1|7|0.85|0 -0.52 0 5.6 48 48|M 66 31 C 64 26 60 23 56 22 M 60 43 C 63 38 59 32 56 31",
                "2|6|1.25|0 -0.52 1.35 5.6 39 30|M 17 30 C 21 22 11 17 11 7 C 18 14 25 12 29 23 L 33 32 Z|1",
                "6|-1|1|0 -0.52 1.35 5.6 39 30|M 13 12 C 18 17 23 17 24 23 L 19 25 Z|1",
                "1|7|1.2|0 -0.52 1.35 5.6 39 30|M 27 24 C 27 17 38 14 39 5 C 44 12 41 20 37 26 L 32 31 Z|1",
                "5|-1|1|0 -0.52 1.35 5.6 39 30|M 31 25 C 33 17 39 17 40 10 C 41 16 38 22 35 25 Z|1",
                "10|6|1.1|0 -0.52 1.35 5.6 39 30|M 34 29 C 41 24 48 26 55 20 C 53 29 49 32 44 34 L 52 34 C 49 42 42 44 36 44 L 40 49 C 32 51 27 48 25 44 Z|1",
                "9|-1|1|0 -0.52 1.35 5.6 39 30|M 38 32 L 50 25 L 43 32 Z M 35 40 L 48 36 L 41 41 Z|1",
                "-1|6|1|0 -0.52 1.35 5.6 39 30|M 35 34 L 48 27 M 35 39 L 46 37 M 33 42 L 36 46",
                "0|6|1.5|0 -0.52 1.35 5.6 39 30|M 7 40 C 12 33 24 33 36 36 L 38 42 L 28 52 C 16 52 9 48 7 40 Z|1",
                "4|1|1|0 -0.52 1.35 5.6 39 30|M 10 46 C 19 51 28 43 34 42 L 29 49 C 22 54 13 51 10 46 Z|1",
                "8|0|0.66|0 -0.52 1.35 5.6 39 30|M 13 41 L 18 41 C 17 43 16 45 15.5 47 Z M 22 41 L 28 39 C 28 42 27 44 24.7 46 Z|1",
                "3|6|1.65|0 -0.52 1.35 5.6 39 30|M 7 41 C 4 38 7 34 12 33 L 17 30 C 18 21 27 18 34 21 L 42 19 C 42 24 39 29 36 31 L 40 34 L 35 40 L 28 39 C 22 44 12 45 7 41 Z|1",
                "5|-1|1|0 -0.52 1.35 5.6 39 30|M 7 39 C 7 35 13 36 18 31 C 20 24 25 23 29 23 L 24 33 C 20 37 16 39 7 39 Z|1",
                "1|-1|1|0 -0.52 1.35 5.6 39 30|M 21 34 C 25 34 32 29 38 28 L 34 34 C 31 38 25 37 21 34 Z|1",
                "8|0|0.88|0 -0.52 1.35 5.6 39 30|M 22.5 33 C 27 32 30 30 35 28.5 C 33 35 27 37 22.5 33 Z|1",
                "0|-1|1|0 -0.52 1.35 5.6 39 30|M 28 31 L 30.5 30 L 29 34.6 Z|1",
                "-1|7|1.8|0 -0.52 1.35 5.6 39 30|M 20 31 C 27 31 33 25 38 24",
                "2|-1|1|0 -0.52 1.35 5.6 39 30|M 9 40 C 17 41 21 38 22 36 L 26 37 L 19 41 L 12 42 Z|1",
                "0|-1|1|0 -0.52 1.35 5.6 39 30|M 9 38 C 10 36 13 35 15 36 L 13 38 Z|1",
                "-1|6|1.15|0 -0.52 1.35 5.6 39 30|M 18 38 L 20 37 M 30 37 L 34 36",
                "-1|8|1.1|0 -0.52 1.35 5.6 39 30|M 20 28 L 23 25 M 15.5 15 L 20 19 M 38 12 L 35 17",
                "7|3|0.55|0 -0.52 1.35 5.6 39 30|M 24 28 L 27 23 L 33 23 L 28 26 Z|1",
                "7|0|0.45|0 -0.52 1.35 5.6 39 30|M 18 48 L 20 45 L 21 47 Z|1",
                "-1|7|1|0 -0.52 1.35 5.6 39 30|M 12 48 C 17 50 22 48 25 47",
                "-1|7|1|0.55 -0.52 1.3 5.6 13 39|M 15.5 39 C 4 40 1 52 9 55 C 14 57 15 52 12 52",
                "8|-1|1|0 0.2 0 3.8 75 15 0.22 0.22|M 75 13 C 74 15 73 15 72 15 C 73 15 74 16 75 18 C 75 16 76 15 78 15 C 76 15 75 15 75 13 Z",
                "7|-1|1|0 0.6 3 5.3 82 11 0.17 0.17|M 82 6 C 82 10 83 11 87 11 C 83 12 82 13 82 17 C 81 13 80 12 76 11 C 80 11 81 10 82 6 Z",
                "6|-1|1|0 -1.2 0 4.7 89 22|M 87.25 22 C 87.25 19.6725 90.75 19.6725 90.75 22 C 90.75 24.3275 87.25 24.3275 87.25 22 Z",
                "6|-1|1|0 -0.6 0 4 89 6|M 88.14 6 C 88.14 4.856199999999999 89.86 4.856199999999999 89.86 6 C 89.86 7.143800000000001 88.14 7.143800000000001 88.14 6 Z"
            ]}
        case "Estrella Rota":
            return {nombre:nombre, paleta:"1E1239 49266C 793AA0 A963D0 EE86CF FFADC7 FFD68F FFF8CA FFFFF7 99A8FF", capas:[
                "-1|2|1.1|0 0 0 0 0 0|M 71.78 19.66 L 75.82 23.6 L 79.21 28.12 L 81.87 33.1 L 83.74 38.42 L 84.78 43.97 L 84.96 49.61 L 84.29 55.22 L 82.77 60.65 M 35.35 82.77 L 30.12 80.39 L 25.32 77.24 L 21.07 73.38 L 17.47 68.9 L 14.6 63.93 L 12.54 58.57 L 11.33 52.96 L 11.01 47.23 L 11.57 41.51 L 13.02 35.95",
                "-1|3|0.8|0 0 0 0 0 0|M 84.25 64.9 L 81.26 70.22 L 77.49 75.02 L 73.04 79.2 L 68 82.64 M 8.39 42.43 L 9.49 37.2 L 11.27 32.16 L 13.71 27.4 L 16.77 23.01 L 20.38 19.07 L 24.49 15.64",
                "3|6|1.6|-0.65 0.4 -1.4 6.8 46 48|M 46 6 L 49 23 L 43 35 L 51 40 L 38 54 L 36 68 L 19 81 L 25 54 L 5 35 L 33 32 Z|1",
                "2|-1|1|-0.65 0.4 -1.4 6.8 46 48|M 46 8 L 43 35 L 32 33 Z M 7 36 L 41 38 L 26 55 Z M 21 78 L 38 54 L 36 68 Z",
                "5|-1|1|-0.65 0.4 -1.4 6.8 46 48|M 6 35 L 32 32 L 43 35 L 39 41 Z M 33 32 L 46 7 L 38 31 Z",
                "1|-1|1|-0.65 0.4 -1.4 6.8 46 48|M 25 54 L 39 42 L 20 79 Z",
                "3|7|1.5|0.65 -0.4 1.4 6.8 50 48|M 51 8 L 63 32 L 91 35 L 70 54 L 76 81 L 54 67 L 49 54 L 59 42 L 50 35 L 55 23 Z|1",
                "2|-1|1|0.65 -0.4 1.4 6.8 50 48|M 59 42 L 90 35 L 70 54 L 63 58 Z M 54 67 L 62 58 L 76 81 Z",
                "5|-1|1|0.65 -0.4 1.4 6.8 50 48|M 63 32 L 91 35 L 59 42 L 50 35 L 55 23 L 52 12 Z",
                "1|-1|1|0.65 -0.4 1.4 6.8 50 48|M 70 54 L 75 79 L 62 58 Z",
                "-1|4|1.15|0.65 -0.4 1.4 6.8 50 48|M 62 34 L 59 42 L 62 58 L 54 66 M 64 57 L 70 54",
                "6|-1|1|0 0 0 0 0 0|M 50 14 L 49 26 L 45 35 L 54 40 L 40 55 L 38 68 L 48 55 L 48 51 L 58 41 L 48 34 L 53 23 Z",
                "-1|8|1.95|0 0 0 0 0 0|M 49 22 L 46 35 L 56 41 L 45 51 L 41 61",
                "3|6|1.45|0 1 0.65 4.6 49 75|M 47 68 L 58 74 L 61 85 L 49 91 L 37 79 Z|1",
                "5|-1|1|0 1 0.65 4.6 49 75|M 47 68 L 58 74 L 52 81 L 38 79 Z",
                "-1|7|0.94|0 0 0 0 0 0|M 11 36 L 32 34 M 21 76 L 26 60 M 65 34 L 83 36 M 71 63 L 74 77",
                "3|5|0.93|0.6 -1.1 9 5 13 55|M 9 54 L 15 51 L 17 56 L 12 59 Z",
                "-1|6|0.83|0.6 -1.1 9 5 13 55|M 9 54 L 17 56",
                "3|5|0.93|0.6 -1.1 9 4.2 25 18|M 21.8 17 L 27 14.8 L 28.2 19 L 24 21.2 Z",
                "-1|6|0.83|0.6 -1.1 9 4.2 25 18|M 21.8 17 L 28.2 19",
                "3|5|0.93|0.6 -1.1 9 5.2 76 18|M 71.8 17 L 78 13.8 L 80.2 19 L 75 22.2 Z",
                "-1|6|0.83|0.6 -1.1 9 5.2 76 18|M 71.8 17 L 80.2 19",
                "3|5|0.93|0.6 -1.1 9 4.7 85 61|M 81.3 60 L 87 57.3 L 88.7 62 L 84 64.7 Z",
                "-1|6|0.83|0.6 -1.1 9 4.7 85 61|M 81.3 60 L 88.7 62",
                "3|5|0.93|0.6 -1.1 9 3.2 64 9|M 61.8 8 L 66 6.8 L 66.2 10 L 63 11.2 Z",
                "-1|6|0.83|0.6 -1.1 9 3.2 64 9|M 61.8 8 L 66.2 10",
                "3|5|0.93|0.6 -1.1 9 3.2 33 85|M 30.8 84 L 35 82.8 L 35.2 86 L 32 87.2 Z",
                "-1|6|0.83|0.6 -1.1 9 3.2 33 85|M 30.8 84 L 35.2 86",
                "8|-1|1|0 0 0 3.8 46 48 0.23 0.23|M 46 42.4 C 46.67 46.71 47.01 47.33 50.59 48 C 47.01 48.67 46.67 49.29 46 53.6 C 45.33 49.29 44.99 48.67 41.41 48 C 44.99 47.33 45.33 46.71 46 42.4 Z",
                "8|-1|1|0 0 0 4.43 32 33 0.23 0.23|M 32 29.4 C 32.43 32.17 32.65 32.57 34.95 33 C 32.65 33.43 32.43 33.83 32 36.6 C 31.57 33.83 31.35 33.43 29.05 33 C 31.35 32.57 31.57 32.17 32 29.4 Z",
                "8|-1|1|0 0 0 5.06 71 57 0.23 0.23|M 71 53.6 C 71.41 56.22 71.61 56.59 73.79 57 C 71.61 57.41 71.41 57.78 71 60.4 C 70.59 57.78 70.39 57.41 68.21 57 C 70.39 56.59 70.59 56.22 71 53.6 Z",
                "8|-1|1|0 0 0 5.69 82 24 0.23 0.23|M 82 22 C 82.24 23.54 82.36 23.76 83.64 24 C 82.36 24.24 82.24 24.46 82 26 C 81.76 24.46 81.64 24.24 80.36 24 C 81.64 23.76 81.76 23.54 82 22 Z",
                "8|-1|1|0 0 0 6.32 9 23 0.23 0.23|M 9 20.3 C 9.32 22.38 9.49 22.68 11.21 23 C 9.49 23.32 9.32 23.62 9 25.7 C 8.68 23.62 8.51 23.32 6.79 23 C 8.51 22.68 8.68 22.38 9 20.3 Z",
                "8|-1|1|0 0 0 6.95 52 76 0.23 0.23|M 52 72.9 C 52.37 75.29 52.56 75.63 54.54 76 C 52.56 76.37 52.37 76.71 52 79.1 C 51.63 76.71 51.44 76.37 49.46 76 C 51.44 75.63 51.63 75.29 52 72.9 Z"
            ]}
        case "Pergamino":
            return {nombre:nombre, paleta:"5E3526 995937 C08A51 E4BB7D FBE4B2 FFF6DA AB3B30", capas:[
                "3|0|1.7|0 -0.8 0 6 48 48|M 18 20 C 18 10 28 11 32 12 L 75 12 C 87 12 87 27 78 27 L 63 27 L 61 71 C 62 78 55 83 49 83 L 17 83 C 6 83 7 68 15 68 L 18 68 Z|1",
                "4|1|1.2|0 -0.8 0 6 48 48|M 29 13 L 74 13 C 66 15 70 52 65 71 C 63 80 59 83 52 83 L 15 83 C 24 82 24 75 23 68 L 26 23 C 26 16 24 14 21 14 Z|1",
                "2|1|1|0 -0.8 0 6 48 48|M 11 76 C 11 69 20 68 20 76 C 20 78 17 81 15 81 L 49 81 C 56 81 57 74 53 71 L 18 69 Z|1",
                "-1|1|1.7|0 -0.8 0 6 48 48|M 33 27 L 60 27 M 32 33 L 53 33 M 32 39 L 58 39 M 31 45 L 46 45 M 30 55 C 35 46 32 65 40 54 L 47 54",
                "6|0|1.1|0 -0.8 0 6 48 48|M 55 60 L 49 79 L 56 75 L 60 82 L 65 60 Z M 64 62 L 68 80 L 72 73 L 79 74 L 70 57 Z|1",
                "6|0|1.2|0 -0.8 0 6 48 48|M 75 54 C 75 60.63 69.63 66 63 66 C 56.37 66 51 60.63 51 54 C 51 47.37 56.37 42 63 42 C 69.63 42 75 47.37 75 54 Z|1",
                "-1|3|1.3|0 -0.8 0 6 48 48|M 71.5 54 C 71.5 58.69 67.69 62.5 63 62.5 C 58.31 62.5 54.5 58.69 54.5 54 C 54.5 49.31 58.31 45.5 63 45.5 C 67.69 45.5 71.5 49.31 71.5 54 Z",
                "5|-1|1|0 -0.8 0 6 48 48|M 63 47.75 C 63.5 52.25 64.2 53.25 68 54 C 64.35 54.63 63.5 55.69 63 60.25 C 62.5 55.69 61.65 54.63 58 54 C 61.65 53.38 62.5 52.31 63 47.75 Z",
                "5|-1|1|0 0 7 3.8 57 46 0.25 0.25|M 57 43 C 57.24 45.16 57.58 45.64 59.4 46 C 57.65 46.3 57.24 46.81 57 49 C 56.76 46.81 56.35 46.3 54.6 46 C 56.35 45.7 56.76 45.19 57 43 Z"
            ]}
        case "Limón":
            return {nombre:nombre, paleta:"604214 9A6916 E6A309 FFDA29 FFF09C FFFCE3 207342 80B63A", capas:[
                "6|0|0.92|0 -0.8 0 6 48 48|M 56 29 C 50.97 16.51 65.55 6.78 78.36 12.15 C 79.06 26.65 67.55 36.57 56 29 Z|1",
                "-1|7|1.15|0 -0.8 0 6 48 48|M 55.07 29.7 C 62.19 25.59 65.98 18.98 73.7 15.66 M 61.59 24.79 L 70.19 24.57 M 66.25 21.28 L 66.97 14.48",
                "7|6|0.92|0 -0.8 0 6 48 48|M 55 30 C 44.59 36.06 35.25 25.09 39.02 13.46 C 51.45 10.78 60.75 19.12 55 30 Z|1",
                "-1|5|1.15|0 -0.8 0 6 48 48|M 55.67 30.69 C 51.65 25.24 45.72 22.98 42.35 16.9 M 51.01 25.86 L 50.25 18.6 M 47.68 22.42 L 41.78 22.79",
                "3|0|1.8|0 -0.8 0 6 48 48|M 11 64 C 13 43 29 24 49 25 C 56 26 58 20 63 24 C 68 28 63 31 65 37 C 72 56 49 77 26 76 C 21 75 20 80 14 78 C 7 76 10 70 11 64 Z|1",
                "-1|4|4|0 -0.8 0 6 48 48|M 18 56 C 20 42 35 30 46 31",
                "-1|2|2.2|0 -0.8 0 6 48 48|M 23 70 C 35 71 45 65 51 59",
                "2|0|1.55|0 -0.8 0 6 48 48|M 86 60 C 86 72.15 76.15 82 64 82 C 51.85 82 42 72.15 42 60 C 42 47.85 51.85 38 64 38 C 76.15 38 86 47.85 86 60 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 83.5 60 C 83.5 70.77 74.77 79.5 64 79.5 C 53.23 79.5 44.5 70.77 44.5 60 C 44.5 49.23 53.23 40.5 64 40.5 C 74.77 40.5 83.5 49.23 83.5 60 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 64 57 L 58 44 C 61 42 67 42 70 44 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 66.12 57.88 L 71.07 44.44 C 74.61 45.15 78.85 49.39 79.56 52.93 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 67 60 L 80 54 C 82 57 82 63 80 66 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 66.12 62.12 L 79.56 67.07 C 78.85 70.61 74.61 74.85 71.07 75.56 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 64 63 L 70 76 C 67 78 61 78 58 76 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 61.88 62.12 L 56.93 75.56 C 53.39 74.85 49.15 70.61 48.44 67.07 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 61 60 L 48 66 C 46 63 46 57 48 54 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 61.88 57.88 L 48.44 52.93 C 49.15 49.39 53.39 45.15 56.93 44.44 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 67 60 C 67 61.66 65.66 63 64 63 C 62.34 63 61 61.66 61 60 C 61 58.34 62.34 57 64 57 C 65.66 57 67 58.34 67 60 Z|1",
                "5|-1|1|0 0 7 3.8 37 38 0.25 0.25|M 37 34.25 C 37.3 36.95 37.72 37.55 40 38 C 37.81 38.38 37.3 39.01 37 41.75 C 36.7 39.01 36.19 38.38 34 38 C 36.19 37.63 36.7 36.99 37 34.25 Z",
                "5|-1|1|0 0 7 3.8 77 51 0.25 0.25|M 77 48.5 C 77.2 50.3 77.48 50.7 79 51 C 77.54 51.25 77.2 51.67 77 53.5 C 76.8 51.67 76.46 51.25 75 51 C 76.46 50.75 76.8 50.33 77 48.5 Z"
            ]}
        case "Porcelana":
            return {nombre:nombre, paleta:"132F64 255098 5995C8 9ECEEF D6EAF8 FFFFFF C78B47", capas:[
                "5|0|1.85|0 -0.8 0 6 48 48|M 32 13 C 43 18 53 18 64 13 C 49 33 78 37 78 57 C 78 69 64 77 61 82 L 35 82 C 32 77 18 69 18 57 C 18 37 47 33 32 13 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 62 15 C 50 33 76 41 76 57 C 76 68 65 74 60 80 L 48 80 C 78 57 52 42 52 19 Z|1",
                "2|0|1.6|0 -0.8 0 6 48 48|M 64 13 C 64 14.66 56.84 16 48 16 C 39.16 16 32 14.66 32 13 C 32 11.34 39.16 10 48 10 C 56.84 10 64 11.34 64 13 Z|1",
                "-1|1|2.7|0 -0.8 0 6 48 48|M 38 24 C 42 26 54 26 58 24 M 29 38 C 36 42 60 42 67 38 M 29 74 C 41 77 55 77 67 74 M 35 82 L 61 82",
                "-1|6|1.1|0 -0.8 0 6 48 48|M 32 35 C 41 38 55 38 64 35 M 26 70 C 41 74 55 74 70 70",
                "-1|0|1.6|0 -0.8 0 6 48 48|M 32 70 C 40 61 48 57 61 52",
                "1|1|1|0 -0.8 0 6 48 48|M 43 54 C 38.6 52.17 38.2 47.58 43 43 C 47.8 47.58 47.4 52.17 43 54 Z|1",
                "1|1|1|0 -0.8 0 6 48 48|M 43 54 C 43.38 49.25 47.62 47.45 53.46 50.6 C 50.59 56.58 46.1 57.62 43 54 Z|1",
                "1|1|1|0 -0.8 0 6 48 48|M 43 54 C 47.64 52.9 50.65 56.37 49.47 62.9 C 42.89 62.01 40.52 58.07 43 54 Z|1",
                "1|1|1|0 -0.8 0 6 48 48|M 43 54 C 45.48 58.07 43.11 62.01 36.53 62.9 C 35.35 56.37 38.36 52.9 43 54 Z|1",
                "1|1|1|0 -0.8 0 6 48 48|M 43 54 C 39.9 57.62 35.41 56.58 32.54 50.6 C 38.38 47.45 42.62 49.25 43 54 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 46 54 C 46 55.66 44.66 57 43 57 C 41.34 57 40 55.66 40 54 C 40 52.34 41.34 51 43 51 C 44.66 51 46 52.34 46 54 Z|1",
                "2|0|0.92|0 -0.8 0 6 48 48|M 52 59 C 55.54 54.75 64.21 58.34 66.1 64.13 C 60.34 67.14 52.57 64.74 52 59 Z|1",
                "-1|5|1.15|0 -0.8 0 6 48 48|M 51.41 58.79 C 55.39 60.66 59.32 60.81 63.16 63.06 M 55.52 60.28 L 58.36 63.44 M 58.46 61.35 L 61.49 60.33",
                "5|-1|1|0 0 7 3.8 68 46 0.25 0.25|M 68 42.25 C 68.3 44.95 68.72 45.55 71 46 C 68.81 46.38 68.3 47.01 68 49.75 C 67.7 47.01 67.19 46.38 65 46 C 67.19 45.63 67.7 44.99 68 42.25 Z"
            ]}
        case "Escarcha":
            return {nombre:nombre, paleta:"274D68 468DA2 83C9D7 BAEAF1 EAFFFF 74A6CC", capas:[
                "2|0|1.05|0 -0.8 4 8 48 48|M 48 7 L 52 16 L 50 26 L 60 19 L 60 25 L 51 34 L 51 44 L 45 44 L 45 34 L 36 25 L 36 19 L 46 26 L 44 16 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 48 9 L 48 43 L 46 32 L 38 23 L 47 28 L 46 16 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 48 15 L 48 37 M 52 30 L 57 25",
                "3|0|1.05|0 -0.8 4 8 48 48|M 83.51 27.5 L 77.71 35.46 L 68.05 38.73 L 79.11 43.89 L 73.92 46.89 L 61.62 43.6 L 52.96 48.6 L 49.96 43.4 L 58.62 38.4 L 61.92 26.11 L 67.11 23.11 L 66.05 35.27 L 73.71 28.54 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 81.77 28.5 L 52.33 45.5 L 60.86 38.27 L 64.65 26.84 L 64.82 37.13 L 74.71 30.27 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 76.58 31.5 L 57.53 42.5 M 65.59 42.46 L 72.42 44.29",
                "2|0|1.05|0 -0.8 4 8 48 48|M 83.51 68.5 L 73.71 67.46 L 66.05 60.73 L 67.11 72.89 L 61.92 69.89 L 58.62 57.6 L 49.96 52.6 L 52.96 47.4 L 61.62 52.4 L 73.92 49.11 L 79.11 52.11 L 68.05 57.27 L 77.71 60.54 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 81.77 67.5 L 52.33 50.5 L 62.86 54.27 L 74.65 51.84 L 65.82 57.13 L 76.71 62.27 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 76.58 64.5 L 57.53 53.5 M 61.59 60.46 L 63.42 67.29",
                "3|0|1.05|0 -0.8 4 8 48 48|M 48 89 L 44 80 L 46 70 L 36 77 L 36 71 L 45 62 L 45 52 L 51 52 L 51 62 L 60 71 L 60 77 L 50 70 L 52 80 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 48 87 L 48 53 L 50 64 L 58 73 L 49 68 L 50 80 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 48 81 L 48 59 M 44 66 L 39 71",
                "2|0|1.05|0 -0.8 4 8 48 48|M 12.49 68.5 L 18.29 60.54 L 27.95 57.27 L 16.89 52.11 L 22.08 49.11 L 34.38 52.4 L 43.04 47.4 L 46.04 52.6 L 37.38 57.6 L 34.08 69.89 L 28.89 72.89 L 29.95 60.73 L 22.29 67.46 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 14.23 67.5 L 43.67 50.5 L 35.14 57.73 L 31.35 69.16 L 31.18 58.87 L 21.29 65.73 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 19.42 64.5 L 38.47 53.5 M 30.41 53.54 L 23.58 51.71",
                "3|0|1.05|0 -0.8 4 8 48 48|M 12.49 27.5 L 22.29 28.54 L 29.95 35.27 L 28.89 23.11 L 34.08 26.11 L 37.38 38.4 L 46.04 43.4 L 43.04 48.6 L 34.38 43.6 L 22.08 46.89 L 16.89 43.89 L 27.95 38.73 L 18.29 35.46 Z|1",
                "4|-1|1|0 -0.8 4 8 48 48|M 14.23 28.5 L 43.67 45.5 L 33.14 41.73 L 21.35 44.16 L 30.18 38.87 L 19.29 33.73 Z",
                "-1|1|0.9|0 -0.8 4 8 48 48|M 19.42 31.5 L 38.47 42.5 M 34.41 35.54 L 32.58 28.71",
                "5|0|1|0 -0.8 4 8 48 48|M 48 34 L 60 41 L 60 55 L 48 62 L 36 55 L 36 41 Z|1",
                "4|1|0.8|0 -0.8 4 8 48 48|M 48 37 L 57 43 L 48 49 L 39 43 Z|1",
                "2|1|0.8|0 -0.8 4 8 48 48|M 48 49 L 57 43 L 57 53 L 48 59 Z|1",
                "-1|4|1|0 -0.8 4 8 48 48|M 39 45 L 39 53 L 47 58",
                "1|-1|1|0 -1 4 4 48 48|M 18 15 L 18.66 17.34 L 21 18 L 18.66 18.66 L 18 21 L 17.34 18.66 L 15 18 L 17.34 17.34 Z M 79 68.5 L 79.77 71.23 L 82.5 72 L 79.77 72.77 L 79 75.5 L 78.23 72.77 L 75.5 72 L 78.23 71.23 Z M 15 58.3 L 15.59 60.41 L 17.7 61 L 15.59 61.59 L 15 63.7 L 14.41 61.59 L 12.3 61 L 14.41 60.41 Z"
            ]}
        case "Malva":
            return {nombre:nombre, paleta:"462A59 73518B 9C79C1 C6A6D8 F8D9EE FFF3D1 528073", capas:[
                "3|0|2|0 -0.8 0 6 48 48|M 22 42 L 46 17 L 74 44 L 74 77 L 22 77 Z|1",
                "1|0|1.5|0 -0.8 0 6 48 48|M 60 34 L 60 16 L 70 16 L 70 43 Z|1",
                "-1|0|9|0 -0.8 0 6 48 48|M 12 45 L 46 14 L 83 45",
                "-1|2|5|0 -0.8 0 6 48 48|M 12 45 L 46 14 L 83 45",
                "5|0|1.4|0 -0.8 0 6 48 48|M 53 36 C 53 39.87 49.87 43 46 43 C 42.13 43 39 39.87 39 36 C 39 32.13 42.13 29 46 29 C 49.87 29 53 32.13 53 36 Z|1",
                "-1|1|1.5|0 -0.8 0 6 48 48|M 39 36 L 53 36 M 46 29 L 46 43",
                "1|0|1.5|0 -0.8 0 6 48 48|M 34 77 L 34 58 C 34 46 53 46 53 58 L 53 77 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 49.65 64 C 49.65 64.91 48.91 65.65 48 65.65 C 47.09 65.65 46.35 64.91 46.35 64 C 46.35 63.09 47.09 62.35 48 62.35 C 48.91 62.35 49.65 63.09 49.65 64 Z|1",
                "5|0|1.3|0 -0.8 0 6 48 48|M 58 49 L 69 49 L 69 61 L 58 61 Z|1",
                "-1|1|1.2|0 -0.8 0 6 48 48|M 63 49 L 63 61 M 58 55 L 69 55",
                "-1|0|3|0 -0.8 0 6 48 48|M 14 79 L 83 79",
                "-1|2|1.6|0 0 0 0 48 48|M 38 83 L 51 83 M 41 87 L 56 87",
                "6|0|0.92|0 -0.8 0 6 48 48|M 18 78 C 12.62 78.56 10.18 71.45 13.5 66.87 C 19.27 68.32 22.07 74.2 18 78 Z|1",
                "-1|3|1.15|0 -0.8 0 6 48 48|M 18.19 78.46 C 17.25 75.07 15.01 72.74 14.44 69.19 M 16.88 75.22 L 17.61 71.69 M 15.94 72.9 L 13.34 71.8",
                "4|1|1|0 -0.8 0 6 48 48|M 18 66 C 15.8 65.17 15.6 63.08 18 61 C 20.4 63.08 20.2 65.17 18 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 18 66 C 18.11 63.65 20.03 62.82 22.76 64.45 C 21.52 67.38 19.47 67.83 18 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 18 66 C 20.27 65.38 21.66 66.95 20.94 70.05 C 17.77 69.77 16.71 67.97 18 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 18 66 C 19.29 67.97 18.23 69.77 15.06 70.05 C 14.34 66.95 15.73 65.38 18 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 18 66 C 16.53 67.83 14.48 67.38 13.24 64.45 C 15.97 62.82 17.89 63.65 18 66 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 19.5 66 C 19.5 66.83 18.83 67.5 18 67.5 C 17.17 67.5 16.5 66.83 16.5 66 C 16.5 65.17 17.17 64.5 18 64.5 C 18.83 64.5 19.5 65.17 19.5 66 Z|1",
                "6|0|0.92|0 -0.8 0 6 48 48|M 26 78 C 20.62 78.56 18.18 71.45 21.5 66.87 C 27.27 68.32 30.07 74.2 26 78 Z|1",
                "-1|3|1.15|0 -0.8 0 6 48 48|M 26.19 78.46 C 25.25 75.07 23.01 72.74 22.44 69.19 M 24.88 75.22 L 25.61 71.69 M 23.94 72.9 L 21.34 71.8",
                "4|1|1|0 -0.8 0 6 48 48|M 26 66 C 23.8 65.17 23.6 63.08 26 61 C 28.4 63.08 28.2 65.17 26 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 26 66 C 26.11 63.65 28.03 62.82 30.76 64.45 C 29.52 67.38 27.47 67.83 26 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 26 66 C 28.27 65.38 29.66 66.95 28.94 70.05 C 25.77 69.77 24.71 67.97 26 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 26 66 C 27.29 67.97 26.23 69.77 23.06 70.05 C 22.34 66.95 23.73 65.38 26 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 26 66 C 24.53 67.83 22.48 67.38 21.24 64.45 C 23.97 62.82 25.89 63.65 26 66 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 27.5 66 C 27.5 66.83 26.83 67.5 26 67.5 C 25.17 67.5 24.5 66.83 24.5 66 C 24.5 65.17 25.17 64.5 26 64.5 C 26.83 64.5 27.5 65.17 27.5 66 Z|1",
                "6|0|0.92|0 -0.8 0 6 48 48|M 63 78 C 58.74 74.66 61.92 67.86 67.5 66.87 C 70.63 71.92 68.57 78.09 63 78 Z|1",
                "-1|3|1.15|0 -0.8 0 6 48 48|M 62.81 78.46 C 64.49 75.37 64.51 72.14 66.56 69.19 M 64.12 75.22 L 67.1 73.19 M 65.06 72.9 L 63.96 70.3",
                "4|1|1|0 -0.8 0 6 48 48|M 63 70 C 60.8 69.17 60.6 67.08 63 65 C 65.4 67.08 65.2 69.17 63 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 63 70 C 63.11 67.65 65.03 66.82 67.76 68.45 C 66.52 71.38 64.47 71.83 63 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 63 70 C 65.27 69.38 66.66 70.95 65.94 74.05 C 62.77 73.77 61.71 71.97 63 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 63 70 C 64.29 71.97 63.23 73.77 60.06 74.05 C 59.34 70.95 60.73 69.38 63 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 63 70 C 61.53 71.83 59.48 71.38 58.24 68.45 C 60.97 66.82 62.89 67.65 63 70 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 64.5 70 C 64.5 70.83 63.83 71.5 63 71.5 C 62.17 71.5 61.5 70.83 61.5 70 C 61.5 69.17 62.17 68.5 63 68.5 C 63.83 68.5 64.5 69.17 64.5 70 Z|1",
                "6|0|0.92|0 -0.8 0 6 48 48|M 74 78 C 69.74 74.66 72.92 67.86 78.5 66.87 C 81.63 71.92 79.57 78.09 74 78 Z|1",
                "-1|3|1.15|0 -0.8 0 6 48 48|M 73.81 78.46 C 75.49 75.37 75.51 72.14 77.56 69.19 M 75.12 75.22 L 78.1 73.19 M 76.06 72.9 L 74.96 70.3",
                "4|1|1|0 -0.8 0 6 48 48|M 74 66 C 71.8 65.17 71.6 63.08 74 61 C 76.4 63.08 76.2 65.17 74 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 74 66 C 74.11 63.65 76.03 62.82 78.76 64.45 C 77.52 67.38 75.47 67.83 74 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 74 66 C 76.27 65.38 77.66 66.95 76.94 70.05 C 73.77 69.77 72.71 67.97 74 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 74 66 C 75.29 67.97 74.23 69.77 71.06 70.05 C 70.34 66.95 71.73 65.38 74 66 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 74 66 C 72.53 67.83 70.48 67.38 69.24 64.45 C 71.97 62.82 73.89 63.65 74 66 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 75.5 66 C 75.5 66.83 74.83 67.5 74 67.5 C 73.17 67.5 72.5 66.83 72.5 66 C 72.5 65.17 73.17 64.5 74 64.5 C 74.83 64.5 75.5 65.17 75.5 66 Z|1",
                "6|0|0.92|0 -0.8 0 6 48 48|M 81 78 C 76.74 74.66 79.92 67.86 85.5 66.87 C 88.63 71.92 86.57 78.09 81 78 Z|1",
                "-1|3|1.15|0 -0.8 0 6 48 48|M 80.81 78.46 C 82.49 75.37 82.51 72.14 84.56 69.19 M 82.12 75.22 L 85.1 73.19 M 83.06 72.9 L 81.96 70.3",
                "4|1|1|0 -0.8 0 6 48 48|M 81 70 C 78.8 69.17 78.6 67.08 81 65 C 83.4 67.08 83.2 69.17 81 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 81 70 C 81.11 67.65 83.03 66.82 85.76 68.45 C 84.52 71.38 82.47 71.83 81 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 81 70 C 83.27 69.38 84.66 70.95 83.94 74.05 C 80.77 73.77 79.71 71.97 81 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 81 70 C 82.29 71.97 81.23 73.77 78.06 74.05 C 77.34 70.95 78.73 69.38 81 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 81 70 C 79.53 71.83 77.48 71.38 76.24 68.45 C 78.97 66.82 80.89 67.65 81 70 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 82.5 70 C 82.5 70.83 81.83 71.5 81 71.5 C 80.17 71.5 79.5 70.83 79.5 70 C 79.5 69.17 80.17 68.5 81 68.5 C 81.83 68.5 82.5 69.17 82.5 70 Z|1",
                "-1|2|1.8|1 0 3 4 65 11|M 65 11 C 61 4 77 10 76 3"
            ]}
        case "Nácar":
            return {nombre:nombre, paleta:"704667 A86986 DC9EA5 F4C7BB FFE9D3 FFFBFA 95C2DB C5ABE7", capas:[
                "2|0|1.7|0 -0.8 0 6 48 48|M 48 75 C 29 73 6 55 9 40 C 9 34 12 31 17 30 C 18 22 24 18 32 20 C 39 9 57 9 64 20 C 72 18 78 22 79 30 C 84 31 87 34 87 40 C 90 55 67 73 48 75 Z|1",
                "7|1|1|0 -0.8 0 6 48 48|M 48 70 C 36.74 74.49 21.57 65.71 12.78 47.13 C 33.33 47.6 47.52 57.88 48 70 Z|1",
                "3|1|1|0 -0.8 0 6 48 48|M 48 70 C 35.48 70.05 22.97 55.5 19.68 33.75 C 39.99 42.21 51.08 57.86 48 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 48 70 C 35.93 65.34 28.29 45.94 31.72 22.72 C 48.72 38.91 54.65 58.9 48 70 Z|1",
                "5|1|1|0 -0.8 0 6 48 48|M 48 70 C 38.1 61 37.2 38.5 48 16 C 58.8 38.5 57.9 61 48 70 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 48 70 C 41.35 58.9 47.28 38.91 64.28 22.72 C 67.71 45.94 60.07 65.34 48 70 Z|1",
                "3|1|1|0 -0.8 0 6 48 48|M 48 70 C 44.92 57.86 56.01 42.21 76.32 33.75 C 73.03 55.5 60.52 70.05 48 70 Z|1",
                "7|1|1|0 -0.8 0 6 48 48|M 48 70 C 48.48 57.88 62.67 47.6 83.22 47.13 C 74.43 65.71 59.26 74.49 48 70 Z|1",
                "7|0|1.6|0 -0.8 0 6 48 48|M 10 52 C 31 65 65 65 86 52 C 83 74 58 83 48 83 C 38 83 13 74 10 52 Z|1",
                "4|1|1|0 -0.8 0 6 48 48|M 13 54 C 24 48 72 48 83 54 C 69 76 27 76 13 54 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 69 60 C 69 62.76 59.6 65 48 65 C 36.4 65 27 62.76 27 60 C 27 57.24 36.4 55 48 55 C 59.6 55 69 57.24 69 60 Z|1",
                "6|0|1.1|0 -0.8 0 6 48 48|M 62 50 C 62 57.73 55.73 64 48 64 C 40.27 64 34 57.73 34 50 C 34 42.27 40.27 36 48 36 C 55.73 36 62 42.27 62 50 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 57.8 48 C 57.8 54.3 52.52 59.4 46 59.4 C 39.48 59.4 34.2 54.3 34.2 48 C 34.2 41.7 39.48 36.6 46 36.6 C 52.52 36.6 57.8 41.7 57.8 48 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 47 44 C 47 46.1 45.21 47.8 43 47.8 C 40.79 47.8 39 46.1 39 44 C 39 41.9 40.79 40.2 43 40.2 C 45.21 40.2 47 41.9 47 44 Z|1",
                "-1|5|1.7|0 -0.8 0 6 48 48|M 57 49 C 58 54 53 59 48 59 M 21 65 C 37 77 59 77 75 65",
                "5|-1|1|0 0 7 3.8 60 38 0.25 0.25|M 60 31.75 C 60.5 36.25 61.2 37.25 65 38 C 61.35 38.63 60.5 39.69 60 44.25 C 59.5 39.69 58.65 38.63 55 38 C 58.65 37.38 59.5 36.31 60 31.75 Z"
            ]}
        case "Faro de Sal":
            return {nombre:nombre, paleta:"101E39 255876 388AA8 80D5D5 F2FFEA FFA55D CF553F", capas:[
                "1|-1|1|0 -0.8 0 6 48 48|M 43 27 L 6 16 L 6 38 L 43 31 Z M 53 27 L 90 16 L 90 38 L 53 31 Z",
                "3|-1|1|0 -0.8 0 6 48 48|M 43 28 L 8 22 L 8 32 L 43 30 Z M 53 28 L 88 22 L 88 32 L 53 30 Z",
                "4|0|1.5|0 -0.8 0 6 48 48|M 39 36 L 57 36 L 65 74 L 31 74 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 38 42 L 58 42 L 60 52 L 36 52 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 34 62 L 62 62 L 64 71 L 32 71 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 53 37 L 57 37 L 65 74 L 58 74 Z|1",
                "-1|0|4|0 -0.8 0 6 48 48|M 48 56 L 48 59 M 32 36 L 64 36",
                "5|0|1.6|0 -0.8 0 6 48 48|M 37 34 L 37 22 L 59 22 L 59 34 Z|1",
                "-1|4|2.4|0 -0.8 0 6 48 48|M 42 25 L 42 31 M 53 25 L 53 31",
                "6|4|1.3|0 -0.8 0 6 48 48|M 32 22 L 48 11 L 64 22 Z|1",
                "-1|4|1.75|0 -0.8 0 6 48 48|M 48 7 L 48 11",
                "1|3|1.4|0 -0.8 0 6 48 48|M 13 76 L 27 67 L 42 73 L 62 68 L 83 77 Z|1",
                "-1|3|1.4|0 0 0 0 48 48|M 14 79 C 31 78 65 80 82 79 M 27.6 83 L 51.4 83 M 56.84 83 L 68.4 83 M 37.8 87 L 58.2 87",
                "4|-1|1|0 0 7 3.8 48 28 0.25 0.25|M 48 21.75 C 48.5 26.25 49.2 27.25 53 28 C 49.35 28.63 48.5 29.69 48 34.25 C 47.5 29.69 46.65 28.63 43 28 C 46.65 27.38 47.5 26.31 48 21.75 Z"
            ]}
        case "Estación Niebla":
            return {nombre:nombre, paleta:"0D1A36 273B57 42658A 84ADCD C3DAEE FFF1B2 D38B4A", capas:[
                "-1|3|1.45|2.8 0 0 6 48 48|M 6 39 L 18 39 M 10 46 L 24 46 M 74 29 L 89 29 M 76 36 L 84 36 M 8 58 L 23 58 M 72 53 L 88 53",
                "-1|4|2|0 -0.8 0 6 48 48|M 34 69 L 20 86 M 62 69 L 76 86 M 30 77 L 66 77 M 24 83 L 72 83 M 48 17 L 37 10 L 61 10 L 48 17",
                "2|4|1.9|0 -0.8 0 6 48 48|M 21 30 C 21 12 75 12 75 30 L 75 63 C 75 76 21 76 21 63 Z|1",
                "0|3|1.6|0 -0.8 0 6 48 48|M 27 33 C 27 30 69 30 69 33 L 69 49 L 27 49 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 29 34 L 39 34 L 30 43 Z M 67 34 L 57 34 L 66 43 Z|1",
                "-1|4|2|0 -0.8 0 6 48 48|M 48 32 L 48 49",
                "-1|5|3|0 -0.8 0 6 48 48|M 40 24 L 56 24",
                "1|-1|1|0 -0.8 0 6 48 48|M 22 54 L 47 58 L 74 54 L 73 66 L 48 72 L 23 66 Z|1",
                "5|6|1.4|0 -0.8 0 6 48 48|M 36 61 C 36 63.21 34.21 65 32 65 C 29.79 65 28 63.21 28 61 C 28 58.79 29.79 57 32 57 C 34.21 57 36 58.79 36 61 Z|1",
                "5|6|1.4|0 -0.8 0 6 48 48|M 68 61 C 68 63.21 66.21 65 64 65 C 61.79 65 60 63.21 60 61 C 60 58.79 61.79 57 64 57 C 66.21 57 68 58.79 68 61 Z|1",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 24 52 L 48 55 L 72 52",
                "-1|4|2.2|0 -0.8 0 6 48 48|M 43 64 L 53 64 M 33 72 L 63 72"
            ]}
        case "Vitral Ámbar":
            return {nombre:nombre, paleta:"442A36 99633E FFEBC0 F1B55E B9624A", capas:[
                "0|3|1.6|0 -0.5 1.8 5.1 47 47|M 12 83 L 12 40 C 12 22 25 16 48 5 C 71 16 84 22 84 40 L 84 83 L 75 90 L 21 90 Z|1",
                "1|3|1.15|0 -0.5 1.8 5.1 47 47|M 18 82 L 18 41 C 18 27 30 19 48 10 C 66 19 78 27 78 41 L 78 82 L 70 85 L 26 85 Z|1",
                "4|0|1.3|0 -0.5 1.8 5.1 47 47|M 20 41 L 35 33 L 48 11 L 48 44 L 32 51 Z M 48 44 L 48 11 L 61 33 L 76 41 L 64 51 Z|1",
                "3|0|1.1|0 -0.5 1.8 5.1 47 47|M 20 41 L 32 51 L 32 69 L 20 78 Z M 64 51 L 76 41 L 76 78 L 64 69 Z|1",
                "2|0|1.2|0 -0.5 1.8 5.1 47 47|M 48 23 L 62 51 L 48 71 L 34 51 Z|1",
                "3|1|1|0 -0.5 1.8 5.1 47 47|M 48 23 L 48 52 L 34 51 Z M 48 52 L 62 51 L 48 71 Z|1",
                "4|0|1.1|0 -0.5 1.8 5.1 47 47|M 20 78 L 32 69 L 48 71 L 48 83 L 28 83 Z M 48 83 L 48 71 L 64 69 L 76 78 L 68 83 Z|1",
                "-1|2|1.4|0 -0.5 1.8 5.1 47 47|M 27 29 C 32 25 37 22 41 20 M 55 20 C 59 22 65 25 69 29 M 21 39 L 21 47 M 75 39 L 75 47 M 25 84 L 70 84",
                "2|-1|1|0 -0.5 1.8 5.1 47 47|M 48 44.6 L 50 50 L 55.4 52 L 50 54 L 48 59.4 L 46 54 L 40.6 52 L 46 50 Z",
                "3|0|1.2|0 0 0 0 0 0|M 8 86 L 15 83 L 81 83 L 89 86 L 84 92 L 12 92 Z|1",
                "-1|2|1.1|0 0 0 0 0 0|M 17 89 L 78 89",
                "2|-1|1|0 0.6 5 4.7 48 45|M 9 13.2 L 9.76 15.24 L 11.8 16 L 9.76 16.76 L 9 18.8 L 8.24 16.76 L 6.2 16 L 8.24 15.24 Z M 87 7.6 L 87.92 10.08 L 90.4 11 L 87.92 11.92 L 87 14.4 L 86.08 11.92 L 83.6 11 L 86.08 10.08 Z"
            ]}
        case "Mandarina":
            return {nombre:nombre, paleta:"883521 C65718 EF771A FFA63A FFD578 FFF3C4 427345 9FC159", capas:[
                "6|7|0.92|0 -0.8 0 6 48 48|M 41 32 C 34.92 18.53 50.18 7.58 64.31 13.12 C 65.82 28.89 53.89 39.97 41 32 Z|1",
                "-1|7|1.15|0 -0.8 0 6 48 48|M 40.03 32.79 C 47.52 28.13 51.27 20.85 59.46 17.05 M 46.83 27.28 L 56.12 26.83 M 51.69 23.35 L 52.11 15.93",
                "7|6|0.92|0 -0.8 0 6 48 48|M 38 32 C 29.64 38.73 19.64 30.19 21.23 19.36 C 31.9 15.38 41.46 21.59 38 32 Z|1",
                "-1|6|1.15|0 -0.8 0 6 48 48|M 38.7 32.53 C 34.29 28.2 28.65 26.96 24.72 21.99 M 33.81 28.84 L 32.02 22.49 M 30.31 26.21 L 25.11 27.3",
                "2|0|1.8|0 -0.8 0 6 48 48|M 40 29 C 53 24 72 34 71 53 C 70 70 57 79 40 78 C 20 81 8 67 8 53 C 8 36 23 24 40 29 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 13 53 C 10 41 24 27 39 32 C 56 28 67 41 64 50 C 60 65 20 72 13 53 Z|1",
                "-1|5|2.3|0 -0.8 0 6 48 48|M 18 46 C 20 40 26 36 31 36",
                "-1|0|2|0 -0.8 0 6 48 48|M 34 33 L 40 34 L 46 32 M 40 33 L 39 23",
                "1|-1|1|0 -0.8 0 6 48 48|M 22.85 56 C 22.85 56.47 22.47 56.85 22 56.85 C 21.53 56.85 21.15 56.47 21.15 56 C 21.15 55.53 21.53 55.15 22 55.15 C 22.47 55.15 22.85 55.53 22.85 56 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 28.85 62 C 28.85 62.47 28.47 62.85 28 62.85 C 27.53 62.85 27.15 62.47 27.15 62 C 27.15 61.53 27.53 61.15 28 61.15 C 28.47 61.15 28.85 61.53 28.85 62 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 18.85 57 C 18.85 57.47 18.47 57.85 18 57.85 C 17.53 57.85 17.15 57.47 17.15 57 C 17.15 56.53 17.53 56.15 18 56.15 C 18.47 56.15 18.85 56.53 18.85 57 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 30.85 57 C 30.85 57.47 30.47 57.85 30 57.85 C 29.53 57.85 29.15 57.47 29.15 57 C 29.15 56.53 29.53 56.15 30 56.15 C 30.47 56.15 30.85 56.53 30.85 57 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 34.85 65 C 34.85 65.47 34.47 65.85 34 65.85 C 33.53 65.85 33.15 65.47 33.15 65 C 33.15 64.53 33.53 64.15 34 64.15 C 34.47 64.15 34.85 64.53 34.85 65 Z|1",
                "3|1|1.5|0 -0.8 0 6 48 48|M 87 63 C 87 75.15 77.15 85 65 85 C 52.85 85 43 75.15 43 63 C 43 50.85 52.85 41 65 41 C 77.15 41 87 50.85 87 63 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 84.5 63 C 84.5 73.77 75.77 82.5 65 82.5 C 54.23 82.5 45.5 73.77 45.5 63 C 45.5 52.23 54.23 43.5 65 43.5 C 75.77 43.5 84.5 52.23 84.5 63 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 65 60 L 60 47 C 62 45 68 45 70 47 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 66.93 60.7 L 71.45 47.53 C 74.27 47.28 78.87 51.14 79.11 53.96 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 67.95 62.48 L 79.89 55.3 C 82.21 56.92 83.25 62.83 81.63 65.15 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 67.6 64.5 L 81.36 66.67 C 82.09 69.4 79.09 74.6 76.36 75.33 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 66.03 65.82 L 75.17 76.32 C 73.98 78.89 68.34 80.94 65.77 79.75 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 63.97 65.82 L 64.23 79.75 C 61.66 80.94 56.02 78.89 54.83 76.32 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 62.4 64.5 L 53.64 75.33 C 50.91 74.6 47.91 69.4 48.64 66.67 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 62.05 62.48 L 48.37 65.15 C 46.75 62.83 47.79 56.92 50.11 55.3 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 63.07 60.7 L 50.89 53.96 C 51.13 51.14 55.73 47.28 58.55 47.53 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 67 63 C 67 64.1 66.1 65 65 65 C 63.9 65 63 64.1 63 63 C 63 61.9 63.9 61 65 61 C 66.1 61 67 61.9 67 63 Z|1",
                "5|-1|1|0 0 7 3.8 75 54 0.25 0.25|M 75 50.63 C 75.27 53.05 75.65 53.59 77.7 54 C 75.73 54.34 75.27 54.91 75 57.38 C 74.73 54.91 74.27 54.34 72.3 54 C 74.27 53.66 74.73 53.09 75 50.63 Z"
            ]}
        case "Barranco Índigo":
            return {nombre:nombre, paleta:"141735 302860 514592 8677CB C6BDF7 F4EDFF F9BFA5", capas:[
                "4|3|1.1|0 -0.8 0 6 48 48|M 75 36 C 75 50.91 62.91 63 48 63 C 33.09 63 21 50.91 21 36 C 21 21.09 33.09 9 48 9 C 62.91 9 75 21.09 75 36 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 60 28 C 60 34.08 55.08 39 49 39 C 42.92 39 38 34.08 38 28 C 38 21.92 42.92 17 49 17 C 55.08 17 60 21.92 60 28 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 23 46 L 40 29 L 50 41 L 58 33 L 73 49 L 69 62 L 25 62 Z|1",
                "1|4|1.4|0 -0.8 0 6 48 48|M 9 71 L 9 34 L 24 19 L 32 23 L 34 37 L 42 44 L 38 70 L 22 80 Z M 87 71 L 87 34 L 72 19 L 64 23 L 62 37 L 54 44 L 58 70 L 74 80 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 11 40 L 25 21 L 21 42 L 26 53 L 11 69 Z M 85 40 L 71 21 L 75 42 L 70 53 L 85 69 Z",
                "-1|3|1.9|0 -0.8 0 6 48 48|M 25 57 L 32 46 L 29 34 M 12 51 L 17 45 M 71 57 L 64 46 L 67 34 M 84 51 L 79 45",
                "4|-1|1|0 -0.8 0 6 48 48|M 39 42 L 57 42 C 53 48 53 59 57 64 C 72 73 39 73 63 85 L 33 85 C 27 75 55 73 40 66 C 45 53 42 46 39 42 Z|1",
                "-1|5|2|0 -0.8 0 6 48 48|M 46 45 L 47 62 M 52 49 L 51 59 M 38 67 L 58 67 M 34 69 L 42 69",
                "5|-1|1|0 0 7 3.8 72 12 0.25 0.25|M 72 8.88 C 72.25 11.13 72.6 11.63 74.5 12 C 72.67 12.31 72.25 12.84 72 15.13 C 71.75 12.84 71.33 12.31 69.5 12 C 71.33 11.69 71.75 11.16 72 8.88 Z"
            ]}
        case "Invernadero":
            return {nombre:nombre, paleta:"102F32 225353 388079 7ADAC1 C9F6DE BFA467 F1DA9F 8DBF5C E89A7C", capas:[
                "1|5|1.6|0 0 0 0 0 0|M 7 79 L 7 44 L 27 34 L 48 14 L 69 34 L 89 44 L 89 79 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 10 47 L 27 37 L 26 75 L 10 75 Z M 69 37 L 86 47 L 86 75 L 70 75 Z M 30 36 L 48 18 L 66 36 Z|1",
                "0|6|1.25|0 0 0 0 0 0|M 30 78 L 30 43 C 30 22 66 22 66 43 L 66 78 Z|1",
                "-1|3|0.8|0 0 0 0 0 0|M 12 47 L 23 41 M 12 52 L 21 47 M 72 47 L 82 52 M 75 44 L 83 48 M 35 42 C 35 27 61 27 61 42",
                "-1|5|1.15|0 0 0 0 0 0|M 17 42 L 17 75 M 79 42 L 79 75 M 7 57 L 27 57 M 69 57 L 89 57 M 27 34 L 27 77 M 69 34 L 69 77 M 48 8 L 48 28 M 43 12 L 53 12",
                "7|0|0.8|0 0 -4 3 15 76|M 15 76 C 15.64 67 7.32 71.2 6.04 61.6 C 11.16 62.2 15 64.6 15 68.8 C 15.64 62.8 18.2 59.2 23.96 59.2 C 23.96 66.4 20.12 66.4 16.28 69.4 L 15.64 76 Z|1",
                "3|0|0.75|0 0 -4 3 15 76|M 15 74.2 C 12.44 68.8 7.32 73 5.4 68.2 C 9.88 67 13.72 69.4 15 74.2 Z M 15.64 74.2 C 17.56 68.2 19.48 68.2 25.24 67.6 C 22.68 73.6 18.84 71.2 15.64 74.2 Z|1",
                "-1|4|0.76|0 0 -4 3 15 76|M 15 74.2 L 15 59.8 M 7.96 64 L 14.36 69.4 M 16.28 67.6 L 21.4 61.6",
                "8|6|0.7|0 0 -4 3 15 76|M 15 60.4 C 13.08 61 9.24 58.6 11.16 56.2 C 12.44 55.6 13.72 56.8 13.72 57.4 C 15 52 17.56 55.6 16.28 57.4 C 21.4 54.4 20.12 59.8 15 60.4 Z|1",
                "7|0|0.8|0 0 5 4.8 77 76|M 77 76 C 77.64 67 69.32 71.2 68.04 61.6 C 73.16 62.2 77 64.6 77 68.8 C 77.64 62.8 80.2 59.2 85.96 59.2 C 85.96 66.4 82.12 66.4 78.28 69.4 L 77.64 76 Z|1",
                "3|0|0.75|0 0 5 4.8 77 76|M 77 74.2 C 74.44 68.8 69.32 73 67.4 68.2 C 71.88 67 75.72 69.4 77 74.2 Z M 77.64 74.2 C 79.56 68.2 81.48 68.2 87.24 67.6 C 84.68 73.6 80.84 71.2 77.64 74.2 Z|1",
                "-1|4|0.76|0 0 5 4.8 77 76|M 77 74.2 L 77 59.8 M 69.96 64 L 76.36 69.4 M 78.28 67.6 L 83.4 61.6",
                "8|6|0.7|0 0 5 4.8 77 76|M 77 60.4 C 75.08 61 71.24 58.6 73.16 56.2 C 74.44 55.6 75.72 56.8 75.72 57.4 C 77 52 79.56 55.6 78.28 57.4 C 83.4 54.4 82.12 59.8 77 60.4 Z|1",
                "7|0|0.8|0 0 3.5 4.1 47 73|M 47 73 C 48 58 35 65 33 49 C 41 50 47 54 47 61 C 48 51 52 45 61 45 C 61 57 55 57 49 62 L 48 73 Z|1",
                "3|0|0.75|0 0 3.5 4.1 47 73|M 47 70 C 43 61 35 68 32 60 C 39 58 45 62 47 70 Z M 48 70 C 51 60 54 60 63 59 C 59 69 53 65 48 70 Z|1",
                "-1|4|0.76|0 0 3.5 4.1 47 73|M 47 70 L 47 46 M 36 53 L 46 62 M 49 59 L 57 49",
                "8|6|0.7|0 0 3.5 4.1 47 73|M 47 47 C 44 48 38 44 41 40 C 43 39 45 41 45 42 C 47 33 51 39 49 42 C 57 37 55 46 47 47 Z|1",
                "5|0|1|0 0 0 0 0 0|M 4 77 L 92 77 L 89 83 L 7 83 Z|1",
                "-1|6|1|0 0 0 0 0 0|M 9 78 L 86 78 M 8 43 L 27 33 L 48 13 L 69 33 L 88 43",
                "4|-1|1|0 -1 0 4 48 30|M 18 24 L 18.66 26.34 L 21 27 L 18.66 27.66 L 18 30 L 17.34 27.66 L 15 27 L 17.34 26.34 Z M 75 18.6 L 75.53 20.47 L 77.4 21 L 75.53 21.53 L 75 23.4 L 74.47 21.53 L 72.6 21 L 74.47 20.47 Z"
            ]}
        case "Arcilla Rosa":
            return {nombre:nombre, paleta:"401C2C 6E2E3E A04451 CC6266 E7877B F2A693 FFD5B4 FFF0D8 498178 94C2A0", capas:[
                "-1|9|1.5|0 0 3.2 6 48 37|M 49 40 C 43 23 33 14 17 17 M 47 38 C 51 16 62 12 73 9 M 49 36 C 57 28 65 28 77 25",
                "8|9|1|0 0 3.2 6 48 37|M 34 21 C 23 27 14 22 9 15 C 22 14 29 13 34 21 Z M 38 23 C 29 16 31 9 32 5 C 42 10 41 17 38 23 Z M 54 23 C 55 12 62 7 68 5 C 67 14 61 17 54 23 Z M 59 29 C 66 20 76 12 87 15 C 82 26 69 28 59 29 Z|1",
                "5|6|0.96|0 0 3.2 6 48 37|M 48 15 C 41 8 54.3 3.8 48 15 Z M 48 15 C 52.49 6.18 60.6 17.53 48 15 Z M 48 15 C 57.78 16.55 49.49 27.76 48 15 Z M 48 15 C 49.55 24.78 36.32 20.36 48 15 Z M 48 15 C 39.18 19.49 39.29 5.55 48 15 Z",
                "7|-1|1|0 0 3.2 6 48 37|M 50 15 C 50 16.1 49.1 17 48 17 C 46.9 17 46 16.1 46 15 C 46 13.9 46.9 13 48 13 C 49.1 13 50 13.9 50 15 Z",
                "5|6|0.96|0 0 3.2 6 48 37|M 68 29 C 62 23 73.4 19.4 68 29 Z M 68 29 C 71.85 21.44 78.8 31.17 68 29 Z M 68 29 C 76.38 30.33 69.27 39.94 68 29 Z M 68 29 C 69.33 37.38 57.99 33.59 68 29 Z M 68 29 C 60.44 32.85 60.54 20.9 68 29 Z",
                "7|-1|1|0 0 3.2 6 48 37|M 70 29 C 70 30.1 69.1 31 68 31 C 66.9 31 66 30.1 66 29 C 66 27.9 66.9 27 68 27 C 69.1 27 70 27.9 70 29 Z",
                "5|6|0.96|0 0 3.2 6 48 37|M 24 28 C 19 23 28.5 20 24 28 Z M 24 28 C 27.21 21.7 33 29.81 24 28 Z M 24 28 C 30.98 29.11 25.06 37.12 24 28 Z M 24 28 C 25.11 34.98 15.66 31.83 24 28 Z M 24 28 C 17.7 31.21 17.78 21.25 24 28 Z",
                "7|-1|1|0 0 3.2 6 48 37|M 26 28 C 26 29.1 25.1 30 24 30 C 22.9 30 22 29.1 22 28 C 22 26.9 22.9 26 24 26 C 25.1 26 26 26.9 26 28 Z",
                "-1|2|7|0 0 0 0 0 0|M 35 44 C 6 27 9 64 32 65 M 61 44 C 90 27 87 64 64 65",
                "-1|5|3.4|0 0 0 0 0 0|M 35 44 C 6 27 9 64 32 65 M 61 44 C 90 27 87 64 64 65",
                "3|6|1.4|0 0 0 0 0 0|M 33 35 L 63 35 C 58 47 77 50 72 69 C 70 78 63 79 62 87 L 34 87 C 33 79 26 78 24 69 C 19 50 38 47 33 35 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 56 39 C 51 51 66 60 59 75 L 53 86 L 62 86 C 63 78 79 70 69 55 C 64 49 59 44 61 39 Z",
                "5|-1|1|0 0 0 0 0 0|M 36 44 C 36 51 23 51 28 70 C 29 60 36 54 40 51 L 40 44 Z",
                "4|6|1.35|0 0 0 0 0 0|M 25 56 C 39 60 57 60 71 56 L 72 68 C 61 74 35 74 24 68 Z|1",
                "-1|1|1.35|0 0 0 0 0 0|M 25 66 L 30 60 L 36 69 L 42 61 L 48 70 L 54 61 L 60 69 L 66 60 L 71 66",
                "7|-1|1|0 0 0 0 0 0|M 31.45 66 C 31.45 66.8 30.8 67.45 30 67.45 C 29.2 67.45 28.55 66.8 28.55 66 C 28.55 65.2 29.2 64.55 30 64.55 C 30.8 64.55 31.45 65.2 31.45 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 43.45 68 C 43.45 68.8 42.8 69.45 42 69.45 C 41.2 69.45 40.55 68.8 40.55 68 C 40.55 67.2 41.2 66.55 42 66.55 C 42.8 66.55 43.45 67.2 43.45 68 Z",
                "7|-1|1|0 0 0 0 0 0|M 55.45 68 C 55.45 68.8 54.8 69.45 54 69.45 C 53.2 69.45 52.55 68.8 52.55 68 C 52.55 67.2 53.2 66.55 54 66.55 C 54.8 66.55 55.45 67.2 55.45 68 Z",
                "7|-1|1|0 0 0 0 0 0|M 67.45 66 C 67.45 66.8 66.8 67.45 66 67.45 C 65.2 67.45 64.55 66.8 64.55 66 C 64.55 65.2 65.2 64.55 66 64.55 C 66.8 64.55 67.45 65.2 67.45 66 Z",
                "2|6|1.35|0 0 0 0 0 0|M 65 36 C 65 38.21 57.39 40 48 40 C 38.61 40 31 38.21 31 36 C 31 33.79 38.61 32 48 32 C 57.39 32 65 33.79 65 36 Z|1",
                "0|-1|1|0 0 0 0 0 0|M 60.5 35.6 C 60.5 36.59 54.9 37.4 48 37.4 C 41.1 37.4 35.5 36.59 35.5 35.6 C 35.5 34.61 41.1 33.8 48 33.8 C 54.9 33.8 60.5 34.61 60.5 35.6 Z|1",
                "-1|6|1.35|0 0 0 0 0 0|M 33 45 C 39 47 57 47 63 45 M 32 80 C 41 82 55 82 64 80 M 32 88 L 64 88"
            ]}
        case "Brújula Polar":
            return {nombre:nombre, paleta:"193348 486B88 E7F4FA A5E3F0 80A1BB", capas:[
                "4|1|1.35|0 0 0 0 0 0|M 5 76 L 22 64 L 38 72 L 49 66 L 64 74 L 79 63 L 91 78 L 76 89 L 30 91 Z|1",
                "3|1|1.05|0 0 0 0 0 0|M 5 76 L 22 64 L 30 82 L 38 72 L 49 66 L 56 80 L 64 74 L 79 63 L 84 78 L 76 89 L 56 84 L 32 90 Z|1",
                "-1|2|1.35|0 0 0 0 0 0|M 6 76 L 30 82 L 22 64 M 30 82 L 36 90 M 49 66 L 56 80 L 64 74 M 56 80 L 65 88 M 79 63 L 84 78 L 76 89",
                "1|4|1.5|0 0 0 0 0 0|M 82 43 C 82 61.78 66.78 77 48 77 C 29.22 77 14 61.78 14 43 C 14 24.22 29.22 9 48 9 C 66.78 9 82 24.22 82 43 Z|1",
                "0|4|1.05|0 0 0 0 0 0|M 78 43 C 78 59.57 64.57 73 48 73 C 31.43 73 18 59.57 18 43 C 18 26.43 31.43 13 48 13 C 64.57 13 78 26.43 78 43 Z|1",
                "-1|3|1.25|0 0 0 0 0 0|M 48 13 L 48 18 M 48 68 L 48 73 M 18 43 L 23 43 M 73 43 L 78 43 M 27 22 L 30 25 M 66 61 L 69 64 M 27 64 L 30 61 M 66 25 L 69 22",
                "4|1|1.3|0 0 7 4.2 48 45|M 48 6 L 55 33 L 84 43 L 55 51 L 48 79 L 40 52 L 12 43 L 40 33 Z|1",
                "2|1|1.1|0 0 7 4.2 48 45|M 48 6 L 48 43 L 40 33 Z M 48 43 L 84 43 L 55 51 Z M 48 43 L 48 79 L 40 52 Z M 48 43 L 12 43 L 40 33 Z|1",
                "3|1|1|0 0 7 4.2 48 45|M 48 43 L 55 33 L 48 6 L 48 43 M 48 43 L 55 51 L 48 79 L 48 43 Z|1",
                "0|2|1.3|0 0 7 4.2 48 45|M 53.7 43 C 53.7 46.15 51.15 48.7 48 48.7 C 44.85 48.7 42.3 46.15 42.3 43 C 42.3 39.85 44.85 37.3 48 37.3 C 51.15 37.3 53.7 39.85 53.7 43 Z|1",
                "2|-1|1|0 0 7 4.2 48 45|M 50.5 43 C 50.5 44.38 49.38 45.5 48 45.5 C 46.62 45.5 45.5 44.38 45.5 43 C 45.5 41.62 46.62 40.5 48 40.5 C 49.38 40.5 50.5 41.62 50.5 43 Z",
                "2|-1|1|0 0.5 4 5.4 48 44|M 83 11.6 L 83.92 14.08 L 86.4 15 L 83.92 15.92 L 83 18.4 L 82.08 15.92 L 79.6 15 L 82.08 14.08 Z M 15 17.7 L 15.62 19.38 L 17.3 20 L 15.62 20.62 L 15 22.3 L 14.38 20.62 L 12.7 20 L 14.38 19.38 Z"
            ]}
        case "Luciérnaga":
            return {nombre:nombre, paleta:"10262B 235455 43837C 88C9AD CEE291 F7D85E FFFBB0 FFFFF2", capas:[
                "1|-1|1|1.3 -1.8 4 4.9 48 49 0.09 0.09|M 66 64 C 66 73.39 57.94 81 48 81 C 38.06 81 30 73.39 30 64 C 30 54.61 38.06 47 48 47 C 57.94 47 66 54.61 66 64 Z|1",
                "2|-1|1|1.3 -1.8 4 4.9 48 49 0.09 0.09|M 62 64 C 62 71.18 55.73 77 48 77 C 40.27 77 34 71.18 34 64 C 34 56.82 40.27 51 48 51 C 55.73 51 62 56.82 62 64 Z|1",
                "4|-1|1|1.3 -1.8 4 4.9 48 49 0.09 0.09|M 58 64 C 58 69.52 53.52 74 48 74 C 42.48 74 38 69.52 38 64 C 38 58.48 42.48 54 48 54 C 53.52 54 58 58.48 58 64 Z|1",
                "-1|3|1.35|1.3 -1.8 4 4.9 48 49|M 44 32 C 42 20 33 20 34 25 M 52 32 C 54 20 63 20 62 25",
                "0|3|1|1.3 -1.8 4 4.9 48 49|M 55 36 C 55 39.87 51.87 43 48 43 C 44.13 43 41 39.87 41 36 C 41 32.13 44.13 29 48 29 C 51.87 29 55 32.13 55 36 Z|1",
                "0|3|1|1.3 -1.8 4 4.9 48 49|M 41 40 C 38 53 38 69 48 72 C 58 69 58 53 55 40 Z|1",
                "5|0|0.95|1.3 -1.8 4 4.9 48 49|M 40 54 C 46 57 50 57 56 54 C 57 64 54 71 48 72 C 42 71 39 63 40 54 Z|1",
                "6|-1|1|1.3 -1.8 4 4.9 48 49|M 53.6 64 C 53.6 67.31 51.09 70 48 70 C 44.91 70 42.4 67.31 42.4 64 C 42.4 60.69 44.91 58 48 58 C 51.09 58 53.6 60.69 53.6 64 Z",
                "-1|0|1.4|1.3 -1.8 4 4.9 48 49|M 41 57 C 44 59 52 59 55 57 M 42 62 C 45 64 51 64 54 62",
                "2|3|0.9|1.3 -1.8 9 2.15 48 41 0.04 0|M 44 42 C 35 30 14 27 14 35 C 14 42 29 51 43 48 Z|1",
                "1|3|1|1.3 -1.8 9 2.15 48 41 0.04 0|M 44 42 C 29 40 16 54 18 64 C 21 74 41 58 44 42 Z|1",
                "-1|3|0.8|1.3 -1.8 9 2.15 48 41 0.04 0|M 21 63 C 26 54 32 48 42 44 M 19 35 L 37 42 M 29 54 L 24 55",
                "2|3|0.9|1.3 -1.8 -9 2.15 48 41 0.04 0|M 52 42 C 61 30 82 27 82 35 C 82 42 67 51 53 48 Z|1",
                "1|3|1|1.3 -1.8 -9 2.15 48 41 0.04 0|M 52 42 C 67 40 80 54 78 64 C 75 74 55 58 52 42 Z|1",
                "-1|3|0.8|1.3 -1.8 -9 2.15 48 41 0.04 0|M 75 63 C 70 54 64 48 54 44 M 77 35 L 59 42 M 67 54 L 72 55",
                "2|0|1|1.3 -1.8 4 4.9 48 49|M 54.7 42 C 54.7 44.98 51.7 47.4 48 47.4 C 44.3 47.4 41.3 44.98 41.3 42 C 41.3 39.02 44.3 36.6 48 36.6 C 51.7 36.6 54.7 39.02 54.7 42 Z|1",
                "6|-1|1|1.3 -1.8 4 4.9 48 49|M 46.25 34 C 46.25 34.69 45.69 35.25 45 35.25 C 44.31 35.25 43.75 34.69 43.75 34 C 43.75 33.31 44.31 32.75 45 32.75 C 45.69 32.75 46.25 33.31 46.25 34 Z M 52.25 34 C 52.25 34.69 51.69 35.25 51 35.25 C 50.31 35.25 49.75 34.69 49.75 34 C 49.75 33.31 50.31 32.75 51 32.75 C 51.69 32.75 52.25 33.31 52.25 34 Z",
                "6|-1|1|0.7 -1.6 0 3 48 47 0.04 0.05|M 22 17.8 L 22.7 20.3 L 25.2 21 L 22.7 21.7 L 22 24.2 L 21.3 21.7 L 18.8 21 L 21.3 20.3 Z M 76 57 L 76.66 59.34 L 79 60 L 76.66 60.66 L 76 63 L 75.34 60.66 L 73 60 L 75.34 59.34 Z M 34 77 L 34.44 78.56 L 36 79 L 34.44 79.44 L 34 81 L 33.56 79.44 L 32 79 L 33.56 78.56 Z",
                "4|-1|1|-0.6 1.1 0 4.4 48 52|M 69.3 18 C 69.3 18.72 68.72 19.3 68 19.3 C 67.28 19.3 66.7 18.72 66.7 18 C 66.7 17.28 67.28 16.7 68 16.7 C 68.72 16.7 69.3 17.28 69.3 18 Z M 13.2 51 C 13.2 51.66 12.66 52.2 12 52.2 C 11.34 52.2 10.8 51.66 10.8 51 C 10.8 50.34 11.34 49.8 12 49.8 C 12.66 49.8 13.2 50.34 13.2 51 Z M 64.4 77 C 64.4 77.77 63.77 78.4 63 78.4 C 62.23 78.4 61.6 77.77 61.6 77 C 61.6 76.23 62.23 75.6 63 75.6 C 63.77 75.6 64.4 76.23 64.4 77 Z"
            ]}
        case "Laca Turquesa":
            return {nombre:nombre, paleta:"061F2C 0C3842 105960 12747A 22ABA3 71DFCD A5F8DA D69540 FBD686 FFF5CD E96E50", capas:[
                "1|7|1.65|0 0 0 0 12.48 5.28|M 14.03 55.65 L 17.21 49.61 L 21.13 44.24 L 25.7 39.66 L 30.79 35.98 L 36.29 33.29 L 42.07 31.64 L 48 31.09 L 53.93 31.64 L 59.71 33.29 L 65.21 35.98 L 70.3 39.66 L 74.87 44.24 L 78.79 49.61 L 81.97 55.65 L 48.65 76.95 L 48.59 76.84 L 48.52 76.73 L 48.43 76.65 L 48.33 76.58 L 48.22 76.52 L 48.11 76.49 L 48 76.48 L 47.89 76.49 L 47.78 76.52 L 47.67 76.58 L 47.57 76.65 L 47.48 76.73 L 47.41 76.84 L 47.35 76.95 Z|1",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 4.22 49.38 L 6.5 44.75 L 9.11 40.38 L 32.91 63.01 L 31.9 64.71 L 31.01 66.5 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 45.39 75.7 L 31.01 66.5",
                "4|0|0.9|0 0 0 0 12.48 5.28|M 9.11 40.38 L 12.04 36.32 L 15.26 32.59 L 35.29 60 L 34.04 61.44 L 32.91 63.01 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 45.68 75.16 L 32.91 63.01",
                "2|0|0.9|0 0 0 0 12.48 5.28|M 15.26 32.59 L 18.74 29.23 L 22.46 26.26 L 38.09 57.53 L 36.65 58.69 L 35.29 60 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 46.05 74.7 L 35.29 60",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 22.46 26.26 L 26.39 23.7 L 30.5 21.58 L 41.21 55.72 L 39.62 56.54 L 38.09 57.53 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 46.48 74.32 L 38.09 57.53",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 30.5 21.58 L 34.75 19.91 L 39.11 18.71 L 44.55 54.6 L 42.86 55.08 L 41.21 55.72 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 46.96 74.04 L 41.21 55.72",
                "4|0|0.9|0 0 0 0 12.48 5.28|M 39.11 18.71 L 43.54 17.98 L 48 17.74 L 48 54.23 L 46.27 54.33 L 44.55 54.6 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 47.47 73.86 L 44.55 54.6",
                "2|0|0.9|0 0 0 0 12.48 5.28|M 48 17.74 L 52.46 17.98 L 56.89 18.71 L 51.45 54.6 L 49.73 54.33 L 48 54.23 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 48 73.81 L 48 54.23",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 56.89 18.71 L 61.25 19.91 L 65.5 21.58 L 54.79 55.72 L 53.14 55.08 L 51.45 54.6 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 48.53 73.86 L 51.45 54.6",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 65.5 21.58 L 69.61 23.7 L 73.54 26.26 L 57.91 57.53 L 56.38 56.54 L 54.79 55.72 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 49.04 74.04 L 54.79 55.72",
                "4|0|0.9|0 0 0 0 12.48 5.28|M 73.54 26.26 L 77.26 29.23 L 80.75 32.59 L 60.71 60 L 59.35 58.69 L 57.91 57.53 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 49.52 74.32 L 57.91 57.53",
                "2|0|0.9|0 0 0 0 12.48 5.28|M 80.75 32.59 L 83.96 36.32 L 86.89 40.38 L 63.09 63.01 L 61.96 61.44 L 60.71 60 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 49.95 74.7 L 60.71 60",
                "3|0|0.9|0 0 0 0 12.48 5.28|M 86.89 40.38 L 89.5 44.75 L 91.78 49.38 L 64.99 66.5 L 64.1 64.71 L 63.09 63.01 Z|1",
                "-1|8|1|0 0 0 0 12.48 5.28|M 50.32 75.16 L 63.09 63.01",
                "-1|8|2|0 0 0 0 12.48 5.28|M 4.22 49.38 L 8.33 41.6 L 13.38 34.69 L 19.26 28.78 L 25.82 24.04 L 32.91 20.57 L 40.36 18.45 L 48 17.74 L 55.64 18.45 L 63.09 20.57 L 70.18 24.04 L 76.74 28.78 L 82.62 34.69 L 87.67 41.6 L 91.78 49.38",
                "-1|7|1.65|0 0 0 0 12.48 5.28|M 6.83 51.04 L 10.7 43.74 L 15.45 37.23 L 20.98 31.69 L 27.15 27.22 L 33.81 23.96 L 40.82 21.97 L 48 21.3 L 55.18 21.97 L 62.19 23.96 L 68.85 27.22 L 75.02 31.69 L 80.55 37.23 L 85.3 43.74 L 89.17 51.04",
                "-1|8|1.6|0 0 0 0 12.48 5.28|M 31.01 66.5 L 32.61 63.49 L 34.57 60.81 L 36.85 58.51 L 39.39 56.68 L 42.15 55.32 L 45.04 54.51 L 48 54.23 L 50.96 54.51 L 53.85 55.32 L 56.61 56.68 L 59.15 58.51 L 61.43 60.81 L 63.39 63.49 L 64.99 66.5",
                "-1|7|1.2|0 0 0 0 12.48 5.28|M 49.31 76.53 L 64.99 66.5",
                "9|0|0.95|0 0 0 0 12.48 5.28|M 31.72 40.88 C 36.16 31.09 45.04 32.87 48 38.21 C 53.92 48 62.06 38.21 65.02 34.65 L 64.28 41.77 L 70.2 43.55 C 63.54 48 58.36 44.44 56.14 46.22 C 50.96 48.89 46.52 48 42.08 43.55 C 39.12 41.77 35.42 44.44 31.72 40.88 Z|1",
                "10|-1|1|0 0 0 0 12.48 5.28|M 34.68 36.43 C 37.64 33.76 40.6 33.76 42.08 34.65 C 39.12 36.43 42.82 39.99 37.64 39.99 Z M 46.52 38.21 C 50.96 44.44 51.7 44.44 53.92 44.44 L 48.74 47.11 Z",
                "0|-1|1|0 0 0 0 12.48 5.28|M 35.42 39.99 C 35.42 40.48 35.09 40.88 34.68 40.88 C 34.27 40.88 33.94 40.48 33.94 39.99 C 33.94 39.5 34.27 39.1 34.68 39.1 C 35.09 39.1 35.42 39.5 35.42 39.99 Z",
                "8|-1|1|0 0 0 0 12.48 5.28|M 43.56 35.54 L 48.74 31.98 L 49.48 39.1 Z M 43.56 43.55 L 42.82 48.89 L 39.12 42.66 Z",
                "-1|6|1.1|0 0 0 0 12.48 5.28|M 26.54 39.1 C 30.24 32.87 31.72 32.87 35.42 31.98 M 33.94 46.22 C 39.86 45.33 41.34 49.78 45.04 50.67 M 53.18 33.76 C 56.14 38.21 59.1 37.32 62.8 32.87",
                "9|-1|1|0 0 0 0 12.48 5.28|M 51.96 32.87 C 51.96 33.54 51.52 34.07 50.96 34.07 C 50.41 34.07 49.96 33.54 49.96 32.87 C 49.96 32.2 50.41 31.67 50.96 31.67 C 51.52 31.67 51.96 32.2 51.96 32.87 Z M 53.92 29.31 C 53.92 29.8 53.59 30.2 53.18 30.2 C 52.77 30.2 52.44 29.8 52.44 29.31 C 52.44 28.82 52.77 28.42 53.18 28.42 C 53.59 28.42 53.92 28.82 53.92 29.31 Z M 66.39 32.87 C 66.39 33.29 66.11 33.63 65.76 33.63 C 65.41 33.63 65.13 33.29 65.13 32.87 C 65.13 32.45 65.41 32.11 65.76 32.11 C 66.11 32.11 66.39 32.45 66.39 32.87 Z M 30.3 42.66 C 30.3 43.19 29.94 43.62 29.5 43.62 C 29.06 43.62 28.7 43.19 28.7 42.66 C 28.7 42.13 29.06 41.7 29.5 41.7 C 29.94 41.7 30.3 42.13 30.3 42.66 Z",
                "7|0|1|0 0 0 0 12.48 5.28|M 52.44 75.59 C 52.44 78.54 50.45 80.93 48 80.93 C 45.55 80.93 43.56 78.54 43.56 75.59 C 43.56 72.64 45.55 70.25 48 70.25 C 50.45 70.25 52.44 72.64 52.44 75.59 Z|1",
                "9|-1|1|0 0 0 0 12.48 5.28|M 49.85 75.59 C 49.85 76.82 49.02 77.81 48 77.81 C 46.98 77.81 46.15 76.82 46.15 75.59 C 46.15 74.36 46.98 73.37 48 73.37 C 49.02 73.37 49.85 74.36 49.85 75.59 Z",
                "-1|8|1.5|0 0 0 0 12.48 5.28|M 50.22 77.37 C 56.14 80.04 62.06 72.03 64.28 74.7",
                "10|8|1|0 0 0 0 12.48 5.28|M 62.8 72.92 L 72.42 75.59 L 70.2 82.71 L 62.06 76.48 Z|1",
                "-1|8|0.8|0 0 0 0 12.48 5.28|M 65.76 74.7 L 70.94 78.26 M 65.02 75.59 L 70.2 80.04",
                "9|-1|1|0 0 0 3.8 22.1 31.09 0.23 0.23|M 22.1 28.24 C 22.38 30.43 22.53 30.75 24.04 31.09 C 22.53 31.43 22.38 31.75 22.1 33.94 C 21.82 31.75 21.67 31.43 20.16 31.09 C 21.67 30.75 21.82 30.43 22.1 28.24 Z",
                "9|-1|1|0 0 0 4.43 48 16.85 0.23 0.23|M 48 13.73 C 48.31 16.14 48.47 16.48 50.12 16.85 C 48.47 17.22 48.31 17.56 48 19.96 C 47.69 17.56 47.53 17.22 45.88 16.85 C 47.53 16.48 47.69 16.14 48 13.73 Z",
                "9|-1|1|0 0 0 5.06 74.64 31.98 0.23 0.23|M 74.64 29.31 C 74.91 31.37 75.04 31.66 76.46 31.98 C 75.04 32.3 74.91 32.59 74.64 34.65 C 74.37 32.59 74.24 32.3 72.82 31.98 C 74.24 31.66 74.37 31.37 74.64 29.31 Z"
            ]}
        case "Hotel Umbral":
            return {nombre:nombre, paleta:"130F23 331630 592444 873454 BB5763 DD905B F5C477 FFE4A3 FFF9D8 A46A87", capas:[
                "5|-1|1|0 0 0 0 0 0|M 81 41 C 81 59.23 66.23 74 48 74 C 29.77 74 15 59.23 15 41 C 15 22.77 29.77 8 48 8 C 66.23 8 81 22.77 81 41 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 77 41 C 77 57.02 64.02 70 48 70 C 31.98 70 19 57.02 19 41 C 19 24.98 31.98 12 48 12 C 64.02 12 77 24.98 77 41 Z|1",
                "-1|3|1.15|0 0 0 0 0 0|M 48 4 L 48 25 M 32 13 L 32 32 M 64 13 L 64 32",
                "1|6|1.4|0 0 0 0 0 0|M 9 85 L 9 43 L 23 43 L 23 31 L 33 31 L 33 23 L 42 23 L 42 14 L 54 14 L 54 23 L 63 23 L 63 31 L 73 31 L 73 43 L 87 43 L 87 85 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 12 46 L 23 46 L 23 34 L 31 34 L 31 81 L 12 81 Z M 84 46 L 73 46 L 73 34 L 65 34 L 65 81 L 84 81 Z",
                "2|5|1.25|0 0 0 0 0 0|M 34 79 L 34 27 L 48 18 L 62 27 L 62 79 Z|1",
                "-1|6|1.1|0 0 0 0 0 0|M 33 84 L 33 23 L 42 23 M 22 84 L 22 32 L 30 32 M 9 46 L 21 46 M 25 35 L 25 82 M 63 84 L 63 23 L 54 23 M 74 84 L 74 32 L 66 32 M 87 46 L 75 46 M 71 35 L 71 82",
                "5|-1|1|0 0 0 0 0 0|M 14 50 L 18.7 50 L 18.7 55 L 14 55 Z M 27 39 L 29.7 39 L 29.7 45 L 27 45 Z M 82 50 L 77.3 50 L 77.3 55 L 82 55 Z M 69 39 L 66.3 39 L 66.3 45 L 69 45 Z",
                "-1|6|1|0 0 0 0 0 0|M 39 36 L 39 58 M 57 36 L 57 58",
                "7|-1|1|0 0 0 0 0 0|M 14 58 L 18.7 58 L 18.7 63 L 14 63 Z M 27 48 L 29.7 48 L 29.7 54 L 27 54 Z M 82 58 L 77.3 58 L 77.3 63 L 82 63 Z M 69 48 L 66.3 48 L 66.3 54 L 69 54 Z",
                "-1|6|1|0 0 0 0 0 0|M 41 36 L 41 58 M 55 36 L 55 58",
                "5|-1|1|0 0 0 0 0 0|M 14 66 L 18.7 66 L 18.7 71 L 14 71 Z M 27 57 L 29.7 57 L 29.7 63 L 27 63 Z M 82 66 L 77.3 66 L 77.3 71 L 82 71 Z M 69 57 L 66.3 57 L 66.3 63 L 69 63 Z",
                "-1|6|1|0 0 0 0 0 0|M 43 36 L 43 58 M 53 36 L 53 58",
                "7|-1|1|0 0 0 0 0 0|M 14 74 L 18.7 74 L 18.7 79 L 14 79 Z M 27 66 L 29.7 66 L 29.7 72 L 27 72 Z M 82 74 L 77.3 74 L 77.3 79 L 82 79 Z M 69 66 L 66.3 66 L 66.3 72 L 69 72 Z",
                "-1|6|1|0 0 0 0 0 0|M 45 36 L 45 58 M 51 36 L 51 58",
                "1|6|1.15|0 0 0 0 0 0|M 55 31 C 55 34.87 51.87 38 48 38 C 44.13 38 41 34.87 41 31 C 41 27.13 44.13 24 48 24 C 51.87 24 55 27.13 55 31 Z|1",
                "-1|8|1.4|0 0 0 0 0 0|M 48 26 L 48 31 L 51 33",
                "4|6|1.35|0 0 0 0 0 0|M 21 57 L 75 57 L 81 63 L 15 63 Z",
                "0|5|1.1|0 0 0 0 0 0|M 18 64 L 78 64 L 78 68 L 18 68 Z",
                "7|-1|1|0 0 0 0 0 0|M 22.85 66 C 22.85 66.47 22.47 66.85 22 66.85 C 21.53 66.85 21.15 66.47 21.15 66 C 21.15 65.53 21.53 65.15 22 65.15 C 22.47 65.15 22.85 65.53 22.85 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 28.55 66 C 28.55 66.47 28.17 66.85 27.7 66.85 C 27.23 66.85 26.85 66.47 26.85 66 C 26.85 65.53 27.23 65.15 27.7 65.15 C 28.17 65.15 28.55 65.53 28.55 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 34.25 66 C 34.25 66.47 33.87 66.85 33.4 66.85 C 32.93 66.85 32.55 66.47 32.55 66 C 32.55 65.53 32.93 65.15 33.4 65.15 C 33.87 65.15 34.25 65.53 34.25 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 39.95 66 C 39.95 66.47 39.57 66.85 39.1 66.85 C 38.63 66.85 38.25 66.47 38.25 66 C 38.25 65.53 38.63 65.15 39.1 65.15 C 39.57 65.15 39.95 65.53 39.95 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 45.65 66 C 45.65 66.47 45.27 66.85 44.8 66.85 C 44.33 66.85 43.95 66.47 43.95 66 C 43.95 65.53 44.33 65.15 44.8 65.15 C 45.27 65.15 45.65 65.53 45.65 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 51.35 66 C 51.35 66.47 50.97 66.85 50.5 66.85 C 50.03 66.85 49.65 66.47 49.65 66 C 49.65 65.53 50.03 65.15 50.5 65.15 C 50.97 65.15 51.35 65.53 51.35 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 57.05 66 C 57.05 66.47 56.67 66.85 56.2 66.85 C 55.73 66.85 55.35 66.47 55.35 66 C 55.35 65.53 55.73 65.15 56.2 65.15 C 56.67 65.15 57.05 65.53 57.05 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 62.75 66 C 62.75 66.47 62.37 66.85 61.9 66.85 C 61.43 66.85 61.05 66.47 61.05 66 C 61.05 65.53 61.43 65.15 61.9 65.15 C 62.37 65.15 62.75 65.53 62.75 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 68.45 66 C 68.45 66.47 68.07 66.85 67.6 66.85 C 67.13 66.85 66.75 66.47 66.75 66 C 66.75 65.53 67.13 65.15 67.6 65.15 C 68.07 65.15 68.45 65.53 68.45 66 Z",
                "7|-1|1|0 0 0 0 0 0|M 74.15 66 C 74.15 66.47 73.77 66.85 73.3 66.85 C 72.83 66.85 72.45 66.47 72.45 66 C 72.45 65.53 72.83 65.15 73.3 65.15 C 73.77 65.15 74.15 65.53 74.15 66 Z",
                "6|0|1.35|0 0 0 0 0 0|M 36 83 L 36 68 L 60 68 L 60 83 Z",
                "1|-1|1|0 0 0 0 0 0|M 41 83 L 41 69 L 55 69 L 55 83 Z",
                "3|6|1.15|0 0 0 0 0 0|M 25 91 L 38 79 L 58 79 L 71 91 Z|1",
                "-1|6|1.1|0 0 0 0 0 0|M 48 69 L 48 80 M 35 83 L 61 83 M 32 87 L 64 87 M 5 86 L 29 86 M 67 86 L 91 86",
                "8|-1|1|0 0 0 3.8 10 31 0.23 0.23|M 10 28 C 10.36 30.31 10.54 30.64 12.46 31 C 10.54 31.36 10.36 31.69 10 34 C 9.64 31.69 9.46 31.36 7.54 31 C 9.46 30.64 9.64 30.31 10 28 Z",
                "8|-1|1|0 0 0 4.43 48 9 0.23 0.23|M 48 5 C 48.48 8.08 48.72 8.52 51.28 9 C 48.72 9.48 48.48 9.92 48 13 C 47.52 9.92 47.28 9.48 44.72 9 C 47.28 8.52 47.52 8.08 48 5 Z",
                "8|-1|1|0 0 0 5.06 84 35 0.23 0.23|M 84 31.2 C 84.46 34.13 84.68 34.54 87.12 35 C 84.68 35.46 84.46 35.87 84 38.8 C 83.54 35.87 83.32 35.46 80.88 35 C 83.32 34.54 83.54 34.13 84 31.2 Z"
            ]}
        case "Atlas Hundido":
            return {nombre:nombre, paleta:"061B34 102F50 114D67 107A8A 2FB6B4 80ECD6 E1FFEF A5673F E7B46E FFE3A6", capas:[
                "1|8|1.55|0 0 0 0 0 0|M 5 40 L 37 42 L 48 51 L 60 42 L 91 40 L 88 80 L 60 81 L 51 87 L 45 87 L 35 81 L 8 80 Z|1",
                "7|9|1|0 0 0 0 0 0|M 8 45 L 48 55 L 48 84 C 34 77 21 79 10 77 Z M 88 45 L 48 55 L 48 84 C 62 77 75 79 86 77 Z",
                "8|0|1.25|0 0 0 0 0 0|M 10 40 C 23 37 32 38 48 48 L 48 80 C 35 72 24 75 12 74 Z M 86 40 C 73 37 64 38 48 48 L 48 80 C 61 72 72 75 84 74 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 13 38 C 23 36 40 40 48 48 L 48 76 C 37 69 26 72 14 70 Z M 83 38 C 73 36 56 40 48 48 L 48 76 C 59 69 70 72 82 70 Z",
                "2|3|1|0 0 0 0 0 0|M 15 42 C 23 54 33 46 43 52 L 48 54 C 65 44 74 52 81 40 L 79 59 C 68 69 58 57 48 69 C 36 58 24 68 17 58 Z|1",
                "-1|7|0.85|0 0 0 0 0 0|M 48 51 L 48 80 M 14 73 C 31 71 40 74 44 76 M 52 77 C 63 71 73 75 81 72",
                "-1|5|1.35|0 0 0 0 0 0|M 14 49 C 27 61 37 44 47 57 C 57 45 71 57 82 47 M 20 59 C 31 62 40 56 45 64 M 51 62 C 61 54 70 64 76 57",
                "2|5|1.6|0.55 -0.7 2.6 6.1 48 54|M 45 55 C 45 36 32 33 25 32 C 15 30 12 21 9 10 C 18 15 34 9 48 28 C 60 10 78 16 87 8 C 84 20 80 31 68 32 C 56 33 50 43 52 55 L 47 59 Z|1",
                "3|-1|1|0.55 -0.7 2.6 6.1 48 54|M 14 15 C 30 17 36 17 47 32 L 47 44 C 39 23 21 36 14 15 Z M 82 15 C 66 17 60 17 49 32 L 49 44 C 57 23 75 36 82 15 Z|1",
                "4|-1|1|0.55 -0.7 2.6 6.1 48 54|M 15 17 C 22 23 35 16 45 33 C 30 21 23 31 15 17 Z M 81 17 C 74 23 61 16 51 33 C 66 21 73 31 81 17 Z",
                "-1|6|1.15|0.55 -0.7 2.6 6.1 48 54|M 50 37 C 56 25 66 27 75 23 M 21 25 C 28 30 36 25 42 35 M 47 42 L 47 48",
                "-1|6|1.5|0 0 0 0 0 0|M 32 52 C 40 47 43 56 49 55 C 57 54 55 48 66 50 M 38 55 L 43 57",
                "1|8|1.5|0 0 0 0 0 0|M 83 65 C 83 71.08 78.08 76 72 76 C 65.92 76 61 71.08 61 65 C 61 58.92 65.92 54 72 54 C 78.08 54 83 58.92 83 65 Z|1",
                "-1|5|0.7|0 0 0 0 0 0|M 80.5 65 C 80.5 69.69 76.69 73.5 72 73.5 C 67.31 73.5 63.5 69.69 63.5 65 C 63.5 60.31 67.31 56.5 72 56.5 C 76.69 56.5 80.5 60.31 80.5 65 Z",
                "9|8|0.65|0 0 0 0 0 0|M 75 54 L 74 64 L 80 68 L 72 67 L 69 76 L 70 66 L 64 62 L 72 63 Z",
                "6|-1|1|0 0 0 0 0 0|M 73.25 65 C 73.25 65.69 72.69 66.25 72 66.25 C 71.31 66.25 70.75 65.69 70.75 65 C 70.75 64.31 71.31 63.75 72 63.75 C 72.69 63.75 73.25 64.31 73.25 65 Z",
                "2|-1|1|0 0 0 0 0 0|M 16 66 L 18 60 L 24 63 L 28 61 L 36 66 L 34 69 L 24 67 Z",
                "-1|4|1|0 0 0 0 0 0|M 41 13 C 41 14.66 39.66 16 38 16 C 36.34 16 35 14.66 35 13 C 35 11.34 36.34 10 38 10 C 39.66 10 41 11.34 41 13 Z",
                "-1|5|0.85|0 0 0 0 0 0|M 59 9 C 59 10.1 58.1 11 57 11 C 55.9 11 55 10.1 55 9 C 55 7.9 55.9 7 57 7 C 58.1 7 59 7.9 59 9 Z",
                "6|-1|1|0 0 0 3.8 19 36 0.23 0.23|M 19 32.2 C 19.46 35.13 19.68 35.54 22.12 36 C 19.68 36.46 19.46 36.87 19 39.8 C 18.54 36.87 18.32 36.46 15.88 36 C 18.32 35.54 18.54 35.13 19 32.2 Z",
                "6|-1|1|0 0 0 4.43 73 36 0.23 0.23|M 73 33.1 C 73.35 35.33 73.52 35.65 75.38 36 C 73.52 36.35 73.35 36.67 73 38.9 C 72.65 36.67 72.48 36.35 70.62 36 C 72.48 35.65 72.65 35.33 73 33.1 Z",
                "6|-1|1|0 0 0 5.06 49 14 0.23 0.23|M 49 12 C 49.24 13.54 49.36 13.76 50.64 14 C 49.36 14.24 49.24 14.46 49 16 C 48.76 14.46 48.64 14.24 47.36 14 C 48.64 13.76 48.76 13.54 49 12 Z"
            ]}
        case "Corona de Polen":
            return {nombre:nombre, paleta:"202418 39532D 699642 ADC75F D8832F F8B845 FFE487 FFF6CB", capas:[
                "1|2|1|0 -1.3 1.45 5.6 48 57|M 43 77 C 21 77 7 65 6 49 C 21 52 36 60 43 77 Z M 53 77 C 75 77 89 65 90 49 C 75 52 60 60 53 77 Z|1",
                "-1|3|1|0 -1.3 1.45 5.6 48 57|M 13 57 L 37 73 M 21 62 L 16 62 M 83 57 L 59 73 M 75 62 L 80 62",
                "4|6|1.3|0 -1.3 1.45 5.6 48 57|M 11 32 L 32 47 L 48 21 L 64 47 L 85 32 L 72 74 L 24 74 Z|1",
                "5|-1|1|0 -1.3 1.45 5.6 48 57|M 12 35 L 37 59 L 48 24 L 59 59 L 84 35 L 70 68 L 26 68 Z|1",
                "6|-1|1|0 -1.3 1.45 5.6 48 57|M 15 41 L 34 57 L 39 66 L 28 65 Z M 81 41 L 62 57 L 57 66 L 68 65 Z|1",
                "2|6|1|0 -1.3 1.45 5.6 48 57|M 23 67 C 37 63 59 63 73 67 L 70 77 C 57 75 39 75 26 77 Z|1",
                "-1|6|1.2|0 -1.3 1.45 5.6 48 57|M 25 73 C 37 70 60 70 71 73",
                "7|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 37 42 45 34 48 34 C 54 36 56 44 48 51 Z|1",
                "6|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 50.29 36.97 61.22 39.9 62.72 42.5 C 63.99 48.7 58.06 54.43 48 51 Z|1",
                "7|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 61.29 45.97 64.22 56.9 62.72 59.5 C 57.99 63.7 50.06 61.43 48 51 Z|1",
                "6|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 59 60 51 68 48 68 C 42 66 40 58 48 51 Z|1",
                "7|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 45.71 65.03 34.78 62.1 33.28 59.5 C 32.01 53.3 37.94 47.57 48 51 Z|1",
                "6|4|0.72|0 -1.3 1.45 5.6 48 57|M 48 51 C 34.71 56.03 31.78 45.1 33.28 42.5 C 38.01 38.3 45.94 40.57 48 51 Z|1",
                "4|5|1|0 -1.3 1.45 5.6 48 57|M 54.8 51 C 54.8 54.76 51.76 57.8 48 57.8 C 44.24 57.8 41.2 54.76 41.2 51 C 41.2 47.24 44.24 44.2 48 44.2 C 51.76 44.2 54.8 47.24 54.8 51 Z|1",
                "7|-1|1|0 -1.3 1.45 5.6 48 57|M 47.7 49 C 47.7 49.94 46.94 50.7 46 50.7 C 45.06 50.7 44.3 49.94 44.3 49 C 44.3 48.06 45.06 47.3 46 47.3 C 46.94 47.3 47.7 48.06 47.7 49 Z M 52.2 52 C 52.2 52.66 51.66 53.2 51 53.2 C 50.34 53.2 49.8 52.66 49.8 52 C 49.8 51.34 50.34 50.8 51 50.8 C 51.66 50.8 52.2 51.34 52.2 52 Z",
                "3|6|1|0 -1.3 1.45 5.6 48 57|M 15.8 31 C 15.8 33.1 14.1 34.8 12 34.8 C 9.9 34.8 8.2 33.1 8.2 31 C 8.2 28.9 9.9 27.2 12 27.2 C 14.1 27.2 15.8 28.9 15.8 31 Z M 87.8 31 C 87.8 33.1 86.1 34.8 84 34.8 C 81.9 34.8 80.2 33.1 80.2 31 C 80.2 28.9 81.9 27.2 84 27.2 C 86.1 27.2 87.8 28.9 87.8 31 Z M 51.8 20 C 51.8 22.1 50.1 23.8 48 23.8 C 45.9 23.8 44.2 22.1 44.2 20 C 44.2 17.9 45.9 16.2 48 16.2 C 50.1 16.2 51.8 17.9 51.8 20 Z|1",
                "6|-1|1|-0.5 -1.8 4 4.5 48 31|M 28 22 L 28.88 25.12 L 32 26 L 28.88 26.88 L 28 30 L 27.12 26.88 L 24 26 L 27.12 25.12 Z M 67 17.8 L 67.7 20.3 L 70.2 21 L 67.7 21.7 L 67 24.2 L 66.3 21.7 L 63.8 21 L 66.3 20.3 Z M 57.5 11 C 57.5 11.83 56.83 12.5 56 12.5 C 55.17 12.5 54.5 11.83 54.5 11 C 54.5 10.17 55.17 9.5 56 9.5 C 56.83 9.5 57.5 10.17 57.5 11 Z M 34.3 14 C 34.3 14.72 33.72 15.3 33 15.3 C 32.28 15.3 31.7 14.72 31.7 14 C 31.7 13.28 32.28 12.7 33 12.7 C 33.72 12.7 34.3 13.28 34.3 14 Z"
            ]}
        case "Kitsune":
            return {nombre:nombre, paleta:"240F29 662647 A22539 E84738 FF8A45 FFD497 FFF4DA B59BFF 55304B", capas:[
                "2|4|0.9|0 0.6 -3.1 5.28 48 55|M 70.25 59.99 C 41.81 68.99 22.95 46.27 7.76 35.82 C 25.57 39.78 45.67 27.41 70.25 59.99 Z|1",
                "5|-1|1|0 0.6 -3.1 5.28 48 55|M 8.68 36.19 C 20.01 37.53 27.07 36.07 33.93 37.77 L 25.75 42.01 L 30.92 50.57 C 25.35 48.32 17.58 40.87 8.68 36.19 Z|1",
                "1|4|0.9|0 0.6 -3.1 5.01 48 55|M 66.65 66.1 C 36.82 66.4 25.42 39.15 13.95 24.72 C 29.83 33.71 52.67 27.76 66.65 66.1 Z|1",
                "4|-1|1|0 0.6 -3.1 5.01 48 55|M 14.73 25.35 C 25.17 29.94 32.35 30.6 38.42 34.23 L 29.35 35.9 L 31.79 45.59 C 27.13 41.82 21.87 32.42 14.73 25.35 Z|1",
                "2|4|0.9|0 0.6 -3.1 4.74 48 55|M 61.42 70.9 C 32.81 62.45 29.87 33.07 23.13 15.91 C 35.68 29.16 59.26 30.14 61.42 70.9 Z|1",
                "5|-1|1|0 0.6 -3.1 4.74 48 55|M 23.68 16.74 C 32.32 24.18 38.99 26.92 43.74 32.16 L 34.58 31.1 L 34.08 41.09 C 30.72 36.12 28.45 25.59 23.68 16.74 Z|1",
                "1|4|0.9|0 0.6 -3.1 4.470000000000001 48 55|M 55.02 73.95 C 30.12 57.51 35.91 28.55 34.47 10.17 C 42.6 26.51 64.87 34.34 55.02 73.95 Z|1",
                "4|-1|1|0 0.6 -3.1 4.470000000000001 48 55|M 34.76 11.13 C 40.85 20.77 46.43 25.34 49.43 31.74 L 40.98 28.05 L 37.58 37.45 C 35.83 31.72 36.73 20.98 34.76 11.13 Z|1",
                "2|4|0.9|0 0.6 3.1 4.2 48 55|M 48 75 C 29 52 43 26 47 8 C 50 26 69 40 48 75 Z|1",
                "5|-1|1|0 0.6 3.1 4.2 48 55|M 47 9 C 50 20 54 26 55 33 L 48 27 L 42 35 C 42 29 46 19 47 9 Z|1",
                "1|4|0.9|0 0.6 3.1 4.470000000000001 48 55|M 40.98 73.95 C 29.54 46.4 50.53 25.63 59.62 9.59 C 57.22 27.68 71.3 46.62 40.98 73.95 Z|1",
                "4|-1|1|0 0.6 3.1 4.470000000000001 48 55|M 59.32 10.54 C 58.98 21.94 61.05 28.85 59.96 35.83 L 55.02 28.05 L 46.94 33.94 C 48.69 28.21 55.44 19.81 59.32 10.54 Z|1",
                "2|4|0.9|0 0.6 3.1 4.74 48 55|M 34.58 70.9 C 31.69 41.2 57.83 27.48 71.22 14.79 C 63.64 31.39 71.56 53.62 34.58 70.9 Z|1",
                "5|-1|1|0 0.6 3.1 4.74 48 55|M 70.66 15.62 C 66.99 26.42 66.95 33.63 63.87 39.99 L 61.42 31.1 L 51.97 34.38 C 55.33 29.41 64.24 23.35 70.66 15.62 Z|1",
                "1|4|0.9|0 0.6 3.1 5.01 48 55|M 29.35 66.1 C 35.27 36.86 64.28 31.38 80.79 23.16 C 68.69 36.82 69.76 60.4 29.35 66.1 Z|1",
                "4|-1|1|0 0.6 3.1 5.01 48 55|M 80.01 23.79 C 73.35 33.05 71.2 39.93 66.39 45.11 L 66.65 35.9 L 56.66 36.27 C 61.32 32.49 71.61 29.31 80.01 23.79 Z|1",
                "2|4|0.9|0 0.6 3.1 5.28 48 55|M 25.75 59.99 C 39.96 33.76 69.31 37 87.49 33.96 C 71.93 43.49 66.07 66.35 25.75 59.99 Z|1",
                "5|-1|1|0 0.6 3.1 5.28 48 55|M 86.57 34.34 C 77.49 41.24 73.43 47.2 67.31 50.75 L 70.25 42.01 L 60.59 39.44 C 66.15 37.2 76.92 37.16 86.57 34.34 Z|1",
                "8|5|1.3|0 -0.9 1.4 6.2 48 52|M 20 19 L 41 34 L 55 34 L 76 19 L 74 50 L 81 58 C 65 77 57 82 48 87 C 39 82 31 77 15 58 L 22 50 Z|1",
                "6|0|1.2|0 -0.9 1.4 6.2 48 52|M 21 20 C 30 24 37 29 41 36 C 45 34 51 34 55 36 C 59 29 66 24 75 20 L 72 50 L 79 56 L 69 63 C 65 73 55 75 48 84 C 41 75 31 73 27 63 L 17 56 L 24 50 Z|1",
                "2|-1|1|0 -0.9 1.4 6.2 48 52|M 25 27 C 31 30 35 34 38 40 L 27 45 Z M 71 27 C 65 30 61 34 58 40 L 69 45 Z|1",
                "3|-1|1|0 -0.9 1.4 6.2 48 52|M 22 54 C 29 44 36 49 43 57 C 34 52 32 57 28 57 Z M 29 62 L 40 65 L 37 68 Z M 33 69 L 41 70 L 43 74 Z M 74 54 C 67 44 60 49 53 57 C 62 52 64 57 68 57 Z M 67 62 L 56 65 L 59 68 Z M 63 69 L 55 70 L 53 74 Z",
                "0|-1|1|0 -0.9 1.4 6.2 48 52|M 26 55 C 30 59 36 52 43 60 C 36 59 34 65 26 55 Z M 70 55 C 66 59 60 52 53 60 C 60 59 62 65 70 55 Z",
                "-1|5|1.05|0 -0.9 1.4 6.2 48 52|M 30 58 L 37 58 M 27 32 L 31 36 M 66 58 L 59 58 M 69 32 L 65 36",
                "3|2|0.75|0 -0.9 1.4 6.2 48 52|M 48 36 L 54 45 L 48 53 L 42 45 Z|1",
                "5|-1|1|0 -0.9 1.4 6.2 48 52|M 48 40.7 L 48.95 44.05 L 52.3 45 L 48.95 45.95 L 48 49.3 L 47.05 45.95 L 43.7 45 L 47.05 44.05 Z",
                "0|-1|1|0 -0.9 1.4 6.2 48 52|M 43 69 C 44 66 52 66 53 69 L 48 73 Z",
                "-1|2|0.9|0 -0.9 1.4 6.2 48 52|M 48 72 L 48 75 M 43 76 C 47 77 48 74 48 74 C 48 74 49 77 53 76",
                "7|-1|1|0 -1.5 2 4 48 48|M 11 59.6 L 11.75 62.25 L 14.4 63 L 11.75 63.75 L 11 66.4 L 10.25 63.75 L 7.6 63 L 10.25 62.25 Z M 85 59.6 L 85.75 62.25 L 88.4 63 L 85.75 63.75 L 85 66.4 L 84.25 63.75 L 81.6 63 L 84.25 62.25 Z M 15 74.5 L 15.55 76.45 L 17.5 77 L 15.55 77.55 L 15 79.5 L 14.45 77.55 L 12.5 77 L 14.45 76.45 Z"
            ]}
        case "Jardín de Jade":
            return {nombre:nombre, paleta:"0D302C 126651 189B71 65D597 B5EFAC E6FFE5 D9A765", capas:[
                "-1|2|1.3|0 -0.8 0 6 48 48|M 83 43 C 83 62.33 67.33 78 48 78 C 28.67 78 13 62.33 13 43 C 13 23.67 28.67 8 48 8 C 67.33 8 83 23.67 83 43 Z",
                "-1|4|1.3|0 -0.8 0 6 48 48|M 20 24 C 30 11 44 5 58 10",
                "6|0|1.3|0 -0.8 0 6 48 48|M 34 71 C 62 49 25 52 34 31 C 35 51 61 39 55 19 C 66 40 40 38 55 54 C 61 47 72 49 77 37 C 76 54 48 52 57 71 Z|1",
                "2|0|1.1|0 -0.8 0 6 48 48|M 8.2 42.09 C 5 37.91 12.2 35.13 15.4 35.13 C 19.4 28.17 29 30.26 33 34.43 C 44.2 35.13 45 43.48 36.2 44.17 L 13.8 44.17 C 10.6 44.17 9 43.48 8.2 42.09 Z|1",
                "-1|4|1.9|0 -0.8 0 6 48 48|M 10.6 39.3 C 12.2 37.22 14.6 37.22 17 37.22 C 21 31.65 28.2 32.35 31.4 35.83 L 35.4 36.52",
                "1|0|1.1|0 -0.8 0 6 48 48|M 48.05 41.48 C 44.25 36.52 52.8 33.22 56.6 33.22 C 61.35 24.96 72.75 27.43 77.5 32.39 C 90.8 33.22 91.75 43.13 81.3 43.96 L 54.7 43.96 C 50.9 43.96 49 43.13 48.05 41.48 Z|1",
                "-1|4|1.9|0 -0.8 0 6 48 48|M 50.9 38.17 C 52.8 35.7 55.65 35.7 58.5 35.7 C 63.25 29.09 71.8 29.91 75.6 34.04 L 80.35 34.87",
                "2|0|1.1|0 -0.8 0 6 48 48|M 27.9 24.87 C 23.5 19.13 33.4 15.3 37.8 15.3 C 43.3 5.74 56.5 8.61 62 14.35 C 77.4 15.3 78.5 26.78 66.4 27.74 L 35.6 27.74 C 31.2 27.74 29 26.78 27.9 24.87 Z|1",
                "-1|4|1.9|0 -0.8 0 6 48 48|M 31.2 21.04 C 33.4 18.17 36.7 18.17 40 18.17 C 45.5 10.52 55.4 11.48 59.8 16.26 L 65.3 17.22",
                "2|0|1.1|0 -0.8 0 6 48 48|M 17.2 32.09 C 14 27.91 21.2 25.13 24.4 25.13 C 28.4 18.17 38 20.26 42 24.43 C 53.2 25.13 54 33.48 45.2 34.17 L 22.8 34.17 C 19.6 34.17 18 33.48 17.2 32.09 Z|1",
                "-1|4|1.9|0 -0.8 0 6 48 48|M 19.6 29.3 C 21.2 27.22 23.6 27.22 26 27.22 C 30 21.65 37.2 22.35 40.4 25.83 L 44.4 26.52",
                "2|0|1.1|0 -0.8 0 6 48 48|M 52.35 52.7 C 49.75 49.3 55.6 47.04 58.2 47.04 C 61.45 41.39 69.25 43.09 72.5 46.48 C 81.6 47.04 82.25 53.83 75.1 54.39 L 56.9 54.39 C 54.3 54.39 53 53.83 52.35 52.7 Z|1",
                "-1|4|1.9|0 -0.8 0 6 48 48|M 54.3 50.43 C 55.6 48.74 57.55 48.74 59.5 48.74 C 62.75 44.22 68.6 44.78 71.2 47.61 L 74.45 48.17",
                "1|3|1.5|0 -0.8 0 6 48 48|M 24 70 L 72 70 L 66 82 L 30 82 Z|1",
                "-1|6|3|0 -0.8 0 6 48 48|M 22 69 L 74 69 M 32 84 L 38 84 M 58 84 L 64 84",
                "4|-1|1|0 -0.8 0 6 48 48|M 48 72.25 C 48.3 74.95 48.72 75.55 51 76 C 48.81 76.38 48.3 77.01 48 79.75 C 47.7 77.01 47.19 76.38 45 76 C 47.19 75.63 47.7 74.99 48 72.25 Z",
                "5|-1|1|0 0 7 3.8 73 18 0.25 0.25|M 73 14.25 C 73.3 16.95 73.72 17.55 76 18 C 73.81 18.38 73.3 19.01 73 21.75 C 72.7 19.01 72.19 18.38 70 18 C 72.19 17.63 72.7 16.99 73 14.25 Z"
            ]}
        case "Cobre Orbital":
            return {nombre:nombre, paleta:"351622 793D38 AC563F D37D52 EBA36D FFC68E FFEBC4", capas:[
                "-1|4|1.8|0 -0.8 0 6 48 48|M 89.11 29.7 C 92.03 36.26 75.99 49.77 53.29 59.88 C 30.59 69.98 9.81 72.86 6.89 66.3 C 3.97 59.74 20.01 46.23 42.71 36.12 C 65.41 26.02 86.19 23.14 89.11 29.7 Z",
                "2|5|1.6|0 -0.8 0 6 48 48|M 77 48 C 77 64.02 64.02 77 48 77 C 31.98 77 19 64.02 19 48 C 19 31.98 31.98 19 48 19 C 64.02 19 77 31.98 77 48 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 21 43 C 24 28 39 16 55 21 C 65 24 71 31 73 38 C 55 28 41 51 21 43 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 30 69 C 52 67 71 51 77 45 C 79 69 54 86 30 69 Z|1",
                "-1|5|2.1|0 -0.8 0 6 48 48|M 22 40 C 33 43 48 29 66 30 M 39 73 C 54 69 64 61 72 58 M 25 35 C 31 25 40 22 47 22",
                "-1|0|5.6|0 -0.8 0 6 48 48|M 6.89 66.3 C 13.8 81.83 96.02 45.23 89.11 29.7",
                "-1|5|2.9|0 -0.8 0 6 48 48|M 6.89 66.3 C 13.8 81.83 96.02 45.23 89.11 29.7",
                "-1|6|1.15|0 -0.8 0 6 48 48|M 14.81 69.34 C 34.41 71.56 75.21 50.11 83.23 41.07",
                "4|6|1.2|1 -1 0 6 21 20|M 26 20 C 26 22.76 23.76 25 21 25 C 18.24 25 16 22.76 16 20 C 16 17.24 18.24 15 21 15 C 23.76 15 26 17.24 26 20 Z|1",
                "6|-1|1|0 0 7 3.8 77 18 0.25 0.25|M 77 13 C 77.4 16.6 77.96 17.4 81 18 C 78.08 18.5 77.4 19.35 77 23 C 76.6 19.35 75.92 18.5 73 18 C 75.92 17.5 76.6 16.65 77 13 Z",
                "4|-1|1|0 0 7 3.8 74 73 0.25 0.25|M 74 69.25 C 74.3 71.95 74.72 72.55 77 73 C 74.81 73.38 74.3 74.01 74 76.75 C 73.7 74.01 73.19 73.38 71 73 C 73.19 72.63 73.7 71.99 74 69.25 Z"
            ]}
        case "Tinta Lunar":
            return {nombre:nombre, paleta:"11142B 263565 405BA1 8099E2 B2CFFB F2F2FF D3A4EF", capas:[
                "1|3|1.25|0 -1.1 1.4 6 42 45|M 11 46 C 11 27 29 9 51 10 C 21 28 39 68 70 57 C 57 87 10 78 11 46 Z|1",
                "4|5|0.9|0 -1.1 1.4 6 42 45|M 16 43 C 17 25 31 15 47 12 C 24 31 37 64 67 59 C 53 77 15 71 16 43 Z|1",
                "3|-1|1|0 -1.1 1.4 6 42 45|M 16 43 C 19 56 29 64 48 65 C 35 73 15 59 16 43 Z|1",
                "5|-1|1|0 0.6 3 5 54 30 0.07 0.07|M 56 26.7 L 57.17 30.83 L 61.3 32 L 57.17 33.17 L 56 37.3 L 54.83 33.17 L 50.7 32 L 54.83 30.83 Z M 68 13 L 68.66 15.34 L 71 16 L 68.66 16.66 L 68 19 L 67.34 16.66 L 65 16 L 67.34 15.34 Z M 46 42.7 L 46.51 44.49 L 48.3 45 L 46.51 45.51 L 46 47.3 L 45.49 45.51 L 43.7 45 L 45.49 44.49 Z",
                "2|4|1|0 -0.6 2.4 5 58 66|M 44 75 C 64 63 57 30 88 22 C 83 32 88 44 75 52 L 80 52 C 71 66 60 63 44 75 Z|1",
                "6|-1|1|0 -0.6 2.4 5 58 66|M 46 73 C 59 59 63 45 86 25 C 82 35 73 41 75 47 L 67 48 L 72 50 C 69 56 55 65 46 73 Z|1",
                "-1|5|1.15|0 -0.6 2.4 5 58 66|M 40 78 C 56 64 66 42 85 27 M 61 55 L 62 46 M 68 44 L 75 42",
                "3|-1|1|1.6 0 0 5 48 80|M 9 79 C 29 74 49 80 68 76 C 80 74 89 78 72 80 C 62 82 41 79 28 83 Z|1",
                "-1|4|1|0 0 0 0 0 0|M 27 86 C 38 84 61 88 71 84 M 7 75 L 24 74",
                "5|-1|1|0 -0.6 2.4 5 58 66|M 41.1 77 C 41.1 77.66 40.16 78.2 39 78.2 C 37.84 78.2 36.9 77.66 36.9 77 C 36.9 76.34 37.84 75.8 39 75.8 C 40.16 75.8 41.1 76.34 41.1 77 Z"
            ]}
        case "Monocromo":
            return {nombre:nombre, paleta:"141923 323C4B 566378 8797AC BCCAD5 F8FCFF", capas:[
                "4|-1|1|0 0 0 0 48 48|M 81 84 C 81 85.66 66.23 87 48 87 C 29.77 87 15 85.66 15 84 C 15 82.34 29.77 81 48 81 C 66.23 81 81 82.34 81 84 Z|1",
                "1|0|2|0 -0.8 0 6 48 48|M 23 73 C 25 59 45 60 48 41 L 32 48 L 23 55 L 12 48 L 16 39 L 35 23 L 34 10 L 45 16 L 51 9 L 54 18 C 75 20 83 48 69 73 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 23 73 C 26 60 47 60 48 41 C 57 37 61 34 60 28 C 71 42 57 60 51 73 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 15 43 L 37 24 L 36 15 L 45 21 L 52 16 L 51 22 L 40 28 L 36 34 L 19 47 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 32 32 L 42 28 L 37 34 L 32 34 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 21.8 44 C 21.8 44.77 20.99 45.4 20 45.4 C 19.01 45.4 18.2 44.77 18.2 44 C 18.2 43.23 19.01 42.6 20 42.6 C 20.99 42.6 21.8 43.23 21.8 44 Z|1",
                "-1|4|1.45|0 -0.8 0 6 48 48|M 50 20 C 68 20 78 46 64 66 M 24 48 L 31 44 M 33 67 C 45 62 54 55 55 47",
                "0|-1|1|0 -0.8 0 6 48 48|M 24 70 L 71 70 L 76 77 L 76 82 L 19 82 L 19 77 Z|1",
                "-1|3|2.1|0 -0.8 0 6 48 48|M 26 73 L 69 73 M 23 78 L 72 78",
                "3|-1|1|0 0 7 3.8 75 22 0.25 0.25|M 75 17 C 75.4 20.6 75.96 21.4 79 22 C 76.08 22.5 75.4 23.35 75 27 C 74.6 23.35 73.92 22.5 71 22 C 73.92 21.5 74.6 20.65 75 17 Z"
            ]}
        case "Atardecer":
            return {nombre:nombre, paleta:"46203E 773253 BB5263 E77A61 FFAD60 FFE2A2 FFF9D8", capas:[
                "4|3|1|0 -0.8 0 6 48 48|M 81 40 C 81 55.46 68.46 68 53 68 C 37.54 68 25 55.46 25 40 C 25 24.54 37.54 12 53 12 C 68.46 12 81 24.54 81 40 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 76 37 C 76 49.7 65.7 60 53 60 C 40.3 60 30 49.7 30 37 C 30 24.3 40.3 14 53 14 C 65.7 14 76 24.3 76 37 Z|1",
                "-1|2|1.8|0 0 0 0 48 48|M 8 52 L 25 52 M 63 44 L 84 44 M 67 49 L 87 49 M 12 58 L 82 58",
                "2|-1|1|0 -0.8 0 6 48 48|M 11 57 C 16 49 27 51 34 44 C 40 38 49 53 56 51 C 70 49 78 38 85 42 L 85 59 L 11 59 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 9 60 C 20 54 37 54 50 58 C 64 61 73 56 87 57 L 80 64 L 16 64 Z|1",
                "6|0|1.35|0 -0.8 0 6 48 48|M 45 26 C 41 40 30 47 26 58 L 45 58 Z|1",
                "3|0|1.35|0 -0.8 0 6 48 48|M 50 34 L 50 58 L 68 58 C 63 47 54 46 50 34 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 21 62 L 74 62 L 64 71 L 31 71 Z|1",
                "-1|0|1.8|0 -0.8 0 6 48 48|M 47 23 L 47 62 M 15 32 C 19 31 22 33 23 35 C 24 31 27 29 31 29 M 67 18 C 70 17 72 18 74 20 L 79 16",
                "-1|5|1.6|0 -0.8 0 6 48 48|M 29 65 L 65 65",
                "-1|2|1.4|0 0 0 0 48 48|M 18 74 C 33 73 63 75 78 74 M 30 78 L 51 78 M 55.8 78 L 66 78 M 39 82 L 57 82",
                "-1|4|2|0 0 0 0 48 48|M 28 74 L 47 74 M 46 78 L 59 78"
            ]}
        case "Melocotón":
            return {nombre:nombre, paleta:"61342D A6534B E98466 FFB18B FFF0C9 906E66 FFDCC8", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.8|1 0 4 4.1 50 24|M 48 34 C 65 25 83 40 77 57 C 73 70 60 75 49 81 C 32 78 17 61 19 46 C 20 34 36 29 48 34 Z",
                "-1|5|2.25|1 0 4 4.1 50 24|M 51 27 C 57.3545 28.7222 68.7945 24.0422 73 18 C 66.8655 16.1878 54.7655 21.1378 51 27 Z",
                "-1|0|4|0 0 0 0 0 0|M 15 23 C 37 31 56 24 78 12",
                "-1|1|3|1 0 4 4.1 50 24|M 50 24 L 48 38",
                "2|1|2|1 0 4 4.1 50 24|M 48 34 C 65 25 83 40 77 57 C 73 70 60 75 49 81 C 32 78 17 61 19 46 C 20 34 36 29 48 34 Z|1",
                "3|6|0.45|1 0 4 4.1 50 24|M 28 40 C 38 29 49 37 49 40 C 39 38 31 49 28 58 C 24 53 24 46 28 40 Z|1",
                "-1|1|1.5|1 0 4 4.1 50 24|M 54 37 C 44 49 59 60 48 74",
                "0|-1|1.4|1 0 4 4.1 50 24|M 51 27 C 57.3545 28.7222 68.7945 24.0422 73 18 C 66.8655 16.1878 54.7655 21.1378 51 27 Z|1"
            ]}
        case "Desierto":
            return {nombre:nombre, paleta:"4C2222 793A27 9B4D26 C86B2D E59339 F7C167 FFDD91 FFF0C1 226572 4FA09B", capas:[
                "5|3|1.25|0 0 0 0 0 0|M 85 45 C 85 65.99 67.99 83 47 83 C 26.01 83 9 65.99 9 45 C 9 24.01 26.01 7 47 7 C 67.99 7 85 24.01 85 45 Z|1",
                "6|-1|1|0 0 0 0 0 0|M 80 45 C 80 63.23 65.23 78 47 78 C 28.77 78 14 63.23 14 45 C 14 26.77 28.77 12 47 12 C 65.23 12 80 26.77 80 45 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 44 31 C 44 37.63 38.63 43 32 43 C 25.37 43 20 37.63 20 31 C 20 24.37 25.37 19 32 19 C 38.63 19 44 24.37 44 31 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 5 63 C 29 55 33 36 58 55 L 89 61 L 74 75 L 29 81 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 7 64 C 27 61 38 43 55 54 C 36 52 38 66 8 68 Z",
                "3|1|1.25|0 0 0 0 0 0|M 8 67 C 31 64 51 76 90 55 C 81 88 34 101 8 67 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 10 68 C 39 70 42 76 87 59 C 63 79 47 66 31 81 Z",
                "1|0|1.35|0 0 0 0 0 0|M 23 56 C 19 47 22 41 31 41 C 36 40 36 31 43 31 C 51 31 50 42 58 43 C 67 44 61 24 72 24 L 75 21 L 75 25 L 83 29 L 82 33 L 75 33 C 70 33 71 52 64 55 L 63 66 L 68 72 L 61 72 L 57 65 L 56 56 L 51 56 L 50 66 L 54 70 L 48 70 L 46 57 L 35 56 L 29 64 L 30 71 L 25 71 L 25 63 L 28 55 L 23 64 L 20 68 L 23 72 L 16 72 L 16 68 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 25 47 L 33 42 C 37 41 38 32 43 33 C 49 34 48 44 55 44 L 42 46 L 30 46 Z M 58 46 C 70 48 64 29 71 27 L 75 28 C 67 31 75 50 59 51 Z",
                "-1|0|1.3|0 0 0 0 0 0|M 24 45 C 18 44 19 54 14 56",
                "0|-1|1|0 0 0 0 0 0|M 75.6 29.3 C 75.6 29.91 75.11 30.4 74.5 30.4 C 73.89 30.4 73.4 29.91 73.4 29.3 C 73.4 28.69 73.89 28.2 74.5 28.2 C 75.11 28.2 75.6 28.69 75.6 29.3 Z",
                "8|0|1|0 0 0 0 0 0|M 33 44 L 52 44 L 51 52 L 42 56 L 33 52 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 36 46 L 49 46 L 42 52 Z",
                "-1|7|0.94|0 0 0 0 0 0|M 37 53 L 37 56 M 42 55 L 42 58 M 47 54 L 47 56",
                "-1|1|1.24|0 0 0 0 0 0|M 19 75 C 37 68 50 83 79 73 M 32 83 C 42 85 51 86 65 81 M 38 20 L 42 22 L 46 19 M 50 14 L 53 16 L 56 14",
                "7|-1|1|0 0 0 3.7 18 42 0.23 0.23|M 18 38.9 C 18.37 41.29 18.56 41.63 20.54 42 C 18.56 42.37 18.37 42.71 18 45.1 C 17.63 42.71 17.44 42.37 15.46 42 C 17.44 41.63 17.63 41.29 18 38.9 Z"
            ]}
        case "Tropical":
            return {nombre:nombre, paleta:"0B2433 173C48 116458 18976D 9CCA40 FFE582 FFFBDC FFAC27 FF6525 D82E39 48CDD1 2D5486", capas:[
                "3|2|1.4|0 0 0 0 0 0|M 29 81 C 9 75 4 54 4 32 L 17 39 L 5 24 C 15 26 21 30 26 36 L 19 17 C 35 24 44 53 29 81 Z|1",
                "-1|4|1.2|0 0 0 0 0 0|M 11 34 C 22 45 27 55 29 74 M 10 48 L 23 55 M 14 59 L 26 66 M 25 42 L 24 54",
                "-1|0|5|0 0 0 0 0 0|M 8 86 C 34 77 60 80 89 65",
                "-1|2|1.7|0 0 0 0 0 0|M 9 85 C 34 76 62 79 89 64",
                "4|2|1.2|0 0 0 0 0 0|M 63 74 C 64 60 78 55 89 46 C 86 69 76 75 63 74 Z|1",
                "-1|2|1.2|0 0 0 0 0 0|M 63 74 L 81 58",
                "0|-1|1|0 0 0 0 0 0|M 33 66 L 21 92 L 33 89 L 39 78 L 43 81 L 50 65 Z",
                "0|0|1.6|0 0 0 0 0 0|M 26 69 C 32 55 24 37 29 23 C 36 5 61 9 67 27 C 65 42 59 42 63 54 C 71 77 44 82 26 69 Z|1 0 0 11",
                "6|-1|1|0 0 0 0 0 0|M 33 29 C 30 17 48 9 57 20 L 61 34 C 49 48 68 56 57 69 C 46 66 47 53 42 45 C 38 38 34 37 33 29 Z|6 6 5 7",
                "9|-1|1|0 0 0 0 0 0|M 51 67 C 57 69 61 64 63 60 C 67 67 61 73 54 74 Z",
                "7|0|1.7|0 0 0 0 0 0|M 53 18 C 74 5 96 18 91 47 C 80 39 66 37 53 40 L 48 31 Z|5 7 8 9",
                "5|-1|1|0 0 0 0 0 0|M 52 29 L 56 20 C 66 16 75 13 83 20 C 71 18 59 27 52 29 Z",
                "0|-1|1|0 0 0 0 0 0|M 78 15 C 90 19 94 32 91 47 L 82 41 C 84 32 83 24 78 15 Z",
                "-1|0|1.45|0 0 0 0 0 0|M 50 32 C 63 33 76 27 86 37",
                "-1|6|1.5|0 0 0 0 0 0|M 58 21 C 64 18 72 17 76 18",
                "10|0|1.25|0 0 0 0 0 0|M 48 26 C 48 29.31 45.31 32 42 32 C 38.69 32 36 29.31 36 26 C 36 22.69 38.69 20 42 20 C 45.31 20 48 22.69 48 26 Z|1",
                "0|-1|1|0 0 0 0 0 0|M 45.8 26 C 45.8 28.1 44.1 29.8 42 29.8 C 39.9 29.8 38.2 28.1 38.2 26 C 38.2 23.9 39.9 22.2 42 22.2 C 44.1 22.2 45.8 23.9 45.8 26 Z",
                "6|-1|1|0 0 0 0 0 0|M 44.85 24.5 C 44.85 25.3 44.2 25.95 43.4 25.95 C 42.6 25.95 41.95 25.3 41.95 24.5 C 41.95 23.7 42.6 23.05 43.4 23.05 C 44.2 23.05 44.85 23.7 44.85 24.5 Z",
                "1|0|1.25|0 0 0 0 0 0|M 38 40 C 49 43 45 64 22 79 C 26 61 21 40 38 40 Z|11 1 0",
                "2|-1|1|0 0 0 0 0 0|M 27 67 C 30 55 26 47 38 44 C 32 48 35 56 27 67 Z",
                "-1|10|1.07|0 0 0 0 0 0|M 28 66 L 30 53 M 30 71 C 36 61 38 57 38 50 M 33 69 L 42 56",
                "-1|7|2.1|0 0 0 0 0 0|M 42 74 L 43 81 M 46 74 L 48 80 M 56 72 L 58 78 M 60 71 L 62 77",
                "9|0|1|0 0 0 0 0 0|M 65 80 C 73 73 84 78 91 68 C 91 76 85 81 77 82 L 85 84 C 79 89 69 86 65 80 Z|1",
                "-1|7|1.3|0 0 0 0 0 0|M 70 80 L 85 76 M 72 82 L 79 84"
            ]}
        case "Naranja":
            return {nombre:nombre, paleta:"853C20 B85C27 EF922F FFBD4E FFF2BC AA6F54 FFD79D", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.15|0 0.8 6 6 48 48|M 77.00 51.00 C 77.00 67.57 63.57 81.00 47.00 81.00 C 30.43 81.00 17.00 67.57 17.00 51.00 C 17.00 34.43 30.43 21.00 47.00 21.00 C 63.57 21.00 77.00 34.43 77.00 51.00 Z",
                "-1|5|2.25|0 0.8 6 6 48 48|M 49 21 C 55.5487 23.939 66.9887 19.779 71 13 C 64.6713 9.98103 52.5713 14.381 49 21 Z",
                "1|6|0.45|0 0.8 6 6 48 48|M 77.00 51.00 C 77.00 67.57 63.57 81.00 47.00 81.00 C 30.43 81.00 17.00 67.57 17.00 51.00 C 17.00 34.43 30.43 21.00 47.00 21.00 C 63.57 21.00 77.00 34.43 77.00 51.00 Z|1",
                "3|6|0.45|0 0.8 6 6 48 48|M 74.00 51.00 C 74.00 65.91 61.91 78.00 47.00 78.00 C 32.09 78.00 20.00 65.91 20.00 51.00 C 20.00 36.09 32.09 24.00 47.00 24.00 C 61.91 24.00 74.00 36.09 74.00 51.00 Z|1",
                "4|-1|1.3|0 0.8 6 6 48 48|M 71.00 51.00 C 71.00 64.25 60.25 75.00 47.00 75.00 C 33.75 75.00 23.00 64.25 23.00 51.00 C 23.00 37.75 33.75 27.00 47.00 27.00 C 60.25 27.00 71.00 37.75 71.00 51.00 Z",
                "3|-1|1|0 0.8 6 6 48 48|M 50.8756 51.9896 L 69 51 L 69.2417 56.8573 L 66.1464 61.8358 Z|1",
                "2|-1|1|0 0.8 6 6 48 48|M 49.3328 54.2493 L 63.853 65.1413 L 60.2731 69.7836 L 54.7019 71.6078 Z|1",
                "3|-1|1|0 0.8 6 6 48 48|M 46.6984 54.9886 L 50.8203 72.6658 L 45.0939 73.9209 L 39.6536 71.7372 Z|1",
                "2|-1|1|0 0.8 6 6 48 48|M 44.2051 53.8616 L 36 70.0526 L 30.8066 67.3332 L 28.0427 62.1634 Z|1",
                "3|-1|1|0 0.8 6 6 48 48|M 43.0196 51.3956 L 26.3268 58.5244 L 24.0964 53.1031 L 25.3022 47.3662 Z|1",
                "2|-1|1|0 0.8 6 6 48 48|M 43.6965 48.7445 L 26.3268 43.4756 L 28.103 37.8889 L 32.7143 34.2692 Z|1",
                "3|-1|1|0 0.8 6 6 48 48|M 45.9192 47.1488 L 36 31.9474 L 40.9517 28.8095 L 46.8108 29.0008 Z|1",
                "2|-1|1|0 0.8 6 6 48 48|M 48.6476 47.3551 L 50.8203 29.3342 L 56.6305 30.1133 L 60.9959 34.026 Z|1",
                "3|-1|1|0 0.8 6 6 48 48|M 50.605 49.2669 L 63.853 36.8587 L 67.8031 41.1902 L 68.6321 46.9936 Z|1",
                "0|-1|1.4|0 0.8 6 6 48 48|M 49 21 C 55.5487 23.939 66.9887 19.779 71 13 C 64.6713 9.98103 52.5713 14.381 49 21 Z|1",
                "-1|0|2.4|0 0.8 6 6 48 48|M 49 22 L 56 13"
            ]}
        case "Mostaza":
            return {nombre:nombre, paleta:"412639 72382B AC5725 D8881B F7BD24 FFDF6B FFF6CC 657D35 99A447 448796", capas:[
                "7|0|1.3|0 0 0 0 0 0|M 5 80 C 26 52 38 79 60 65 C 69 59 83 63 91 80 L 64 88 L 34 88 Z|1",
                "8|-1|1|0 0 0 0 0 0|M 8 80 C 26 70 52 73 66 64 L 54 75 L 37 83 Z",
                "6|0|1.6|0 0 0 0 0 0|M 36 40 L 60 40 L 68 80 L 28 80 Z|5 6 5 3",
                "2|-1|1|0 0 0 0 0 0|M 55 43 L 60 44 L 67 79 L 58 79 Z",
                "1|0|1.25|0 0 0 0 0 0|M 27 44 C 30 32 40 30 48 20 C 56 30 66 32 69 44 L 66 46 L 30 46 Z|2 1 0",
                "-1|4|1.2|0 0 0 0 0 0|M 32 40 C 35 34 43 33 47 26 M 30 43 L 66 43",
                "0|-1|1|0 0 0 0 0 0|M 42 80 L 42 70 C 42 61 54 61 54 70 L 54 80 Z",
                "-1|2|1.1|0 0 0 0 0 0|M 44 78 L 44 70 C 44 64 52 64 52 70",
                "5|-1|1|0 0 0 0 0 0|M 51.2 73 C 51.2 73.66 50.66 74.2 50 74.2 C 49.34 74.2 48.8 73.66 48.8 73 C 48.8 72.34 49.34 71.8 50 71.8 C 50.66 71.8 51.2 72.34 51.2 73 Z",
                "-1|1|1.4|0 0 0 0 0 0|M 30 61 L 66 61 M 31 57 L 65 57 M 35 57 L 35 61 M 42 57 L 42 61 M 54 57 L 54 61 M 61 57 L 61 61",
                "9|0|1|0 0 0 0 0 0|M 45 48 L 51 48 L 51 54 L 45 54 Z",
                "5|0|1.3|0 0 0 26 48 40 0 0 1|M 49.97 35.3 L 67.3 9.6 L 74.47 16.85 L 60.51 33.97 L 54.98 31.44 L 51.63 36.41 Z M 52.7 41.97 L 78.4 59.3 L 71.15 66.47 L 54.03 52.51 L 56.56 46.98 L 51.59 43.63 Z M 46.03 44.7 L 28.7 70.4 L 21.53 63.15 L 35.49 46.03 L 41.02 48.56 L 44.37 43.59 Z M 43.3 38.03 L 17.6 20.7 L 24.85 13.53 L 41.97 27.49 L 39.44 33.02 L 44.41 36.37 Z|6 5 4",
                "-1|2|0.96|0 0 0 26 48 40 0 0 1|M 69.23 12.1 L 56.37 31.17 M 64.78 15.13 L 70.85 20.43 M 61.98 19.27 L 68.05 24.58 M 59.18 23.42 L 64.43 28.16 M 56.39 27.56 L 61.63 32.31 M 75.9 61.23 L 56.83 48.37 M 72.87 56.78 L 67.57 62.85 M 68.73 53.98 L 63.42 60.05 M 64.58 51.18 L 59.84 56.43 M 60.44 48.39 L 55.69 53.63 M 26.77 67.9 L 39.63 48.83 M 31.22 64.87 L 25.15 59.57 M 34.02 60.73 L 27.95 55.42 M 36.82 56.58 L 31.57 51.84 M 39.61 52.44 L 34.37 47.69 M 20.1 18.77 L 39.17 31.63 M 23.13 23.22 L 28.43 17.15 M 27.27 26.02 L 32.58 19.95 M 31.42 28.82 L 36.16 23.57 M 35.56 31.61 L 40.31 26.37",
                "-1|0|1.8|0 0 0 26 48 40 0 0 1|M 67.3 9.6 L 48.85 36.95 M 78.4 59.3 L 51.05 40.85 M 28.7 70.4 L 47.15 43.05 M 17.6 20.7 L 44.95 39.15",
                "3|0|1.45|0 0 0 0 0 0|M 53 40 C 53 42.76 50.76 45 48 45 C 45.24 45 43 42.76 43 40 C 43 37.24 45.24 35 48 35 C 50.76 35 53 37.24 53 40 Z|1",
                "6|-1|1|0 0 0 0 0 0|M 50 40 C 50 41.1 49.1 42 48 42 C 46.9 42 46 41.1 46 40 C 46 38.9 46.9 38 48 38 C 49.1 38 50 38.9 50 40 Z",
                "-1|1|1.28|0 0 0 0 0 0|M 22 84 L 15 52 M 74 84 L 81 52",
                "4|2|0.85|0 0 0 0 0 0|M 16 60 C 11 58 11 55 11 52 C 15 53 16 57 16 60 Z M 16 60 C 16 55 19 52 22 51 C 22 55 19 58 16 60 Z M 80 60 C 85 58 85 55 85 52 C 81 53 80 57 80 60 Z M 80 60 C 80 55 77 52 74 51 C 74 55 77 58 80 60 Z",
                "4|2|0.85|0 0 0 0 0 0|M 17 65 C 12 63 12 60 12 57 C 16 58 17 62 17 65 Z M 17 65 C 17 60 20 57 23 56 C 23 60 20 63 17 65 Z M 79 65 C 84 63 84 60 84 57 C 80 58 79 62 79 65 Z M 79 65 C 79 60 76 57 73 56 C 73 60 76 63 79 65 Z",
                "4|2|0.85|0 0 0 0 0 0|M 18 70 C 13 68 13 65 13 62 C 17 63 18 67 18 70 Z M 18 70 C 18 65 21 62 24 61 C 24 65 21 68 18 70 Z M 78 70 C 83 68 83 65 83 62 C 79 63 78 67 78 70 Z M 78 70 C 78 65 75 62 72 61 C 72 65 75 68 78 70 Z",
                "4|2|0.85|0 0 0 0 0 0|M 19 75 C 14 73 14 70 14 67 C 18 68 19 72 19 75 Z M 19 75 C 19 70 22 67 25 66 C 25 70 22 73 19 75 Z M 77 75 C 82 73 82 70 82 67 C 78 68 77 72 77 75 Z M 77 75 C 77 70 74 67 71 66 C 71 70 74 73 77 75 Z",
                "-1|0|1.3|0 0 0 0 0 0|M 21 81 L 75 81",
                "-1|3|1.6|0 0 0 0 0 0|M 32 85 L 64 85"
            ]}
        case "Miel":
            return {nombre:nombre, paleta:"341E30 6F3128 B8541A EC8717 FFC232 FFE793 FFFFF4 8FCDD6 CDF5E9 B67431", capas:[
                "5|3|1.2|0 0 0 0 0 0|M 20.79 65.5 L 13 70 L 5.21 65.5 L 5.21 56.5 L 13 52 L 20.79 56.5 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 18.3 64.06 L 13 67.12 L 7.7 64.06 L 7.7 57.94 L 13 54.88 L 18.3 57.94 Z",
                "-1|6|1|0 0 0 0 0 0|M 8.5 58.39 L 13 56.05",
                "5|3|1.2|0 0 0 0 0 0|M 28.93 80 L 22 84 L 15.07 80 L 15.07 72 L 22 68 L 28.93 72 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 26.71 78.72 L 22 81.44 L 17.29 78.72 L 17.29 73.28 L 22 70.56 L 26.71 73.28 Z",
                "-1|6|1|0 0 0 0 0 0|M 18 73.68 L 22 71.6",
                "5|3|1.2|0 0 0 0 0 0|M 82.93 79 L 76 83 L 69.07 79 L 69.07 71 L 76 67 L 82.93 71 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 80.71 77.72 L 76 80.44 L 71.29 77.72 L 71.29 72.28 L 76 69.56 L 80.71 72.28 Z",
                "-1|6|1|0 0 0 0 0 0|M 72 72.68 L 76 70.6",
                "5|3|1.2|0 0 0 0 0 0|M 90.79 63.5 L 83 68 L 75.21 63.5 L 75.21 54.5 L 83 50 L 90.79 54.5 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 88.3 62.06 L 83 65.12 L 77.7 62.06 L 77.7 55.94 L 83 52.88 L 88.3 55.94 Z",
                "-1|6|1|0 0 0 0 0 0|M 78.5 56.39 L 83 54.05",
                "5|3|1.2|0 0 0 0 0 0|M 78.2 19 L 73 22 L 67.8 19 L 67.8 13 L 73 10 L 78.2 13 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 76.53 18.04 L 73 20.08 L 69.47 18.04 L 69.47 13.96 L 73 11.92 L 76.53 13.96 Z",
                "-1|6|1|0 0 0 0 0 0|M 70 14.26 L 73 12.7",
                "8|0|1.45|0 0 -5.7 1.9 48 46|M 42 48 C 29 51 5 40 6 22 C 7 8 28 12 42 48 Z|6 8 7",
                "7|0|1.25|0 0 -5.7 1.9 48 46|M 40 45 C 25 63 12 55 13 44 C 19 40 29 41 40 45 Z|8 7 8",
                "-1|7|0.98|0 0 -5.7 1.9 48 46|M 11 19 C 25 22 26 39 40 45 M 24 30 L 23 21 M 28 35 L 15 34 M 34 43 L 20 50",
                "-1|6|1.5|0 0 -5.7 1.9 48 46|M 10 26 C 7 16 17 15 22 21 M 16 47 C 17 51 19 52 21 52",
                "8|0|1.45|0 0 5.7 1.9 48 46|M 54 48 C 67 51 91 40 90 22 C 89 8 68 12 54 48 Z|6 8 7",
                "7|0|1.25|0 0 5.7 1.9 48 46|M 56 45 C 71 63 84 55 83 44 C 77 40 67 41 56 45 Z|8 7 8",
                "-1|7|0.98|0 0 5.7 1.9 48 46|M 85 19 C 71 22 70 39 56 45 M 72 30 L 73 21 M 68 35 L 81 34 M 62 43 L 76 50",
                "-1|6|1.5|0 0 5.7 1.9 48 46|M 86 26 C 89 16 79 15 74 21 M 80 47 C 79 51 77 52 75 52",
                "-1|0|2.3|0 0 0 0 0 0|M 32 52 L 24 57 L 24 61 M 34 63 L 26 69 M 43 25 C 42 16 34 16 35 9 M 64 52 L 72 57 L 72 61 M 62 63 L 70 69 M 53 25 C 54 16 62 16 61 9",
                "0|-1|1|0 0 0 0 0 0|M 37.55 9 C 37.55 10.41 36.41 11.55 35 11.55 C 33.59 11.55 32.45 10.41 32.45 9 C 32.45 7.59 33.59 6.45 35 6.45 C 36.41 6.45 37.55 7.59 37.55 9 Z M 58.45 9 C 58.45 10.41 59.59 11.55 61 11.55 C 62.41 11.55 63.55 10.41 63.55 9 C 63.55 7.59 62.41 6.45 61 6.45 C 59.59 6.45 58.45 7.59 58.45 9 Z",
                "0|-1|1|0 0 0 0 0 0|M 42 77 L 48 89 L 54 77 Z",
                "5|0|1.9|0 0 0 0 0 0|M 67 56 C 67 70.36 58.49 82 48 82 C 37.51 82 29 70.36 29 56 C 29 41.64 37.51 30 48 30 C 58.49 30 67 41.64 67 56 Z|4 5 4 3 2",
                "0|-1|1|0 0 0 0 0 0|M 30 48 C 40 54 56 54 66 48 L 67 55 C 54 63 42 63 29 55 Z M 30 63 C 42 71 54 71 66 63 L 62 72 C 52 77 42 77 34 72 Z",
                "2|-1|1|0 0 0 0 0 0|M 60 41 C 66 55 59 70 49 81 C 62 77 69 61 65 48 Z",
                "-1|6|1.5|0 0 0 0 0 0|M 34 57 L 37 63 M 40 77 L 44 79",
                "0|0|1.4|0 0 0 0 0 0|M 64 34 C 64 41.73 56.84 48 48 48 C 39.16 48 32 41.73 32 34 C 32 26.27 39.16 20 48 20 C 56.84 20 64 26.27 64 34 Z|1 0 0",
                "5|-1|1|0 0 0 0 0 0|M 34 33 C 34 27 41 26 45 31 L 45 37 C 44 43 34 41 34 33 Z M 62 33 C 62 27 55 26 51 31 L 51 37 C 52 43 62 41 62 33 Z",
                "0|-1|1|0 0 0 0 0 0|M 43 34 C 43 36.21 41.66 38 40 38 C 38.34 38 37 36.21 37 34 C 37 31.79 38.34 30 40 30 C 41.66 30 43 31.79 43 34 Z M 53 34 C 53 36.21 54.34 38 56 38 C 57.66 38 59 36.21 59 34 C 59 31.79 57.66 30 56 30 C 54.34 30 53 31.79 53 34 Z",
                "6|-1|1|0 0 0 0 0 0|M 42.2 32 C 42.2 32.66 41.66 33.2 41 33.2 C 40.34 33.2 39.8 32.66 39.8 32 C 39.8 31.34 40.34 30.8 41 30.8 C 41.66 30.8 42.2 31.34 42.2 32 Z M 53.8 32 C 53.8 32.66 54.34 33.2 55 33.2 C 55.66 33.2 56.2 32.66 56.2 32 C 56.2 31.34 55.66 30.8 55 30.8 C 54.34 30.8 53.8 31.34 53.8 32 Z",
                "-1|4|1.2|0 0 0 0 0 0|M 45 42 C 47 44 49 44 51 42",
                "-1|3|1.4|0 0 0 0 0 0|M 45 24 L 48 27 L 51 24",
                "4|2|1|0 0.6 0 4 76 78 0 0.1|M 76 78 C 80 84 82 90 76 91 C 69 90 73 83 76 78 Z|5 4 3",
                "6|-1|1|0 0 0 0 0 0|M 76.35 87 C 76.35 87.75 75.75 88.35 75 88.35 C 74.25 88.35 73.65 87.75 73.65 87 C 73.65 86.25 74.25 85.65 75 85.65 C 75.75 85.65 76.35 86.25 76.35 87 Z",
                "6|-1|1|0 0 0 3.7 12 60 0.23 0.23|M 12 57 C 12.36 59.31 12.54 59.64 14.46 60 C 12.54 60.36 12.36 60.69 12 63 C 11.64 60.69 11.46 60.36 9.54 60 C 11.46 59.64 11.64 59.31 12 57 Z"
            ]}
        case "Vainilla":
            return {nombre:nombre, paleta:"46251E 774731 A07142 D89B43 F6C959 FFE5A0 FFF2CC FFFFF4 475F35 839F53 AFBD71", capas:[
                "8|8|1.3|0 0 0 0 0 0|M 16 73 C 9 55 18 26 6 16 C 30 19 43 41 36 61 Z M 46 59 C 48 25 86 31 90 14 C 96 44 76 63 46 59 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 17 61 C 19 42 17 31 11 22 C 26 29 32 41 31 55 Z M 54 55 C 70 39 82 40 88 23 C 86 46 65 54 54 55 Z",
                "-1|10|1.15|0 0 0 0 0 0|M 13 25 C 27 42 20 60 26 69 M 56 54 C 71 45 80 46 86 34",
                "1|0|1.35|0 0 1.7 6 26 66|M 19 54 C 43 60 66 66 86 78 C 90 80 89 83 84 82 C 60 77 41 60 22 62 Z|1",
                "-1|2|1.6|0 0 1.7 6 26 66|M 29 60 C 51 63 65 77 84 80",
                "1|0|1.35|0 0 2.45 6 26 66|M 14 61 C 38 67 61 73 81 85 C 85 87 84 90 79 89 C 55 84 36 67 17 69 Z|1",
                "-1|2|1.6|0 0 2.45 6 26 66|M 24 67 C 46 70 60 84 79 87",
                "6|2|1.15|0 -0.55 1.55 6 44 43|M 44.18 45.11 C 37.29 39.33 25.44 25.47 34.02 14.08 C 36.82 9.58 40.95 8.15 41.73 4.89 C 47.66 11.82 56.2 12.14 55.01 22.88 C 53.73 32.57 49.78 36.11 44.18 45.11 Z|1",
                "7|-1|1|0 -0.55 1.55 6 44 43|M 43.72 39.83 C 39.91 32.72 31.69 23.86 36.23 14.95 L 41.04 9.21 C 46.1 18.34 45 30.14 43.72 39.83 Z",
                "-1|5|1.4|0 -0.55 1.55 6 44 43|M 43.91 41.94 L 41.6 15.54 M 45.56 36.48 L 50.69 22.2 M 42.48 37.81 L 37.06 24.45",
                "6|2|1.15|0 -0.55 1.55 6 44 43|M 42.34 42.16 C 49.85 39.72 65.67 37.34 70.16 49.02 C 72.21 53.2 71.34 56.93 73.41 59.03 C 65.5 60.22 61.29 66.42 53.85 60.54 C 47.24 55.09 46.44 50.51 42.34 42.16 Z|1",
                "7|-1|1|0 -0.55 1.55 6 44 43|M 46.49 44.27 C 53.55 44.74 63.97 42.74 68.48 50.26 L 70.52 56.51 C 61.37 56.03 53.1 49.72 46.49 44.27 Z",
                "-1|5|1.4|0 -0.55 1.55 6 44 43|M 44.83 43.42 L 65.54 53.98 M 48.13 47.19 L 56.37 57.65 M 48.57 44.28 L 61.03 46.46",
                "6|2|1.15|0 -0.55 1.55 6 44 43|M 45.68 42.11 C 43.32 49.82 36.04 64.45 23.64 61.36 C 18.94 60.63 16.32 57.72 13.36 58.22 C 17 50.9 14.27 43.74 23.55 40.96 C 31.99 38.63 36.29 40.64 45.68 42.11 Z|1",
                "7|-1|1|0 -0.55 1.55 6 44 43|M 41.48 44.34 C 36.95 49.98 32.52 59.86 23.58 59.24 L 17.16 57.27 C 22.92 49.9 33.04 46.67 41.48 44.34 Z",
                "-1|5|1.4|0 -0.55 1.55 6 44 43|M 43.16 43.45 L 22.19 54.6 M 38.08 44 L 24.49 44.76 M 40.25 46.07 L 31.13 55.22",
                "6|2|1.15|0 -0.55 1.55 6 44 43|M 41.99 43.98 C 45.08 35 54.26 18.06 68.75 22.21 C 74.25 23.26 77.22 26.8 80.73 26.33 C 76.14 34.8 79.06 43.35 68.01 46.24 C 57.97 48.65 52.99 46.09 41.99 43.98 Z|1",
                "7|-1|1|0 -0.55 1.55 6 44 43|M 47.02 41.53 C 52.59 35.07 58.22 23.6 68.72 24.71 L 76.21 27.29 C 69.12 35.73 57.06 39.12 47.02 41.53 Z",
                "-1|5|1.4|0 -0.55 1.55 6 44 43|M 45.01 42.51 L 70.17 30.23 M 51.02 42.07 L 67.05 41.72 M 48.54 39.54 L 59.66 29.13",
                "6|2|1.15|0 -0.55 1.55 6 44 43|M 45.97 43.88 C 37.42 47.16 19.21 50.88 13.3 37.61 C 10.67 32.89 11.44 28.5 8.92 26.2 C 18.02 24.34 22.52 16.89 31.51 23.25 C 39.51 29.18 40.72 34.44 45.97 43.88 Z|1",
                "7|-1|1|0 -0.55 1.55 6 44 43|M 41.04 41.68 C 32.82 41.57 20.86 44.52 15.16 36.07 L 12.43 28.94 C 23.06 28.95 33.04 35.76 41.04 41.68 Z",
                "-1|5|1.4|0 -0.55 1.55 6 44 43|M 43.01 42.56 L 18.35 31.58 M 38.96 38.39 L 28.77 26.76 M 38.63 41.79 L 24.04 40.03",
                "4|2|1.25|0 -0.55 1.55 6 44 43|M 34 41 C 39 37 48 36 54 42 L 51 48 C 59 54 56 65 49 64 C 44 69 36 66 36 62 C 29 59 30 53 37 47 Z|1",
                "3|6|1.45|0 -0.55 1.55 6 44 43|M 38 43 C 45 38 53 42 50 48 L 52 57 L 42 55 L 36 58 L 39 48 Z|1",
                "1|-1|1|0 -0.55 1.55 6 44 43|M 40 43 C 44 41 49 42 48 46 C 46 53 42 51 40 43 Z",
                "-1|7|1.35|0 -0.55 1.55 6 44 43|M 44 48 L 44 62 M 42 50 L 38 59 M 46 51 L 50 59",
                "7|3|1|0 -0.55 1.55 6 44 43|M 48 40 C 48 42.1 46.21 43.8 44 43.8 C 41.79 43.8 40 42.1 40 40 C 40 37.9 41.79 36.2 44 36.2 C 46.21 36.2 48 37.9 48 40 Z|1",
                "4|-1|1|0 -0.55 1.55 6 44 43|M 45.9 41 C 45.9 42.05 45.05 42.9 44 42.9 C 42.95 42.9 42.1 42.05 42.1 41 C 42.1 39.95 42.95 39.1 44 39.1 C 45.05 39.1 45.9 39.95 45.9 41 Z",
                "2|-1|1|0 0 0 3.8 67 14 0.23 0.23|M 67 10.6 C 67.41 13.22 67.61 13.59 69.79 14 C 67.61 14.41 67.41 14.78 67 17.4 C 66.59 14.78 66.39 14.41 64.21 14 C 66.39 13.59 66.59 13.22 67 10.6 Z",
                "2|-1|1|0 0 0 4.43 80 60 0.23 0.23|M 80 57.6 C 80.29 59.45 80.43 59.71 81.97 60 C 80.43 60.29 80.29 60.55 80 62.4 C 79.71 60.55 79.57 60.29 78.03 60 C 79.57 59.71 79.71 59.45 80 57.6 Z",
                "2|-1|1|0 0 0 5.06 13 81 0.23 0.23|M 13 78 C 13.36 80.31 13.54 80.64 15.46 81 C 13.54 81.36 13.36 81.69 13 84 C 12.64 81.69 12.46 81.36 10.54 81 C 12.46 80.64 12.64 80.31 13 78 Z"
            ]}
        case "Bambú":
            return {nombre:nombre, paleta:"254D36 547740 84A955 B0CF7A F0F4BF 637F6B DBE7BF", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.25|1 0 6 4 51 35|M 50 35 C 56.0389 34.0546 65.9189 26.2546 69 20 C 63.1511 20.7954 52.7011 29.0454 50 35 Z",
                "-1|5|2.25|1 0 6 4 51 35|M 50 35 C 55.974 37.0823 68.974 35.0023 75 31 C 69.276 28.8777 55.526 31.0777 50 35 Z",
                "-1|5|2.25|1 0 6 4 51 35|M 50 35 C 50.84 39.38 57.08 44.06 62 44 C 61.28 39.71 54.68 34.76 50 35 Z",
                "-1|5|2.25|1 0 6 4 51 35|M 50 35 C 46.9842 30.4751 37.1042 26.3151 31 27 C 33.8258 31.4449 44.2758 35.8449 50 35 Z",
                "-1|1|5|0 0 0 0 0 0|M 25 76 L 29 31",
                "-1|3|1|0 0 0 0 0 0|M 27 76 L 30 31",
                "-1|0|2|0 0 0 0 0 0|M 23 63 L 31 62",
                "-1|0|2|0 0 0 0 0 0|M 23 45 L 31 44",
                "-1|1|5|0 0 0 0 0 0|M 47 81 L 51 19",
                "-1|3|1|0 0 0 0 0 0|M 49 81 L 52 19",
                "-1|0|2|0 0 0 0 0 0|M 45 68 L 53 67",
                "-1|0|2|0 0 0 0 0 0|M 45 50 L 53 49",
                "-1|1|5|0 0 0 0 0 0|M 68 72 L 72 23",
                "-1|3|1|0 0 0 0 0 0|M 70 72 L 73 23",
                "-1|0|2|0 0 0 0 0 0|M 66 59 L 74 58",
                "-1|0|2|0 0 0 0 0 0|M 66 41 L 74 40",
                "2|-1|1.4|1 0 6 4 51 35|M 50 35 C 56.0389 34.0546 65.9189 26.2546 69 20 C 63.1511 20.7954 52.7011 29.0454 50 35 Z|1",
                "2|-1|1.4|1 0 6 4 51 35|M 50 35 C 55.974 37.0823 68.974 35.0023 75 31 C 69.276 28.8777 55.526 31.0777 50 35 Z|1",
                "0|-1|1.4|1 0 6 4 51 35|M 50 35 C 50.84 39.38 57.08 44.06 62 44 C 61.28 39.71 54.68 34.76 50 35 Z|1",
                "2|-1|1.4|1 0 6 4 51 35|M 50 35 C 46.9842 30.4751 37.1042 26.3151 31 27 C 33.8258 31.4449 44.2758 35.8449 50 35 Z|1"
            ]}
        case "Verde":
            return {nombre:nombre, paleta:"073D34 0A6544 12895B 4BAC4B 93CD40 D7EF79 F5FFD2 23BBA1 B2FFF2 FFFFFF", capas:[
                "-1|0|4.2|0.3 0 1.6 6.6 30 85|M 23 88 C 43 67 37 32 56 17 C 78 -1 93 29 77 35 C 62 41 59 23 71 23 C 77 22 77 29 73 29",
                "-1|4|1.9|0.3 0 1.6 6.6 30 85|M 23 88 C 43 67 37 32 56 17 C 78 -1 93 29 77 35 C 62 41 59 23 71 23",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 35 71 C 28.56 52.74 14.76 61.04 4.64 44.06 C 5.56 59.24 17.52 72.58 35 71 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 35 71 C 26.72 64.38 13.84 60.86 6.48 48.42 C 13.84 64.86 23.96 70.84 35 71 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 33.16 69.64 C 24.88 63.02 18.44 63.76 9.24 51.96 M 25.8 65.2 L 22.12 60.48 M 19.36 61.94 L 15.68 61.22",
                "4|0|1|0.3 0 1.6 6.6 30 85|M 35 69 C 41.44 52 55.24 63 65.36 48 C 64.44 63 52.48 74 35 69 Z|5 4 2",
                "3|-1|1|0.3 0 1.6 6.6 30 85|M 35 69 C 43.28 64 56.16 63 63.52 52 C 56.16 67 46.04 71 35 69 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 36.84 68 C 45.12 63 51.56 65 60.76 55 M 44.2 65 L 47.88 61 M 50.64 63 L 54.32 63",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 39 61 C 33.08 43.89 20.4 51.67 11.1 35.76 C 11.94 49.98 22.94 62.48 39 61 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 39 61 C 31.39 54.8 19.55 51.5 12.79 39.84 C 19.55 55.25 28.85 60.85 39 61 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 37.31 59.73 C 29.7 53.52 23.78 54.22 15.33 43.16 M 30.55 55.57 L 27.16 51.14 M 24.63 52.51 L 21.24 51.84",
                "4|0|1|0.3 0 1.6 6.6 30 85|M 39 59.13 C 44.92 43.2 57.6 53.5 66.9 39.45 C 66.06 53.5 55.06 63.81 39 59.13 Z|5 4 2",
                "3|-1|1|0.3 0 1.6 6.6 30 85|M 39 59.13 C 46.61 54.44 58.45 53.5 65.21 43.2 C 58.45 57.25 49.15 61 39 59.13 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 40.69 58.19 C 48.3 53.5 54.22 55.38 62.67 46.01 M 47.45 55.38 L 50.84 51.63 M 53.37 53.5 L 56.76 53.5",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 42 51 C 36.6 35.04 25.04 42.29 16.56 27.45 C 17.33 40.72 27.35 52.38 42 51 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 42 51 C 35.06 45.21 24.27 42.14 18.1 31.27 C 24.27 45.63 32.75 50.86 42 51 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 40.46 49.81 C 33.52 44.03 28.12 44.67 20.41 34.36 M 34.29 45.93 L 31.21 41.81 M 28.89 43.08 L 25.81 42.45",
                "4|0|1|0.3 0 1.6 6.6 30 85|M 42 49.25 C 47.4 34.39 58.96 44.01 67.44 30.9 C 66.67 44.01 56.65 53.62 42 49.25 Z|5 4 2",
                "3|-1|1|0.3 0 1.6 6.6 30 85|M 42 49.25 C 48.94 44.88 59.73 44.01 65.9 34.39 C 59.73 47.5 51.25 51 42 49.25 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 43.54 48.38 C 50.48 44.01 55.88 45.76 63.59 37.02 M 49.71 45.76 L 52.79 42.26 M 55.11 44.01 L 58.19 44.01",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 45 41 C 40.12 26.19 29.68 32.92 22.02 19.15 C 22.71 31.46 31.77 42.28 45 41 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 45 41 C 38.73 35.63 28.98 32.78 23.41 22.69 C 28.98 36.02 36.64 40.87 45 41 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 43.61 39.9 C 37.34 34.53 32.46 35.13 25.5 25.56 M 38.04 36.3 L 35.25 32.47 M 33.16 33.65 L 30.37 33.07",
                "4|0|1|0.3 0 1.6 6.6 30 85|M 45 39.38 C 49.88 25.59 60.32 34.51 67.98 22.35 C 67.29 34.51 58.23 43.43 45 39.38 Z|5 4 2",
                "3|-1|1|0.3 0 1.6 6.6 30 85|M 45 39.38 C 51.27 35.32 61.02 34.51 66.59 25.59 C 61.02 37.76 53.36 41 45 39.38 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 46.39 38.57 C 52.66 34.51 57.54 36.13 64.5 28.02 M 51.96 36.13 L 54.75 32.89 M 56.84 34.51 L 59.63 34.51",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 48 32 C 43.65 18.34 34.32 24.55 27.48 11.85 C 28.1 23.2 36.18 33.18 48 32 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 48 32 C 42.4 27.05 33.7 24.42 28.72 15.11 C 33.7 27.41 40.54 31.88 48 32 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 46.76 30.98 C 41.16 26.03 36.81 26.58 30.59 17.76 M 41.78 27.66 L 39.29 24.13 M 37.43 25.22 L 34.94 24.68",
                "4|0|1|0.3 0 1.6 6.6 30 85|M 48 30.5 C 52.35 17.79 61.68 26.02 68.52 14.8 C 67.9 26.02 59.82 34.24 48 30.5 Z|5 4 2",
                "3|-1|1|0.3 0 1.6 6.6 30 85|M 48 30.5 C 53.6 26.76 62.3 26.02 67.28 17.79 C 62.3 29.01 55.46 32 48 30.5 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 49.24 29.76 C 54.84 26.02 59.19 27.51 65.41 20.03 M 54.22 27.51 L 56.71 24.52 M 58.57 26.02 L 61.06 26.02",
                "2|0|1|0.3 0 1.6 6.6 30 85|M 53 23 C 49.17 10.49 40.96 16.18 34.94 4.55 C 35.48 14.94 42.6 24.08 53 23 Z|4 2 1",
                "1|-1|1|0.3 0 1.6 6.6 30 85|M 53 23 C 48.07 18.47 40.41 16.05 36.03 7.53 C 40.41 18.79 46.43 22.89 53 23 Z",
                "-1|5|0.85|0.3 0 1.6 6.6 30 85|M 51.91 22.07 C 46.98 17.53 43.15 18.04 37.67 9.96 M 47.53 19.03 L 45.34 15.79 M 43.69 16.79 L 41.5 16.3",
                "-1|5|1.1|0.3 0 1.6 6.6 30 85|M 27 83 C 40 70 42 39 48 32",
                "0|-1|1|0.3 0 1.6 6.6 30 85|M 61.7 59 C 61.7 61.43 59.6 63.4 57 63.4 C 54.4 63.4 52.3 61.43 52.3 59 C 52.3 56.57 54.4 54.6 57 54.6 C 59.6 54.6 61.7 56.57 61.7 59 Z|1",
                "7|0|0.64|0.3 0 1.6 6.6 30 85|M 61.4 58 C 61.4 60.43 59.43 62.4 57 62.4 C 54.57 62.4 52.6 60.43 52.6 58 C 52.6 55.57 54.57 53.6 57 53.6 C 59.43 53.6 61.4 55.57 61.4 58 Z|1 7 8",
                "9|-1|1|0.3 0 1.6 6.6 30 85|M 57.09 55.98 C 57.09 56.71 56.5 57.3 55.77 57.3 C 55.04 57.3 54.45 56.71 54.45 55.98 C 54.45 55.25 55.04 54.66 55.77 54.66 C 56.5 54.66 57.09 55.25 57.09 55.98 Z",
                "0|-1|1|0.3 0 1.6 6.6 30 85|M 27.5 44 C 27.5 45.77 25.93 47.2 24 47.2 C 22.07 47.2 20.5 45.77 20.5 44 C 20.5 42.23 22.07 40.8 24 40.8 C 25.93 40.8 27.5 42.23 27.5 44 Z|1",
                "7|0|0.64|0.3 0 1.6 6.6 30 85|M 27.2 43 C 27.2 44.77 25.77 46.2 24 46.2 C 22.23 46.2 20.8 44.77 20.8 43 C 20.8 41.23 22.23 39.8 24 39.8 C 25.77 39.8 27.2 41.23 27.2 43 Z|1 7 8",
                "9|-1|1|0.3 0 1.6 6.6 30 85|M 24.06 41.53 C 24.06 42.06 23.63 42.49 23.1 42.49 C 22.57 42.49 22.14 42.06 22.14 41.53 C 22.14 41 22.57 40.57 23.1 40.57 C 23.63 40.57 24.06 41 24.06 41.53 Z",
                "0|-1|1|0.3 0 1.6 6.6 30 85|M 67.2 52 C 67.2 53.05 66.22 53.9 65 53.9 C 63.78 53.9 62.8 53.05 62.8 52 C 62.8 50.95 63.78 50.1 65 50.1 C 66.22 50.1 67.2 50.95 67.2 52 Z|1",
                "7|0|0.64|0.3 0 1.6 6.6 30 85|M 66.9 51 C 66.9 52.05 66.05 52.9 65 52.9 C 63.95 52.9 63.1 52.05 63.1 51 C 63.1 49.95 63.95 49.1 65 49.1 C 66.05 49.1 66.9 49.95 66.9 51 Z|1 7 8",
                "9|-1|1|0.3 0 1.6 6.6 30 85|M 65.04 50.13 C 65.04 50.44 64.78 50.7 64.47 50.7 C 64.15 50.7 63.9 50.44 63.9 50.13 C 63.9 49.81 64.15 49.56 64.47 49.56 C 64.78 49.56 65.04 49.81 65.04 50.13 Z",
                "2|-1|1|0 0 0 3.8 16 24 0.23 0.23|M 16 21 C 16.36 23.31 16.54 23.64 18.46 24 C 16.54 24.36 16.36 24.69 16 27 C 15.64 24.69 15.46 24.36 13.54 24 C 15.46 23.64 15.64 23.31 16 21 Z",
                "2|-1|1|0 0 0 4.43 76 42 0.23 0.23|M 76 40 C 76.24 41.54 76.36 41.76 77.64 42 C 76.36 42.24 76.24 42.46 76 44 C 75.76 42.46 75.64 42.24 74.36 42 C 75.64 41.76 75.76 41.54 76 40 Z",
                "2|-1|1|0 0 0 5.06 66 75 0.23 0.23|M 66 71.6 C 66.41 74.22 66.61 74.59 68.79 75 C 66.61 75.41 66.41 75.78 66 78.4 C 65.59 75.78 65.39 75.41 63.21 75 C 65.39 74.59 65.59 74.22 66 71.6 Z"
            ]}
        case "Menta":
            return {nombre:nombre, paleta:"163E38 216657 37987B 7DCC9C C8EBC4 FFFFF0 66AB55", capas:[
                "3|0|1.3|0 -0.8 0 6 48 48|M 80 77 C 80 80.31 64.78 83 46 83 C 27.22 83 12 80.31 12 77 C 12 73.69 27.22 71 46 71 C 64.78 71 80 73.69 80 77 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 71 76 C 71 77.66 59.81 79 46 79 C 32.19 79 21 77.66 21 76 C 21 74.34 32.19 73 46 73 C 59.81 73 71 74.34 71 76 Z|1",
                "-1|0|8|0 -0.8 0 6 48 48|M 71 43 C 91 37 87 61 64 62",
                "-1|3|4|0 -0.8 0 6 48 48|M 71 43 C 91 37 87 61 64 62",
                "2|0|2|0 -0.8 0 6 48 48|M 14 40 C 16 60 22 75 43 75 C 64 75 70 60 73 40 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 41 74 C 59 69 62 57 63 43 L 72 41 C 69 58 63 75 41 74 Z|1",
                "5|0|1.6|0 -0.8 0 6 48 48|M 73 40 C 73 43.87 59.79 47 43.5 47 C 27.21 47 14 43.87 14 40 C 14 36.13 27.21 33 43.5 33 C 59.79 33 73 36.13 73 40 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 68.5 41 C 68.5 43.21 57.31 45 43.5 45 C 29.69 45 18.5 43.21 18.5 41 C 18.5 38.79 29.69 37 43.5 37 C 57.31 37 68.5 38.79 68.5 41 Z|1",
                "-1|4|3|0 -0.8 0 6 48 48|M 21 50 C 22 57 26 63 30 65",
                "-1|5|1.25|0 -0.8 0 6 48 48|M 35 65 C 40 56 48 53 53 55 C 51 64 43 66 35 65 L 47 59",
                "3|0|0.92|0 -0.8 0 6 48 48|M 43 39 C 31.96 46.71 19.2 34.69 21.55 21 C 35.52 17.06 47.78 26.04 43 39 Z|1",
                "-1|1|1.15|0 -0.8 0 6 48 48|M 43.89 39.75 C 38.28 33.73 30.99 31.53 26.02 24.75 M 37.64 34.5 L 35.49 26.17 M 33.17 30.75 L 26.38 31.58",
                "6|0|0.92|0 -0.8 0 6 48 48|M 43 39 C 32.66 26.57 45.83 9.85 62.5 11.15 C 68.61 27.53 59.03 43.31 43 39 Z|1",
                "-1|4|1.15|0 -0.8 0 6 48 48|M 42.19 40.16 C 48.86 32.73 50.78 23.7 58.44 16.95 M 47.88 32.04 L 57.67 28.52 M 51.94 26.23 L 50.27 18.15"
            ]}
        case "Agua":
            return {nombre:nombre, paleta:"094D68 087B96 13B3CB 68E2E9 C5FAF7 F4FFFF", capas:[
                "-1|2|1.15|0 0 0 4 48 77 0.05 0.04|M 87 77 C 87 81.97 69.54 86 48 86 C 26.46 86 9 81.97 9 77 C 9 72.03 26.46 68 48 68 C 69.54 68 87 72.03 87 77 Z",
                "-1|1|1.2|0 0 0 0 0 0|M 23 73 C 10 82 77 85 75 75 M 28 71 C 36 69 64 69 68 72",
                "1|0|1.6|0 -1.5 0 4.1 48 45 0.017 -0.015|M 48 8 C 42 24 23 39 23 54 C 23 85 73 85 73 54 C 73 39 54 24 48 8 Z|1",
                "2|-1|1|0 -1.5 0 4.1 48 45 0.017 -0.015|M 48 13 C 43 28 26 42 26 53 C 26 69 41 73 51 69 C 68 63 68 47 60 35 Z|1",
                "3|-1|1|0 -1.5 0 4.1 48 45 0.017 -0.015|M 27 52 C 39 39 55 58 69 42 C 58 68 41 54 27 63 Z|1",
                "4|-1|1|0 -1.5 0 4.1 48 45 0.017 -0.015|M 48 18 C 43 31 33 37 33 46 C 35 48 39 46 39 42 C 39 37 47 26 48 18 Z",
                "-1|5|1.6|0 -1.5 0 4.1 48 45 0.017 -0.015|M 28 52 C 43 39 52 59 68 43 M 46 72 C 56 74 66 67 68 60",
                "5|-1|1|0 -1.5 0 4.1 48 45 0.017 -0.015|M 35.4 54 C 35.4 55.33 34.33 56.4 33 56.4 C 31.67 56.4 30.6 55.33 30.6 54 C 30.6 52.67 31.67 51.6 33 51.6 C 34.33 51.6 35.4 52.67 35.4 54 Z M 61.6 40 C 61.6 40.88 60.88 41.6 60 41.6 C 59.12 41.6 58.4 40.88 58.4 40 C 58.4 39.12 59.12 38.4 60 38.4 C 60.88 38.4 61.6 39.12 61.6 40 Z",
                "3|1|1|0 1.7 0 3.8 48 40|M 15 37 C 14 42 7 48 13 51 C 21 55 22 45 15 37 Z M 78 26 C 77 33 69 39 77 42 C 85 43 85 34 78 26 Z|1",
                "-1|1|1.15|0 0 0 0 0 0|M 9 66 C 14 67 18 65 21 63 M 73 64 C 78 67 82 66 87 65"
            ]}
        case "Polar":
            return {nombre:nombre, paleta:"213554 467198 78A8CC B2D8ED DEEFF7 FFFFFF EC9E9B", capas:[
                "3|-1|1|0 0 0 0 48 48|M 79 78 C 79 80.76 64.67 83 47 83 C 29.33 83 15 80.76 15 78 C 15 75.24 29.33 73 47 73 C 64.67 73 79 75.24 79 78 Z|1",
                "4|0|1.9|0 -0.8 0 6 48 48|M 23 46 C 19 41 14 22 18 10 C 27 11 35 16 42 25 L 54 25 C 61 16 69 11 78 10 C 82 22 77 41 73 46 L 79 54 C 63 60 60 73 48 74 C 36 73 33 60 17 54 Z|1",
                "6|1|1|0 -0.8 0 6 48 48|M 24 19 C 30 21 34 26 36 30 L 24 40 C 21 33 21 23 24 19 Z M 72 19 C 66 21 62 26 60 30 L 72 40 C 75 33 75 23 72 19 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 18 51 C 23 31 37 23 48 25 C 59 23 73 31 78 51 C 58 44 55 65 48 67 C 41 65 38 44 18 51 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 48 67 C 38 45 29 50 19 47 L 25 52 L 19 54 C 29 60 37 70 48 73 Z M 48 67 C 58 45 67 50 77 47 L 71 52 L 77 54 C 67 60 59 70 48 73 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 48 32 C 47 45 39 54 43 62 L 53 62 C 57 54 49 45 48 32 Z|1",
                "0|-1|1|0 -0.8 0 6 48 48|M 27 42 C 32 45 39 41 40 52 C 34 54 30 49 27 42 Z M 69 42 C 64 45 57 41 56 52 C 62 54 66 49 69 42 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 36.2 47 C 36.2 47.66 35.66 48.2 35 48.2 C 34.34 48.2 33.8 47.66 33.8 47 C 33.8 46.34 34.34 45.8 35 45.8 C 35.66 45.8 36.2 46.34 36.2 47 Z M 59.8 47 C 59.8 47.66 60.34 48.2 61 48.2 C 61.66 48.2 62.2 47.66 62.2 47 C 62.2 46.34 61.66 45.8 61 45.8 C 60.34 45.8 59.8 46.34 59.8 47 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 42 61 C 42 58 54 58 54 61 C 53 66 49 67 48 67 C 47 67 43 66 42 61 Z|1",
                "-1|1|1.2|0 -0.8 0 6 48 48|M 45 69 L 48 67 L 51 69",
                "2|-1|1|0 0 7 3.8 11 39 0.25 0.25|M 11 35.25 C 11.3 37.95 11.72 38.55 14 39 C 11.81 39.38 11.3 40.01 11 42.75 C 10.7 40.01 10.19 39.38 8 39 C 10.19 38.63 10.7 37.99 11 35.25 Z",
                "2|-1|1|0 0 7 3.8 83 60 0.25 0.25|M 83 56.25 C 83.3 58.95 83.72 59.55 86 60 C 83.81 60.38 83.3 61.01 83 63.75 C 82.7 61.01 82.19 60.38 80 60 C 82.19 59.63 82.7 58.99 83 56.25 Z"
            ]}
        case "Nube":
            return {nombre:nombre, paleta:"355679 789FC7 A8D1EB DAF1FF FFFFFF F9B449 FFE899", capas:[
                "6|5|1.3|0 -1.2 3 7 66 29|M 81 30 C 81 38.28 74.28 45 66 45 C 57.72 45 51 38.28 51 30 C 51 21.72 57.72 15 66 15 C 74.28 15 81 21.72 81 30 Z|1",
                "-1|5|1.7|0 -1.2 3 7 66 29|M 66 11 L 66 7 M 75.5 13.55 L 77.5 10.08 M 82.45 20.5 L 85.92 18.5 M 85 30 L 89 30 M 82.45 39.5 L 85.92 41.5 M 75.5 46.45 L 77.5 49.92 M 56.5 13.55 L 54.5 10.08 M 49.55 20.5 L 46.08 18.5 M 47 30 L 43 30",
                "2|0|1.6|1.6 -1.2 0 6 45 48|M 24 68 C 5 68 3 43 21 39 C 22 17 51 9 61 33 C 73 28 81 37 80 46 C 95 50 90 68 77 68 Z|1",
                "4|-1|1|1.6 -1.2 0 6 45 48|M 13 54 C 11 47 17 41 25 42 C 22 18 54 16 59 38 C 69 31 79 38 76 48 C 88 47 90 59 78 61 L 26 61 C 20 61 15 58 13 54 Z|1",
                "-1|1|1.4|1.6 -1.2 0 6 45 48|M 16 43 C 24 39 31 42 33 49 M 53 43 C 58 33 68 31 74 37 M 71 52 C 75 46 81 45 85 48",
                "4|-1|1|1.6 -1.2 0 6 45 48|M 29 36 C 29 28 41 22 47 27 C 38 26 34 31 29 36 Z",
                "-1|0|1.6|2 0 0 4.7 48 75|M 18 74 L 51 74 C 61 74 58 66 54 70 M 33 80 L 69 80 C 77 80 77 74 72 74",
                "-1|1|1.3|-2 0 0 4 43 82|M 25 80 L 28 80 M 42 86 L 59 86"
            ]}
        case "Hielo":
            return {nombre:nombre, paleta:"102B5D 154E90 1D79CD 439BDB 70D6F1 9EF0FD E0FDFF FFFFFF 756ADA B8ABFF", capas:[
                "1|0|1.1|0 0 0 0 0 0|M 5 76 L 22 67 L 71 65 L 91 76 L 63 90 L 31 88 Z",
                "4|0|1.42|0 0 0 0 0 0|M 12 35 L 28.29 49.19 L 33.18 73.7 L 25 78 L 13.6 72.84 L 4.29 49.19 Z|6 4 2 1",
                "5|-1|1|0 0 0 0 0 0|M 12 35 L 20.04 55.64 L 4.65 49.19 Z|7 5 4",
                "3|-1|1|0 0 0 0 0 0|M 12 35 L 28.29 49.19 L 20.04 55.64 Z|5 3 1",
                "1|-1|1|0 0 0 0 0 0|M 28.29 49.19 L 33.18 73.7 L 25 78 L 20.04 55.64 Z|3 1 8",
                "9|-1|1|0 0 0 0 0 0|M 33.18 73.7 L 25 78 L 22.6 67.68 Z",
                "4|-1|1|0 0 0 0 0 0|M 13.6 72.84 L 20.37 59.51 L 25 78 Z",
                "6|-1|1|0 0 0 0 0 0|M 5.75 50.05 L 8.91 51.77 L 11.25 64.67 Z",
                "-1|7|1.02|0 0 0 0 0 0|M 12.39 36.29 L 20.04 55.64 L 24.87 77.57 M 4.41 49.19 L 20.04 55.64 L 28.17 49.19 M 13.81 71.55 L 20.78 61.66 L 32.33 73.27",
                "4|0|1.42|0 0 0 0 0 0|M 85 28 L 92.05 44.83 L 80.98 73.9 L 70 79 L 61.96 72.88 L 68.05 44.83 Z|6 4 2 1",
                "5|-1|1|0 0 0 0 0 0|M 85 28 L 79.6 52.48 L 68.41 44.83 Z|7 5 4",
                "3|-1|1|0 0 0 0 0 0|M 85 28 L 92.05 44.83 L 79.6 52.48 Z|5 3 1",
                "1|-1|1|0 0 0 0 0 0|M 92.05 44.83 L 80.98 73.9 L 70 79 L 79.6 52.48 Z|3 1 8",
                "9|-1|1|0 0 0 0 0 0|M 80.98 73.9 L 70 79 L 74.32 66.76 Z",
                "4|-1|1|0 0 0 0 0 0|M 61.96 72.88 L 77.41 57.07 L 70 79 Z",
                "6|-1|1|0 0 0 0 0 0|M 68.95 45.85 L 70.99 47.89 L 64.93 63.19 Z",
                "-1|7|1.02|0 0 0 0 0 0|M 84.55 29.53 L 79.6 52.48 L 70.15 78.49 M 68.17 44.83 L 79.6 52.48 L 91.93 44.83 M 63.01 71.35 L 76.42 59.62 L 80.41 73.39",
                "4|0|1.42|0 0 0 0 0 0|M 44 6 L 59.99 30.09 L 58.55 71.7 L 47 79 L 34.34 70.24 L 29.99 30.09 Z|6 4 2 1",
                "5|-1|1|0 0 0 0 0 0|M 44 6 L 47.69 41.04 L 30.44 30.09 Z|7 5 4",
                "3|-1|1|0 0 0 0 0 0|M 44 6 L 59.99 30.09 L 47.69 41.04 Z|5 3 1",
                "1|-1|1|0 0 0 0 0 0|M 59.99 30.09 L 58.55 71.7 L 47 79 L 47.69 41.04 Z|3 1 8",
                "9|-1|1|0 0 0 0 0 0|M 58.55 71.7 L 47 79 L 47.18 61.48 Z",
                "4|-1|1|0 0 0 0 0 0|M 34.34 70.24 L 46.91 47.61 L 47 79 Z",
                "6|-1|1|0 0 0 0 0 0|M 31.55 31.55 L 34.97 34.47 L 33.92 56.37 Z",
                "-1|7|1.02|0 0 0 0 0 0|M 44.09 8.19 L 47.69 41.04 L 46.97 78.27 M 30.14 30.09 L 47.69 41.04 L 59.84 30.09 M 35 68.05 L 46.76 51.26 L 57.62 70.97",
                "4|0|1.42|0 0 0 0 0 0|M 19 51 L 33.96 61.89 L 38.49 80.7 L 31 84 L 20.54 80.04 L 11.96 61.89 Z|6 4 2 1",
                "5|-1|1|0 0 0 0 0 0|M 19 51 L 26.41 66.84 L 12.29 61.89 Z|7 5 4",
                "3|-1|1|0 0 0 0 0 0|M 19 51 L 33.96 61.89 L 26.41 66.84 Z|5 3 1",
                "1|-1|1|0 0 0 0 0 0|M 33.96 61.89 L 38.49 80.7 L 31 84 L 26.41 66.84 Z|3 1 8",
                "9|-1|1|0 0 0 0 0 0|M 38.49 80.7 L 31 84 L 28.78 76.08 Z",
                "4|-1|1|0 0 0 0 0 0|M 20.54 80.04 L 26.72 69.81 L 31 84 Z",
                "6|-1|1|0 0 0 0 0 0|M 13.3 62.55 L 16.2 63.87 L 18.37 73.77 Z",
                "-1|7|1.02|0 0 0 0 0 0|M 19.36 51.99 L 26.41 66.84 L 30.88 83.67 M 12.07 61.89 L 26.41 66.84 L 33.85 61.89 M 20.73 79.05 L 27.1 71.46 L 37.71 80.37",
                "4|0|1.42|0 0 0 0 0 0|M 72 47 L 78.7 59.54 L 70.9 81.2 L 62 85 L 55 80.44 L 58.7 59.54 Z|6 4 2 1",
                "5|-1|1|0 0 0 0 0 0|M 72 47 L 68.7 65.24 L 59 59.54 Z|7 5 4",
                "3|-1|1|0 0 0 0 0 0|M 72 47 L 78.7 59.54 L 68.7 65.24 Z|5 3 1",
                "1|-1|1|0 0 0 0 0 0|M 78.7 59.54 L 70.9 81.2 L 62 85 L 68.7 65.24 Z|3 1 8",
                "9|-1|1|0 0 0 0 0 0|M 70.9 81.2 L 62 85 L 65 75.88 Z",
                "4|-1|1|0 0 0 0 0 0|M 55 80.44 L 67.1 68.66 L 62 85 Z",
                "6|-1|1|0 0 0 0 0 0|M 59.5 60.3 L 61.3 61.82 L 57 73.22 Z",
                "-1|7|1.02|0 0 0 0 0 0|M 71.7 48.14 L 68.7 65.24 L 62.1 84.62 M 58.8 59.54 L 68.7 65.24 L 78.6 59.54 M 55.8 79.3 L 66.4 70.56 L 70.4 80.82",
                "-1|5|1.3|0 0 0 0 0 0|M 15 80 L 36 87 L 49 84 L 60 88 L 81 80",
                "7|-1|1|0 0 0 3.8 47 39 0.23 0.23|M 47 33.9 C 47.61 37.83 47.92 38.39 51.18 39 C 47.92 39.61 47.61 40.17 47 44.1 C 46.39 40.17 46.08 39.61 42.82 39 C 46.08 38.39 46.39 37.83 47 33.9 Z",
                "7|-1|1|0 0 0 4.43 76 45 0.23 0.23|M 76 41.1 C 76.47 44.1 76.7 44.53 79.2 45 C 76.7 45.47 76.47 45.9 76 48.9 C 75.53 45.9 75.3 45.47 72.8 45 C 75.3 44.53 75.53 44.1 76 41.1 Z",
                "7|-1|1|0 0 0 5.06 19 53 0.23 0.23|M 19 49.8 C 19.38 52.26 19.58 52.62 21.62 53 C 19.58 53.38 19.38 53.74 19 56.2 C 18.62 53.74 18.42 53.38 16.38 53 C 18.42 52.62 18.62 52.26 19 49.8 Z",
                "7|-1|1|0 0 0 5.69 62 68 0.23 0.23|M 62 64.6 C 62.41 67.22 62.61 67.59 64.79 68 C 62.61 68.41 62.41 68.78 62 71.4 C 61.59 68.78 61.39 68.41 59.21 68 C 61.39 67.59 61.59 67.22 62 64.6 Z",
                "2|-1|1|0 0 0 3.8 22 17 0.23 0.23|M 22 13.1 C 22.47 16.1 22.7 16.53 25.2 17 C 22.7 17.47 22.47 17.9 22 20.9 C 21.53 17.9 21.3 17.47 18.8 17 C 21.3 16.53 21.53 16.1 22 13.1 Z",
                "2|-1|1|0 0 0 4.43 68 12 0.23 0.23|M 68 9 C 68.36 11.31 68.54 11.64 70.46 12 C 68.54 12.36 68.36 12.69 68 15 C 67.64 12.69 67.46 12.36 65.54 12 C 67.46 11.64 67.64 11.31 68 9 Z"
            ]}
        case "Lila":
            return {nombre:nombre, paleta:"331849 522574 663796 9560CC BD83E7 E3AEF4 F3D9FF FFF6FA E2A65B F9D897", capas:[
                "2|0|1.48|0 0 0 4.9 48 48 0.04 -0.03|M 47 46 C 20 27 5 54 20 69 C 28 76 22 83 17 89 C 35 86 40 68 46 57 Z M 49 46 C 76 27 91 54 76 69 C 68 76 74 83 79 89 C 61 86 56 68 50 57 Z|1",
                "4|1|1|0 0 0 4.9 48 48 0.04 -0.03|M 45 51 C 21 33 13 56 22 65 C 30 71 25 80 24 83 C 35 76 37 61 45 51 Z M 51 51 C 75 33 83 56 74 65 C 66 71 71 80 72 83 C 61 76 59 61 51 51 Z|1",
                "3|0|1.7|0 0 0 4.9 48 48 0.04 -0.03|M 47 45 C 40 22 23 14 5 12 C 3 23 11 44 19 47 C 21 54 35 59 47 51 Z M 49 45 C 56 22 73 14 91 12 C 93 23 85 44 77 47 C 75 54 61 59 49 51 Z|1",
                "5|2|1.1|0 0 0 4.9 48 48 0.04 -0.03|M 44 44 C 34 22 20 22 9 16 C 13 30 17 39 27 43 L 25 47 L 44 49 Z M 52 44 C 62 22 76 22 87 16 C 83 30 79 39 69 43 L 71 47 L 52 49 Z|1",
                "-1|2|1|0 0 0 4.9 48 48 0.04 -0.03|M 43 46 L 23 31 L 13 21 M 23 31 L 15 30 M 29 36 L 24 25 M 34 40 L 30 28 M 40 53 L 30 70 M 53 46 L 73 31 L 83 21 M 73 31 L 81 30 M 67 36 L 72 25 M 62 40 L 66 28 M 56 53 L 66 70",
                "0|7|1.25|0 0 0 4.9 48 48 0.04 -0.03|M 31.6 36 C 31.6 39.48 28.65 42.3 25 42.3 C 21.35 42.3 18.4 39.48 18.4 36 C 18.4 32.52 21.35 29.7 25 29.7 C 28.65 29.7 31.6 32.52 31.6 36 Z|1",
                "8|9|1|0 0 0 4.9 48 48 0.04 -0.03|M 29 36 C 29 38.21 27.21 40 25 40 C 22.79 40 21 38.21 21 36 C 21 33.79 22.79 32 25 32 C 27.21 32 29 33.79 29 36 Z|1",
                "1|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 27.8 36 C 27.8 37.55 26.55 38.8 25 38.8 C 23.45 38.8 22.2 37.55 22.2 36 C 22.2 34.45 23.45 33.2 25 33.2 C 26.55 33.2 27.8 34.45 27.8 36 Z",
                "7|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 25.42 34.8 C 25.42 35.58 24.78 36.22 24 36.22 C 23.22 36.22 22.58 35.58 22.58 34.8 C 22.58 34.02 23.22 33.38 24 33.38 C 24.78 33.38 25.42 34.02 25.42 34.8 Z",
                "2|6|1.15|0 0 0 4.9 48 48 0.04 -0.03|M 29.6 58 C 29.6 60.54 27.54 62.6 25 62.6 C 22.46 62.6 20.4 60.54 20.4 58 C 20.4 55.46 22.46 53.4 25 53.4 C 27.54 53.4 29.6 55.46 29.6 58 Z|1",
                "9|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 27 58 C 27 59.1 26.1 60 25 60 C 23.9 60 23 59.1 23 58 C 23 56.9 23.9 56 25 56 C 26.1 56 27 56.9 27 58 Z",
                "0|7|1.25|0 0 0 4.9 48 48 0.04 -0.03|M 77.6 36 C 77.6 39.48 74.65 42.3 71 42.3 C 67.35 42.3 64.4 39.48 64.4 36 C 64.4 32.52 67.35 29.7 71 29.7 C 74.65 29.7 77.6 32.52 77.6 36 Z|1",
                "8|9|1|0 0 0 4.9 48 48 0.04 -0.03|M 75 36 C 75 38.21 73.21 40 71 40 C 68.79 40 67 38.21 67 36 C 67 33.79 68.79 32 71 32 C 73.21 32 75 33.79 75 36 Z|1",
                "1|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 73.8 36 C 73.8 37.55 72.55 38.8 71 38.8 C 69.45 38.8 68.2 37.55 68.2 36 C 68.2 34.45 69.45 33.2 71 33.2 C 72.55 33.2 73.8 34.45 73.8 36 Z",
                "7|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 71.42 34.8 C 71.42 35.58 70.78 36.22 70 36.22 C 69.22 36.22 68.58 35.58 68.58 34.8 C 68.58 34.02 69.22 33.38 70 33.38 C 70.78 33.38 71.42 34.02 71.42 34.8 Z",
                "2|6|1.15|0 0 0 4.9 48 48 0.04 -0.03|M 75.6 58 C 75.6 60.54 73.54 62.6 71 62.6 C 68.46 62.6 66.4 60.54 66.4 58 C 66.4 55.46 68.46 53.4 71 53.4 C 73.54 53.4 75.6 55.46 75.6 58 Z|1",
                "9|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 73 58 C 73 59.1 72.1 60 71 60 C 69.9 60 69 59.1 69 58 C 69 56.9 69.9 56 71 56 C 72.1 56 73 56.9 73 58 Z",
                "0|1|1.5|0 0 0 0 0 0|M 48 31 C 56 34 52 60 48 69 C 44 60 40 34 48 31 Z|1",
                "1|8|1.1|0 0 0 0 0 0|M 52.8 37 C 52.8 39.93 50.65 42.3 48 42.3 C 45.35 42.3 43.2 39.93 43.2 37 C 43.2 34.07 45.35 31.7 48 31.7 C 50.65 31.7 52.8 34.07 52.8 37 Z|1",
                "-1|8|1.1|0 0 0 0 0 0|M 45 45 L 51 45 M 45 50 L 51 50 M 46 55 L 50 55",
                "-1|1|1.65|0 0 0 0 0 0|M 47 34 C 47 27 42 22 38 21 M 49 34 C 49 27 54 22 58 21",
                "2|-1|1|0 0 0 0 0 0|M 44 26 C 35 26 34 19 33 15 C 40 16 44 19 44 26 Z M 52 26 C 61 26 62 19 63 15 C 56 16 52 19 52 26 Z",
                "2|-1|1|0 0 0 3.8 48 12 0.23 0.23|M 48 8 C 48.48 11.08 48.72 11.52 51.28 12 C 48.72 12.48 48.48 12.92 48 16 C 47.52 12.92 47.28 12.48 44.72 12 C 47.28 11.52 47.52 11.08 48 8 Z",
                "2|-1|1|0 0 0 4.43 10 56 0.23 0.23|M 10 53 C 10.36 55.31 10.54 55.64 12.46 56 C 10.54 56.36 10.36 56.69 10 59 C 9.64 56.69 9.46 56.36 7.54 56 C 9.46 55.64 9.64 55.31 10 53 Z",
                "2|-1|1|0 0 0 5.06 86 56 0.23 0.23|M 86 53 C 86.36 55.31 86.54 55.64 88.46 56 C 86.54 56.36 86.36 56.69 86 59 C 85.64 56.69 85.46 56.36 83.54 56 C 85.46 55.64 85.64 55.31 86 53 Z",
                "2|-1|1|0 0 0 5.69 48 81 0.23 0.23|M 48 77 C 48.48 80.08 48.72 80.52 51.28 81 C 48.72 81.48 48.48 81.92 48 85 C 47.52 81.92 47.28 81.48 44.72 81 C 47.28 80.52 47.52 80.08 48 77 Z",
                "7|-1|1|0 0 0 4.9 48 48 0.04 -0.03|M 17 23.4 C 17.31 25.4 17.47 25.69 19.13 26 C 17.47 26.31 17.31 26.6 17 28.6 C 16.69 26.6 16.53 26.31 14.87 26 C 16.53 25.69 16.69 25.4 17 23.4 Z M 79 23.4 C 78.69 25.4 78.53 25.69 76.87 26 C 78.53 26.31 78.69 26.6 79 28.6 C 79.31 26.6 79.47 26.31 81.13 26 C 79.47 25.69 79.31 25.4 79 23.4 Z"
            ]}
        case "Lavanda":
            return {nombre:nombre, paleta:"32234C 533482 7545AA 9854C6 C08BE8 E6C5FF FFF6DD 237467 689A69 C68856 F7CC82", capas:[
                "-1|7|1.7|0 0 1.76 5.33 48 74|M 13 34 L 51.59 77",
                "2|1|0.85|0 0 1.76 5.33 48 74|M 22.87 45 C 16.25 39.81 16.39 47.63 8.66 36.82 C 11.14 35.21 14.17 36.4 18.38 40 C 16.04 35.19 15.48 32.39 17.34 31.18 C 26.66 39.37 19.63 39.19 22.87 45 Z|4 2 1",
                "-1|5|0.83|0 0 1.76 5.33 48 74|M 13.24 40.18 L 16.71 41.09 M 19.05 34.82 L 19.16 37.91",
                "3|1|0.85|0 0 1.76 5.33 48 74|M 27.76 50.45 C 21.05 45.31 20.9 53.32 13.25 42.46 C 15.9 40.74 19.02 41.88 23.28 45.45 C 21.01 40.59 20.54 37.73 22.53 36.44 C 31.93 44.58 24.6 44.59 27.76 50.45 Z|5 3 1",
                "-1|5|0.83|0 0 1.76 5.33 48 74|M 18.13 45.63 L 21.6 46.54 M 23.94 40.27 L 24.06 43.36",
                "2|1|0.85|0 0 1.76 5.33 48 74|M 32.65 55.9 C 25.86 50.81 25.42 59.02 17.85 48.1 C 20.67 46.27 23.87 47.36 28.17 50.9 C 25.99 45.99 25.6 43.07 27.71 41.7 C 37.2 49.78 29.58 49.99 32.65 55.9 Z|4 2 1",
                "-1|5|0.83|0 0 1.76 5.33 48 74|M 23.02 51.08 L 26.49 51.99 M 28.83 45.72 L 28.95 48.81",
                "3|1|0.85|0 0 1.76 5.33 48 74|M 37.54 61.35 C 30.67 56.32 29.93 64.71 22.45 53.74 C 25.43 51.8 28.72 52.83 33.06 56.35 C 30.96 51.38 30.66 48.41 32.9 46.96 C 42.47 54.99 34.55 55.38 37.54 61.35 Z|5 3 1",
                "-1|5|0.83|0 0 1.76 5.33 48 74|M 27.91 56.53 L 31.38 57.44 M 33.72 51.17 L 33.84 54.26",
                "3|1|0.84|0 0 1.76 5.33 48 74|M 15.68 32.26 C 18.16 35.02 18.97 38.04 17.49 39 C 16 39.96 12.79 38.5 10.32 35.74 C 7.84 32.98 7.03 29.96 8.51 29 C 10 28.04 13.21 29.5 15.68 32.26 Z|5 3 2",
                "-1|7|1.7|0 0 2.08 5.72 48 74|M 29 19 L 49.41 77",
                "2|1|0.85|0 0 2.08 5.72 48 74|M 32.87 30 C 29.35 24.46 26.18 31.06 24.07 20.6 C 26.89 19.69 29 21.23 31.11 25 C 31.11 20.54 31.82 18.09 33.93 17.4 C 38.5 25.94 32.52 24.54 32.87 30 Z|4 2 1",
                "-1|5|0.83|0 0 2.08 5.72 48 74|M 26.6 24.24 L 29.21 25.62 M 33.86 20.76 L 32.66 23.38",
                "3|1|0.85|0 0 2.08 5.72 48 74|M 34.79 35.45 C 31.17 29.94 27.67 36.65 25.66 26.16 C 28.66 25.18 30.87 26.69 33.03 30.45 C 33.12 25.96 33.92 23.47 36.18 22.74 C 40.85 31.25 34.53 29.96 34.79 35.45 Z|5 3 1",
                "-1|5|0.83|0 0 2.08 5.72 48 74|M 28.52 29.69 L 31.13 31.07 M 35.78 26.21 L 34.58 28.83",
                "2|1|0.85|0 0 2.08 5.72 48 74|M 36.71 40.9 C 33 35.42 29.16 42.24 27.24 31.72 C 30.44 30.68 32.74 32.16 34.95 35.9 C 35.14 31.38 36.03 28.86 38.43 28.08 C 43.19 36.56 36.54 35.38 36.71 40.9 Z|4 2 1",
                "-1|5|0.83|0 0 2.08 5.72 48 74|M 30.44 35.14 L 33.04 36.52 M 37.69 31.66 L 36.5 34.28",
                "3|1|0.85|0 0 2.08 5.72 48 74|M 38.62 46.35 C 34.82 40.9 30.65 47.83 28.83 37.28 C 32.21 36.18 34.61 37.63 36.86 41.35 C 37.15 36.8 38.14 34.25 40.68 33.42 C 45.54 41.87 38.56 40.8 38.62 46.35 Z|5 3 1",
                "-1|5|0.83|0 0 2.08 5.72 48 74|M 32.36 40.59 L 34.96 41.97 M 39.61 37.11 L 38.41 39.73",
                "2|1|0.85|0 0 2.08 5.72 48 74|M 40.54 51.8 C 36.64 46.38 32.14 53.41 30.41 42.83 C 33.99 41.67 36.48 43.09 38.78 46.8 C 39.16 42.22 40.25 39.64 42.93 38.77 C 47.88 47.19 40.57 46.22 40.54 51.8 Z|4 2 1",
                "-1|5|0.83|0 0 2.08 5.72 48 74|M 34.27 46.04 L 36.88 47.42 M 41.53 42.56 L 40.33 45.18",
                "3|1|0.84|0 0 2.08 5.72 48 74|M 32.04 18.01 C 33.01 20.77 32.44 23.45 30.76 24 C 29.08 24.55 26.93 22.75 25.96 19.99 C 24.99 17.23 25.56 14.55 27.24 14 C 28.92 13.45 31.07 15.25 32.04 18.01 Z|5 3 2",
                "-1|7|1.7|0 0 3.14 7.05 48 74|M 82 32 L 44.68 77",
                "2|1|0.85|0 0 3.14 7.05 48 74|M 72.88 43 C 76.6 36.22 68.06 38.47 77.61 29.26 C 80.12 30.82 79.71 33.61 77.02 38 C 81.6 34.78 84.51 33.57 86.39 34.74 C 80.18 44.53 78.28 38.78 72.88 43 Z|4 2 1",
                "-1|5|0.83|0 0 3.14 7.05 48 74|M 75.29 33.88 L 75.33 36.94 M 82.9 37.12 L 79.55 38.06",
                "3|1|0.85|0 0 3.14 7.05 48 74|M 68.36 48.45 C 71.99 41.61 63.16 43.68 72.79 34.52 C 75.47 36.19 75.15 39.03 72.5 43.45 C 77.16 40.29 80.16 39.12 82.17 40.38 C 76.05 50.22 73.84 44.29 68.36 48.45 Z|5 3 1",
                "-1|5|0.83|0 0 3.14 7.05 48 74|M 70.77 39.33 L 70.81 42.39 M 78.38 42.57 L 75.03 43.51",
                "2|1|0.85|0 0 3.14 7.05 48 74|M 63.84 53.9 C 67.39 47.01 58.26 48.89 67.97 39.78 C 70.82 41.56 70.59 44.45 67.99 48.9 C 72.73 45.79 75.81 44.68 77.95 46.02 C 71.91 55.91 69.41 49.79 63.84 53.9 Z|4 2 1",
                "-1|5|0.83|0 0 3.14 7.05 48 74|M 66.25 44.78 L 66.29 47.84 M 73.87 48.02 L 70.51 48.96",
                "3|1|0.85|0 0 3.14 7.05 48 74|M 59.32 59.35 C 62.79 52.41 53.36 54.11 63.16 45.05 C 66.18 46.94 66.03 49.88 63.47 54.35 C 68.29 51.29 71.46 50.24 73.72 51.65 C 67.77 61.59 64.98 55.29 59.32 59.35 Z|5 3 1",
                "-1|5|0.83|0 0 3.14 7.05 48 74|M 61.73 50.23 L 61.77 53.29 M 69.35 53.47 L 65.99 54.41",
                "3|1|0.84|0 0 3.14 7.05 48 74|M 84.71 33.7 C 82.42 36.46 79.35 37.94 77.85 37 C 76.35 36.06 77 33.06 79.29 30.3 C 81.58 27.54 84.65 26.06 86.15 27 C 87.65 27.94 87 30.94 84.71 33.7 Z|5 3 2",
                "-1|7|1.7|0 0 2.84 6.67 48 74|M 67 20 L 46.57 77",
                "2|1|0.85|0 0 2.84 6.67 48 74|M 63.06 31 C 63.8 24.54 57.08 27.94 62.07 18.4 C 64.89 19.31 65.58 21.77 64.85 26 C 67.69 22.46 69.82 20.91 71.93 21.6 C 70.11 31.06 66.26 26.46 63.06 31 Z|4 2 1",
                "-1|5|0.83|0 0 2.84 6.67 48 74|M 61.76 22.76 L 62.95 25.38 M 69.73 24.24 L 67.11 25.62",
                "3|1|0.85|0 0 2.84 6.67 48 74|M 61.1 36.45 C 61.75 29.96 54.7 33.25 59.79 23.74 C 62.79 24.72 63.58 27.21 62.9 31.45 C 65.83 27.94 68.05 26.43 70.31 27.16 C 68.58 36.65 64.4 31.94 61.1 36.45 Z|5 3 1",
                "-1|5|0.83|0 0 2.84 6.67 48 74|M 59.81 28.21 L 60.99 30.83 M 67.77 29.69 L 65.16 31.07",
                "2|1|0.85|0 0 2.84 6.67 48 74|M 59.15 41.9 C 59.7 35.38 52.32 38.56 57.5 29.08 C 60.7 30.12 61.58 32.64 60.94 36.9 C 63.97 33.42 66.29 31.94 68.68 32.72 C 67.06 42.24 62.54 37.42 59.15 41.9 Z|4 2 1",
                "-1|5|0.83|0 0 2.84 6.67 48 74|M 57.85 33.66 L 59.04 36.28 M 65.82 35.14 L 63.2 36.52",
                "3|1|0.85|0 0 2.84 6.67 48 74|M 57.2 47.35 C 57.65 40.8 49.94 43.87 55.21 34.42 C 58.6 35.52 59.58 38.07 58.99 42.35 C 62.11 38.9 64.52 37.45 67.06 38.28 C 65.53 47.83 60.68 42.9 57.2 47.35 Z|5 3 1",
                "-1|5|0.83|0 0 2.84 6.67 48 74|M 55.9 39.11 L 57.09 41.73 M 63.87 40.59 L 61.25 41.97",
                "2|1|0.85|0 0 2.84 6.67 48 74|M 55.24 52.8 C 55.6 46.22 47.55 49.19 52.93 39.77 C 56.5 40.93 57.57 43.51 57.03 47.8 C 60.26 44.38 62.76 42.96 65.44 43.83 C 64 53.41 58.82 48.38 55.24 52.8 Z|4 2 1",
                "-1|5|0.83|0 0 2.84 6.67 48 74|M 53.95 44.56 L 55.13 47.18 M 61.91 46.04 L 59.29 47.42",
                "3|1|0.84|0 0 2.84 6.67 48 74|M 70.04 20.99 C 69.05 23.75 66.89 25.55 65.21 25 C 63.52 24.45 62.97 21.77 63.96 19.01 C 64.95 16.25 67.11 14.45 68.79 15 C 70.48 15.55 71.03 18.23 70.04 20.99 Z|5 3 2",
                "-1|7|1.7|0 0 2.48 6.22 48 74|M 49 10 L 47.94 77",
                "2|1|0.85|0 0 2.48 6.22 48 74|M 48.83 21 C 47.44 14.97 42.18 19.88 43.82 9.91 C 46.78 9.96 48.23 11.99 48.9 16 C 50.45 12.03 51.96 10.05 54.18 10.09 C 55.52 19.12 50.38 16.03 48.83 21 Z|4 2 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.94 13.93 L 46.91 15.97 M 52.95 13.07 L 50.92 15.03",
                "3|1|0.85|0 0 2.48 6.22 48 74|M 48.74 26.45 C 47.25 20.42 41.65 25.33 43.38 15.35 C 46.54 15.41 48.09 17.44 48.82 21.45 C 50.46 17.48 52.07 15.51 54.44 15.55 C 55.88 24.57 50.4 21.48 48.74 26.45 Z|5 3 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.85 19.38 L 46.82 21.42 M 52.87 18.52 L 50.83 20.48",
                "2|1|0.85|0 0 2.48 6.22 48 74|M 48.65 31.9 C 47.07 25.87 41.11 30.77 42.95 20.8 C 46.31 20.86 47.96 22.89 48.73 26.9 C 50.47 22.93 52.19 20.96 54.71 21 C 56.24 30.03 50.41 26.93 48.65 31.9 Z|4 2 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.76 24.83 L 46.73 26.87 M 52.78 23.97 L 50.75 25.93",
                "3|1|0.85|0 0 2.48 6.22 48 74|M 48.57 37.35 C 46.88 31.32 40.57 36.21 42.51 26.24 C 46.07 26.3 47.82 28.33 48.65 32.35 C 50.49 28.38 52.3 26.41 54.97 26.46 C 56.61 35.49 50.42 32.38 48.57 37.35 Z|5 3 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.68 30.28 L 46.65 32.32 M 52.69 29.42 L 50.66 31.38",
                "2|1|0.85|0 0 2.48 6.22 48 74|M 48.48 42.8 C 46.69 36.77 40.04 41.65 42.07 31.69 C 45.83 31.75 47.68 33.78 48.56 37.8 C 50.5 33.83 52.41 31.87 55.23 31.91 C 56.97 40.95 50.44 37.83 48.48 42.8 Z|4 2 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.59 35.73 L 46.56 37.77 M 52.61 34.87 L 50.57 36.83",
                "3|1|0.85|0 0 2.48 6.22 48 74|M 48.39 48.25 C 46.51 42.22 39.5 47.09 41.64 37.13 C 45.6 37.2 47.55 39.23 48.47 43.25 C 50.52 39.28 52.53 37.32 55.5 37.37 C 57.33 46.41 50.45 43.28 48.39 48.25 Z|5 3 1",
                "-1|5|0.83|0 0 2.48 6.22 48 74|M 44.5 41.18 L 46.47 43.22 M 52.52 40.32 L 50.49 42.28",
                "3|1|0.84|0 0 2.48 6.22 48 74|M 52.2 10.06 C 52.16 12.82 50.69 15.03 48.92 15 C 47.15 14.97 45.76 12.7 45.8 9.94 C 45.84 7.18 47.31 4.97 49.08 5 C 50.85 5.03 52.24 7.3 52.2 10.06 Z|5 3 2",
                "7|0|0.96|0 0 0 0 0 0|M 45 73 C 31 62 22 75 12 51 C 26 59 31 51 45 73 Z M 44 66 L 30 41 C 41 45 42 52 44 66 Z M 51 73 C 65 62 74 75 84 51 C 70 59 65 51 51 73 Z M 52 66 L 66 41 C 55 45 54 52 52 66 Z",
                "-1|8|1.2|0 0 0 0 0 0|M 21 58 L 40 69 M 47 72 L 38 87 M 43 69 L 48 89 M 75 58 L 56 69 M 49 72 L 58 87 M 53 69 L 48 89",
                "9|0|0.95|0 0 0 0 0 0|M 48 72 C 36 77 34 81 30 89 L 40 86 L 42 91 L 49 73 Z M 48 72 C 60 77 62 81 66 89 L 56 86 L 54 91 L 47 73 Z|10 9 1",
                "6|0|1.25|0 0 0 0 0 0|M 46 69 C 24 53 24 80 37 76 L 47 73 Z M 50 69 C 72 53 72 80 59 76 L 49 73 Z|10 6 9",
                "9|-1|1|0 0 0 0 0 0|M 45 72 C 34 64 30 69 34 74 Z M 51 72 C 62 64 66 69 62 74 Z",
                "10|0|1.12|0 0 0 0 0 0|M 52.6 71 C 52.6 73.43 50.54 75.4 48 75.4 C 45.46 75.4 43.4 73.43 43.4 71 C 43.4 68.57 45.46 66.6 48 66.6 C 50.54 66.6 52.6 68.57 52.6 71 Z|1"
            ]}
        case "Sakura":
            return {nombre:nombre, paleta:"482338 7C354A AD3159 E55884 FF97B2 FFCECE FFF5E5 FFB846 79853D CD8B52", capas:[
                "0|0|1.3|0 0 0 0 0 0|M 6 80 C 24 63 42 57 60 32 L 78 15 L 69 29 L 91 23 L 68 33 L 49 55 L 74 53 L 48 59 L 12 88 Z|1 0 1",
                "-1|9|1.12|0 0 0 0 0 0|M 11 80 C 35 62 35 65 49 51 M 55 56 L 66 55",
                "-1|1|2.1|0 0 0 0 0 0|M 29 66 C 36 53 29 41 16 28 M 30 43 L 35 25 M 42 56 C 60 37 53 24 48 16 M 65 32 L 83 43 M 67 54 L 81 49",
                "8|1|0.84|0 0 0 0 0 0|M 25 42 C 16 39 10 42 6 29 C 15 32 19 29 25 42 Z M 60 49 C 61 36 84 33 90 36 C 83 46 72 43 60 49 Z M 48 29 C 38 21 43 18 42 9 C 49 14 54 15 48 29 Z",
                "4|1|0.85|0 0 0 0 0 0|M 34.84 27.99 C 25.23 18.37 36.05 14 39.37 18.58 C 42.85 22.17 40.09 26.79 34.84 27.99 Z|5 4 2",
                "1|-1|1|0 0 0 0 0 0|M 36.7 27 C 36.7 27.94 35.94 28.7 35 28.7 C 34.06 28.7 33.3 27.94 33.3 27 C 33.3 26.06 34.06 25.3 35 25.3 C 35.94 25.3 36.7 26.06 36.7 27 Z",
                "4|1|0.85|0 0 0 0 0 0|M 17.31 28.95 C 4.38 24.74 12.03 15.95 17.07 18.51 C 21.8 20.13 21.45 25.5 17.31 28.95 Z|5 4 2",
                "1|-1|1|0 0 0 0 0 0|M 18.7 28 C 18.7 28.94 17.94 29.7 17 29.7 C 16.06 29.7 15.3 28.94 15.3 28 C 15.3 27.06 16.06 26.3 17 26.3 C 17.94 26.3 18.7 27.06 18.7 28 Z",
                "4|1|0.85|0 0 0 0 0 0|M 81.36 49.77 C 78.07 36.57 89.59 38.4 90.08 44.03 C 91.22 48.9 86.47 51.45 81.36 49.77 Z|5 4 2",
                "1|-1|1|0 0 0 0 0 0|M 83.7 49 C 83.7 49.94 82.94 50.7 82 50.7 C 81.06 50.7 80.3 49.94 80.3 49 C 80.3 48.06 81.06 47.3 82 47.3 C 82.94 47.3 83.7 48.06 83.7 49 Z",
                "4|1|0.85|0 0 0 0 0 0|M 52.39 19.92 C 39.14 16.85 46 7.42 51.24 9.54 C 56.1 10.74 56.21 16.13 52.39 19.92 Z|5 4 2",
                "1|-1|1|0 0 0 0 0 0|M 53.7 19 C 53.7 19.94 52.94 20.7 52 20.7 C 51.06 20.7 50.3 19.94 50.3 19 C 50.3 18.06 51.06 17.3 52 17.3 C 52.94 17.3 53.7 18.06 53.7 19 Z",
                "5|1|1.02|0.25 -0.25 3 4.66 23 66|M 23 66 C 21.23 63.25 16.83 55.46 23.76 54.25 L 25.37 56.73 L 27.82 55.22 C 33.06 58.22 29.12 63.99 23 66 Z M 23 66 C 25.07 63.47 31.11 56.87 34.41 63.09 L 32.55 65.39 L 34.74 67.26 C 33.51 73.16 26.8 71.2 23 66 Z M 23 66 C 26.05 67.19 34.19 70.9 29.3 75.96 L 26.53 74.89 L 25.43 77.56 C 19.44 78.21 19.23 71.22 23 66 Z M 23 66 C 22.81 69.27 21.8 78.15 15.48 75.06 L 15.63 72.11 L 12.76 71.88 C 10.29 66.38 16.87 64.03 23 66 Z M 23 66 C 19.84 66.83 11.07 68.62 12.06 61.65 L 14.91 60.88 L 14.24 58.08 C 18.71 54.03 22.98 59.56 23 66 Z|6 5 4 5 6",
                "4|-1|1|0.25 -0.25 3 4.66 23 66|M 23 66 C 20.16 63.42 19.93 58.34 21.7 55.97 C 22.38 59.8 25.63 60.44 23 66 Z M 23 66 C 24.58 62.5 29.33 60.71 32.14 61.67 C 28.71 63.5 29.1 66.78 23 66 Z M 23 66 C 26.81 66.42 29.99 70.39 29.95 73.35 C 27.14 70.65 24.14 72.04 23 66 Z M 23 66 C 23.78 69.76 20.99 74 18.16 74.88 C 19.85 71.38 17.61 68.95 23 66 Z M 23 66 C 19.67 67.9 14.77 66.56 13.06 64.14 C 16.91 64.67 18.53 61.78 23 66 Z",
                "3|-1|1|0.25 -0.25 3 4.66 23 66|M 23 66 L 22.51 61.46 L 23.7 63.4 L 25.65 61.6 L 24.8 64.47 Z M 23 66 L 27.17 64.13 L 25.69 65.86 L 28 67.16 L 25.01 67.24 Z M 23 66 L 26.06 69.39 L 23.97 68.51 L 23.44 71.12 L 22.44 68.3 Z M 23 66 L 20.72 69.96 L 20.91 67.69 L 18.27 68 L 20.64 66.18 Z M 23 66 L 18.53 65.06 L 20.74 64.53 L 19.63 62.12 L 22.1 63.81 Z",
                "2|-1|1|0.25 -0.25 3 4.66 23 66|M 25.2 66 C 25.2 67.22 24.22 68.2 23 68.2 C 21.78 68.2 20.8 67.22 20.8 66 C 20.8 64.78 21.78 63.8 23 63.8 C 24.22 63.8 25.2 64.78 25.2 66 Z",
                "-1|6|0.72|0.25 -0.25 3 4.66 23 66|M 23 66 L 24.95 62.18 M 23 66 L 27.24 66.67 M 23 66 L 23.67 70.24 M 23 66 L 19.18 67.95 M 23 66 L 19.97 62.97",
                "7|-1|1|0.25 -0.25 3 4.66 23 66|M 25.73 62.58 C 25.53 62.97 24.94 63.16 24.55 62.96 C 24.16 62.76 23.96 62.17 24.16 61.78 C 24.36 61.39 24.96 61.19 25.35 61.39 C 25.74 61.59 25.93 62.19 25.73 62.58 Z M 27.1 67.54 C 26.66 67.47 26.3 66.97 26.37 66.53 C 26.44 66.1 26.94 65.73 27.37 65.8 C 27.81 65.87 28.18 66.37 28.11 66.81 C 28.04 67.24 27.53 67.61 27.1 67.54 Z M 22.8 70.37 C 22.73 69.94 23.1 69.44 23.53 69.37 C 23.97 69.3 24.47 69.66 24.54 70.1 C 24.61 70.53 24.24 71.04 23.81 71.11 C 23.37 71.18 22.87 70.81 22.8 70.37 Z M 18.78 67.16 C 19.17 66.96 19.76 67.16 19.96 67.55 C 20.16 67.94 19.97 68.53 19.58 68.73 C 19.19 68.93 18.59 68.74 18.39 68.35 C 18.19 67.96 18.39 67.36 18.78 67.16 Z M 20.59 62.34 C 20.9 62.66 20.9 63.28 20.59 63.59 C 20.28 63.9 19.66 63.9 19.34 63.59 C 19.03 63.28 19.03 62.66 19.34 62.34 C 19.66 62.03 20.28 62.03 20.59 62.34 Z",
                "6|-1|1|0.25 -0.25 3 4.66 23 66|M 24.45 66 C 24.45 66.8 23.8 67.45 23 67.45 C 22.2 67.45 21.55 66.8 21.55 66 C 21.55 65.2 22.2 64.55 23 64.55 C 23.8 64.55 24.45 65.2 24.45 66 Z",
                "5|1|1.02|0.25 -0.25 3 5.8 63 22|M 63 22 C 59.15 20.42 48.87 15.52 55.21 9.19 L 58.7 10.6 L 60.16 7.24 C 67.8 6.54 67.91 15.44 63 22 Z M 63 22 C 63.31 17.85 64.8 6.56 72.77 10.63 L 72.51 14.39 L 76.16 14.74 C 79.18 21.79 70.75 24.65 63 22 Z M 63 22 C 67.04 21.01 78.24 18.94 76.83 27.78 L 73.18 28.69 L 73.97 32.27 C 68.2 37.33 62.88 30.19 63 22 Z M 63 22 C 65.19 25.54 70.62 35.55 61.77 36.94 L 59.78 33.75 L 56.62 35.61 C 50.03 31.68 55.17 24.42 63 22 Z M 63 22 C 60.31 25.18 52.47 33.43 48.41 25.45 L 50.83 22.56 L 48.09 20.14 C 49.79 12.66 58.28 15.3 63 22 Z|6 5 4 5 6",
                "4|-1|1|0.25 -0.25 3 5.8 63 22|M 63 22 C 58.16 21.38 54.21 16.26 54.33 12.49 C 57.83 15.99 61.68 14.29 63 22 Z M 63 22 C 62.09 17.2 65.74 11.86 69.36 10.81 C 67.12 15.23 69.93 18.36 63 22 Z M 63 22 C 67.28 19.65 73.49 21.47 75.61 24.59 C 70.72 23.83 68.6 27.47 63 22 Z M 63 22 C 66.55 25.35 66.74 31.81 64.43 34.79 C 63.65 29.9 59.53 29.02 63 22 Z M 63 22 C 60.91 26.42 54.82 28.59 51.28 27.31 C 55.68 25.06 55.26 20.87 63 22 Z",
                "3|-1|1|0.25 -0.25 3 5.8 63 22|M 63 22 L 59.18 17.62 L 61.83 18.78 L 62.55 15.48 L 63.76 19.09 Z M 63 22 L 65.99 17.01 L 65.7 19.89 L 69.06 19.56 L 66.01 21.83 Z M 63 22 L 68.67 23.3 L 65.84 23.92 L 67.2 27.01 L 64.09 24.8 Z M 63 22 L 63.52 27.79 L 62.06 25.29 L 59.53 27.54 L 60.67 23.91 Z M 63 22 L 57.65 24.28 L 59.57 22.12 L 56.66 20.41 L 60.47 20.37 Z",
                "2|-1|1|0.25 -0.25 3 5.8 63 22|M 65.8 22 C 65.8 23.55 64.55 24.8 63 24.8 C 61.45 24.8 60.2 23.55 60.2 22 C 60.2 20.45 61.45 19.2 63 19.2 C 64.55 19.2 65.8 20.45 65.8 22 Z",
                "-1|6|0.72|0.25 -0.25 3 5.8 63 22|M 63 22 L 62.24 16.59 M 63 22 L 67.91 19.61 M 63 22 L 66.79 25.93 M 63 22 L 60.44 26.82 M 63 22 L 57.62 21.05",
                "7|-1|1|0.25 -0.25 3 5.8 63 22|M 63.35 16.44 C 63.43 16.99 62.95 17.62 62.4 17.7 C 61.84 17.78 61.21 17.3 61.13 16.75 C 61.05 16.19 61.53 15.56 62.08 15.48 C 62.64 15.41 63.27 15.88 63.35 16.44 Z M 68.4 20.61 C 67.9 20.86 67.15 20.6 66.9 20.1 C 66.66 19.59 66.91 18.85 67.42 18.6 C 67.92 18.35 68.67 18.61 68.91 19.12 C 69.16 19.62 68.9 20.37 68.4 20.61 Z M 65.99 26.71 C 65.6 26.3 65.61 25.51 66.01 25.12 C 66.42 24.73 67.21 24.75 67.6 25.15 C 67.99 25.55 67.97 26.34 67.57 26.73 C 67.17 27.12 66.38 27.11 65.99 26.71 Z M 59.45 26.3 C 59.71 25.8 60.47 25.57 60.96 25.83 C 61.46 26.09 61.69 26.85 61.43 27.35 C 61.16 27.84 60.41 28.07 59.91 27.81 C 59.42 27.55 59.18 26.79 59.45 26.3 Z M 57.82 19.95 C 58.37 20.05 58.82 20.69 58.73 21.25 C 58.63 21.8 57.98 22.25 57.43 22.15 C 56.88 22.06 56.42 21.41 56.52 20.86 C 56.62 20.31 57.27 19.85 57.82 19.95 Z",
                "6|-1|1|0.25 -0.25 3 5.8 63 22|M 64.45 22 C 64.45 22.8 63.8 23.45 63 23.45 C 62.2 23.45 61.55 22.8 61.55 22 C 61.55 21.2 62.2 20.55 63 20.55 C 63.8 20.55 64.45 21.2 64.45 22 Z",
                "5|1|1.02|0.25 -0.25 3 5.97 69 53|M 69 53 C 66.57 49.62 60.45 40.02 69.18 38.01 L 71.4 41.06 L 74.41 38.98 C 81.26 42.44 76.64 50.04 69 53 Z M 69 53 C 71.46 49.64 78.7 40.86 83.31 48.54 L 81.1 51.59 L 84.01 53.82 C 82.83 61.4 74.17 59.35 69 53 Z M 69 53 C 72.95 54.31 83.55 58.48 77.66 65.23 L 74.08 64.07 L 72.86 67.53 C 65.29 68.75 64.56 59.88 69 53 Z M 69 53 C 68.98 57.16 68.29 68.53 60.04 65.02 L 60.04 61.25 L 56.38 61.16 C 52.87 54.34 61.08 50.9 69 53 Z M 69 53 C 65.04 54.27 54.01 57.12 54.8 48.2 L 58.38 47.03 L 57.34 43.52 C 62.75 38.07 68.55 44.82 69 53 Z|6 5 4 5 6",
                "4|-1|1|0.25 -0.25 3 5.97 69 53|M 69 53 C 65.22 49.91 64.58 43.47 66.68 40.34 C 67.8 45.16 71.97 45.76 69 53 Z M 69 53 C 70.77 48.45 76.7 45.86 80.32 46.88 C 76.09 49.44 76.8 53.59 69 53 Z M 69 53 C 73.88 53.28 78.17 58.11 78.32 61.88 C 74.58 58.64 70.85 60.6 69 53 Z M 69 53 C 70.24 57.72 66.97 63.3 63.44 64.6 C 65.36 60.05 62.34 57.11 69 53 Z M 69 53 C 64.89 55.64 58.58 54.26 56.24 51.29 C 61.17 51.71 63.03 47.94 69 53 Z",
                "3|-1|1|0.25 -0.25 3 5.97 69 53|M 69 53 L 68.08 47.26 L 69.71 49.65 L 72.08 47.23 L 71.19 50.94 Z M 69 53 L 74.18 50.35 L 72.41 52.64 L 75.44 54.14 L 71.64 54.45 Z M 69 53 L 73.12 57.11 L 70.39 56.13 L 69.9 59.48 L 68.44 55.96 Z M 69 53 L 66.37 58.19 L 66.45 55.29 L 63.12 55.86 L 66.01 53.38 Z M 69 53 L 63.25 52.1 L 66.03 51.29 L 64.46 48.29 L 67.71 50.28 Z",
                "2|-1|1|0.25 -0.25 3 5.97 69 53|M 71.8 53 C 71.8 54.55 70.55 55.8 69 55.8 C 67.45 55.8 66.2 54.55 66.2 53 C 66.2 51.45 67.45 50.2 69 50.2 C 70.55 50.2 71.8 51.45 71.8 53 Z",
                "-1|6|0.72|0.25 -0.25 3 5.97 69 53|M 69 53 L 71.22 48.01 M 69 53 L 74.43 53.57 M 69 53 L 70.14 58.34 M 69 53 L 64.27 55.73 M 69 53 L 64.94 49.35",
                "7|-1|1|0.25 -0.25 3 5.97 69 53|M 72.24 48.47 C 72.02 48.98 71.28 49.26 70.77 49.04 C 70.25 48.81 69.97 48.07 70.2 47.56 C 70.43 47.04 71.16 46.76 71.68 46.99 C 72.19 47.22 72.47 47.96 72.24 48.47 Z M 74.31 54.68 C 73.76 54.63 73.26 54.01 73.32 53.45 C 73.37 52.9 73.99 52.4 74.55 52.46 C 75.1 52.52 75.6 53.13 75.54 53.69 C 75.49 54.24 74.87 54.74 74.31 54.68 Z M 69.04 58.57 C 68.92 58.03 69.35 57.36 69.9 57.25 C 70.45 57.13 71.11 57.56 71.23 58.11 C 71.35 58.66 70.92 59.32 70.37 59.44 C 69.82 59.55 69.16 59.12 69.04 58.57 Z M 63.71 54.76 C 64.2 54.48 64.96 54.69 65.24 55.17 C 65.52 55.65 65.32 56.42 64.83 56.7 C 64.35 56.98 63.58 56.77 63.3 56.29 C 63.02 55.81 63.23 55.04 63.71 54.76 Z M 65.69 48.51 C 66.11 48.89 66.15 49.68 65.77 50.1 C 65.4 50.51 64.61 50.55 64.19 50.18 C 63.78 49.8 63.74 49.01 64.11 48.6 C 64.48 48.18 65.28 48.14 65.69 48.51 Z",
                "6|-1|1|0.25 -0.25 3 5.97 69 53|M 70.45 53 C 70.45 53.8 69.8 54.45 69 54.45 C 68.2 54.45 67.55 53.8 67.55 53 C 67.55 52.2 68.2 51.55 69 51.55 C 69.8 51.55 70.45 52.2 70.45 53 Z",
                "5|1|1.02|0.25 -0.25 3 5 35 43|M 35 43 C 30.82 40.15 19.86 31.74 28.98 25.82 L 32.77 28.38 L 35.35 24.75 C 44.61 25.86 42.49 36.45 35 43 Z M 35 43 C 36.42 38.15 41.03 25.12 49.48 31.97 L 48.22 36.36 L 52.46 37.7 C 54.27 46.84 43.54 48.1 35 43 Z M 35 43 C 40.05 42.85 53.87 43.21 49.97 53.36 L 45.4 53.52 L 45.44 57.97 C 37.3 62.52 32.79 52.7 35 43 Z M 35 43 C 36.71 47.76 40.63 61.01 29.77 60.44 L 28.21 56.14 L 23.99 57.55 C 17.15 51.22 25.09 43.89 35 43 Z M 35 43 C 31 46.09 19.61 53.92 16.8 43.42 L 20.41 40.6 L 17.76 37.02 C 21.66 28.56 31.09 33.85 35 43 Z|6 5 4 5 6",
                "4|-1|1|0.25 -0.25 3 5 35 43|M 35 43 C 29.4 41.04 26 33.96 27.1 29.52 C 30.38 34.55 35.38 33.5 35 43 Z M 35 43 C 35.13 37.07 40.81 31.65 45.38 31.32 C 41.61 35.99 44.15 40.43 35 43 Z M 35 43 C 40.68 41.3 47.59 45.02 49.32 49.26 C 43.7 47.12 40.27 50.91 35 43 Z M 35 43 C 38.38 47.88 36.97 55.6 33.47 58.55 C 33.77 52.55 29.11 50.46 35 43 Z M 35 43 C 31.41 47.72 23.63 48.76 19.74 46.35 C 25.54 44.78 26.09 39.7 35 43 Z",
                "3|-1|1|0.25 -0.25 3 5 35 43|M 35 43 L 31.56 36.83 L 34.42 38.88 L 36.11 35.14 L 36.64 39.73 Z M 35 43 L 39.81 37.83 L 38.74 41.18 L 42.82 41.63 L 38.61 43.55 Z M 35 43 L 41.41 45.97 L 37.89 45.99 L 38.72 50.01 L 35.59 46.61 Z M 35 43 L 34.15 50.01 L 33.05 46.67 L 29.48 48.71 L 31.75 44.68 Z M 35 43 L 28.07 44.36 L 30.9 42.28 L 27.87 39.51 L 32.4 40.43 Z",
                "2|-1|1|0.25 -0.25 3 5 35 43|M 38.4 43 C 38.4 44.88 36.88 46.4 35 46.4 C 33.12 46.4 31.6 44.88 31.6 43 C 31.6 41.12 33.12 39.6 35 39.6 C 36.88 39.6 38.4 41.12 38.4 43 Z",
                "-1|6|0.72|0.25 -0.25 3 5 35 43|M 35 43 L 35.46 36.39 M 35 43 L 41.43 41.4 M 35 43 L 38.51 48.62 M 35 43 L 30.74 48.08 M 35 43 L 28.85 40.52",
                "7|-1|1|0.25 -0.25 3 5 35 43|M 36.82 36.48 C 36.77 37.16 36.05 37.79 35.37 37.74 C 34.69 37.7 34.06 36.97 34.11 36.29 C 34.15 35.61 34.88 34.98 35.56 35.03 C 36.24 35.08 36.87 35.8 36.82 36.48 Z M 41.76 42.72 C 41.1 42.88 40.28 42.38 40.11 41.73 C 39.95 41.07 40.44 40.24 41.1 40.08 C 41.76 39.91 42.59 40.41 42.75 41.07 C 42.92 41.73 42.42 42.55 41.76 42.72 Z M 37.36 49.34 C 37 48.77 37.22 47.83 37.79 47.47 C 38.37 47.11 39.31 47.33 39.67 47.9 C 40.03 48.48 39.81 49.42 39.23 49.78 C 38.66 50.14 37.72 49.92 37.36 49.34 Z M 29.7 47.2 C 30.13 46.68 31.09 46.6 31.61 47.04 C 32.13 47.47 32.22 48.43 31.78 48.95 C 31.34 49.47 30.39 49.56 29.86 49.12 C 29.34 48.68 29.26 47.73 29.7 47.2 Z M 29.36 39.26 C 29.99 39.51 30.37 40.4 30.11 41.03 C 29.86 41.66 28.97 42.03 28.34 41.78 C 27.71 41.52 27.34 40.64 27.59 40.01 C 27.85 39.38 28.73 39 29.36 39.26 Z",
                "6|-1|1|0.25 -0.25 3 5 35 43|M 36.45 43 C 36.45 43.8 35.8 44.45 35 44.45 C 34.2 44.45 33.55 43.8 33.55 43 C 33.55 42.2 34.2 41.55 35 41.55 C 35.8 41.55 36.45 42.2 36.45 43 Z",
                "5|1|1.02|0.25 -0.25 3 5.37 48 61|M 48 61 C 46.9 57.92 44.36 49.34 51.38 49.72 L 52.4 52.5 L 55.13 51.58 C 59.55 55.68 54.41 60.42 48 61 Z M 48 61 C 50.59 59 57.96 53.93 59.78 60.73 L 57.44 62.55 L 59.16 64.87 C 56.63 70.34 50.53 66.92 48 61 Z M 48 61 C 50.7 62.84 57.8 68.29 51.89 72.12 L 49.44 70.46 L 47.77 72.81 C 41.78 72.09 43.15 65.24 48 61 Z M 48 61 C 47.08 64.14 44.1 72.57 38.63 68.14 L 39.45 65.29 L 36.7 64.43 C 35.53 58.52 42.47 57.7 48 61 Z M 48 61 C 44.73 61.1 35.79 60.86 38.32 54.3 L 41.27 54.19 L 41.25 51.31 C 46.51 48.37 49.43 54.72 48 61 Z|6 5 4 5 6",
                "4|-1|1|0.25 -0.25 3 5.37 48 61|M 48 61 C 45.82 57.85 46.73 52.85 48.99 50.94 C 48.79 54.82 51.81 56.17 48 61 Z M 48 61 C 50.33 57.95 55.36 57.27 57.88 58.83 C 54.12 59.85 53.77 63.13 48 61 Z M 48 61 C 51.62 62.27 53.82 66.85 53.11 69.72 C 50.99 66.47 47.75 67.14 48 61 Z M 48 61 C 47.91 64.84 44.24 68.34 41.28 68.56 C 43.72 65.53 42.08 62.66 48 61 Z M 48 61 C 44.32 62.1 39.85 59.69 38.74 56.95 C 42.37 58.33 44.59 55.88 48 61 Z",
                "3|-1|1|0.25 -0.25 3 5.37 48 61|M 48 61 L 48.55 56.46 L 49.26 58.62 L 51.57 57.31 L 50.1 59.91 Z M 48 61 L 52.48 60.12 L 50.65 61.47 L 52.62 63.26 L 49.68 62.66 Z M 48 61 L 50.22 64.99 L 48.37 63.67 L 47.28 66.09 L 46.94 63.11 Z M 48 61 L 44.89 64.35 L 45.58 62.18 L 42.94 61.89 L 45.66 60.64 Z M 48 61 L 43.85 59.08 L 46.13 59.06 L 45.59 56.46 L 47.62 58.67 Z",
                "2|-1|1|0.25 -0.25 3 5.37 48 61|M 50.2 61 C 50.2 62.22 49.22 63.2 48 63.2 C 46.78 63.2 45.8 62.22 45.8 61 C 45.8 59.78 46.78 58.8 48 58.8 C 49.22 58.8 50.2 59.78 50.2 61 Z",
                "-1|6|0.72|0.25 -0.25 3 5.37 48 61|M 48 61 L 50.76 57.71 M 48 61 L 51.98 62.61 M 48 61 L 47.7 65.28 M 48 61 L 43.84 62.04 M 48 61 L 45.73 57.36",
                "7|-1|1|0.25 -0.25 3 5.37 48 61|M 51.43 58.28 C 51.15 58.62 50.53 58.67 50.19 58.39 C 49.85 58.1 49.8 57.49 50.08 57.15 C 50.37 56.81 50.99 56.76 51.32 57.04 C 51.66 57.32 51.71 57.94 51.43 58.28 Z M 51.65 63.42 C 51.24 63.26 51 62.69 51.16 62.28 C 51.33 61.87 51.9 61.63 52.31 61.79 C 52.72 61.96 52.96 62.53 52.79 62.94 C 52.63 63.34 52.06 63.59 51.65 63.42 Z M 46.82 65.22 C 46.85 64.78 47.32 64.37 47.76 64.4 C 48.2 64.43 48.61 64.9 48.58 65.34 C 48.55 65.78 48.08 66.19 47.64 66.16 C 47.2 66.13 46.79 65.66 46.82 65.22 Z M 43.62 61.18 C 44.05 61.08 44.58 61.4 44.69 61.82 C 44.8 62.25 44.48 62.79 44.05 62.89 C 43.62 63 43.09 62.68 42.98 62.25 C 42.88 61.82 43.2 61.29 43.62 61.18 Z M 46.47 56.9 C 46.71 57.27 46.57 57.87 46.19 58.11 C 45.82 58.34 45.21 58.2 44.98 57.83 C 44.75 57.46 44.89 56.85 45.26 56.62 C 45.63 56.38 46.24 56.52 46.47 56.9 Z",
                "6|-1|1|0.25 -0.25 3 5.37 48 61|M 49.45 61 C 49.45 61.8 48.8 62.45 48 62.45 C 47.2 62.45 46.55 61.8 46.55 61 C 46.55 60.2 47.2 59.55 48 59.55 C 48.8 59.55 49.45 60.2 49.45 61 Z",
                "4|2|0.62|1.6 3 13 5.18 19 15|M 16.82 18.35 C 12.84 9.8 20.84 6.66 21.18 11.65 C 26.17 11.31 22.65 18.56 16.82 18.35 Z|5 4 3",
                "4|2|0.62|1.6 3 13 6.04 62 80|M 63.63 83.65 C 54.28 82.34 56.01 73.91 60.37 76.35 C 62.81 71.98 66.97 78.88 63.63 83.65 Z|5 4 3",
                "4|2|0.62|1.6 3 13 6.4 80 72|M 77.03 74.68 C 75.39 65.39 83.94 64.42 82.97 69.32 C 87.88 70.29 82.6 76.38 77.03 74.68 Z|5 4 3",
                "4|2|0.62|1.6 3 13 5.44 32 86|M 30.63 89.76 C 24.82 82.32 31.92 77.46 33.37 82.24 C 38.15 80.79 36.36 88.65 30.63 89.76 Z|5 4 3"
            ]}
        case "Rosa":
            return {nombre:nombre, paleta:"641E3A 9E284D D33E63 F9819B FFB7BF FFF2DD 34715B 75AB7C", capas:[
                "-1|6|3|0 -0.8 0 6 48 48|M 48 51 C 43 64 55 74 43 86",
                "6|0|0.92|0 -0.8 0 6 48 48|M 48 77 C 38.47 86.51 23.81 76.89 23.75 63 C 36.82 56.69 50.46 63.41 48 77 Z|1",
                "-1|7|1.15|0 -0.8 0 6 48 48|M 49.01 77.58 C 42.44 72.63 34.88 71.73 28.8 65.92 M 41.94 73.5 L 38.38 65.67 M 36.89 70.58 L 30.34 72.58",
                "7|6|0.92|0 -0.8 0 6 48 48|M 48 70 C 45.49 58.09 60.81 50.96 71.84 57.32 C 69.96 70.56 57.47 78.22 48 70 Z|1",
                "-1|6|1.15|0 -0.8 0 6 48 48|M 47.01 70.53 C 54.38 67.63 59.07 62.07 66.87 59.97 M 53.96 66.83 L 62.03 67.64 M 58.93 64.19 L 60.79 58.1",
                "2|0|1.8|0 -0.8 0 6 48 48|M 48 62 C 25 65 10 48 18 32 C 15 20 30 12 39 15 C 48 6 65 12 68 21 C 86 22 86 47 69 55 C 65 62 54 65 48 62 Z|1",
                "3|1|1.3|0 -0.8 0 6 48 48|M 21 34 C 16 14 43 10 55 24 C 49 18 68 11 73 31 C 61 30 49 40 44 50 C 36 41 33 35 21 34 Z|1",
                "4|1|1.2|0 -0.8 0 6 48 48|M 26 27 C 39 29 38 16 54 22 C 70 28 54 42 41 40 C 30 39 30 26 45 26 C 56 26 55 34 46 35 C 52 28 38 29 39 34 C 40 39 58 34 54 28 C 46 20 38 45 26 27 Z|1",
                "1|0|1.25|0 -0.8 0 6 48 48|M 18 33 C 36 30 59 48 60 60 C 42 69 17 57 18 33 Z|1",
                "3|0|1.25|0 -0.8 0 6 48 48|M 77 27 C 84 52 63 69 38 61 C 56 57 54 31 77 27 Z|1",
                "-1|4|2|0 -0.8 0 6 48 48|M 21 36 C 32 35 44 42 48 49 M 55 53 C 63 45 64 36 74 33",
                "5|-1|1|0 0 7 3.8 67 39 0.25 0.25|M 67 36 C 67.24 38.16 67.58 38.64 69.4 39 C 67.65 39.3 67.24 39.81 67 42 C 66.76 39.81 66.35 39.3 64.6 39 C 66.35 38.7 66.76 38.19 67 36 Z"
            ]}
        case "Chicle":
            return {nombre:nombre, paleta:"4C1D48 8A1C53 C92468 F8548D FF8EB1 FFD2E3 FFF9F2 E88338 FFDC6B 18A6BE 9C64D6 97F6DE BDF1FD", capas:[
                "1|-1|1|0 0 0 0 0 0|M 76 85 C 76 87.21 63.46 89 48 89 C 32.54 89 20 87.21 20 85 C 20 82.79 32.54 81 48 81 C 63.46 81 76 82.79 76 85 Z|1",
                "3|0|1.4|0 0 0 0 0 0|M 55 12 C 55 15.31 51.87 18 48 18 C 44.13 18 41 15.31 41 12 C 41 8.69 44.13 6 48 6 C 51.87 6 55 8.69 55 12 Z|4 3 1",
                "12|0|1.85|0 0 0 0 0 0|M 76 39 C 76 53.91 63.46 66 48 66 C 32.54 66 20 53.91 20 39 C 20 24.09 32.54 12 48 12 C 63.46 12 76 24.09 76 39 Z|6 12 5 4",
                "3|0|1.5|0 0 0 0 0 0|M 26 19 C 31 8 65 8 70 19 L 68 21 L 28 21 Z|5 3 2 1",
                "-1|6|1.3|0 0 0 0 0 0|M 33 16 C 39 13 45 13 50 13 M 29 20 L 65 20",
                "8|0|0.87|0 0 0 0 0 0|M 44.1 35 C 44.1 38.37 41.37 41.1 38 41.1 C 34.63 41.1 31.9 38.37 31.9 35 C 31.9 31.63 34.63 28.9 38 28.9 C 41.37 28.9 44.1 31.63 44.1 35 Z|6 8 7",
                "6|-1|1|0 0 0 0 0 0|M 37.42 32.45 C 37.42 33.29 36.74 33.97 35.9 33.97 C 35.06 33.97 34.38 33.29 34.38 32.45 C 34.38 31.61 35.06 30.93 35.9 30.93 C 36.74 30.93 37.42 31.61 37.42 32.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 42.04 36.97 C 41.51 38.07 40.55 38.9 39.39 39.28",
                "9|0|0.87|0 0 0 0 0 0|M 55.1 31 C 55.1 34.37 52.37 37.1 49 37.1 C 45.63 37.1 42.9 34.37 42.9 31 C 42.9 27.63 45.63 24.9 49 24.9 C 52.37 24.9 55.1 27.63 55.1 31 Z|12 9 0",
                "6|-1|1|0 0 0 0 0 0|M 48.42 28.45 C 48.42 29.29 47.74 29.97 46.9 29.97 C 46.06 29.97 45.38 29.29 45.38 28.45 C 45.38 27.61 46.06 26.93 46.9 26.93 C 47.74 26.93 48.42 27.61 48.42 28.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 53.04 32.97 C 52.51 34.07 51.55 34.9 50.39 35.28",
                "3|0|0.87|0 0 0 0 0 0|M 66.1 33 C 66.1 36.37 63.37 39.1 60 39.1 C 56.63 39.1 53.9 36.37 53.9 33 C 53.9 29.63 56.63 26.9 60 26.9 C 63.37 26.9 66.1 29.63 66.1 33 Z|5 3 2",
                "6|-1|1|0 0 0 0 0 0|M 59.42 30.45 C 59.42 31.29 58.74 31.97 57.9 31.97 C 57.06 31.97 56.38 31.29 56.38 30.45 C 56.38 29.61 57.06 28.93 57.9 28.93 C 58.74 28.93 59.42 29.61 59.42 30.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 64.04 34.97 C 63.51 36.07 62.55 36.9 61.39 37.28",
                "10|0|0.87|0 0 0 0 0 0|M 35.1 40 C 35.1 43.37 32.37 46.1 29 46.1 C 25.63 46.1 22.9 43.37 22.9 40 C 22.9 36.63 25.63 33.9 29 33.9 C 32.37 33.9 35.1 36.63 35.1 40 Z|5 10 1",
                "6|-1|1|0 0 0 0 0 0|M 28.42 37.45 C 28.42 38.29 27.74 38.97 26.9 38.97 C 26.06 38.97 25.38 38.29 25.38 37.45 C 25.38 36.61 26.06 35.93 26.9 35.93 C 27.74 35.93 28.42 36.61 28.42 37.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 33.04 41.97 C 32.51 43.07 31.55 43.9 30.39 44.28",
                "3|0|0.87|0 0 0 0 0 0|M 46.1 44 C 46.1 47.37 43.37 50.1 40 50.1 C 36.63 50.1 33.9 47.37 33.9 44 C 33.9 40.63 36.63 37.9 40 37.9 C 43.37 37.9 46.1 40.63 46.1 44 Z|5 3 2",
                "6|-1|1|0 0 0 0 0 0|M 39.42 41.45 C 39.42 42.29 38.74 42.97 37.9 42.97 C 37.06 42.97 36.38 42.29 36.38 41.45 C 36.38 40.61 37.06 39.93 37.9 39.93 C 38.74 39.93 39.42 40.61 39.42 41.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 44.04 45.97 C 43.51 47.07 42.55 47.9 41.39 48.28",
                "10|0|0.87|0 0 0 0 0 0|M 58.1 41 C 58.1 44.37 55.37 47.1 52 47.1 C 48.63 47.1 45.9 44.37 45.9 41 C 45.9 37.63 48.63 34.9 52 34.9 C 55.37 34.9 58.1 37.63 58.1 41 Z|5 10 1",
                "6|-1|1|0 0 0 0 0 0|M 51.42 38.45 C 51.42 39.29 50.74 39.97 49.9 39.97 C 49.06 39.97 48.38 39.29 48.38 38.45 C 48.38 37.61 49.06 36.93 49.9 36.93 C 50.74 36.93 51.42 37.61 51.42 38.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 56.04 42.97 C 55.51 44.07 54.55 44.9 53.39 45.28",
                "9|0|0.87|0 0 0 0 0 0|M 72.1 41 C 72.1 44.37 69.37 47.1 66 47.1 C 62.63 47.1 59.9 44.37 59.9 41 C 59.9 37.63 62.63 34.9 66 34.9 C 69.37 34.9 72.1 37.63 72.1 41 Z|12 9 0",
                "6|-1|1|0 0 0 0 0 0|M 65.42 38.45 C 65.42 39.29 64.74 39.97 63.9 39.97 C 63.06 39.97 62.38 39.29 62.38 38.45 C 62.38 37.61 63.06 36.93 63.9 36.93 C 64.74 36.93 65.42 37.61 65.42 38.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 70.04 42.97 C 69.51 44.07 68.55 44.9 67.39 45.28",
                "9|0|0.87|0 0 0 0 0 0|M 40.1 51 C 40.1 54.37 37.37 57.1 34 57.1 C 30.63 57.1 27.9 54.37 27.9 51 C 27.9 47.63 30.63 44.9 34 44.9 C 37.37 44.9 40.1 47.63 40.1 51 Z|12 9 0",
                "6|-1|1|0 0 0 0 0 0|M 33.42 48.45 C 33.42 49.29 32.74 49.97 31.9 49.97 C 31.06 49.97 30.38 49.29 30.38 48.45 C 30.38 47.61 31.06 46.93 31.9 46.93 C 32.74 46.93 33.42 47.61 33.42 48.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 38.04 52.97 C 37.51 54.07 36.55 54.9 35.39 55.28",
                "3|0|0.87|0 0 0 0 0 0|M 63.1 54 C 63.1 57.37 60.37 60.1 57 60.1 C 53.63 60.1 50.9 57.37 50.9 54 C 50.9 50.63 53.63 47.9 57 47.9 C 60.37 47.9 63.1 50.63 63.1 54 Z|5 3 2",
                "6|-1|1|0 0 0 0 0 0|M 56.42 51.45 C 56.42 52.29 55.74 52.97 54.9 52.97 C 54.06 52.97 53.38 52.29 53.38 51.45 C 53.38 50.61 54.06 49.93 54.9 49.93 C 55.74 49.93 56.42 50.61 56.42 51.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 61.04 55.97 C 60.51 57.07 59.55 57.9 58.39 58.28",
                "8|0|0.87|0 0 0 0 0 0|M 71.1 50 C 71.1 53.37 68.37 56.1 65 56.1 C 61.63 56.1 58.9 53.37 58.9 50 C 58.9 46.63 61.63 43.9 65 43.9 C 68.37 43.9 71.1 46.63 71.1 50 Z|6 8 7",
                "6|-1|1|0 0 0 0 0 0|M 64.42 47.45 C 64.42 48.29 63.74 48.97 62.9 48.97 C 62.06 48.97 61.38 48.29 61.38 47.45 C 61.38 46.61 62.06 45.93 62.9 45.93 C 63.74 45.93 64.42 46.61 64.42 47.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 69.04 51.97 C 68.51 53.07 67.55 53.9 66.39 54.28",
                "8|0|0.87|0 0 0 0 0 0|M 51.1 53 C 51.1 56.37 48.37 59.1 45 59.1 C 41.63 59.1 38.9 56.37 38.9 53 C 38.9 49.63 41.63 46.9 45 46.9 C 48.37 46.9 51.1 49.63 51.1 53 Z|6 8 7",
                "6|-1|1|0 0 0 0 0 0|M 44.42 50.45 C 44.42 51.29 43.74 51.97 42.9 51.97 C 42.06 51.97 41.38 51.29 41.38 50.45 C 41.38 49.61 42.06 48.93 42.9 48.93 C 43.74 48.93 44.42 49.61 44.42 50.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 49.04 54.97 C 48.51 56.07 47.55 56.9 46.39 57.28",
                "11|0|0.87|0 0 0 0 0 0|M 61.1 49 C 61.1 52.37 58.37 55.1 55 55.1 C 51.63 55.1 48.9 52.37 48.9 49 C 48.9 45.63 51.63 42.9 55 42.9 C 58.37 42.9 61.1 45.63 61.1 49 Z|6 11 9",
                "6|-1|1|0 0 0 0 0 0|M 54.42 46.45 C 54.42 47.29 53.74 47.97 52.9 47.97 C 52.06 47.97 51.38 47.29 51.38 46.45 C 51.38 45.61 52.06 44.93 52.9 44.93 C 53.74 44.93 54.42 45.61 54.42 46.45 Z",
                "-1|6|0.81|0 0 0 0 0 0|M 59.04 50.97 C 58.51 52.07 57.55 52.9 56.39 53.28",
                "-1|6|2.4|0 0 0 0 0 0|M 24 39 C 24 32 28 27 33 24 M 72 34 C 74 39 72 47 69 50",
                "6|-1|1|0 0 0 0 0 0|M 26.3 44 C 26.3 44.72 25.72 45.3 25 45.3 C 24.28 45.3 23.7 44.72 23.7 44 C 23.7 43.28 24.28 42.7 25 42.7 C 25.72 42.7 26.3 43.28 26.3 44 Z",
                "3|0|1.6|0 0 0 0 0 0|M 30 58 L 66 58 L 73 83 L 23 83 Z|4 3 2 1",
                "3|0|1.35|0 0 0 0 0 0|M 28 57 L 68 57 L 68 62 L 28 62 Z|6 3 1",
                "2|0|1.25|0 0 0 0 0 0|M 24 81 L 72 81 C 76 82 76 87 73 88 L 23 88 C 20 87 20 82 24 81 Z|4 2 1",
                "0|-1|1|0 0 0 0 0 0|M 39 64 L 57 64 L 57 81 L 39 81 Z",
                "8|0|0.91|0 0 0 0 0 0|M 54.8 69 C 54.8 72.76 51.76 75.8 48 75.8 C 44.24 75.8 41.2 72.76 41.2 69 C 41.2 65.24 44.24 62.2 48 62.2 C 51.76 62.2 54.8 65.24 54.8 69 Z|6 8 7",
                "-1|0|2.6|0 0 0 0 0 0|M 43 69 L 53 69",
                "-1|6|1.36|0 0 0 0 0 0|M 43 68 L 53 68 M 31 65 L 28 76 M 25 83 L 45 83",
                "3|-1|1|0 0 0 0 0 0|M 43 77 L 53 77 L 53 79 L 43 79 Z",
                "8|-1|1|0 0 0 0 0 0|M 64.4 69 C 64.4 69.77 63.77 70.4 63 70.4 C 62.23 70.4 61.6 69.77 61.6 69 C 61.6 68.23 62.23 67.6 63 67.6 C 63.77 67.6 64.4 68.23 64.4 69 Z",
                "6|-1|1|0 0 0 3.7 64 23 0.23 0.23|M 64 19 C 64.48 22.08 64.72 22.52 67.28 23 C 64.72 23.48 64.48 23.92 64 27 C 63.52 23.92 63.28 23.48 60.72 23 C 63.28 22.52 63.52 22.08 64 19 Z",
                "6|-1|1|0 0 0 3.7 52 66 0.23 0.23|M 52 63.7 C 52.28 65.47 52.41 65.72 53.89 66 C 52.41 66.28 52.28 66.53 52 68.3 C 51.72 66.53 51.59 66.28 50.11 66 C 51.59 65.72 51.72 65.47 52 63.7 Z"
            ]}
        case "Noche":
            return {nombre:nombre, paleta:"090D20 131D3D 203469 36578E 6888C1 B2DCF2 F8AC38 FFDC78 FFF7BD FFFFF1 876144", capas:[
                "7|8|1.05|0 0 0 0 0 0|M 77 5 C 54 6 49 35 71 43 C 82 47 91 40 93 29 C 74 41 59 15 77 5 Z",
                "-1|8|1.1|0 0 0 0 0 0|M 67 11 C 56 21 61 35 73 39",
                "-1|2|5|0 0 0 0 0 0|M 8 84 C 31 71 61 89 90 62",
                "-1|5|1.3|0 0 0 0 0 0|M 7 82 C 31 69 60 87 90 60",
                "4|-1|1|0 0 0 0 0 0|M 69 73 C 74 65 67 61 78 55 C 76 64 79 66 69 73 Z M 77 72 C 84 65 89 70 93 69 C 90 76 81 77 77 72 Z",
                "3|5|1.36|0 0 0 0 0 0|M 18 17 C 29 20 34 27 40 24 C 46 23 48 23 52 24 L 70 16 L 66 34 C 74 56 64 75 45 79 C 25 79 14 56 22 35 Z|2 3 1",
                "5|-1|1|0 0 0 0 0 0|M 27 48 C 31 47 57 47 61 48 C 59 63 55 72 44 76 C 34 74 28 62 27 48 Z|4 5 3 1",
                "-1|1|1.36|0 0 0 0 0 0|M 31 57 L 34 60 L 37 57",
                "-1|1|1.36|0 0 0 0 0 0|M 41 57 L 44 60 L 47 57",
                "-1|1|1.36|0 0 0 0 0 0|M 51 57 L 54 60 L 57 57",
                "-1|2|1.55|0 0 0 0 0 0|M 35 64 L 39 67 L 43 64 M 45 64 L 49 67 L 53 64 M 41 69 L 44 72 L 47 69",
                "2|4|1|0 0 0 0 0 0|M 22 44 C 12 58 20 67 27 72 L 27 67 L 33 70 C 33 59 28 52 22 44 Z|3 2 0",
                "-1|4|1|0 0 0 0 0 0|M 21 53 C 20 59 23 62 25 64 M 24 54 L 28 62",
                "0|4|1.05|0 0 0 0 0 0|M 45.5 41 C 45.5 47.63 39.9 53 33 53 C 26.1 53 20.5 47.63 20.5 41 C 20.5 34.37 26.1 29 33 29 C 39.9 29 45.5 34.37 45.5 41 Z|1",
                "7|1|1|0 0 0 0 0 0|M 41.35 41 C 41.35 45.61 37.61 49.35 33 49.35 C 28.39 49.35 24.65 45.61 24.65 41 C 24.65 36.39 28.39 32.65 33 32.65 C 37.61 32.65 41.35 36.39 41.35 41 Z|8 7 6",
                "0|-1|1|0 0 0 0 0 0|M 38.4 41 C 38.4 43.98 35.98 46.4 33 46.4 C 30.02 46.4 27.6 43.98 27.6 41 C 27.6 38.02 30.02 35.6 33 35.6 C 35.98 35.6 38.4 38.02 38.4 41 Z",
                "9|-1|1|0 0 0 0 0 0|M 33.28 39 C 33.28 40.04 32.44 40.88 31.4 40.88 C 30.36 40.88 29.52 40.04 29.52 39 C 29.52 37.96 30.36 37.12 31.4 37.12 C 32.44 37.12 33.28 37.96 33.28 39 Z",
                "7|-1|1|0 0 0 0 0 0|M 35.81 43 C 35.81 43.45 35.45 43.81 35 43.81 C 34.55 43.81 34.19 43.45 34.19 43 C 34.19 42.55 34.55 42.19 35 42.19 C 35.45 42.19 35.81 42.55 35.81 43 Z",
                "3|-1|1|0 0 0 0 0 0|M 18 17 L 43 32 L 42 37 L 31 29 L 24 30 Z",
                "-1|5|1.7|0 0 0 0 0 0|M 20 19 C 29 26 37 24 44 34",
                "-1|6|2|0 0 0 0 0 0|M 35 76 L 36 81 M 39 76 L 40 81",
                "2|4|1|0 0 0 0 0 0|M 66 44 C 76 58 68 67 61 72 L 61 67 L 55 70 C 55 59 60 52 66 44 Z|3 2 0",
                "-1|4|1|0 0 0 0 0 0|M 67 53 C 68 59 65 62 63 64 M 64 54 L 60 62",
                "0|4|1.05|0 0 0 0 0 0|M 67.5 41 C 67.5 47.63 61.9 53 55 53 C 48.1 53 42.5 47.63 42.5 41 C 42.5 34.37 48.1 29 55 29 C 61.9 29 67.5 34.37 67.5 41 Z|1",
                "7|1|1|0 0 0 0 0 0|M 63.35 41 C 63.35 45.61 59.61 49.35 55 49.35 C 50.39 49.35 46.65 45.61 46.65 41 C 46.65 36.39 50.39 32.65 55 32.65 C 59.61 32.65 63.35 36.39 63.35 41 Z|8 7 6",
                "0|-1|1|0 0 0 0 0 0|M 60.4 41 C 60.4 43.98 57.98 46.4 55 46.4 C 52.02 46.4 49.6 43.98 49.6 41 C 49.6 38.02 52.02 35.6 55 35.6 C 57.98 35.6 60.4 38.02 60.4 41 Z",
                "9|-1|1|0 0 0 0 0 0|M 55.28 39 C 55.28 40.04 54.44 40.88 53.4 40.88 C 52.36 40.88 51.52 40.04 51.52 39 C 51.52 37.96 52.36 37.12 53.4 37.12 C 54.44 37.12 55.28 37.96 55.28 39 Z",
                "7|-1|1|0 0 0 0 0 0|M 57.81 43 C 57.81 43.45 57.45 43.81 57 43.81 C 56.55 43.81 56.19 43.45 56.19 43 C 56.19 42.55 56.55 42.19 57 42.19 C 57.45 42.19 57.81 42.55 57.81 43 Z",
                "3|-1|1|0 0 0 0 0 0|M 70 17 L 45 32 L 46 37 L 57 29 L 64 30 Z",
                "-1|5|1.7|0 0 0 0 0 0|M 68 19 C 59 26 51 24 44 34",
                "-1|6|2|0 0 0 0 0 0|M 53 76 L 52 81 M 49 76 L 48 81",
                "6|0|1.2|0 0 0 0 0 0|M 39 51 L 44 48 L 49 51 L 44 58 Z|8 6 10",
                "8|-1|1|0 0 0 3.8 9 38 0.23 0.23|M 9 35 C 9.36 37.31 9.54 37.64 11.46 38 C 9.54 38.36 9.36 38.69 9 41 C 8.64 38.69 8.46 38.36 6.54 38 C 8.46 37.64 8.64 37.31 9 35 Z",
                "8|-1|1|0 0 0 4.43 45 11 0.23 0.23|M 45 7.6 C 45.41 10.22 45.61 10.59 47.79 11 C 45.61 11.41 45.41 11.78 45 14.4 C 44.59 11.78 44.39 11.41 42.21 11 C 44.39 10.59 44.59 10.22 45 7.6 Z",
                "8|-1|1|0 0 0 5.06 77 51 0.23 0.23|M 77 48.9 C 77.25 50.52 77.38 50.75 78.72 51 C 77.38 51.25 77.25 51.48 77 53.1 C 76.75 51.48 76.62 51.25 75.28 51 C 76.62 50.75 76.75 50.52 77 48.9 Z",
                "8|-1|1|0 0 0 5.69 85 14 0.23 0.23|M 85 11.5 C 85.3 13.43 85.45 13.7 87.05 14 C 85.45 14.3 85.3 14.57 85 16.5 C 84.7 14.57 84.55 14.3 82.95 14 C 84.55 13.7 84.7 13.43 85 11.5 Z"
            ]}
        case "Ceniza":
            return {nombre:nombre, paleta:"181823 383A46 5B626D 949AA7 CDD1D3 FCF4DC FF8857", capas:[
                "3|0|2|0 -0.8 0 6 48 48|M 19 72 C 15 62 22 47 28 41 L 29 48 L 33 33 C 43 20 63 9 83 11 L 79 29 L 69 34 L 78 33 C 73 48 67 49 56 52 L 66 53 C 56 65 43 73 19 72 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 21 69 L 40 39 L 36 38 C 45 26 64 15 79 14 C 54 29 40 50 21 69 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 23 70 L 67 29 L 62 40 L 51 47 L 61 45 L 43 57 L 49 59 Z|1",
                "-1|5|2|0 -0.8 0 6 48 48|M 20 71 C 36 56 55 30 77 17 M 32 59 L 36 44 M 48 42 L 54 30",
                "-1|6|2.8|0 -0.8 0 6 48 48|M 12 83 C 23 69 34 57 43 48",
                "6|-1|1|0.7 -3 6 5.04 52 76 0.25 0.25|M 52 72.25 C 52.3 74.95 52.72 75.55 55 76 C 52.81 76.38 52.3 77.01 52 79.75 C 51.7 77.01 51.19 76.38 49 76 C 51.19 75.63 51.7 74.99 52 72.25 Z",
                "6|-1|1|0.7 -3 6 4.7 35 80 0.25 0.25|M 35 77.5 C 35.2 79.3 35.48 79.7 37 80 C 35.54 80.25 35.2 80.67 35 82.5 C 34.8 80.67 34.46 80.25 33 80 C 34.46 79.75 34.8 79.33 35 77.5 Z",
                "6|-1|1|0.7 -3 6 5.48 74 58 0.25 0.25|M 74 55.5 C 74.2 57.3 74.48 57.7 76 58 C 74.54 58.25 74.2 58.67 74 60.5 C 73.8 58.67 73.46 58.25 72 58 C 73.46 57.75 73.8 57.33 74 55.5 Z",
                "6|-1|1|0.7 -3 6 4.36 18 33 0.25 0.25|M 18 30.5 C 18.2 32.3 18.48 32.7 20 33 C 18.54 33.25 18.2 33.67 18 35.5 C 17.8 33.67 17.46 33.25 16 33 C 17.46 32.75 17.8 32.33 18 30.5 Z"
            ]}
        case "Sangre":
            return {nombre:nombre, paleta:"26071C 530022 890828 C10A32 F41C3F FF4C58 FF9285 FFC6A1 FFF3D4 FFFFFF", capas:[
                "4|5|1.7|0 0 0 2.1 48 48 0.03 0.03|M 48 27 C 23 -3 0 27 12 50 L 48 86 L 84 50 C 96 27 73 -3 48 27 Z|6 4 2 0",
                "5|6|0.8|0 0 0 2.1 48 48 0.03 0.03|M 12 37 L 21 19 L 36 17 L 48 29 L 32 40 Z M 84 37 L 75 19 L 60 17 L 48 29 L 64 40 Z|7 5 3",
                "3|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 20 20 L 24 33 L 12 37 Z M 76 20 L 72 33 L 84 37 Z",
                "4|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 34 17 L 25 33 L 45 29 Z M 62 17 L 71 33 L 51 29 Z",
                "4|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 12 37 L 32 40 L 48 84 L 16 50 Z M 84 37 L 64 40 L 48 84 L 80 50 Z|5 4 1",
                "2|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 12 37 L 21 44 L 31 40 L 26 58 L 16 50 Z M 84 37 L 75 44 L 65 40 L 70 58 L 80 50 Z",
                "6|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 17 51 L 25 54 L 44 80 Z M 79 51 L 71 54 L 52 80 Z",
                "3|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 32 40 L 48 29 L 64 40 L 48 82 Z|5 3 2 4",
                "3|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 32 40 L 48 44 L 48 80 Z",
                "5|-1|1|0 0 0 2.1 48 48 0.03 0.03|M 32 40 L 48 29 L 64 40 L 48 44 Z",
                "-1|6|0.86|0 0 0 2.1 48 48 0.03 0.03|M 13 37 L 32 40 L 47 81 M 32 40 L 24 33 L 36 18 M 31 40 L 48 28 M 83 37 L 64 40 L 49 81 M 64 40 L 72 33 L 60 18 M 65 40 L 48 28",
                "-1|8|1.7|0 0 0 2.1 48 48 0.03 0.03|M 15 31 C 19 21 24 19 31 18 M 63 17 C 71 14 78 21 79 23 M 57 71 L 72 57",
                "-1|0|4.2|0 0 0 2.1 48 48 0.03 0.03|M 6.5 50 L 25 50 L 32 43 L 40 59 L 49 33 L 57 54 L 63 47 L 68 50 L 89.5 50",
                "-1|8|1.8|0 0 0 2.1 48 48 0.03 0.03|M 6.5 50 L 25 50 L 32 43 L 40 59 L 49 33 L 57 54 L 63 47 L 68 50 L 89.5 50",
                "-1|9|1.25|0 0 0 2.1 48 48 0.03 0.03|M 41 56 L 49 33 L 57 54",
                "9|-1|1|0 0 0 3.8 23 23 0.23 0.23|M 23 18.6 C 23.53 21.99 23.79 22.47 26.61 23 C 23.79 23.53 23.53 24.01 23 27.4 C 22.47 24.01 22.21 23.53 19.39 23 C 22.21 22.47 22.47 21.99 23 18.6 Z",
                "9|-1|1|0 0 0 4.43 69 64 0.23 0.23|M 69 60.2 C 69.46 63.13 69.68 63.54 72.12 64 C 69.68 64.46 69.46 64.87 69 67.8 C 68.54 64.87 68.32 64.46 65.88 64 C 68.32 63.54 68.54 63.13 69 60.2 Z",
                "9|-1|1|0 0 0 5.06 78 27 0.23 0.23|M 78 24.8 C 78.26 26.49 78.4 26.74 79.8 27 C 78.4 27.26 78.26 27.51 78 29.2 C 77.74 27.51 77.6 27.26 76.2 27 C 77.6 26.74 77.74 26.49 78 24.8 Z",
                "9|-1|1|0 0 0 5.69 11 50 0.23 0.23|M 11 47.65 C 11.28 49.46 11.42 49.72 12.93 50 C 11.42 50.28 11.28 50.54 11 52.35 C 10.72 50.54 10.58 50.28 9.07 50 C 10.58 49.72 10.72 49.46 11 47.65 Z"
            ]}
        case "Rojo":
            return {nombre:nombre, paleta:"36031E 69102E BD1742 F63C39 FF823D FFD581 FFFADD F74F61 FFA1AB", capas:[
                "-1|1|2.4|0 0 0 0 0 0|M 89 48 C 89 70.64 70.64 89 48 89 C 25.36 89 7 70.64 7 48 C 7 25.36 25.36 7 48 7 C 70.64 7 89 25.36 89 48 Z",
                "-1|2|0.64|0 0 0 0 0 0|M 92 48 C 92 72.3 72.3 92 48 92 C 23.7 92 4 72.3 4 48 C 4 23.7 23.7 4 48 4 C 72.3 4 92 23.7 92 48 Z",
                "-1|1|0.8|0 0 0 0 0 0|M 83.6 48 C 83.6 67.66 67.66 83.6 48 83.6 C 28.34 83.6 12.4 67.66 12.4 48 C 12.4 28.34 28.34 12.4 48 12.4 C 67.66 12.4 83.6 28.34 83.6 48 Z",
                "-1|2|4|0 0 0 17 48 48 0 0 -1|M 7.9 56.52 C 11.1 71.61 22.5 83.61 37.39 87.6 C 52.28 91.59 68.15 86.89 78.47 75.43",
                "-1|3|3|0 0 0 17 48 48 0 0 -1|M 18.01 75.96 C 25.85 84.37 36.86 89.1 48.36 89 C 59.85 88.9 70.78 83.98 78.47 75.43",
                "-1|4|2.25|0 0 0 17 48 48 0 0 -1|M 41.59 88.5 C 55.3 90.67 69.18 85.75 78.47 75.43",
                "-1|5|1.45|0 0 0 17 48 48 0 0 -1|M 58.61 87.6 C 66.27 85.55 73.17 81.32 78.47 75.43",
                "-1|6|0.86|0 0 0 17 48 48 0 0 -1|M 71.52 81.59 C 74.06 79.8 76.39 77.74 78.47 75.43",
                "3|2|0.61|0 0 0 17 48 48 0 0 -1|M 82.67 75.43 C 82.67 77.75 80.79 79.63 78.47 79.63 C 76.15 79.63 74.27 77.75 74.27 75.43 C 74.27 73.11 76.15 71.23 78.47 71.23 C 80.79 71.23 82.67 73.11 82.67 75.43 Z|1",
                "5|4|0.9|0 0 0 17 48 48 0 0 -1|M 81.27 75.43 C 81.27 76.98 80.02 78.23 78.47 78.23 C 76.92 78.23 75.67 76.98 75.67 75.43 C 75.67 73.89 76.92 72.63 78.47 72.63 C 80.02 72.63 81.27 73.89 81.27 75.43 Z|1",
                "6|-1|1|0 0 0 17 48 48 0 0 -1|M 80.12 75.43 C 80.12 76.35 79.38 77.08 78.47 77.08 C 77.56 77.08 76.82 76.35 76.82 75.43 C 76.82 74.52 77.56 73.78 78.47 73.78 C 79.38 73.78 80.12 74.52 80.12 75.43 Z",
                "-1|3|1.16|0 0 0 26 48 48 0 0 1|M 53.57 83.16 C 43.82 84.71 33.86 82.13 26.08 76.05 C 18.3 69.97 13.4 60.94 12.54 51.1",
                "-1|5|1.4|0 0 0 26 48 48 0 0 1|M 53.57 83.16 C 48.23 84.01 42.76 83.63 37.59 82.04",
                "-1|6|0.95|0 0 0 26 48 48 0 0 1|M 54.35 80.69 L 54.95 83.73",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 57.48 81.07 L 58.03 82.99",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 60.33 80.12 L 61.04 81.98",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 63.08 78.92 L 63.96 80.72",
                "5|-1|1|0 0 0 17 48 48 0 0 -1|M 87.41 56.7 C 87.72 58.7 87.88 58.99 89.54 59.3 C 87.88 59.61 87.72 59.9 87.41 61.9 C 87.1 59.9 86.94 59.61 85.28 59.3 C 86.94 58.99 87.1 58.7 87.41 56.7 Z",
                "-1|2|4|0 0 0 17 48 48 0 0 -1|M 88.1 39.48 C 84.9 24.39 73.5 12.39 58.61 8.4 C 43.72 4.41 27.85 9.11 17.53 20.57",
                "-1|3|3|0 0 0 17 48 48 0 0 -1|M 77.99 20.04 C 70.15 11.63 59.14 6.9 47.64 7 C 36.15 7.1 25.22 12.02 17.53 20.57",
                "-1|4|2.25|0 0 0 17 48 48 0 0 -1|M 54.41 7.5 C 40.7 5.33 26.82 10.25 17.53 20.57",
                "-1|5|1.45|0 0 0 17 48 48 0 0 -1|M 37.39 8.4 C 29.73 10.45 22.83 14.68 17.53 20.57",
                "-1|6|0.86|0 0 0 17 48 48 0 0 -1|M 24.48 14.41 C 21.94 16.2 19.61 18.26 17.53 20.57",
                "3|2|0.61|0 0 0 17 48 48 0 0 -1|M 21.73 20.57 C 21.73 22.89 19.85 24.77 17.53 24.77 C 15.21 24.77 13.33 22.89 13.33 20.57 C 13.33 18.25 15.21 16.37 17.53 16.37 C 19.85 16.37 21.73 18.25 21.73 20.57 Z|1",
                "5|4|0.9|0 0 0 17 48 48 0 0 -1|M 20.33 20.57 C 20.33 22.11 19.08 23.37 17.53 23.37 C 15.98 23.37 14.73 22.11 14.73 20.57 C 14.73 19.02 15.98 17.77 17.53 17.77 C 19.08 17.77 20.33 19.02 20.33 20.57 Z|1",
                "6|-1|1|0 0 0 17 48 48 0 0 -1|M 19.18 20.57 C 19.18 21.48 18.44 22.22 17.53 22.22 C 16.62 22.22 15.88 21.48 15.88 20.57 C 15.88 19.65 16.62 18.92 17.53 18.92 C 18.44 18.92 19.18 19.65 19.18 20.57 Z",
                "-1|3|1.16|0 0 0 26 48 48 0 0 1|M 42.43 12.84 C 52.18 11.29 62.14 13.87 69.92 19.95 C 77.7 26.03 82.6 35.06 83.46 44.9",
                "-1|5|1.4|0 0 0 26 48 48 0 0 1|M 42.43 12.84 C 47.77 11.99 53.24 12.37 58.41 13.96",
                "-1|6|0.95|0 0 0 26 48 48 0 0 1|M 41.65 15.31 L 41.05 12.27",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 38.52 14.93 L 37.97 13.01",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 35.67 15.88 L 34.96 14.02",
                "-1|3|0.95|0 0 0 26 48 48 0 0 1|M 32.92 17.08 L 32.04 15.28",
                "5|-1|1|0 0 0 17 48 48 0 0 -1|M 8.59 34.1 C 8.9 36.1 9.06 36.39 10.72 36.7 C 9.06 37.01 8.9 37.3 8.59 39.3 C 8.28 37.3 8.12 37.01 6.46 36.7 C 8.12 36.39 8.28 36.1 8.59 34.1 Z",
                "-1|4|1.45|0 -0.55 2.2 5.6 48 43|M 51 56 C 75 68 27 61 46 78",
                "3|5|1.6|0 -0.55 2.2 5.6 48 43|M 46 19 L 69 36 L 51 58 L 28 38 Z|5 3 2",
                "4|-1|1|0 -0.55 2.2 5.6 48 43|M 46 19 L 49 37 L 29 38 Z",
                "1|-1|1|0 -0.55 2.2 5.6 48 43|M 49 37 L 69 36 L 51 58 Z",
                "7|-1|1|0 -0.55 2.2 5.6 48 43|M 46 19 L 55 32 L 68 36 Z",
                "3|-1|1|0 -0.55 2.2 5.6 48 43|M 29 38 L 49 41 L 51 58 Z",
                "-1|6|1.1|0 -0.55 2.2 5.6 48 43|M 46 19 L 51 58 M 28 38 L 69 36",
                "5|1|0.9|0 -0.55 2.2 5.6 48 43|M 49 32 L 54 37 L 50 42 L 45 37 Z",
                "3|5|0.85|0 -0.55 2.2 5.6 48 43|M 52.5 59.21 L 56 62 L 60.33 60.88 L 59.5 64.79 L 56 62 L 51.67 63.12 Z",
                "3|5|0.85|0 -0.55 2.2 5.6 48 43|M 39.6 66.18 L 44 67 L 47.29 63.97 L 48.4 67.82 L 44 67 L 40.71 70.03 Z",
                "3|5|0.85|0 -0.55 2.2 5.6 48 43|M 38.93 70.75 L 42 74 L 46.44 73.49 L 45.07 77.25 L 42 74 L 37.56 74.51 Z",
                "6|-1|1|0 0 0 3.7 46 22 0.23 0.23|M 46 19 C 46.36 21.31 46.54 21.64 48.46 22 C 46.54 22.36 46.36 22.69 46 25 C 45.64 22.69 45.46 22.36 43.54 22 C 45.46 21.64 45.64 21.31 46 19 Z"
            ]}
        case "Magma":
            return {nombre:nombre, paleta:"1A0F21 34172B 652139 9B2B34 DE422A FF7621 FFBA38 FFF196 FFF5DA", capas:[
                "2|4|1|0 0 0 0 0 0|M 85 48 C 85 68.44 68.44 85 48 85 C 27.56 85 11 68.44 11 48 C 11 27.56 27.56 11 48 11 C 68.44 11 85 27.56 85 48 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 79 48 C 79 65.12 65.12 79 48 79 C 30.88 79 17 65.12 17 48 C 17 30.88 30.88 17 48 17 C 65.12 17 79 30.88 79 48 Z|1",
                "4|5|1.4|0.4 -1 1.5 4 48 42 0.01 0.05|M 34 44 C 36 33 23 30 27 16 C 30 23 40 22 39 29 C 46 18 37 17 42 5 C 44 13 55 10 54 28 C 59 25 65 21 65 14 C 71 27 57 33 64 42 Z|1",
                "6|7|1|0.4 -1 1.5 4 48 42 0.01 0.05|M 38 40 C 43 29 32 30 32 24 C 42 32 48 27 47 17 C 56 25 46 36 62 25 C 55 34 61 39 59 42 Z|1",
                "0|5|1.4|0 0 0 0 0 0|M 5 74 L 19 63 L 29 46 L 35 38 L 60 38 L 69 47 L 76 62 L 92 74 L 75 84 L 47 89 L 21 84 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 6 74 L 22 62 L 33 44 L 38 42 L 29 67 L 19 75 L 34 69 L 19 80 Z M 58 41 L 67 47 L 75 64 L 89 74 L 69 70 L 60 60 Z",
                "4|5|0.9|0 0 0 0 0 0|M 34 39 L 63 39 L 71 60 L 58 48 L 62 58 L 53 64 L 74 76 L 64 85 L 43 88 L 53 78 L 38 65 L 47 51 L 36 58 L 40 47 L 24 61 Z|1",
                "6|-1|1|0 0 0 0 0 0|M 36 40 L 60 40 L 64 50 L 53 45 L 55 55 L 46 65 L 63 76 L 57 85 L 49 87 L 56 77 L 41 65 L 50 53 L 50 46 L 37 53 L 43 44 L 31 51 Z",
                "-1|7|1.8|0 0 0 0 0 0|M 52 44 L 53 54 L 44 64 L 58 76 L 54 84 M 52 54 L 59 57 M 46 66 L 35 68 L 27 77",
                "5|7|1.55|0 0 0 0 0 0|M 62 40 C 62 42.21 55.73 44 48 44 C 40.27 44 34 42.21 34 40 C 34 37.79 40.27 36 48 36 C 55.73 36 62 37.79 62 40 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 58 39 C 58 40.33 53.52 41.4 48 41.4 C 42.48 41.4 38 40.33 38 39 C 38 37.67 42.48 36.6 48 36.6 C 53.52 36.6 58 37.67 58 39 Z|1",
                "-1|4|1.1|0 0 0 0 0 0|M 10 73 L 23 68 L 28 62 M 64 65 L 74 72 L 83 74 M 17 78 L 23 80 M 67 52 L 77 61",
                "5|6|0.7|0.7 -2 7 4.2 15 32|M 12.8 32 L 15 28.48 L 17.2 32 L 16 36.4 Z",
                "5|6|0.7|0.7 -2 7 3.3 11 46|M 9.7 46 L 11 43.92 L 12.3 46 L 12 48.6 Z",
                "5|6|0.7|0.7 -2 7 3.3 27 10|M 25.7 10 L 27 7.92 L 28.3 10 L 28 12.6 Z",
                "5|6|0.7|0.7 -2 7 4.3 76 18|M 73.7 18 L 76 14.32 L 78.3 18 L 77 22.6 Z",
                "5|6|0.7|0.7 -2 7 3.6 81 37|M 79.4 37 L 81 34.44 L 82.6 37 L 82 40.2 Z",
                "5|6|0.7|0.7 -2 7 3.1 87 53|M 85.9 53 L 87 51.24 L 88.1 53 L 88 55.2 Z",
                "5|6|0.7|0.7 -2 7 3.25 56 7|M 54.75 7 L 56 5 L 57.25 7 L 57 9.5 Z",
                "8|-1|1|0 0 0 3.7 41 38 0.23 0.23|M 41 35 C 41.36 37.31 41.54 37.64 43.46 38 C 41.54 38.36 41.36 38.69 41 41 C 40.64 38.69 40.46 38.36 38.54 38 C 40.46 37.64 40.64 37.31 41 35 Z"
            ]}
        case "Cobre":
            return {nombre:nombre, paleta:"351B25 6B362C 9C4935 DB7542 F3A367 FFCD8F FFECCA", capas:[
                "1|-1|1|0 0 0 0 48 48|M 80 80 C 80 81.66 65.67 83 48 83 C 30.33 83 16 81.66 16 80 C 16 78.34 30.33 77 48 77 C 65.67 77 80 78.34 80 80 Z|1",
                "-1|4|3.2|0 -0.8 0 6 48 48|M 16.48 60.74 L 9.99 63.36 L 17.1 80.98 M 75.82 36.76 L 85.09 33.02 L 78.34 16.33",
                "1|3|1.3|0 -0.8 0 6 48 48|M 13.42 37.16 L 62.56 17.31 L 79.8 59.96 L 30.65 79.81 C 14.89 86.18 -2.34 43.53 13.42 37.16 Z|1",
                "2|0|1.65|0 -0.8 0 6 48 48|M 35.02 53.24 C 39.78 65.02 38.66 76.58 32.51 79.07 C 26.36 81.55 17.52 74.01 12.77 62.24 C 8.01 50.46 9.13 38.9 15.28 36.41 C 21.42 33.93 30.26 41.47 35.02 53.24 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 16.03 38.27 C 4.9 42.76 18.78 82.46 31.76 77.21",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 13.82 43.48 L 14.23 55.17",
                "2|0|1.65|0 -0.8 0 6 48 48|M 42.44 50.25 C 47.19 62.02 46.07 73.58 39.93 76.07 C 33.78 78.55 24.94 71.01 20.18 59.24 C 15.43 47.46 16.55 35.9 22.69 33.42 C 28.84 30.93 37.68 38.47 42.44 50.25 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 23.44 35.27 C 12.32 39.77 26.2 79.46 39.18 74.21",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 21.23 40.48 L 21.65 52.18",
                "2|0|1.65|0 -0.8 0 6 48 48|M 49.85 47.25 C 54.61 59.03 53.49 70.59 47.34 73.07 C 41.2 75.55 32.36 68.02 27.6 56.24 C 22.84 44.47 23.96 32.9 30.11 30.42 C 36.26 27.94 45.1 35.48 49.85 47.25 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 30.86 32.28 C 19.74 36.77 33.61 76.46 46.59 71.22",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 28.65 37.48 L 29.06 49.18",
                "2|0|1.65|0 -0.8 0 6 48 48|M 57.27 44.25 C 62.03 56.03 60.91 67.59 54.76 70.07 C 48.61 72.56 39.78 65.02 35.02 53.24 C 30.26 41.47 31.38 29.91 37.53 27.42 C 43.68 24.94 52.51 32.48 57.27 44.25 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 38.28 29.28 C 27.15 33.77 41.03 73.46 54.01 68.22",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 36.07 34.49 L 36.48 46.18",
                "2|0|1.65|0 -0.8 0 6 48 48|M 64.69 41.26 C 69.45 53.03 68.33 64.59 62.18 67.08 C 56.03 69.56 47.19 62.02 42.44 50.25 C 37.68 38.47 38.8 26.91 44.95 24.43 C 51.09 21.94 59.93 29.48 64.69 41.26 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 45.7 26.28 C 34.57 30.78 48.45 70.47 61.43 65.22",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 43.49 31.49 L 43.9 43.19",
                "2|0|1.65|0 -0.8 0 6 48 48|M 72.11 38.26 C 76.86 50.04 75.74 61.6 69.6 64.08 C 63.45 66.56 54.61 59.03 49.85 47.25 C 45.1 35.48 46.22 23.91 52.36 21.43 C 58.51 18.95 67.35 26.48 72.11 38.26 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 53.11 23.28 C 41.99 27.78 55.87 67.47 68.85 62.23",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 50.9 28.49 L 51.32 40.19",
                "2|0|1.65|0 -0.8 0 6 48 48|M 79.52 35.26 C 84.28 47.04 83.16 58.6 77.01 61.08 C 70.87 63.57 62.03 56.03 57.27 44.25 C 52.51 32.48 53.63 20.92 59.78 18.43 C 65.93 15.95 74.77 23.49 79.52 35.26 Z|1",
                "-1|4|3.6|0 -0.8 0 6 48 48|M 60.53 20.29 C 49.41 24.78 63.28 64.47 76.26 59.23",
                "-1|6|1.9|0 -0.8 0 6 48 48|M 58.32 25.49 L 58.73 37.19",
                "3|5|1.5|0 -0.8 0 6 48 48|M 81.38 34.51 C 86.14 46.29 85.02 57.85 78.87 60.33 C 72.72 62.82 63.88 55.28 59.13 43.5 C 54.37 31.73 55.49 20.17 61.64 17.68 C 67.78 15.2 76.62 22.74 81.38 34.51 Z|1",
                "0|1|2|0 -0.8 0 6 48 48|M 77.21 36.2 C 80.52 44.4 80.08 52.29 76.25 53.84 C 72.41 55.4 66.61 50.02 63.3 41.82 C 59.99 33.62 60.42 25.73 64.26 24.17 C 68.1 22.62 73.89 28 77.21 36.2 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 29 8 L 18 19 L 25 19 L 21 28 L 34 15 L 27 15 Z",
                "5|-1|1|0 0 7 3.8 69 67 0.25 0.25|M 69 62.25 C 69.38 65.67 69.91 66.43 72.8 67 C 70.03 67.47 69.38 68.28 69 71.75 C 68.62 68.28 67.97 67.47 65.2 67 C 67.97 66.53 68.62 65.72 69 62.25 Z"
            ]}
        case "Cafe":
            return {nombre:nombre, paleta:"2B1B20 704032 A56748 D69A67 F0C397 FFF0D3 CE6444", capas:[
                "1|-1|1|0 0 0 0 48 48|M 78 83 C 78 84.66 64.57 86 48 86 C 31.43 86 18 84.66 18 83 C 18 81.34 31.43 80 48 80 C 64.57 80 78 81.34 78 83 Z|1",
                "-1|1|8|0 -0.8 0 6 48 48|M 69 37 C 90 30 87 51 66 57",
                "-1|3|3|0 -0.8 0 6 48 48|M 69 36 C 88 32 87 49 67 55",
                "3|0|1.8|0 -0.8 0 6 48 48|M 14 31 L 72 31 L 65 55 L 31 55 L 26 41 L 14 31 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 31 32 L 54 32 L 52 53 L 36 53 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 57 32 L 70 32 L 63 53 L 54 53 Z|1",
                "-1|5|2|0 -0.8 0 6 48 48|M 34 34 L 39 50",
                "2|0|1.8|0 -0.8 0 6 48 48|M 31 57 L 64 57 L 73 79 L 22 79 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 37 58 L 51 58 L 55 77 L 30 77 Z|1",
                "-1|5|2|0 -0.8 0 6 48 48|M 39 61 L 34 74",
                "-1|1|4.3|0 -0.8 0 6 48 48|M 30 55 L 66 55 M 23 79 L 72 79",
                "-1|5|1.2|0 -0.8 0 6 48 48|M 31 55 L 65 55",
                "3|0|1.6|0 -0.8 0 6 48 48|M 18 30 L 42 21 L 53 21 L 72 30 Z|1",
                "1|4|1|0 -0.8 0 6 48 48|M 53 19 C 53 21.21 50.31 23 47 23 C 43.69 23 41 21.21 41 19 C 41 16.79 43.69 15 47 15 C 50.31 15 53 16.79 53 19 Z|1",
                "0|4|1|0 -0.8 0 6 48 48|M 63.7 65 C 63.7 66.49 62.49 67.7 61 67.7 C 59.51 67.7 58.3 66.49 58.3 65 C 58.3 63.51 59.51 62.3 61 62.3 C 62.49 62.3 63.7 63.51 63.7 65 Z|1",
                "-1|5|1.65|0.7 -1 4 4 45 18|M 32 20 C 17 11 37 14 29 5 M 59 18 C 70 13 56 11 63 5"
            ]}
        case "Bosque":
            return {nombre:nombre, paleta:"102E2D 23594A 4C8A64 9ABC78 F1C585 FFF3C4 B87346", capas:[
                "1|-1|1|0 -0.8 0 6 48 48|M 17 47 L 9.08 61.08 L 12.6 61.08 L 5.56 72.52 L 15.24 72.52 L 15.24 76.92 L 18.76 76.92 L 18.76 72.52 L 28.44 72.52 L 21.4 61.08 L 24.92 61.08 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 79 45 L 71.35 58.6 L 74.75 58.6 L 67.95 69.65 L 77.3 69.65 L 77.3 73.9 L 80.7 73.9 L 80.7 69.65 L 90.05 69.65 L 83.25 58.6 L 86.65 58.6 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 8 60 L 3.05 68.8 L 5.25 68.8 L 0.85 75.95 L 6.9 75.95 L 6.9 78.7 L 9.1 78.7 L 9.1 75.95 L 15.15 75.95 L 10.75 68.8 L 12.95 68.8 Z|1",
                "2|-1|1|0 -0.8 0 6 48 48|M 87 58 L 81.6 67.6 L 84 67.6 L 79.2 75.4 L 85.8 75.4 L 85.8 78.4 L 88.2 78.4 L 88.2 75.4 L 94.8 75.4 L 90 67.6 L 92.4 67.6 Z|1",
                "-1|4|3.8|0 -0.8 0 6 48 48|M 39 42 C 27 33 19 29 21 9 M 28 32 C 28 25 33 23 32 12 M 22 24 C 17 24 11 18 11 15 M 57 42 C 69 33 77 29 75 9 M 68 32 C 68 25 63 23 64 12 M 74 24 C 79 24 85 18 85 15",
                "6|4|1.3|0 -0.8 0 6 48 48|M 36 42 C 27 35 23 37 15 36 C 19 48 27 52 35 51 Z M 60 42 C 69 35 73 37 81 36 C 77 48 69 52 61 51 Z|1",
                "6|4|1.7|0 -0.8 0 6 48 48|M 48 35 C 32 32 27 43 32 55 L 42 79 C 46 84 50 84 54 79 L 64 55 C 69 43 64 32 48 35 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 48 77 C 41 64 44 58 31 51 C 30 60 41 77 44 79 Z M 48 77 C 55 64 52 58 65 51 C 66 60 55 77 52 79 Z",
                "0|-1|1|0 -0.8 0 6 48 48|M 34 51 C 40 51 42 54 42 58 C 36 57 35 55 34 51 Z M 62 51 C 56 51 54 54 54 58 C 60 57 61 55 62 51 Z|1",
                "0|5|1.2|0 -0.8 0 6 48 48|M 54 74 C 54 76.21 51.31 78 48 78 C 44.69 78 42 76.21 42 74 C 42 71.79 44.69 70 48 70 C 51.31 70 54 71.79 54 74 Z|1",
                "5|-1|1|0 -0.8 0 6 48 48|M 48 42.25 C 48.3 44.95 48.72 45.55 51 46 C 48.81 46.38 48.3 47.01 48 49.75 C 47.7 47.01 47.19 46.38 45 46 C 47.19 45.63 47.7 44.99 48 42.25 Z",
                "3|-1|1|0 0 7 3.8 48 18 0.25 0.25|M 48 12.5 C 48.44 16.46 49.06 17.34 52.4 18 C 49.19 18.55 48.44 19.48 48 23.5 C 47.56 19.48 46.81 18.55 43.6 18 C 46.81 17.45 47.56 16.52 48 12.5 Z"
            ]}
        case "Dorado":
            return {nombre:nombre, paleta:"100E26 182044 26355F 733A19 B06823 E59E34 FFCE61 FFF3AD FFFFE4 2BC0AB 95F7E5", capas:[
                "5|3|1.5|0 0 0 0 0 0|M 90 48 C 90 71.2 71.2 90 48 90 C 24.8 90 6 71.2 6 48 C 6 24.8 24.8 6 48 6 C 71.2 6 90 24.8 90 48 Z|7 5 8 6 4 7",
                "0|7|0.9|0 0 0 0 0 0|M 86 48 C 86 68.99 68.99 86 48 86 C 27.01 86 10 68.99 10 48 C 10 27.01 27.01 10 48 10 C 68.99 10 86 27.01 86 48 Z|1",
                "-1|5|0.72|0 0 0 0 0 0|M 84.3 48 C 84.3 68.05 68.05 84.3 48 84.3 C 27.95 84.3 11.7 68.05 11.7 48 C 11.7 27.95 27.95 11.7 48 11.7 C 68.05 11.7 84.3 27.95 84.3 48 Z",
                "8|-1|1|0 0 0 0 0 0|M 48 12 L 49.45 15 L 48 19 L 46.55 15 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 81.42 51.51 L 83.45 51.73 M 80.87 54.99 L 82.87 55.41 M 79.96 58.38 L 81.91 59.02 M 78.7 61.67 L 80.57 62.5",
                "6|-1|1|0 0 0 0 0 0|M 66 16.82 L 65.76 20.15 L 62.5 22.89 L 63.24 18.7 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 75.18 67.75 L 76.84 68.95 M 72.97 70.48 L 74.49 71.85 M 70.48 72.97 L 71.85 74.49 M 67.75 75.18 L 68.95 76.84",
                "6|-1|1|0 0 0 0 0 0|M 79.18 30 L 77.3 32.76 L 73.11 33.5 L 75.85 30.24 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 61.67 78.7 L 62.5 80.57 M 58.38 79.96 L 59.02 81.91 M 54.99 80.87 L 55.41 82.87 M 51.51 81.42 L 51.73 83.45",
                "8|-1|1|0 0 0 0 0 0|M 84 48 L 81 49.45 L 77 48 L 81 46.55 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 44.49 81.42 L 44.27 83.45 M 41.01 80.87 L 40.59 82.87 M 37.62 79.96 L 36.98 81.91 M 34.33 78.7 L 33.5 80.57",
                "6|-1|1|0 0 0 0 0 0|M 79.18 66 L 75.85 65.76 L 73.11 62.5 L 77.3 63.24 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 28.25 75.18 L 27.05 76.84 M 25.52 72.97 L 24.15 74.49 M 23.03 70.48 L 21.51 71.85 M 20.82 67.75 L 19.16 68.95",
                "6|-1|1|0 0 0 0 0 0|M 66 79.18 L 63.24 77.3 L 62.5 73.11 L 65.76 75.85 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 17.3 61.67 L 15.43 62.5 M 16.04 58.38 L 14.09 59.02 M 15.13 54.99 L 13.13 55.41 M 14.58 51.51 L 12.55 51.73",
                "8|-1|1|0 0 0 0 0 0|M 48 84 L 46.55 81 L 48 77 L 49.45 81 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 14.58 44.49 L 12.55 44.27 M 15.13 41.01 L 13.13 40.59 M 16.04 37.62 L 14.09 36.98 M 17.3 34.33 L 15.43 33.5",
                "6|-1|1|0 0 0 0 0 0|M 30 79.18 L 30.24 75.85 L 33.5 73.11 L 32.76 77.3 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 20.82 28.25 L 19.16 27.05 M 23.03 25.52 L 21.51 24.15 M 25.52 23.03 L 24.15 21.51 M 28.25 20.82 L 27.05 19.16",
                "6|-1|1|0 0 0 0 0 0|M 16.82 66 L 18.7 63.24 L 22.89 62.5 L 20.15 65.76 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 34.33 17.3 L 33.5 15.43 M 37.62 16.04 L 36.98 14.09 M 41.01 15.13 L 40.59 13.13 M 44.49 14.58 L 44.27 12.55",
                "8|-1|1|0 0 0 0 0 0|M 12 48 L 15 46.55 L 19 48 L 15 49.45 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 51.51 14.58 L 51.73 12.55 M 54.99 15.13 L 55.41 13.13 M 58.38 16.04 L 59.02 14.09 M 61.67 17.3 L 62.5 15.43",
                "6|-1|1|0 0 0 0 0 0|M 16.82 30 L 20.15 30.24 L 22.89 33.5 L 18.7 32.76 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 67.75 20.82 L 68.95 19.16 M 70.48 23.03 L 71.85 21.51 M 72.97 25.52 L 74.49 24.15 M 75.18 28.25 L 76.84 27.05",
                "6|-1|1|0 0 0 0 0 0|M 30 16.82 L 32.76 18.7 L 33.5 22.89 L 30.24 20.15 Z",
                "-1|4|0.75|0 0 0 0 0 0|M 78.7 34.33 L 80.57 33.5 M 79.96 37.62 L 81.91 36.98 M 80.87 41.01 L 82.87 40.59 M 81.42 44.49 L 83.45 44.27",
                "1|6|1.36|0 0 0 0 0 0|M 76 48 C 76 63.46 63.46 76 48 76 C 32.54 76 20 63.46 20 48 C 20 32.54 32.54 20 48 20 C 63.46 20 76 32.54 76 48 Z|0 1 2 1",
                "-1|4|0.76|0 0 0 0 0 0|M 73.9 48 C 73.9 62.3 62.3 73.9 48 73.9 C 33.7 73.9 22.1 62.3 22.1 48 C 22.1 33.7 33.7 22.1 48 22.1 C 62.3 22.1 73.9 33.7 73.9 48 Z",
                "-1|4|0.55|0 0 0 0 0 0|M 58.18 54.36 C 50.57 66.54 39.84 73.56 34.22 70.05 C 28.6 66.54 30.21 53.82 37.82 41.64 C 45.43 29.46 56.16 22.44 61.78 25.95 C 67.4 29.46 65.79 42.18 58.18 54.36 Z",
                "-1|4|0.56|0 0 0 0 0 0|M 70.05 61.78 C 67.12 66.46 54.88 64.09 42.7 56.48 C 30.52 48.87 23.03 38.9 25.95 34.22 C 28.88 29.54 41.12 31.91 53.3 39.52 C 65.48 47.13 72.97 57.1 70.05 61.78 Z",
                "7|-1|1|0 0 0 0 0 0|M 36.9 37 C 36.9 37.5 36.5 37.9 36 37.9 C 35.5 37.9 35.1 37.5 35.1 37 C 35.1 36.5 35.5 36.1 36 36.1 C 36.5 36.1 36.9 36.5 36.9 37 Z M 42.65 32 C 42.65 32.36 42.36 32.65 42 32.65 C 41.64 32.65 41.35 32.36 41.35 32 C 41.35 31.64 41.64 31.35 42 31.35 C 42.36 31.35 42.65 31.64 42.65 32 Z M 50.92 29 C 50.92 29.51 50.51 29.92 50 29.92 C 49.49 29.92 49.08 29.51 49.08 29 C 49.08 28.49 49.49 28.08 50 28.08 C 50.51 28.08 50.92 28.49 50.92 29 Z M 60.88 33 C 60.88 33.49 60.49 33.88 60 33.88 C 59.51 33.88 59.12 33.49 59.12 33 C 59.12 32.51 59.51 32.12 60 32.12 C 60.49 32.12 60.88 32.51 60.88 33 Z M 64.63 39 C 64.63 39.35 64.35 39.63 64 39.63 C 63.65 39.63 63.37 39.35 63.37 39 C 63.37 38.65 63.65 38.37 64 38.37 C 64.35 38.37 64.63 38.65 64.63 39 Z M 33.8 57 C 33.8 57.44 33.44 57.8 33 57.8 C 32.56 57.8 32.2 57.44 32.2 57 C 32.2 56.56 32.56 56.2 33 56.2 C 33.44 56.2 33.8 56.56 33.8 57 Z M 50.83 70 C 50.83 70.46 50.46 70.83 50 70.83 C 49.54 70.83 49.17 70.46 49.17 70 C 49.17 69.54 49.54 69.17 50 69.17 C 50.46 69.17 50.83 69.54 50.83 70 Z",
                "-1|5|0.6|0 0 0 0 0 0|M 36 37 L 42 32 L 50 29 L 60 33 L 64 39",
                "6|-1|1|0 0 0 0 0 0|M 48 29 L 52 44 L 48 48 L 44 44 Z M 61.44 34.56 L 53.66 48 L 48 48 L 48 42.34 Z M 67 48 L 52 52 L 48 48 L 52 44 Z M 61.44 61.44 L 48 53.66 L 48 48 L 53.66 48 Z M 48 67 L 44 52 L 48 48 L 52 52 Z M 34.56 61.44 L 42.34 48 L 48 48 L 48 53.66 Z M 29 48 L 44 44 L 48 48 L 44 52 Z M 34.56 34.56 L 48 42.34 L 48 48 L 42.34 48 Z",
                "4|-1|1|0 0 0 0 0 0|M 48 29 L 52 44 L 48 48 Z M 61.44 34.56 L 53.66 48 L 48 48 Z M 67 48 L 52 52 L 48 48 Z M 61.44 61.44 L 48 53.66 L 48 48 Z M 48 67 L 44 52 L 48 48 Z M 34.56 61.44 L 42.34 48 L 48 48 Z M 29 48 L 44 44 L 48 48 Z M 34.56 34.56 L 48 42.34 L 48 48 Z",
                "7|5|0.77|0 0 0 0 0 0|M 62 50 C 52 59 64 72 71 59 C 63 64 60 56 62 50 Z",
                "-1|7|0.85|0 0 0 60 48 48 0 0 1|M 78.86 29.46 C 82.56 35.61 71.74 48.9 54.7 59.14 C 37.66 69.38 20.84 72.7 17.14 66.54 C 13.44 60.39 24.26 47.1 41.3 36.86 C 58.34 26.62 75.16 23.3 78.86 29.46 Z",
                "9|8|0.94|0 0 0 60 48 48 0 0 1|M 82.06 29.46 C 82.06 31.23 80.63 32.66 78.86 32.66 C 77.09 32.66 75.66 31.23 75.66 29.46 C 75.66 27.69 77.09 26.26 78.86 26.26 C 80.63 26.26 82.06 27.69 82.06 29.46 Z|10 9 2",
                "-1|0|4|0 0 0 0 0 0|M 37 39 L 48 48 L 58 30",
                "-1|8|1.82|0 0 0 0 0 0|M 37 39 L 48 48 L 58 30",
                "5|0|1.32|0 0 0 0 0 0|M 53 48 C 53 50.76 50.76 53 48 53 C 45.24 53 43 50.76 43 48 C 43 45.24 45.24 43 48 43 C 50.76 43 53 45.24 53 48 Z|7 5 8 6 4 7",
                "9|1|0.6|0 0 0 0 0 0|M 50.75 48 C 50.75 49.52 49.52 50.75 48 50.75 C 46.48 50.75 45.25 49.52 45.25 48 C 45.25 46.48 46.48 45.25 48 45.25 C 49.52 45.25 50.75 46.48 50.75 48 Z|1",
                "8|-1|1|0 0 0 3.8 18 21 0.23 0.23|M 18 17.3 C 18.44 20.15 18.67 20.56 21.03 21 C 18.67 21.44 18.44 21.85 18 24.7 C 17.56 21.85 17.33 21.44 14.97 21 C 17.33 20.56 17.56 20.15 18 17.3 Z",
                "8|-1|1|0 0 0 4.43 64 13 0.23 0.23|M 64 10.85 C 64.26 12.51 64.39 12.74 65.76 13 C 64.39 13.26 64.26 13.49 64 15.15 C 63.74 13.49 63.61 13.26 62.24 13 C 63.61 12.74 63.74 12.51 64 10.85 Z",
                "8|-1|1|0 0 0 5.06 82 69 0.23 0.23|M 82 65.45 C 82.43 68.18 82.64 68.57 84.91 69 C 82.64 69.43 82.43 69.82 82 72.55 C 81.57 69.82 81.36 69.43 79.09 69 C 81.36 68.57 81.57 68.18 82 65.45 Z",
                "8|-1|1|0 0 0 5.69 30 54 0.23 0.23|M 30 51.5 C 30.3 53.42 30.45 53.7 32.05 54 C 30.45 54.3 30.3 54.58 30 56.5 C 29.7 54.58 29.55 54.3 27.95 54 C 29.55 53.7 29.7 53.42 30 51.5 Z"
            ]}
        case "Veneno":
            return {nombre:nombre, paleta:"142918 294531 4B7647 8CCC36 C7FA4C F4FFE4 A77545 7ED8A4", capas:[
                "6|0|1.6|0 -0.8 0 6 48 48|M 35 9 L 61 9 L 58 23 L 38 23 Z|1",
                "1|7|1.8|0 -0.8 0 6 48 48|M 36 20 L 60 20 L 60 33 C 92 44 89 83 52 85 L 44 85 C 7 83 4 44 36 33 Z|1",
                "3|4|1.75|0 -0.8 0 6 48 48|M 21 54 C 43 39 58 64 75 51 C 82 66 66 81 48 81 C 29 81 17 69 21 54 Z|1",
                "-1|7|4.2|0 -0.8 0 6 48 48|M 33 21 L 63 21",
                "-1|5|1.6|0 -0.8 0 6 48 48|M 23 48 C 26 43 31 40 38 38 L 39 29 M 26 60 C 25 65 29 70 33 72",
                "0|-1|1|0 -0.8 0 6 48 48|M 40 67 C 30 64 36 50 48 51 C 60 50 66 64 56 67 L 56 73 L 40 73 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 46 61 C 46 62.93 44.66 64.5 43 64.5 C 41.34 64.5 40 62.93 40 61 C 40 59.07 41.34 57.5 43 57.5 C 44.66 57.5 46 59.07 46 61 Z M 50 61 C 50 62.93 51.34 64.5 53 64.5 C 54.66 64.5 56 62.93 56 61 C 56 59.07 54.66 57.5 53 57.5 C 51.34 57.5 50 59.07 50 61 Z M 46 67 L 48 64 L 50 67 Z",
                "-1|4|1.3|0 -0.8 0 6 48 48|M 45 71 L 45 74 M 51 71 L 51 74",
                "-1|4|1.3|0.8 -2 0 2.8666666666666667 43 42|M 45 42 C 45 43.1 44.1 44 43 44 C 41.9 44 41 43.1 41 42 C 41 40.9 41.9 40 43 40 C 44.1 40 45 40.9 45 42 Z",
                "-1|4|1.3|0.8 -2 0 3.533333333333333 53 35|M 55.6 35 C 55.6 36.44 54.44 37.6 53 37.6 C 51.56 37.6 50.4 36.44 50.4 35 C 50.4 33.56 51.56 32.4 53 32.4 C 54.44 32.4 55.6 33.56 55.6 35 Z",
                "-1|4|1.3|0.8 -2 0 4.266666666666667 64 48|M 66 48 C 66 49.1 65.1 50 64 50 C 62.9 50 62 49.1 62 48 C 62 46.9 62.9 46 64 46 C 65.1 46 66 46.9 66 48 Z",
                "-1|4|1.3|0.8 -2 0 4.666666666666667 70 23|M 73 23 C 73 24.66 71.66 26 70 26 C 68.34 26 67 24.66 67 23 C 67 21.34 68.34 20 70 20 C 71.66 20 73 21.34 73 23 Z",
                "-1|4|1.3|0.8 -2 0 1.8666666666666667 28 14|M 30 14 C 30 15.1 29.1 16 28 16 C 26.9 16 26 15.1 26 14 C 26 12.9 26.9 12 28 12 C 29.1 12 30 12.9 30 14 Z"
            ]}
        case "Neon":
            return {nombre:nombre, paleta:"10230C 194C18 32A120 56FF38 D6FFA6 0D1D09 236817", capas:[
                "-1|5|2.8|0 0 0 0 0 0|M 22 27 L 74 27 C 83 27 89 34 89 43 L 89 53 C 89 62 83 69 74 69 L 22 69 C 13 69 7 62 7 53 L 7 43 C 7 34 13 27 22 27 Z",
                "-1|1|2|0 0 0 0 0 0|M 24 27 L 24 17 L 33 17 M 72 27 L 72 17 L 63 17 M 39 69 L 39 77 L 57 77 L 57 69",
                "0|1|7|0 0 0 0 0 0|M 22 27 L 74 27 C 83 27 89 34 89 43 L 89 53 C 89 62 83 69 74 69 L 22 69 C 13 69 7 62 7 53 L 7 43 C 7 34 13 27 22 27 Z",
                "-1|2|3|0 0 0 0 0 0|M 22 27 L 74 27 C 83 27 89 34 89 43 L 89 53 C 89 62 83 69 74 69 L 22 69 C 13 69 7 62 7 53 L 7 43 C 7 34 13 27 22 27 Z",
                "-1|3|1.1|0 0 0 0 0 0|M 22 27 L 74 27 C 83 27 89 34 89 43 L 89 53 C 89 62 83 69 74 69 L 22 69 C 13 69 7 62 7 53 L 7 43 C 7 34 13 27 22 27 Z",
                "-1|1|6.2|0 0 0 0 0 0|M 18 55 L 18 41 L 29 55 L 29 41 M 46 41 L 36 41 L 36 55 L 46 55 M 36 48 L 44 48 M 57 41 L 61 41 C 63 41 64 43 64 45 L 64 51 C 64 53 63 55 61 55 L 57 55 C 55 55 53 54 53 51 L 53 45 C 53 43 55 41 57 41 Z M 71 55 L 71 41 L 82 55 L 82 41",
                "-1|3|2.7|0 0 0 0 0 0|M 18 55 L 18 41 L 29 55 L 29 41 M 46 41 L 36 41 L 36 55 L 46 55 M 36 48 L 44 48 M 57 41 L 61 41 C 63 41 64 43 64 45 L 64 51 C 64 53 63 55 61 55 L 57 55 C 55 55 53 54 53 51 L 53 45 C 53 43 55 41 57 41 Z M 71 55 L 71 41 L 82 55 L 82 41",
                "-1|4|1.25|0 0 0 0 0 0|M 18 55 L 18 41 L 29 55 L 29 41 M 46 41 L 36 41 L 36 55 L 46 55 M 36 48 L 44 48 M 57 41 L 61 41 C 63 41 64 43 64 45 L 64 51 C 64 53 63 55 61 55 L 57 55 C 55 55 53 54 53 51 L 53 45 C 53 43 55 41 57 41 Z M 71 55 L 71 41 L 82 55 L 82 41",
                "-1|1|1.2|0 0 0 0 0 0|M 29 33 L 63 33 M 34 63 L 67 63",
                "-1|4|1.55|11 0 0 3.8 48 63|M 43 63 L 50 63",
                "-1|4|1.65|-13 0 0 3.8 47 27|M 43 27 L 49 27",
                "-1|4|1.15|1 -1.3 25 4.5 76 18.5|M 76 16 L 76 21 M 73.5 18.5 L 78.5 18.5"
            ]}
        case "Jungla":
            return {nombre:nombre, paleta:"050F1A 0E2430 1B3942 2E655F 258458 63B65C BAE978 F5C249 FFF297 FFFFE4", capas:[
                "4|5|1.3|0 0 0 0 0 0|M 45 79 C 20 82 7 61 5 41 L 18 47 L 7 31 C 24 37 34 43 33 55 L 25 52 L 35 61 L 38 55 Z M 51 79 C 76 82 89 61 91 41 L 78 47 L 89 31 C 72 37 62 43 63 55 L 71 52 L 61 61 L 58 55 Z|1",
                "-1|6|1|0 0 0 0 0 0|M 15 44 L 38 71 M 13 57 L 29 62 M 25 42 L 26 56 M 81 44 L 58 71 M 83 57 L 67 62 M 71 42 L 70 56",
                "1|5|1.75|0 0 0 0 0 0|M 15 40 C 8 32 10 14 18 13 C 28 11 35 20 38 28 Z M 81 40 C 88 32 86 14 78 13 C 68 11 61 20 58 28 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 18 33 C 14 17 20 14 30 26 Z M 78 33 C 82 17 76 14 66 26 Z",
                "1|6|1.6|0 0 0 0 0 0|M 48 18 C 23 18 15 33 18 52 L 16 61 L 26 63 L 36 78 L 48 84 L 60 78 L 70 63 L 80 61 L 78 52 C 81 33 73 18 48 18 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 20 49 C 19 28 34 22 46 21 L 39 32 L 48 30 L 45 45 L 31 35 L 35 41 Z M 21 55 L 36 51 L 39 61 L 31 67 Z M 76 49 C 77 28 62 22 50 21 L 57 32 L 48 30 L 51 45 L 65 35 L 61 41 Z M 75 55 L 60 51 L 57 61 L 65 67 Z",
                "0|-1|1|0 0 0 0 0 0|M 20 36 L 35 40 L 45 50 L 42 60 L 36 55 L 27 52 Z M 76 36 L 61 40 L 51 50 L 54 60 L 60 55 L 69 52 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 24 42 L 37 45 L 42 51 C 33 54 28 49 24 42 Z M 72 42 L 59 45 L 54 51 C 63 54 68 49 72 42 Z",
                "0|-1|1|0 0 0 0 0 0|M 31 43 L 35 45 L 34 52 Z M 65 43 L 61 45 L 62 52 Z",
                "9|-1|1|0 0 0 0 0 0|M 37.25 47 C 37.25 47.69 36.69 48.25 36 48.25 C 35.31 48.25 34.75 47.69 34.75 47 C 34.75 46.31 35.31 45.75 36 45.75 C 36.69 45.75 37.25 46.31 37.25 47 Z M 58.75 47 C 58.75 47.69 59.31 48.25 60 48.25 C 60.69 48.25 61.25 47.69 61.25 47 C 61.25 46.31 60.69 45.75 60 45.75 C 59.31 45.75 58.75 46.31 58.75 47 Z",
                "-1|5|1.1|0 0 0 0 0 0|M 23 35 L 37 39 L 43 44 M 31 57 L 22 59 M 73 35 L 59 39 L 53 44 M 65 57 L 74 59",
                "2|0|1.35|0 0 0 0 0 0|M 48 61 C 28 51 27 77 41 74 L 48 70 Z M 48 61 C 68 51 69 77 55 74 L 48 70 Z|1",
                "0|-1|1|0 0 0 0 0 0|M 39 59 L 57 59 L 54 64 L 48 68 L 42 64 Z",
                "-1|6|1.4|0 0 0 0 0 0|M 42 60 L 54 60",
                "-1|0|1.5|0 0 0 0 0 0|M 48 65 L 48 70 M 39 73 C 45 70 51 70 57 73",
                "-1|5|1|0 0 0 0 0 0|M 33 62 L 15 60 M 34 65 L 18 69 M 39 68 L 29 75 M 63 62 L 81 60 M 62 65 L 78 69 M 57 68 L 67 75",
                "7|-1|1|0 0 0 0 0 0|M 44 76 L 52 76 L 48 79 Z",
                "4|5|1.1|0 0 0 0 0 0|M 26 85 C 41 85 48 76 53 73 L 54 79 L 65 68 L 60 78 L 78 72 C 73 83 63 90 53 88 L 55 84 L 47 89 Z|1",
                "-1|6|1.2|0 0 0 0 0 0|M 36 86 L 70 78",
                "8|-1|1|0 0 0 3.8 37 10 0.23 0.23|M 37 7 C 37.36 9.31 37.54 9.64 39.46 10 C 37.54 10.36 37.36 10.69 37 13 C 36.64 10.69 36.46 10.36 34.54 10 C 36.46 9.64 36.64 9.31 37 7 Z",
                "8|-1|1|0 0 0 4.43 65 13 0.23 0.23|M 65 10.6 C 65.29 12.45 65.43 12.71 66.97 13 C 65.43 13.29 65.29 13.55 65 15.4 C 64.71 13.55 64.57 13.29 63.03 13 C 64.57 12.71 64.71 12.45 65 10.6 Z",
                "8|-1|1|0 0 0 5.06 87 29 0.23 0.23|M 87 25.2 C 87.46 28.13 87.68 28.54 90.12 29 C 87.68 29.46 87.46 29.87 87 32.8 C 86.54 29.87 86.32 29.46 83.88 29 C 86.32 28.54 86.54 28.13 87 25.2 Z"
            ]}
        case "Cyber":
            return {nombre:nombre, paleta:"081C26 123D48 1E6A75 17B798 2BF3BF C1FFF3 74B7FF", capas:[
                "-1|2|2.5|0 -0.8 0 6 48 48|M 32 25 L 32 16 L 25 10 M 42 21 L 42 8 M 53 21 L 53 15 L 60 8 M 64 25 L 64 19 L 72 12",
                "4|-1|1|0 -0.8 0 6 48 48|M 27 10 C 27 11.1 26.1 12 25 12 C 23.9 12 23 11.1 23 10 C 23 8.9 23.9 8 25 8 C 26.1 8 27 8.9 27 10 Z M 44 8 C 44 9.1 43.1 10 42 10 C 40.9 10 40 9.1 40 8 C 40 6.9 40.9 6 42 6 C 43.1 6 44 6.9 44 8 Z M 62 8 C 62 9.1 61.1 10 60 10 C 58.9 10 58 9.1 58 8 C 58 6.9 58.9 6 60 6 C 61.1 6 62 6.9 62 8 Z M 74 12 C 74 13.1 73.1 14 72 14 C 70.9 14 70 13.1 70 12 C 70 10.9 70.9 10 72 10 C 73.1 10 74 10.9 74 12 Z",
                "-1|2|2.5|0 -0.8 0 6 48 48|M 71 32 L 80 32 L 86 25 M 75 42 L 88 42 M 75 53 L 81 53 L 88 60 M 71 64 L 77 64 L 84 72",
                "4|-1|1|0 -0.8 0 6 48 48|M 86 27 C 84.9 27 84 26.1 84 25 C 84 23.9 84.9 23 86 23 C 87.1 23 88 23.9 88 25 C 88 26.1 87.1 27 86 27 Z M 88 44 C 86.9 44 86 43.1 86 42 C 86 40.9 86.9 40 88 40 C 89.1 40 90 40.9 90 42 C 90 43.1 89.1 44 88 44 Z M 88 62 C 86.9 62 86 61.1 86 60 C 86 58.9 86.9 58 88 58 C 89.1 58 90 58.9 90 60 C 90 61.1 89.1 62 88 62 Z M 84 74 C 82.9 74 82 73.1 82 72 C 82 70.9 82.9 70 84 70 C 85.1 70 86 70.9 86 72 C 86 73.1 85.1 74 84 74 Z",
                "-1|2|2.5|0 -0.8 0 6 48 48|M 64 71 L 64 80 L 71 86 M 54 75 L 54 88 M 43 75 L 43 81 L 36 88 M 32 71 L 32 77 L 24 84",
                "4|-1|1|0 -0.8 0 6 48 48|M 69 86 C 69 84.9 69.9 84 71 84 C 72.1 84 73 84.9 73 86 C 73 87.1 72.1 88 71 88 C 69.9 88 69 87.1 69 86 Z M 52 88 C 52 86.9 52.9 86 54 86 C 55.1 86 56 86.9 56 88 C 56 89.1 55.1 90 54 90 C 52.9 90 52 89.1 52 88 Z M 34 88 C 34 86.9 34.9 86 36 86 C 37.1 86 38 86.9 38 88 C 38 89.1 37.1 90 36 90 C 34.9 90 34 89.1 34 88 Z M 22 84 C 22 82.9 22.9 82 24 82 C 25.1 82 26 82.9 26 84 C 26 85.1 25.1 86 24 86 C 22.9 86 22 85.1 22 84 Z",
                "-1|2|2.5|0 -0.8 0 6 48 48|M 25 64 L 16 64 L 10 71 M 21 54 L 8 54 M 21 43 L 15 43 L 8 36 M 25 32 L 19 32 L 12 24",
                "4|-1|1|0 -0.8 0 6 48 48|M 10 69 C 11.1 69 12 69.9 12 71 C 12 72.1 11.1 73 10 73 C 8.9 73 8 72.1 8 71 C 8 69.9 8.9 69 10 69 Z M 8 52 C 9.1 52 10 52.9 10 54 C 10 55.1 9.1 56 8 56 C 6.9 56 6 55.1 6 54 C 6 52.9 6.9 52 8 52 Z M 8 34 C 9.1 34 10 34.9 10 36 C 10 37.1 9.1 38 8 38 C 6.9 38 6 37.1 6 36 C 6 34.9 6.9 34 8 34 Z M 12 22 C 13.1 22 14 22.9 14 24 C 14 25.1 13.1 26 12 26 C 10.9 26 10 25.1 10 24 C 10 22.9 10.9 22 12 22 Z",
                "1|4|1.9|0 -0.8 0 6 48 48|M 30 21 L 66 21 L 75 30 L 75 66 L 66 75 L 30 75 L 21 66 L 21 30 Z|1",
                "0|2|1|0 -0.8 0 6 48 48|M 33 28 L 63 28 L 68 33 L 68 63 L 63 68 L 33 68 L 28 63 L 28 33 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 34 40 L 48 33 L 62 40 L 48 47 Z|1",
                "3|-1|1|0 -0.8 0 6 48 48|M 34 43 L 46 50 L 46 64 L 34 56 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 62 43 L 50 50 L 50 64 L 62 56 Z|1",
                "-1|5|1.4|0 -0.8 0 6 48 48|M 36 40 L 48 34 L 60 40",
                "5|-1|1|0 0 7 3.8 61 41 0.25 0.25|M 61 37 C 61.32 39.88 61.77 40.52 64.2 41 C 61.86 41.4 61.32 42.08 61 45 C 60.68 42.08 60.14 41.4 57.8 41 C 60.14 40.6 60.68 39.92 61 37 Z"
            ]}
        case "Esmeralda":
            return {nombre:nombre, paleta:"062D2C 075547 0E9870 19D595 72F9BB E2FFDD E9CA78", capas:[
                "1|6|1.8|0 -0.8 0 6 48 48|M 27 10 L 69 10 L 85 27 L 85 69 L 69 86 L 27 86 L 11 69 L 11 27 Z|1",
                "4|0|1.1|0 -0.8 0 6 48 48|M 27 11 L 69 11 L 61 23 L 35 23 Z",
                "2|0|1.1|0 -0.8 0 6 48 48|M 69 11 L 84 27 L 73 35 L 61 23 Z",
                "2|0|0.75|0 -0.8 0 6 48 48|M 35 23 L 61 23 L 48 35 Z",
                "3|0|0.75|0 -0.8 0 6 48 48|M 61 23 L 73 35 L 61 48 L 48 35 Z",
                "3|0|1.1|0 -0.8 0 6 48 48|M 85 27 L 85 69 L 73 61 L 73 35 Z",
                "4|0|1.1|0 -0.8 0 6 48 48|M 85 69 L 69 84 L 61 73 L 73 61 Z",
                "1|0|0.75|0 -0.8 0 6 48 48|M 73 35 L 73 61 L 61 48 Z",
                "2|0|0.75|0 -0.8 0 6 48 48|M 73 61 L 61 73 L 48 61 L 61 48 Z",
                "2|0|1.1|0 -0.8 0 6 48 48|M 69 85 L 27 85 L 35 73 L 61 73 Z",
                "1|0|1.1|0 -0.8 0 6 48 48|M 27 85 L 12 69 L 23 61 L 35 73 Z",
                "4|0|0.75|0 -0.8 0 6 48 48|M 61 73 L 35 73 L 48 61 Z",
                "1|0|0.75|0 -0.8 0 6 48 48|M 35 73 L 23 61 L 35 48 L 48 61 Z",
                "2|0|1.1|0 -0.8 0 6 48 48|M 11 69 L 11 27 L 23 35 L 23 61 Z",
                "3|0|1.1|0 -0.8 0 6 48 48|M 11 27 L 27 12 L 35 23 L 23 35 Z",
                "3|0|0.75|0 -0.8 0 6 48 48|M 23 61 L 23 35 L 35 48 Z",
                "4|0|0.75|0 -0.8 0 6 48 48|M 23 35 L 35 23 L 48 35 L 35 48 Z",
                "1|4|1|0 -0.8 0 6 48 48|M 48 34 L 62 48 L 48 62 L 34 48 Z|1",
                "-1|5|2.3|0 -0.8 0 6 48 48|M 17 36 L 17 29 L 29 16 L 47 16 M 77 61 L 77 67 L 65 79 M 33 44 L 45 32",
                "5|-1|1|0 0 7 3.8 68 23 0.25 0.25|M 68 15.5 C 68.6 20.9 69.44 22.1 74 23 C 69.62 23.75 68.6 25.02 68 30.5 C 67.4 25.02 66.38 23.75 62 23 C 66.38 22.25 67.4 20.98 68 15.5 Z",
                "5|-1|1|0 0 7 3.8 24 64 0.25 0.25|M 24 59.63 C 24.35 62.77 24.84 63.48 27.5 64 C 24.95 64.44 24.35 65.18 24 68.38 C 23.65 65.18 23.05 64.44 20.5 64 C 23.05 63.56 23.65 62.82 24 59.63 Z"
            ]}
        case "Tundra":
            return {nombre:nombre, paleta:"091A34 103759 1B607C 378A9B 79D9DA 92B8CE D5E5E8 FFFFF1 EDA8A6 507893 C1F9F4", capas:[
                "2|4|1.2|0 0 0 0 0 0|M 5 73 L 29 62 L 69 64 L 91 69 L 74 84 L 46 89 L 18 83 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 8 74 L 28 79 L 31 85 L 16 82 Z M 51 78 L 88 69 L 72 82 L 47 88 Z",
                "6|10|1.12|0 0 0 0 0 0|M 5 73 C 9 69 22 65 30 63 L 72 61 L 91 69 L 69 75 L 54 74 L 40 79 L 21 76 Z",
                "-1|10|0.9|0 0 0 0 0 0|M 41 79 L 45 86 M 72 75 L 68 81 M 18 86 L 31 89 M 58 90 L 72 87",
                "5|-1|1|0 0 0 0 0 0|M 72 68 C 72 70.21 59.91 72 45 72 C 30.09 72 18 70.21 18 68 C 18 65.79 30.09 64 45 64 C 59.91 64 72 65.79 72 68 Z|1",
                "6|5|1.1|0 0.2 2.6 6.5 59 39|M 58 41 C 50 37 29 12 35 7 C 43 2 60 23 62 37 Z|7 6 5",
                "8|-1|1|0 0.2 2.6 6.5 59 39|M 55 32 C 42 23 36 10 39 10 C 46 10 56 26 55 32 Z",
                "6|5|1.3|0 0.2 2.6 6.5 59 39|M 58 38 C 56 28 61 4 69 5 C 77 7 69 33 64 39 Z|7 6 5",
                "8|-1|1|0 0.2 2.6 6.5 59 39|M 62 34 C 61 26 66 8 69 9 C 72 10 68 31 62 34 Z",
                "7|5|1.35|0 0 0 0 0 0|M 25 55 C 25 58.87 21.87 62 18 62 C 14.13 62 11 58.87 11 55 C 11 51.13 14.13 48 18 48 C 21.87 48 25 51.13 25 55 Z|1",
                "7|9|1.45|0 0 0 0 0 0|M 20 61 C 19 45 32 34 46 38 L 52 39 C 54 32 61 29 68 34 C 73 37 72 41 79 44 C 80 50 72 54 64 53 C 62 60 58 62 59 63 L 72 63 C 76 63 78 69 72 69 L 54 69 L 47 65 L 31 68 L 24 68 Z|7 7 6 5",
                "5|-1|1|0 0 0 0 0 0|M 39 41 C 51 42 53 57 62 51 L 55 60 L 58 65 L 51 65 L 44 59 Z",
                "7|-1|1|0 0 0 0 0 0|M 52 51 L 56 52 L 60 49 L 56 56 Z",
                "6|9|0.94|0 0 0 0 0 0|M 49 60 C 52 66 61 65 61 68 C 61 71 50 70 44 69 Z",
                "6|9|1.25|0 0 0 0 0 0|M 22 65 C 17 58 25 44 35 45 C 45 46 48 55 43 62 C 47 62 54 64 51 69 L 26 69 Z|7 6 5",
                "7|-1|1|0 0 0 0 0 0|M 24 56 C 29 44 39 44 42 52 C 34 48 32 52 24 56 Z",
                "-1|9|1|0 0 0 0 0 0|M 42 62 L 34 62 M 46 66 L 46 69 M 70 66 L 70 68 M 67 49 C 71 51 75 50 76 48",
                "1|-1|1|0 0 0 0 0 0|M 61 41 C 63 37 68 38 68 42 C 67 46 62 46 61 41 Z",
                "7|-1|1|0 0 0 0 0 0|M 66.93 40.5 C 66.93 41.12 66.42 41.63 65.8 41.63 C 65.18 41.63 64.67 41.12 64.67 40.5 C 64.67 39.88 65.18 39.37 65.8 39.37 C 66.42 39.37 66.93 39.88 66.93 40.5 Z",
                "0|-1|1|0 0 0 0 0 0|M 75 44 L 80 44 L 78 47 Z",
                "-1|6|1|0 0 0 0 0 0|M 72 46 L 83 44 M 72 47 L 84 49",
                "10|-1|1|0 0 0 3.8 11 38 0.23 0.23|M 11 35 C 11.36 37.31 11.54 37.64 13.46 38 C 11.54 38.36 11.36 38.69 11 41 C 10.64 38.69 10.46 38.36 8.54 38 C 10.46 37.64 10.64 37.31 11 35 Z",
                "10|-1|1|0 0 0 4.43 23 21 0.23 0.23|M 23 16.9 C 23.49 20.06 23.74 20.51 26.36 21 C 23.74 21.49 23.49 21.94 23 25.1 C 22.51 21.94 22.26 21.49 19.64 21 C 22.26 20.51 22.51 20.06 23 16.9 Z",
                "10|-1|1|0 0 0 5.06 81 29 0.23 0.23|M 81 26.65 C 81.28 28.46 81.42 28.72 82.93 29 C 81.42 29.28 81.28 29.54 81 31.35 C 80.72 29.54 80.58 29.28 79.07 29 C 80.58 28.72 80.72 28.46 81 26.65 Z",
                "10|-1|1|0 0 0 5.69 87 58 0.23 0.23|M 87 55.7 C 87.28 57.47 87.41 57.72 88.89 58 C 87.41 58.28 87.28 58.53 87 60.3 C 86.72 58.53 86.59 58.28 85.11 58 C 86.59 57.72 86.72 57.47 87 55.7 Z"
            ]}
        case "Submarino":
            return {nombre:nombre, paleta:"062038 093553 1B778D 35CDD4 BBFDF2 633225 9D5120 DF8627 FEC755 FFF0A8 FFFFF2 147674", capas:[
                "-1|6|6|0 0 0 0 0 0|M 41 32 L 41 17 L 51 17",
                "-1|8|3.8|0 0 0 0 0 0|M 41 32 L 41 17 L 51 17",
                "6|9|0.9|0 0 0 0 0 0|M 48 12 L 56 12 L 56 22 L 48 22 Z",
                "3|-1|1|0 0 0 0 0 0|M 54 13 L 56 13 L 56 21 L 54 21 Z",
                "-1|10|1|0 0 0 0 0 0|M 40 23 L 40 16 L 47 16",
                "8|5|1.35|0 0 0 0 0 0|M 26 39 L 31 28 L 52 28 L 59 39 Z|9 8 7 6",
                "0|-1|1|0 0 0 0 0 0|M 34 30 L 51 30 L 51 34 L 34 34 Z",
                "-1|3|1.25|0 0 0 0 0 0|M 36 31 L 40 31 M 44 31 L 49 31",
                "2|4|1|0 0 0 0 0 0|M 64 46 L 79 36 L 77 48 L 77 55 L 80 66 L 64 58 Z|3 2 1",
                "-1|8|2.5|0 0 0 0 0 0|M 75 51 L 85 51",
                "8|6|0.7|0 0 0 3.5 83 51 0 0 1|M 83 51 C 76.05 42.95 86.65 39.4 87.22 42.51 C 89.78 45.89 87.24 49.58 83 51 Z M 83 51 C 93.44 49.01 91.22 59.96 88.25 58.9 C 84.03 59.42 82.11 55.38 83 51 Z M 83 51 C 79.51 61.04 71.12 53.64 73.53 51.59 C 75.19 47.68 79.65 48.04 83 51 Z|9 8 7",
                "6|9|0.9|0 0 0 0 0 0|M 85.7 51 C 85.7 52.49 84.49 53.7 83 53.7 C 81.51 53.7 80.3 52.49 80.3 51 C 80.3 49.51 81.51 48.3 83 48.3 C 84.49 48.3 85.7 49.51 85.7 51 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 84 51 C 84 51.55 83.55 52 83 52 C 82.45 52 82 51.55 82 51 C 82 50.45 82.45 50 83 50 C 83.55 50 84 50.45 84 51 Z",
                "8|8|1.55|0 0 0 0 0 0|M 6 52 C 6 39 21 34 39 35 C 58 35 73 42 75 51 C 74 65 50 71 30 69 C 16 68 6 63 6 52 Z|9 8 7 6 5",
                "11|5|0.9|0 0 0 0 0 0|M 8 57 C 17 65 54 68 72 56 C 63 72 17 76 8 57 Z",
                "-1|9|1.1|0 0 0 0 0 0|M 9 57 C 18 65 55 67 72 56",
                "-1|10|1.25|0 0 0 0 0 0|M 15 42 C 23 38 39 37 48 39",
                "-1|6|0.94|0 0 0 0 0 0|M 16 43 C 12 49 12 55 16 59 M 64 44 L 69 50 L 65 58",
                "7|5|0.85|0 0 0 0 0 0|M 30.75 51 C 30.75 55.28 27.28 58.75 23 58.75 C 18.72 58.75 15.25 55.28 15.25 51 C 15.25 46.72 18.72 43.25 23 43.25 C 27.28 43.25 30.75 46.72 30.75 51 Z|9 7 5 9",
                "1|0|0.87|0 0 0 0 0 0|M 28.93 51 C 28.93 54.28 26.28 56.93 23 56.93 C 19.72 56.93 17.07 54.28 17.07 51 C 17.07 47.72 19.72 45.07 23 45.07 C 26.28 45.07 28.93 47.72 28.93 51 Z|0 1 2 3",
                "-1|4|1.35|0 0 0 0 0 0|M 18.53 50.21 C 18.85 48.39 20.25 46.94 22.06 46.56",
                "10|-1|1|0 0 0 0 0 0|M 25.9 49 C 25.9 49.55 25.45 50 24.9 50 C 24.35 50 23.9 49.55 23.9 49 C 23.9 48.45 24.35 48 24.9 48 C 25.45 48 25.9 48.45 25.9 49 Z",
                "2|-1|1|0 0 0 0 0 0|M 19 54 C 23 50 24 52 27 48 L 26 52 L 21 55 Z",
                "7|5|0.85|0 0 0 0 0 0|M 47.75 51 C 47.75 55.28 44.28 58.75 40 58.75 C 35.72 58.75 32.25 55.28 32.25 51 C 32.25 46.72 35.72 43.25 40 43.25 C 44.28 43.25 47.75 46.72 47.75 51 Z|9 7 5 9",
                "1|0|0.87|0 0 0 0 0 0|M 45.93 51 C 45.93 54.28 43.28 56.93 40 56.93 C 36.72 56.93 34.07 54.28 34.07 51 C 34.07 47.72 36.72 45.07 40 45.07 C 43.28 45.07 45.93 47.72 45.93 51 Z|0 1 2 3",
                "-1|4|1.35|0 0 0 0 0 0|M 35.53 50.21 C 35.85 48.39 37.25 46.94 39.06 46.56",
                "10|-1|1|0 0 0 0 0 0|M 42.9 49 C 42.9 49.55 42.45 50 41.9 50 C 41.35 50 40.9 49.55 40.9 49 C 40.9 48.45 41.35 48 41.9 48 C 42.45 48 42.9 48.45 42.9 49 Z",
                "2|-1|1|0 0 0 0 0 0|M 36 54 C 40 50 41 52 44 48 L 43 52 L 38 55 Z",
                "7|5|0.85|0 0 0 0 0 0|M 64.75 51 C 64.75 55.28 61.28 58.75 57 58.75 C 52.72 58.75 49.25 55.28 49.25 51 C 49.25 46.72 52.72 43.25 57 43.25 C 61.28 43.25 64.75 46.72 64.75 51 Z|9 7 5 9",
                "1|0|0.87|0 0 0 0 0 0|M 62.93 51 C 62.93 54.28 60.28 56.93 57 56.93 C 53.72 56.93 51.07 54.28 51.07 51 C 51.07 47.72 53.72 45.07 57 45.07 C 60.28 45.07 62.93 47.72 62.93 51 Z|0 1 2 3",
                "-1|4|1.35|0 0 0 0 0 0|M 52.53 50.21 C 52.85 48.39 54.25 46.94 56.06 46.56",
                "10|-1|1|0 0 0 0 0 0|M 59.9 49 C 59.9 49.55 59.45 50 58.9 50 C 58.35 50 57.9 49.55 57.9 49 C 57.9 48.45 58.35 48 58.9 48 C 59.45 48 59.9 48.45 59.9 49 Z",
                "2|-1|1|0 0 0 0 0 0|M 53 54 C 57 50 58 52 61 48 L 60 52 L 55 55 Z",
                "9|-1|1|0 0 0 0 0 0|M 21.74 65 C 21.74 65.41 21.41 65.74 21 65.74 C 20.59 65.74 20.26 65.41 20.26 65 C 20.26 64.59 20.59 64.26 21 64.26 C 21.41 64.26 21.74 64.59 21.74 65 Z",
                "9|-1|1|0 0 0 0 0 0|M 28.74 65.99 C 28.74 66.4 28.41 66.73 28 66.73 C 27.59 66.73 27.26 66.4 27.26 65.99 C 27.26 65.58 27.59 65.25 28 65.25 C 28.41 65.25 28.74 65.58 28.74 65.99 Z",
                "9|-1|1|0 0 0 0 0 0|M 35.74 66.58 C 35.74 66.99 35.41 67.32 35 67.32 C 34.59 67.32 34.26 66.99 34.26 66.58 C 34.26 66.17 34.59 65.84 35 65.84 C 35.41 65.84 35.74 66.17 35.74 66.58 Z",
                "9|-1|1|0 0 0 0 0 0|M 42.74 66.52 C 42.74 66.93 42.41 67.26 42 67.26 C 41.59 67.26 41.26 66.93 41.26 66.52 C 41.26 66.11 41.59 65.78 42 65.78 C 42.41 65.78 42.74 66.11 42.74 66.52 Z",
                "9|-1|1|0 0 0 0 0 0|M 49.74 65.85 C 49.74 66.25 49.41 66.59 49 66.59 C 48.59 66.59 48.26 66.25 48.26 65.85 C 48.26 65.44 48.59 65.11 49 65.11 C 49.41 65.11 49.74 65.44 49.74 65.85 Z",
                "9|-1|1|0 0 0 0 0 0|M 56.74 64.82 C 56.74 65.23 56.41 65.56 56 65.56 C 55.59 65.56 55.26 65.23 55.26 64.82 C 55.26 64.41 55.59 64.08 56 64.08 C 56.41 64.08 56.74 64.41 56.74 64.82 Z",
                "-1|7|2.5|0 0 0 0 0 0|M 25 69 L 25 74 M 54 68 L 54 74 M 17 74 L 61 74",
                "-1|9|0.83|0 0 0 0 0 0|M 18 73 L 60 73",
                "-1|3|1|0.4 -2 0 7 69 27|M 73 27 C 73 29.21 71.21 31 69 31 C 66.79 31 65 29.21 65 27 C 65 24.79 66.79 23 69 23 C 71.21 23 73 24.79 73 27 Z",
                "10|-1|1|0.4 -2 0 7 69 27|M 68.32 25.36 C 68.32 25.78 67.98 26.12 67.56 26.12 C 67.14 26.12 66.8 25.78 66.8 25.36 C 66.8 24.94 67.14 24.6 67.56 24.6 C 67.98 24.6 68.32 24.94 68.32 25.36 Z",
                "-1|3|1|0.4 -2 0 5.6 76 15|M 78.6 15 C 78.6 16.44 77.44 17.6 76 17.6 C 74.56 17.6 73.4 16.44 73.4 15 C 73.4 13.56 74.56 12.4 76 12.4 C 77.44 12.4 78.6 13.56 78.6 15 Z",
                "10|-1|1|0.4 -2 0 5.6 76 15|M 75.82 13.93 C 75.82 14.35 75.48 14.69 75.06 14.69 C 74.64 14.69 74.3 14.35 74.3 13.93 C 74.3 13.51 74.64 13.17 75.06 13.17 C 75.48 13.17 75.82 13.51 75.82 13.93 Z",
                "-1|3|1|0.4 -2 0 4.6 61 12|M 62.6 12 C 62.6 12.88 61.88 13.6 61 13.6 C 60.12 13.6 59.4 12.88 59.4 12 C 59.4 11.12 60.12 10.4 61 10.4 C 61.88 10.4 62.6 11.12 62.6 12 Z",
                "10|-1|1|0.4 -2 0 4.6 61 12|M 61.18 11.34 C 61.18 11.76 60.84 12.1 60.42 12.1 C 60 12.1 59.66 11.76 59.66 11.34 C 59.66 10.92 60 10.58 60.42 10.58 C 60.84 10.58 61.18 10.92 61.18 11.34 Z",
                "-1|3|1|0.4 -2 0 5.8 11 28|M 13.8 28 C 13.8 29.55 12.55 30.8 11 30.8 C 9.45 30.8 8.2 29.55 8.2 28 C 8.2 26.45 9.45 25.2 11 25.2 C 12.55 25.2 13.8 26.45 13.8 28 Z",
                "10|-1|1|0.4 -2 0 5.8 11 28|M 10.75 26.85 C 10.75 27.27 10.41 27.61 9.99 27.61 C 9.57 27.61 9.23 27.27 9.23 26.85 C 9.23 26.43 9.57 26.09 9.99 26.09 C 10.41 26.09 10.75 26.43 10.75 26.85 Z",
                "-1|2|0.72|1.2 0.3 0 7 34 81|M 16 81 L 52 81 M 26.8 83.2 L 44.8 83.2",
                "-1|3|0.72|1.2 0.3 0 6 61 86|M 52 86 L 70 86 M 57.4 88.2 L 66.4 88.2"
            ]}
        case "Profundo":
            return {nombre:nombre, paleta:"081A31 113350 1B607B 3299AA 64E5D4 B8FCEA F4FFCD 756AB9", capas:[
                "-1|3|1.5|0 0 0 0 0 0|M 14 37 C 18 16 47 8 65 23 M 34 82 C 53 87 74 80 85 70",
                "2|3|1|0.6 -1.4 2 5 47 51|M 22 43 L 31 27 L 40 36 L 52 23 L 57 36 L 67 31 L 65 44 Z|1",
                "2|4|1|0.6 -1.4 2 5 47 51|M 28 49 C 18 46 13 38 7 38 L 10 53 L 6 67 C 15 66 24 60 28 57 Z|1",
                "2|4|1.25|0.6 -1.4 2 5 47 51|M 17 51 C 28 29 65 23 78 47 L 56 50 L 75 66 C 55 81 26 72 17 51 Z|1",
                "1|-1|1|0.6 -1.4 2 5 47 51|M 18 51 C 44 70 48 47 67 63 L 75 66 C 52 78 28 70 18 51 Z|1",
                "0|3|1|0.6 -1.4 2 5 47 51|M 46 49 L 77 47 L 62 53 L 74 65 C 58 63 52 57 46 49 Z|1",
                "5|-1|1|0.6 -1.4 2 5 47 51|M 52 49 L 55 54 L 56 49 Z M 58 49 L 61 54 L 62 49 Z M 64 48 L 67 52 L 68 48 Z M 59 58 L 60 54 L 64 61 Z M 64 61 L 65 56 L 70 64 Z",
                "0|5|0.85|0.6 -1.4 2 5 47 51|M 51.2 43 C 51.2 46.42 48.42 49.2 45 49.2 C 41.58 49.2 38.8 46.42 38.8 43 C 38.8 39.58 41.58 36.8 45 36.8 C 48.42 36.8 51.2 39.58 51.2 43 Z|1",
                "6|-1|1|0.6 -1.4 2 5 47 51|M 49 42 C 49 43.1 48.1 44 47 44 C 45.9 44 45 43.1 45 42 C 45 40.9 45.9 40 47 40 C 48.1 40 49 40.9 49 42 Z",
                "3|4|1|0.6 -1.4 -5 3.6 34 54|M 37 53 C 41 67 30 68 26 63 C 32 61 29 54 37 53 Z|1",
                "-1|4|1.6|0.6 -1.4 2 5 47 51|M 52 35 C 49 5 81 3 83 29",
                "3|-1|1|0.6 -1.4 2 5 47 51 0.025 0.025|M 90 31 C 90 34.87 86.87 38 83 38 C 79.13 38 76 34.87 76 31 C 76 27.13 79.13 24 83 24 C 86.87 24 90 27.13 90 31 Z|1",
                "6|-1|1|0.6 -1.4 2 5 47 51|M 87.3 31 C 87.3 33.37 85.37 35.3 83 35.3 C 80.63 35.3 78.7 33.37 78.7 31 C 78.7 28.63 80.63 26.7 83 26.7 C 85.37 26.7 87.3 28.63 87.3 31 Z",
                "4|-1|1|0.6 -1.4 2 5 47 51|M 25.1 49 C 25.1 49.61 24.61 50.1 24 50.1 C 23.39 50.1 22.9 49.61 22.9 49 C 22.9 48.39 23.39 47.9 24 47.9 C 24.61 47.9 25.1 48.39 25.1 49 Z M 30.25 45 C 30.25 45.69 29.69 46.25 29 46.25 C 28.31 46.25 27.75 45.69 27.75 45 C 27.75 44.31 28.31 43.75 29 43.75 C 29.69 43.75 30.25 44.31 30.25 45 Z M 35 42 C 35 42.55 34.55 43 34 43 C 33.45 43 33 42.55 33 42 C 33 41.45 33.45 41 34 41 C 34.55 41 35 41.45 35 42 Z",
                "-1|3|0.85|0.5 -2 0 3.8 83 60|M 88 51 C 88 52.1 87.1 53 86 53 C 84.9 53 84 52.1 84 51 C 84 49.9 84.9 49 86 49 C 87.1 49 88 49.9 88 51 Z M 82.3 58 C 82.3 58.72 81.72 59.3 81 59.3 C 80.28 59.3 79.7 58.72 79.7 58 C 79.7 57.28 80.28 56.7 81 56.7 C 81.72 56.7 82.3 57.28 82.3 58 Z M 88.7 65 C 88.7 66.49 87.49 67.7 86 67.7 C 84.51 67.7 83.3 66.49 83.3 65 C 83.3 63.51 84.51 62.3 86 62.3 C 87.49 62.3 88.7 63.51 88.7 65 Z"
            ]}
        case "Océano":
            return {nombre:nombre, paleta:"041C36 103C64 0D6893 099AAC 50DECD A2F7EB F4FFF4 FFCF83 E77958", capas:[
                "7|6|1.1|0 0 0 0 0 0|M 85 34 C 85 44.49 76.49 53 66 53 C 55.51 53 47 44.49 47 34 C 47 23.51 55.51 15 66 15 C 76.49 15 85 23.51 85 34 Z|1",
                "8|-1|1|0 0 0 0 0 0|M 47 36 L 85 36 C 82 59 51 59 47 36 Z",
                "-1|6|1.3|0 0 0 0 0 0|M 53 39 L 86 39 M 59 44 L 79 44 M 50 32 L 61 32",
                "2|5|1.6|0 -0.8 1.3 5.6 48 54|M 5 68 C 20 66 16 24 40 20 C 56 17 70 27 66 44 C 62 36 52 37 47 43 C 39 56 60 70 89 56 C 83 76 63 88 38 84 C 19 83 11 76 5 68 Z|1",
                "3|-1|1|0 -0.8 1.3 5.6 48 54|M 8 68 C 28 61 19 25 46 25 C 55 25 63 31 64 37 C 45 29 32 48 45 64 C 54 73 70 69 84 61 C 66 81 49 76 37 69 C 24 63 23 76 8 68 Z|1",
                "1|-1|1|0 -0.8 1.3 5.6 48 54|M 10 72 C 36 74 28 37 49 33 C 30 46 41 74 61 78 C 40 86 23 81 10 72 Z|1",
                "-1|4|1.5|0 -0.8 1.3 5.6 48 54|M 17 74 C 37 70 29 48 40 40 M 23 77 C 33 76 35 65 35 61 M 39 69 C 45 78 53 79 58 79 M 51 71 C 61 76 73 69 75 68",
                "5|6|1.2|0 -0.8 1.3 5.6 48 54|M 15 54 C 22 45 16 37 25 31 L 22 30 C 24 23 30 20 34 21 C 37 14 47 13 52 18 C 62 14 72 24 70 32 C 77 36 70 47 66 48 C 66 38 60 43 58 38 L 58 43 C 52 41 54 34 45 36 L 49 32 C 40 30 37 38 32 37 L 33 33 C 24 37 24 52 15 54 Z|1",
                "6|-1|1|0 -0.8 1.3 5.6 48 54|M 21 43 C 23 31 29 33 30 27 C 35 29 34 20 43 21 C 50 16 54 24 59 21 C 68 22 65 32 70 35 C 62 34 62 25 55 27 C 41 23 38 31 33 30 C 23 35 29 36 21 43 Z",
                "4|6|1|0 -0.8 1.3 5.6 48 54|M 7 68 C 20 69 22 59 23 56 C 26 63 19 73 7 68 Z M 52 61 C 67 67 74 55 81 55 L 79 59 C 85 58 91 52 93 47 C 93 60 85 65 76 65 C 69 71 59 68 52 61 Z",
                "-1|6|1.2|0 0 0 0 0 0|M 56 59 C 68 63 74 50 86 52 M 9 61 C 13 61 16 57 16 57 M 29 81 L 23 80",
                "5|-1|1|0 0 0 0 0 0|M 20.1 29 C 20.1 30.16 19.16 31.1 18 31.1 C 16.84 31.1 15.9 30.16 15.9 29 C 15.9 27.84 16.84 26.9 18 26.9 C 19.16 26.9 20.1 27.84 20.1 29 Z M 13.3 37 C 13.3 37.72 12.72 38.3 12 38.3 C 11.28 38.3 10.7 37.72 10.7 37 C 10.7 36.28 11.28 35.7 12 35.7 C 12.72 35.7 13.3 36.28 13.3 37 Z M 28.5 16 C 28.5 16.83 27.83 17.5 27 17.5 C 26.17 17.5 25.5 16.83 25.5 16 C 25.5 15.17 26.17 14.5 27 14.5 C 27.83 14.5 28.5 15.17 28.5 16 Z M 59.6 49 C 59.6 49.88 58.88 50.6 58 50.6 C 57.12 50.6 56.4 49.88 56.4 49 C 56.4 48.12 57.12 47.4 58 47.4 C 58.88 47.4 59.6 48.12 59.6 49 Z M 53.05 45 C 53.05 45.58 52.58 46.05 52 46.05 C 51.42 46.05 50.95 45.58 50.95 45 C 50.95 44.42 51.42 43.95 52 43.95 C 52.58 43.95 53.05 44.42 53.05 45 Z M 76.6 10 C 76.6 10.88 75.88 11.6 75 11.6 C 74.12 11.6 73.4 10.88 73.4 10 C 73.4 9.12 74.12 8.4 75 8.4 C 75.88 8.4 76.6 9.12 76.6 10 Z M 91.35 44 C 91.35 44.75 90.75 45.35 90 45.35 C 89.25 45.35 88.65 44.75 88.65 44 C 88.65 43.25 89.25 42.65 90 42.65 C 90.75 42.65 91.35 43.25 91.35 44 Z",
                "6|-1|1|0 0 0 3.8 10 47 0.23 0.23|M 10 44 C 10.36 46.31 10.54 46.64 12.46 47 C 10.54 47.36 10.36 47.69 10 50 C 9.64 47.69 9.46 47.36 7.54 47 C 9.46 46.64 9.64 46.31 10 44 Z",
                "6|-1|1|0 0 0 4.43 36 9 0.23 0.23|M 36 5.2 C 36.46 8.13 36.68 8.54 39.12 9 C 36.68 9.46 36.46 9.87 36 12.8 C 35.54 9.87 35.32 9.46 32.88 9 C 35.32 8.54 35.54 8.13 36 5.2 Z",
                "6|-1|1|0 0 0 5.06 84 20 0.23 0.23|M 84 16.4 C 84.43 19.17 84.65 19.57 86.95 20 C 84.65 20.43 84.43 20.83 84 23.6 C 83.57 20.83 83.35 20.43 81.05 20 C 83.35 19.57 83.57 19.17 84 16.4 Z"
            ]}
        case "Aurora":
            return {nombre:nombre, paleta:"07122F 11214B 243A7F 6137CA A071FF 176490 16A9A1 21F7B9 B2FFE7 F2FFFA 818CEB", capas:[
                "2|5|1.27|0 0 0 0 0 0|M 89 48 C 89 70.64 70.64 89 48 89 C 25.36 89 7 70.64 7 48 C 7 25.36 25.36 7 48 7 C 70.64 7 89 25.36 89 48 Z|0 2 3 6",
                "2|-1|1|0 -0.83 -1 7 48 44|M 10 41 C 30 43 35 1 64 14 C 74 18 80 19 84 19 C 53 34 57 7 34 35 C 22 49 16 42 10 41 Z|1 2 4",
                "4|-1|1|0 0.83 1 8 48 44|M 9 46 C 34 51 39 6 59 18 C 74 26 74 28 88 23 C 70 44 54 9 39 38 C 27 53 14 49 9 46 Z|2 4 8",
                "5|-1|1|0 -1.66 -2 6.5 48 44|M 16 49 C 41 56 33 22 54 22 C 66 22 74 40 90 25 C 73 58 54 13 44 43 C 40 58 25 58 16 49 Z|1 5 6 7",
                "6|-1|1|0 1.66 2 8.5 48 44|M 32 55 C 52 42 42 24 61 30 C 72 34 77 48 88 36 C 74 61 57 19 51 46 C 47 60 41 56 32 55 Z|2 6 7 8",
                "-1|8|0.99|0 1.2 1.1 7 48 44|M 25 49 C 40 48 43 23 57 27 C 67 29 78 46 87 34",
                "0|5|1.17|0 0 0 0 0 0|M 5 55 L 22 38 L 41 58 L 48 52 L 57 57 L 71 40 L 90 58 L 82 68 L 14 68 Z",
                "5|-1|1|0 0 0 0 0 0|M 6 55 L 22 38 L 16 51 L 30 63 L 14 60 Z M 56 58 L 71 40 L 67 52 L 74 60 L 65 57 L 58 65 Z",
                "8|-1|1|0 0 0 0 0 0|M 11 49 L 22 38 L 32 49 L 23 45 L 20 48 L 20 44 Z M 62 51 L 71 40 L 81 51 L 71 46 L 68 50 L 68 46 Z",
                "2|0|0.86|0 0 0 0 0 0|M 11 63 L 86 63 C 75 97 25 99 11 63 Z|6 2 1 0",
                "5|-1|1|0 0 0 0 0 0|M 24 64 L 66 64 L 46 69 L 63 71 L 37 76 L 51 82 L 31 76 L 51 71 L 30 69 L 47 66 Z",
                "-1|7|0.72|1.2 0.3 0 6 49 66|M 34 66 L 64 66 M 43 68.2 L 58 68.2",
                "-1|6|0.72|1.2 0.3 0 7 50 73|M 41 73 L 59 73 M 46.4 75.2 L 55.4 75.2",
                "-1|10|0.72|1.2 0.3 0 8 43 78|M 37 78 L 49 78 M 40.6 80.2 L 46.6 80.2",
                "0|-1|1|0 0 0 0 0 0|M 13 56 L 10 65 L 16 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 17 53 L 14 65 L 20 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 23 52 L 20 65 L 26 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 26 55 L 23 65 L 29 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 70 50 L 67 65 L 73 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 76 56 L 73 65 L 79 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 80 53 L 77 65 L 83 65 Z",
                "0|-1|1|0 0 0 0 0 0|M 84 50 L 81 65 L 87 65 Z",
                "9|-1|1|0 0 0 3.8 25 24 0.23 0.23|M 25 21.2 C 25.34 23.36 25.5 23.66 27.3 24 C 25.5 24.34 25.34 24.64 25 26.8 C 24.66 24.64 24.5 24.34 22.7 24 C 24.5 23.66 24.66 23.36 25 21.2 Z",
                "9|-1|1|0 0 0 4.43 39 13 0.23 0.23|M 39 10.9 C 39.25 12.52 39.38 12.75 40.72 13 C 39.38 13.25 39.25 13.48 39 15.1 C 38.75 13.48 38.62 13.25 37.28 13 C 38.62 12.75 38.75 12.52 39 10.9 Z",
                "9|-1|1|0 0 0 5.06 59 44 0.23 0.23|M 59 41.8 C 59.26 43.49 59.4 43.74 60.8 44 C 59.4 44.26 59.26 44.51 59 46.2 C 58.74 44.51 58.6 44.26 57.2 44 C 58.6 43.74 58.74 43.49 59 41.8 Z",
                "9|-1|1|0 0 0 5.69 15 34 0.23 0.23|M 15 32.6 C 15.17 33.68 15.25 33.83 16.15 34 C 15.25 34.17 15.17 34.32 15 35.4 C 14.83 34.32 14.75 34.17 13.85 34 C 14.75 33.83 14.83 33.68 15 32.6 Z",
                "8|-1|1|0 0 0 0 0 0|M 38 20 C 38 20.55 37.55 21 37 21 C 36.45 21 36 20.55 36 20 C 36 19.45 36.45 19 37 19 C 37.55 19 38 19.45 38 20 Z M 32.62 19 C 32.62 19.34 32.34 19.62 32 19.62 C 31.66 19.62 31.38 19.34 31.38 19 C 31.38 18.66 31.66 18.38 32 18.38 C 32.34 18.38 32.62 18.66 32.62 19 Z M 61.67 17 C 61.67 17.37 61.37 17.67 61 17.67 C 60.63 17.67 60.33 17.37 60.33 17 C 60.33 16.63 60.63 16.33 61 16.33 C 61.37 16.33 61.67 16.63 61.67 17 Z M 80.77 40 C 80.77 40.43 80.43 40.77 80 40.77 C 79.57 40.77 79.23 40.43 79.23 40 C 79.23 39.57 79.57 39.23 80 39.23 C 80.43 39.23 80.77 39.57 80.77 40 Z"
            ]}
        case "Grafito":
            return {nombre:nombre, paleta:"0A1426 223046 435575 809AB4 B8CFD8 F4F7FF DCB574", capas:[
                "1|3|1.8|0 -0.8 0 6 48 48|M 58.88 13.62 L 78.05 28.07 L 70.81 42.65 L 46.85 24.6 Z|1",
                "3|5|1.7|0 -0.8 0 6 48 48|M 46.66 23.2 L 72.21 42.45 L 64.37 62.84 C 50.37 59.81 35.55 71.17 25.13 78.35 C 29.16 66.36 36 48.97 29.23 36.36 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 47.85 26.6 L 58.23 34.42 L 28.14 74.35 C 37.98 57.98 35.8 47.57 33.02 37.97 Z",
                "-1|6|4|0 -0.8 0 6 48 48|M 46.46 21.8 L 73.61 42.26",
                "-1|0|2.2|0 -0.8 0 6 48 48|M 47.4 48.8 L 26.33 76.75",
                "0|5|1.1|0 -0.8 0 6 48 48|M 51.99 51.01 C 50.33 53.21 47.2 53.65 44.99 51.99 C 42.79 50.33 42.35 47.2 44.01 44.99 C 45.67 42.79 48.8 42.35 51.01 44.01 C 53.21 45.67 53.65 48.8 51.99 51.01 Z|1",
                "-1|5|1.5|0 -0.8 0 6 48 48|M 47.64 30.2 L 37.22 37.38 L 39.81 45.58 M 65.21 43.44 L 61.18 55.43 L 52.58 55.21",
                "-1|4|1.9|0 0 0 0 48 48|M 26 79 C 41 85 51 67 62 74 C 67 78 71 78 79 75",
                "6|-1|1|0 0 7 3.8 28 27 0.25 0.25|M 28 22.75 C 28.34 25.81 28.82 26.49 31.4 27 C 28.92 27.43 28.34 28.15 28 31.25 C 27.66 28.15 27.08 27.43 24.6 27 C 27.08 26.57 27.66 25.85 28 22.75 Z"
            ]}
        case "Azul":
            return {nombre:nombre, paleta:"061038 112F67 0C53BD 138FF8 43D9FF A6F6FF F5FFFF 5279DE A8B5FF", capas:[
                "-1|1|2.4|0 0 0 0 0 0|M 89 48 C 89 70.64 70.64 89 48 89 C 25.36 89 7 70.64 7 48 C 7 25.36 25.36 7 48 7 C 70.64 7 89 25.36 89 48 Z",
                "-1|2|0.64|0 0 0 0 0 0|M 92 48 C 92 72.3 72.3 92 48 92 C 23.7 92 4 72.3 4 48 C 4 23.7 23.7 4 48 4 C 72.3 4 92 23.7 92 48 Z",
                "-1|1|0.8|0 0 0 0 0 0|M 83.6 48 C 83.6 67.66 67.66 83.6 48 83.6 C 28.34 83.6 12.4 67.66 12.4 48 C 12.4 28.34 28.34 12.4 48 12.4 C 67.66 12.4 83.6 28.34 83.6 48 Z",
                "-1|2|4|0 0 0 17 48 48 0 0 1|M 9.99 32.64 C 15.76 18.35 29.07 8.5 44.43 7.16 C 59.79 5.81 74.6 13.2 82.77 26.27",
                "-1|3|3|0 0 0 17 48 48 0 0 1|M 23.33 15.26 C 32.51 8.34 44.17 5.59 55.47 7.69 C 66.77 9.78 76.68 16.52 82.77 26.27",
                "-1|4|2.25|0 0 0 17 48 48 0 0 1|M 48.72 7.01 C 62.6 7.25 75.41 14.5 82.77 26.27",
                "-1|5|1.45|0 0 0 17 48 48 0 0 1|M 65.33 10.84 C 72.51 14.19 78.57 19.55 82.77 26.27",
                "-1|6|0.86|0 0 0 17 48 48 0 0 1|M 76.99 19.01 C 79.19 21.2 81.12 23.64 82.77 26.27",
                "3|2|0.61|0 0 0 17 48 48 0 0 1|M 86.97 26.27 C 86.97 28.59 85.09 30.47 82.77 30.47 C 80.45 30.47 78.57 28.59 78.57 26.27 C 78.57 23.95 80.45 22.07 82.77 22.07 C 85.09 22.07 86.97 23.95 86.97 26.27 Z|1",
                "5|4|0.9|0 0 0 17 48 48 0 0 1|M 85.57 26.27 C 85.57 27.82 84.32 29.07 82.77 29.07 C 81.22 29.07 79.97 27.82 79.97 26.27 C 79.97 24.73 81.22 23.47 82.77 23.47 C 84.32 23.47 85.57 24.73 85.57 26.27 Z|1",
                "6|-1|1|0 0 0 17 48 48 0 0 1|M 84.42 26.27 C 84.42 27.18 83.68 27.92 82.77 27.92 C 81.86 27.92 81.12 27.18 81.12 26.27 C 81.12 25.36 81.86 24.62 82.77 24.62 C 83.68 24.62 84.42 25.36 84.42 26.27 Z",
                "-1|3|1.16|0 0 0 26 48 48 0 0 -1|M 83.33 52.34 C 82.13 62.14 76.91 71 68.93 76.8 C 60.94 82.6 50.9 84.83 41.21 82.95",
                "-1|5|1.4|0 0 0 26 48 48 0 0 -1|M 83.33 52.34 C 82.68 57.71 80.8 62.85 77.86 67.39",
                "-1|6|0.95|0 0 0 26 48 48 0 0 -1|M 81.17 50.9 L 84.26 51.17",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 82.4 48 L 84.4 48",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 82.27 45 L 84.26 44.83",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 81.88 42.03 L 83.85 41.68",
                "5|-1|1|0 0 0 17 48 48 0 0 1|M 88.78 41.11 C 89.09 43.12 89.24 43.4 90.91 43.71 C 89.24 44.03 89.09 44.31 88.78 46.31 C 88.46 44.31 88.31 44.03 86.64 43.71 C 88.31 43.4 88.46 43.12 88.78 41.11 Z",
                "-1|2|4|0 0 0 17 48 48 0 0 1|M 86.01 63.36 C 80.24 77.65 66.93 87.5 51.57 88.84 C 36.21 90.19 21.4 82.8 13.23 69.73",
                "-1|3|3|0 0 0 17 48 48 0 0 1|M 72.67 80.74 C 63.49 87.66 51.83 90.41 40.53 88.31 C 29.23 86.22 19.32 79.48 13.23 69.73",
                "-1|4|2.25|0 0 0 17 48 48 0 0 1|M 47.28 88.99 C 33.4 88.75 20.59 81.5 13.23 69.73",
                "-1|5|1.45|0 0 0 17 48 48 0 0 1|M 30.67 85.16 C 23.49 81.81 17.43 76.45 13.23 69.73",
                "-1|6|0.86|0 0 0 17 48 48 0 0 1|M 19.01 76.99 C 16.81 74.8 14.88 72.36 13.23 69.73",
                "3|2|0.61|0 0 0 17 48 48 0 0 1|M 17.43 69.73 C 17.43 72.05 15.55 73.93 13.23 73.93 C 10.91 73.93 9.03 72.05 9.03 69.73 C 9.03 67.41 10.91 65.53 13.23 65.53 C 15.55 65.53 17.43 67.41 17.43 69.73 Z|1",
                "5|4|0.9|0 0 0 17 48 48 0 0 1|M 16.03 69.73 C 16.03 71.27 14.78 72.53 13.23 72.53 C 11.68 72.53 10.43 71.27 10.43 69.73 C 10.43 68.18 11.68 66.93 13.23 66.93 C 14.78 66.93 16.03 68.18 16.03 69.73 Z|1",
                "6|-1|1|0 0 0 17 48 48 0 0 1|M 14.88 69.73 C 14.88 70.64 14.14 71.38 13.23 71.38 C 12.32 71.38 11.58 70.64 11.58 69.73 C 11.58 68.82 12.32 68.08 13.23 68.08 C 14.14 68.08 14.88 68.82 14.88 69.73 Z",
                "-1|3|1.16|0 0 0 26 48 48 0 0 -1|M 12.67 43.66 C 13.87 33.86 19.09 25 27.07 19.2 C 35.06 13.4 45.1 11.17 54.79 13.05",
                "-1|5|1.4|0 0 0 26 48 48 0 0 -1|M 12.67 43.66 C 13.32 38.29 15.2 33.15 18.14 28.61",
                "-1|6|0.95|0 0 0 26 48 48 0 0 -1|M 14.83 45.1 L 11.74 44.83",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 13.6 48 L 11.6 48",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 13.73 51 L 11.74 51.17",
                "-1|3|0.95|0 0 0 26 48 48 0 0 -1|M 14.12 53.97 L 12.15 54.32",
                "5|-1|1|0 0 0 17 48 48 0 0 1|M 7.22 49.69 C 7.54 51.69 7.69 51.97 9.36 52.29 C 7.69 52.6 7.54 52.88 7.22 54.89 C 6.91 52.88 6.76 52.6 5.09 52.29 C 6.76 51.97 6.91 51.69 7.22 49.69 Z",
                "5|6|1.26|0.38 -0.7 -2.5 5 48 48|M 17 44 L 71 29 L 59 65 L 44 57 L 36 68 L 34 52 Z|6 5 4",
                "3|-1|1|0.38 -0.7 -2.5 5 48 48|M 34 52 L 71 29 L 44 57 L 36 68 Z",
                "1|-1|1|0.38 -0.7 -2.5 5 48 48|M 36 67 L 40 53 L 69 31 L 44 57 Z",
                "4|6|1.1|0.38 -0.7 -2.5 5 48 48|M 43 56 L 71 29 L 59 65 Z|5 4 2",
                "7|-1|1|0.38 -0.7 -2.5 5 48 48|M 43 56 L 59 58 L 59 65 Z",
                "6|-1|1|0.38 -0.7 -2.5 5 48 48|M 20 44 L 71 29 L 33 44 L 28 47 Z",
                "-1|6|1.05|0.38 -0.7 -2.5 5 48 48|M 34 52 L 71 29 M 37 62 L 40 53",
                "-1|4|1.2|0.38 -0.7 -2.5 5 48 48|M 22 56 L 29 53 M 28 61 L 32 58 M 24 64 L 26 63",
                "6|-1|1|0 0 0 3.7 52 36 0.23 0.23|M 52 33.3 C 52.32 35.38 52.49 35.68 54.21 36 C 52.49 36.32 52.32 36.62 52 38.7 C 51.68 36.62 51.51 36.32 49.79 36 C 51.51 35.68 51.68 35.38 52 33.3 Z"
            ]}
        case "Glitch":
            return {nombre:nombre, paleta:"09091F 161235 312262 5736A9 B369FF 12EBD9 B1FFFA FF247C FF98DE FFFFFF", capas:[
                "7|-1|1|1.6 0 0 2.1 48 48|M 15 13 L 37 28 L 46 25 L 59 25 L 67 28 L 87 13 L 85 49 L 90 57 L 82 72 L 61 84 L 41 84 L 18 72 L 12 58 L 17 46 Z",
                "5|-1|1|-1.45 0 0 2.1 48 48|M 9 11 L 31 26 L 40 23 L 53 23 L 61 26 L 81 11 L 79 47 L 84 55 L 76 70 L 55 82 L 35 82 L 12 70 L 6 56 L 11 44 Z",
                "1|4|1.6|0 0 0 0 0 0|M 12 12 L 34 27 L 43 24 L 56 24 L 64 27 L 84 12 L 82 48 L 87 56 L 79 71 L 58 83 L 38 83 L 15 71 L 9 57 L 14 45 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 14 16 L 35 31 L 24 43 L 15 46 Z M 82 16 L 61 31 L 72 43 L 81 46 Z",
                "7|-1|1|0 0 0 0 0 0|M 17 22 L 29 31 L 18 38 Z",
                "5|-1|1|0 0 0 0 0 0|M 79 22 L 67 31 L 78 38 Z",
                "0|3|1.4|0 0 0 0 0 0|M 14 52 L 22 42 L 74 42 L 82 52 L 79 64 L 59 75 L 38 75 L 17 65 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 28 34 L 39 28 L 52 28 L 42 37 L 51 37 L 47 41 L 33 41 Z",
                "-1|5|4.2|0 0 0 0 0 0|M 25 49 L 37 60 M 25 60 L 37 49",
                "7|-1|1|0 0 0 0 0 0|M 56 50 L 74 48 L 71 56 L 60 60 Z",
                "-1|8|1.65|0 0 0 0 0 0|M 59 52 L 70 51",
                "-1|6|1.9|0 0 0 0 0 0|M 41 65 L 45 68 L 48 65 L 52 68 L 56 65",
                "4|-1|1|0 0 0 0 0 0|M 45 61 L 51 61 L 48 64 Z",
                "-1|4|1.5|0 0 0 0 0 0|M 25 72 L 36 78 L 40 78 M 62 75 L 68 72",
                "5|-1|1|3 0 0 2.1 48 48|M 4 35 L 23 35 L 23 36.8 L 4 36.8 Z",
                "7|-1|1|-2.7 0 0 2.1 48 48|M 64 39 L 91 39 L 91 40.8 L 64 40.8 Z",
                "7|-1|1|-2.7 0 0 2.1 48 48|M 1 61 L 18 61 L 18 62.8 L 1 62.8 Z",
                "5|-1|1|3 0 0 2.1 48 48|M 66 67 L 90 67 L 90 68.8 L 66 68.8 Z",
                "5|-1|1|3 0 0 2.1 48 48|M 26 80 L 43 80 L 43 81.8 L 26 81.8 Z",
                "7|-1|1|-2.7 0 0 2.1 48 48|M 36 17 L 46 17 L 46 18.8 L 36 18.8 Z",
                "5|-1|1|3 0 0 2.1 48 48|M 46 27 L 56 27 L 56 28.8 L 46 28.8 Z",
                "4|-1|1|-2.7 0 0 2.1 48 48|M 4 45 L 9 45 L 9 46.8 L 4 46.8 Z",
                "7|-1|1|-2.7 0 0 2.1 48 48|M 72 75 L 79 75 L 79 76.8 L 72 76.8 Z",
                "6|-1|1|0 0 0 0 0 0|M 5 54 L 9 54 L 9 57 L 5 57 Z M 55 19 L 58 19 L 58 22 L 55 22 Z M 81 81 L 84 81 L 84 84 L 81 84 Z",
                "9|-1|1|0 0 0 3.7 36 49 0.23 0.23|M 36 46 C 36.36 48.31 36.54 48.64 38.46 49 C 36.54 49.36 36.36 49.69 36 52 C 35.64 49.69 35.46 49.36 33.54 49 C 35.46 48.64 35.64 48.31 36 46 Z"
            ]}
        case "Electrico":
            return {nombre:nombre, paleta:"090F27 152458 224D99 4798EF 53E6FF E4FFFF FFA31C FFE671 FFFDE4 9464FF", capas:[
                "-1|2|1.6|0 0 0 0 0 0|M 82 46 C 82 65.33 66.33 81 47 81 C 27.67 81 12 65.33 12 46 C 12 26.67 27.67 11 47 11 C 66.33 11 82 26.67 82 46 Z",
                "-1|9|1.35|0 0 0 0 0 0|M 11.37 61.86 L 9.42 56.42 L 8.29 50.75 L 8.01 44.98 L 8.59 39.23 L 10.02 33.63 L 12.25 28.29 L 15.25 23.35 L 18.95 18.91 L 23.26 15.06 L 28.09 11.89 L 33.34 9.47 L 38.89 7.85 L 44.62 7.07 L 50.4 7.15",
                "-1|4|1.8|0 0 0 0 0 0|M 76.88 20.93 L 80.39 25.86 L 83.11 31.26 L 84.95 37.03 L 85.89 43.01 L 85.88 49.06 L 84.94 55.04 L 83.08 60.8 L 80.36 66.2 L 76.83 71.12 L 72.59 75.43",
                "1|4|1.45|0 0 0 0 0 0|M 11 68 L 29 37 L 19 39 L 44 14 L 39 24 C 51 13 67 20 73 33 L 88 43 L 73 52 L 54 51 L 42 70 L 38 59 L 20 79 L 24 61 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 15 62 L 37 32 L 28 35 L 45 25 L 42 34 C 49 25 65 24 70 34 L 53 40 L 32 55 L 35 46 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 27 63 L 49 43 L 47 49 L 61 44 L 45 57 L 42 54 Z",
                "6|8|1.35|0 0 0 0 0 0|M 67 35 L 81 38 C 90 40 90 49 85 56 C 83 50 76 48 66 48 L 59 51 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 71 38 C 78 39 85 39 86 46 L 79 44 L 67 45 Z",
                "0|4|1|0 0 0 0 0 0|M 39 30 L 67 35 L 57 44 L 44 41 L 48 38 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 47 34 L 62 36 C 58 42 52 42 47 34 Z",
                "0|-1|1|0 0 0 0 0 0|M 56.65 37 C 56.65 37.91 55.91 38.65 55 38.65 C 54.09 38.65 53.35 37.91 53.35 37 C 53.35 36.09 54.09 35.35 55 35.35 C 55.91 35.35 56.65 36.09 56.65 37 Z",
                "-1|5|1.8|0 0 0 0 0 0|M 31 22 L 49 31 L 68 34 M 32 43 L 41 40 M 56 23 L 61 25",
                "-1|1|1.2|0 0 0 0 0 0|M 69 43 L 73 42",
                "6|8|1.4|0 -0.7 0 3.8 56 60 0 0.03|M 55 49 L 77 49 L 64 62 L 74 62 L 41 92 L 52 70 L 41 70 Z|1",
                "7|-1|1|0 -0.7 0 3.8 56 60 0 0.03|M 56 51 L 72 51 L 58 64 L 68 64 L 48 84 L 55 67 L 46 67 Z",
                "-1|8|1.5|0 -0.7 0 3.8 56 60 0 0.03|M 59 53 L 51 64 M 62 67 L 54 75",
                "-1|4|1.5|0 0 0 0 0 0|M 8 24 L 19 32 L 12 33 L 18 42 M 69 10 L 63 21 L 72 18 L 71 26 M 82 61 L 86 67 L 80 67 L 79 75 M 26 84 L 35 75",
                "5|-1|1|0 0 0 3.8 18 18 0.23 0.23|M 18 15 C 18.36 17.31 18.54 17.64 20.46 18 C 18.54 18.36 18.36 18.69 18 21 C 17.64 18.69 17.46 18.36 15.54 18 C 17.46 17.64 17.64 17.31 18 15 Z",
                "5|-1|1|0 0 0 4.43 48 10 0.23 0.23|M 48 7 C 48.36 9.31 48.54 9.64 50.46 10 C 48.54 10.36 48.36 10.69 48 13 C 47.64 10.69 47.46 10.36 45.54 10 C 47.46 9.64 47.64 9.31 48 7 Z",
                "5|-1|1|0 0 0 5.06 88 30 0.23 0.23|M 88 26.8 C 88.38 29.26 88.58 29.62 90.62 30 C 88.58 30.38 88.38 30.74 88 33.2 C 87.62 30.74 87.42 30.38 85.38 30 C 87.42 29.62 87.62 29.26 88 26.8 Z",
                "5|-1|1|0 0 0 5.69 32 65 0.23 0.23|M 32 62.4 C 32.31 64.4 32.47 64.69 34.13 65 C 32.47 65.31 32.31 65.6 32 67.6 C 31.69 65.6 31.53 65.31 29.87 65 C 31.53 64.69 31.69 64.4 32 62.4 Z"
            ]}
        case "Abismo":
            return {nombre:nombre, paleta:"080614 150C35 2F1863 5227AB 8852ED BB76FD F1ABFF FFF6FA 536AF3 69E7FD", capas:[
                "-1|2|0.69|0 0 0 0 0 0|M 91 48 C 91 71.75 71.75 91 48 91 C 24.25 91 5 71.75 5 48 C 5 24.25 24.25 5 48 5 C 71.75 5 91 24.25 91 48 Z",
                "-1|3|1.15|0 0 0 32 48 48 0 0 -1|M 86.53 62.02 C 82.68 72.59 74.66 81.12 64.35 85.6 C 54.04 90.08 42.33 90.13 31.98 85.74 M 7.4 42.29 C 9.19 29.55 16.86 18.38 28.12 12.14 C 39.38 5.9 52.92 5.31 64.68 10.54",
                "7|-1|1|0 0 0 3.8 15 20 0.23 0.23|M 15 17.9 C 15.25 19.52 15.38 19.75 16.72 20 C 15.38 20.25 15.25 20.48 15 22.1 C 14.75 20.48 14.62 20.25 13.28 20 C 14.62 19.75 14.75 19.52 15 17.9 Z",
                "7|-1|1|0 0 0 4.43 83 73 0.23 0.23|M 83 70 C 83.36 72.31 83.54 72.64 85.46 73 C 83.54 73.36 83.36 73.69 83 76 C 82.64 73.69 82.46 73.36 80.54 73 C 82.46 72.64 82.64 72.31 83 70 Z",
                "7|-1|1|0 0 0 5.06 22 85 0.23 0.23|M 22 83.4 C 22.19 84.63 22.29 84.81 23.31 85 C 22.29 85.19 22.19 85.37 22 86.6 C 21.81 85.37 21.71 85.19 20.69 85 C 21.71 84.81 21.81 84.63 22 83.4 Z",
                "7|-1|1|0 0 0 5.69 74 17 0.23 0.23|M 74 15.3 C 74.2 16.61 74.31 16.8 75.39 17 C 74.31 17.2 74.2 17.39 74 18.7 C 73.8 17.39 73.69 17.2 72.61 17 C 73.69 16.8 73.8 16.61 74 15.3 Z",
                "1|2|1.5|0 0 0 0 0 0|M 86 48 C 86 68.99 68.99 86 48 86 C 27.01 86 10 68.99 10 48 C 10 27.01 27.01 10 48 10 C 68.99 10 86 27.01 86 48 Z|2 1 0",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 36 48 C 21 36 28 7 58 4 C 34 14 51 35 56 36 L 41 41 Z|5 3 2 1",
                "4|-1|1|0 0 0 35 48 48 0 0 1|M 33 40 C 26 21 44 5 55 5 C 39 12 35 27 41 36 Z",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 30 34 C 28 18 44 6 56 4 C 40 10 34 18 30 34 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 38 33 C 36 28 38 21 41 18",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 34.8 19 C 34.8 19.44 34.44 19.8 34 19.8 C 33.56 19.8 33.2 19.44 33.2 19 C 33.2 18.56 33.56 18.2 34 18.2 C 34.44 18.2 34.8 18.56 34.8 19 Z",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 42 37.61 C 44.89 18.62 73.51 10.18 91.11 34.66 C 70.44 18.88 60.76 44.1 62.39 48.93 L 50.56 38.44 Z|8 3 2 1",
                "8|-1|1|0 0 0 35 48 48 0 0 1|M 47.43 31.01 C 60.38 15.45 83.24 23.04 88.74 32.56 C 74.68 22.21 59.69 26.24 54.89 35.94 Z",
                "9|-1|1|0 0 0 35 48 48 0 0 1|M 51.12 25.41 C 63.98 15.68 82.37 23.54 90.11 32.93 C 76.91 22.07 66.98 20.88 51.12 25.41 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 55.99 31.84 C 59.32 27.61 66.38 25.84 70.48 26.94",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 66.51 22.07 C 66.13 22.29 65.64 22.16 65.42 21.78 C 65.2 21.39 65.33 20.9 65.71 20.68 C 66.1 20.46 66.59 20.59 66.81 20.98 C 67.03 21.36 66.9 21.85 66.51 22.07 Z",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 54 37.61 C 71.89 30.62 93.51 51.18 81.11 78.66 C 84.44 52.88 57.76 57.1 54.39 60.93 L 57.56 45.44 Z|5 3 2 1",
                "4|-1|1|0 0 0 35 48 48 0 0 1|M 62.43 39.01 C 82.38 42.45 87.24 66.04 81.74 75.56 C 83.68 58.21 72.69 47.24 61.89 47.94 Z",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 69.12 39.41 C 83.98 45.68 86.37 65.54 82.11 76.93 C 84.91 60.07 80.98 50.88 69.12 39.41 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 65.99 46.84 C 71.32 47.61 76.38 52.84 77.48 56.94",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 79.71 51.07 C 79.33 50.85 79.2 50.36 79.42 49.98 C 79.64 49.59 80.13 49.46 80.51 49.68 C 80.9 49.9 81.03 50.39 80.81 50.78 C 80.59 51.16 80.1 51.29 79.71 51.07 Z",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 60 48 C 75 60 68 89 38 92 C 62 82 45 61 40 60 L 55 55 Z|8 3 2 1",
                "8|-1|1|0 0 0 35 48 48 0 0 1|M 63 56 C 70 75 52 91 41 91 C 57 84 61 69 55 60 Z",
                "9|-1|1|0 0 0 35 48 48 0 0 1|M 66 62 C 68 78 52 90 40 92 C 56 86 62 78 66 62 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 58 63 C 60 68 58 75 55 78",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 61.2 77 C 61.2 76.56 61.56 76.2 62 76.2 C 62.44 76.2 62.8 76.56 62.8 77 C 62.8 77.44 62.44 77.8 62 77.8 C 61.56 77.8 61.2 77.44 61.2 77 Z",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 54 58.39 C 51.11 77.38 22.49 85.82 4.89 61.34 C 25.56 77.12 35.24 51.9 33.61 47.07 L 45.44 57.56 Z|5 3 2 1",
                "4|-1|1|0 0 0 35 48 48 0 0 1|M 48.57 64.99 C 35.62 80.55 12.76 72.96 7.26 63.44 C 21.32 73.79 36.31 69.76 41.11 60.06 Z",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 44.88 70.59 C 32.02 80.32 13.63 72.46 5.89 63.07 C 19.09 73.93 29.02 75.12 44.88 70.59 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 40.01 64.16 C 36.68 68.39 29.62 70.16 25.52 69.06",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 29.49 73.93 C 29.87 73.71 30.36 73.84 30.58 74.22 C 30.8 74.61 30.67 75.1 30.29 75.32 C 29.9 75.54 29.41 75.41 29.19 75.02 C 28.97 74.64 29.1 74.15 29.49 73.93 Z",
                "3|4|0.72|0 0 0 35 48 48 0 0 1|M 42 58.39 C 24.11 65.38 2.49 44.82 14.89 17.34 C 11.56 43.12 38.24 38.9 41.61 35.07 L 38.44 50.56 Z|8 3 2 1",
                "8|-1|1|0 0 0 35 48 48 0 0 1|M 33.57 56.99 C 13.62 53.55 8.76 29.96 14.26 20.44 C 12.32 37.79 23.31 48.76 34.11 48.06 Z",
                "9|-1|1|0 0 0 35 48 48 0 0 1|M 26.88 56.59 C 12.02 50.32 9.63 30.46 13.89 19.07 C 11.09 35.93 15.02 45.12 26.88 56.59 Z",
                "-1|5|0.8|0 0 0 35 48 48 0 0 1|M 30.01 49.16 C 24.68 48.39 19.62 43.16 18.52 39.06",
                "6|-1|1|0 0 0 35 48 48 0 0 1|M 16.29 44.93 C 16.67 45.15 16.8 45.64 16.58 46.02 C 16.36 46.41 15.87 46.54 15.49 46.32 C 15.1 46.1 14.97 45.61 15.19 45.22 C 15.41 44.84 15.9 44.71 16.29 44.93 Z",
                "1|3|1|0 0 0 0 0 0|M 70 48 C 70 60.15 60.15 70 48 70 C 35.85 70 26 60.15 26 48 C 26 35.85 35.85 26 48 26 C 60.15 26 70 35.85 70 48 Z|1",
                "-1|4|2.3|0 0 0 0 0 0|M 67.5 48 C 67.5 58.77 58.77 67.5 48 67.5 C 37.23 67.5 28.5 58.77 28.5 48 C 28.5 37.23 37.23 28.5 48 28.5 C 58.77 28.5 67.5 37.23 67.5 48 Z",
                "-1|6|1.72|0 0 0 0 0 0|M 65.2 48 C 65.2 57.5 57.5 65.2 48 65.2 C 38.5 65.2 30.8 57.5 30.8 48 C 30.8 38.5 38.5 30.8 48 30.8 C 57.5 30.8 65.2 38.5 65.2 48 Z",
                "0|-1|1|0 0 0 0 0 0|M 64.3 48 C 64.3 57 57 64.3 48 64.3 C 39 64.3 31.7 57 31.7 48 C 31.7 39 39 31.7 48 31.7 C 57 31.7 64.3 39 64.3 48 Z",
                "-1|7|1.3|0 0 0 13 48 48 0 0 -1|M 64.04 54.48 C 61.99 59.57 57.64 63.38 52.33 64.75 C 47.02 66.12 41.38 64.9 37.11 61.44",
                "-1|9|1.1|0 0 0 13 48 48 0 0 -1|M 27.12 50.2 C 26.23 41.75 30.52 33.6 37.98 29.54 C 45.44 25.49 54.61 26.33 61.22 31.68",
                "-1|5|0.92|0 0 0 13 48 48 0 0 -1|M 37.76 57.55 C 34.14 53.67 33.03 48.07 34.89 43.1 C 36.75 38.12 41.26 34.63 46.54 34.08",
                "7|-1|1|0 0 0 13 48 48 0 0 -1|M 39 58.6 C 39.53 61.99 39.79 62.47 42.61 63 C 39.79 63.53 39.53 64.01 39 67.4 C 38.47 64.01 38.21 63.53 35.39 63 C 38.21 62.47 38.47 61.99 39 58.6 Z",
                "7|-1|1|0 0 0 13 48 48 0 0 -1|M 37 27.1 C 37.35 29.33 37.52 29.65 39.38 30 C 37.52 30.35 37.35 30.67 37 32.9 C 36.65 30.67 36.48 30.35 34.62 30 C 36.48 29.65 36.65 29.33 37 27.1 Z"
            ]}
        case "Vino":
            return {nombre:nombre, paleta:"260E23 49122C 7E1945 B63760 EA6380 FFB5AE FFE6BB A58242 E5C86A 703650", capas:[
                "-1|7|4.2|0 0 0 0 0 0|M 47 40 C 47 27 54 22 62 14 L 74 9 M 58 19 C 45 14 37 13 25 22",
                "-1|8|1.1|0 0 0 0 0 0|M 48 33 L 57 21 L 71 10",
                "-1|8|1.55|0 0 0 0 0 0|M 56 23 C 70 11 85 18 82 28 C 79 37 68 30 74 26 C 76 25 78 26 77 28",
                "7|8|1.4|0.5 0 2 6 55 23|M 52 27 L 37 11 L 33 18 L 19 11 L 22 21 L 6 23 L 13 32 L 8 40 L 21 40 L 17 49 L 31 44 L 37 48 L 41 35 Z|1",
                "-1|6|1.12|0.5 0 2 6 55 23|M 50 27 L 15 34 M 37 30 L 27 22 M 28 31 L 22 27 M 31 32 L 26 40 M 40 29 L 36 37",
                "7|8|1.3|0.5 0 2 6 55 23|M 54 31 L 70 23 L 68 32 L 87 36 L 80 41 L 91 51 L 73 50 L 69 59 L 60 45 Z|1",
                "-1|8|1.15|0.5 0 2 6 55 23|M 58 33 L 81 45 M 67 39 L 68 34 M 73 42 L 71 47",
                "2|0|1.6|0 0 0 0 0 0|M 55 80 C 55 85.25 50.97 89.5 46 89.5 C 41.03 89.5 37 85.25 37 80 C 37 74.75 41.03 70.5 46 70.5 C 50.97 70.5 55 74.75 55 80 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 38 80 C 38 70 52 68 54 78 C 49 74 43 75 38 80 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 40.7 77.18 L 41.21 76.39 L 41.83 75.68 L 42.56 75.09 L 43.37 74.61 L 44.25 74.26",
                "6|-1|1|0 0 0 0 0 0|M 45.05 74.2 C 45.05 74.78 44.58 75.25 44 75.25 C 43.42 75.25 42.95 74.78 42.95 74.2 C 42.95 73.62 43.42 73.15 44 73.15 C 44.58 73.15 45.05 73.62 45.05 74.2 Z",
                "3|0|1.6|0 0 0 0 0 0|M 49 67 C 49 72.8 44.52 77.5 39 77.5 C 33.48 77.5 29 72.8 29 67 C 29 61.2 33.48 56.5 39 56.5 C 44.52 56.5 49 61.2 49 67 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 31 67 C 31 57 45 55 47 65 C 42 61 36 62 31 67 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 32.82 63.71 L 33.41 62.79 L 34.14 61.96 L 34.98 61.27 L 35.93 60.71 L 36.95 60.31",
                "6|-1|1|0 0 0 0 0 0|M 38.05 61.2 C 38.05 61.78 37.58 62.25 37 62.25 C 36.42 62.25 35.95 61.78 35.95 61.2 C 35.95 60.62 36.42 60.15 37 60.15 C 37.58 60.15 38.05 60.62 38.05 61.2 Z",
                "2|0|1.6|0 0 0 0 0 0|M 66 67 C 66 72.8 61.52 77.5 56 77.5 C 50.48 77.5 46 72.8 46 67 C 46 61.2 50.48 56.5 56 56.5 C 61.52 56.5 66 61.2 66 67 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 48 67 C 48 57 62 55 64 65 C 59 61 53 62 48 67 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 49.82 63.71 L 50.41 62.79 L 51.14 61.96 L 51.98 61.27 L 52.93 60.71 L 53.95 60.31",
                "6|-1|1|0 0 0 0 0 0|M 55.05 61.2 C 55.05 61.78 54.58 62.25 54 62.25 C 53.42 62.25 52.95 61.78 52.95 61.2 C 52.95 60.62 53.42 60.15 54 60.15 C 54.58 60.15 55.05 60.62 55.05 61.2 Z",
                "2|0|1.6|0 0 0 0 0 0|M 41 54 C 41 59.8 36.52 64.5 31 64.5 C 25.48 64.5 21 59.8 21 54 C 21 48.2 25.48 43.5 31 43.5 C 36.52 43.5 41 48.2 41 54 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 23 54 C 23 44 37 42 39 52 C 34 48 28 49 23 54 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 24.82 50.71 L 25.41 49.79 L 26.14 48.96 L 26.98 48.27 L 27.93 47.71 L 28.95 47.31",
                "6|-1|1|0 0 0 0 0 0|M 30.05 48.2 C 30.05 48.78 29.58 49.25 29 49.25 C 28.42 49.25 27.95 48.78 27.95 48.2 C 27.95 47.62 28.42 47.15 29 47.15 C 29.58 47.15 30.05 47.62 30.05 48.2 Z",
                "3|0|1.6|0 0 0 0 0 0|M 58 51 C 58 56.8 53.52 61.5 48 61.5 C 42.48 61.5 38 56.8 38 51 C 38 45.2 42.48 40.5 48 40.5 C 53.52 40.5 58 45.2 58 51 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 40 51 C 40 41 54 39 56 49 C 51 45 45 46 40 51 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 41.82 47.71 L 42.41 46.79 L 43.14 45.96 L 43.98 45.27 L 44.93 44.71 L 45.95 44.31",
                "6|-1|1|0 0 0 0 0 0|M 47.05 45.2 C 47.05 45.78 46.58 46.25 46 46.25 C 45.42 46.25 44.95 45.78 44.95 45.2 C 44.95 44.62 45.42 44.15 46 44.15 C 46.58 44.15 47.05 44.62 47.05 45.2 Z",
                "3|0|1.6|0 0 0 0 0 0|M 75 52 C 75 57.8 70.52 62.5 65 62.5 C 59.48 62.5 55 57.8 55 52 C 55 46.2 59.48 41.5 65 41.5 C 70.52 41.5 75 46.2 75 52 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 57 52 C 57 42 71 40 73 50 C 68 46 62 47 57 52 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 58.82 48.71 L 59.41 47.79 L 60.14 46.96 L 60.98 46.27 L 61.93 45.71 L 62.95 45.31",
                "6|-1|1|0 0 0 0 0 0|M 64.05 46.2 C 64.05 46.78 63.58 47.25 63 47.25 C 62.42 47.25 61.95 46.78 61.95 46.2 C 61.95 45.62 62.42 45.15 63 45.15 C 63.58 45.15 64.05 45.62 64.05 46.2 Z",
                "3|0|1.6|0 0 0 0 0 0|M 47 39 C 47 44.8 42.52 49.5 37 49.5 C 31.48 49.5 27 44.8 27 39 C 27 33.2 31.48 28.5 37 28.5 C 42.52 28.5 47 33.2 47 39 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 29 39 C 29 29 43 27 45 37 C 40 33 34 34 29 39 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 30.82 35.71 L 31.41 34.79 L 32.14 33.96 L 32.98 33.27 L 33.93 32.71 L 34.95 32.31",
                "6|-1|1|0 0 0 0 0 0|M 36.05 33.2 C 36.05 33.78 35.58 34.25 35 34.25 C 34.42 34.25 33.95 33.78 33.95 33.2 C 33.95 32.62 34.42 32.15 35 32.15 C 35.58 32.15 36.05 32.62 36.05 33.2 Z",
                "2|0|1.6|0 0 0 0 0 0|M 65 38 C 65 43.8 60.52 48.5 55 48.5 C 49.48 48.5 45 43.8 45 38 C 45 32.2 49.48 27.5 55 27.5 C 60.52 27.5 65 32.2 65 38 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 47 38 C 47 28 61 26 63 36 C 58 32 52 33 47 38 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 48.82 34.71 L 49.41 33.79 L 50.14 32.96 L 50.98 32.27 L 51.93 31.71 L 52.95 31.31",
                "6|-1|1|0 0 0 0 0 0|M 54.05 32.2 C 54.05 32.78 53.58 33.25 53 33.25 C 52.42 33.25 51.95 32.78 51.95 32.2 C 51.95 31.62 52.42 31.15 53 31.15 C 53.58 31.15 54.05 31.62 54.05 32.2 Z",
                "3|0|1.6|0 0 0 0 0 0|M 56.5 59 C 56.5 64.52 52.25 69 47 69 C 41.75 69 37.5 64.52 37.5 59 C 37.5 53.48 41.75 49 47 49 C 52.25 49 56.5 53.48 56.5 59 Z|1",
                "9|-1|1|0 0 0 0 0 0|M 39 59 C 39 49 53 47 55 57 C 50 53 44 54 39 59 Z",
                "-1|5|1.5|0 0 0 0 0 0|M 41.26 55.95 L 41.81 55.09 L 42.48 54.32 L 43.27 53.68 L 44.15 53.16 L 45.1 52.78",
                "6|-1|1|0 0 0 0 0 0|M 46.05 53.2 C 46.05 53.78 45.58 54.25 45 54.25 C 44.42 54.25 43.95 53.78 43.95 53.2 C 43.95 52.62 44.42 52.15 45 52.15 C 45.58 52.15 46.05 52.62 46.05 53.2 Z",
                "6|-1|1|0 0 0 3.8 24 62 0.23 0.23|M 24 58.7 C 24.4 61.24 24.59 61.6 26.71 62 C 24.59 62.4 24.4 62.76 24 65.3 C 23.6 62.76 23.41 62.4 21.29 62 C 23.41 61.6 23.6 61.24 24 58.7 Z",
                "6|-1|1|0 0 0 4.43 73 65 0.23 0.23|M 73 61.2 C 73.46 64.13 73.68 64.54 76.12 65 C 73.68 65.46 73.46 65.87 73 68.8 C 72.54 65.87 72.32 65.46 69.88 65 C 72.32 64.54 72.54 64.13 73 61.2 Z",
                "6|-1|1|0 0 0 5.06 43 24 0.23 0.23|M 43 21.6 C 43.29 23.45 43.43 23.71 44.97 24 C 43.43 24.29 43.29 24.55 43 26.4 C 42.71 24.55 42.57 24.29 41.03 24 C 42.57 23.71 42.71 23.45 43 21.6 Z"
            ]}
        case "⚡ V O I D ⚡":
            return {nombre:nombre, paleta:"020102 290508 56070E 961422 DA2130 FF5141 FF9476 FFE0BD", capas:[
                "1|-1|1|0 0 0 5.6 48 48 0.025 0.025|M 81 48 C 81 66.23 66.23 81 48 81 C 29.77 81 15 66.23 15 48 C 15 29.77 29.77 15 48 15 C 66.23 15 81 29.77 81 48 Z|1",
                "2|3|0.9|0 0 0 5.6 48 48 0.025 0.025|M 77 48 C 77 64.02 64.02 77 48 77 C 31.98 77 19 64.02 19 48 C 19 31.98 31.98 19 48 19 C 64.02 19 77 31.98 77 48 Z|1",
                "4|5|1.2|0 0 0 5.6 48 48 0.025 0.025|M 73.8 48 C 73.8 62.25 62.25 73.8 48 73.8 C 33.75 73.8 22.2 62.25 22.2 48 C 22.2 33.75 33.75 22.2 48 22.2 C 62.25 22.2 73.8 33.75 73.8 48 Z|1",
                "0|6|0.95|0 0 0 5.6 48 48 0.025 0.025|M 71.5 48 C 71.5 60.98 60.98 71.5 48 71.5 C 35.02 71.5 24.5 60.98 24.5 48 C 24.5 35.02 35.02 24.5 48 24.5 C 60.98 24.5 71.5 35.02 71.5 48 Z",
                "-1|6|1.15|0 0 0 5.6 48 48 0.025 0.025|M 24 47 C 25 21 58 12 70 40 M 41 71 C 55 77 71 64 72 49",
                "3|2|0.8|0 0 3.5 7.8 48 48|M 4 69 C 7 61 17 53 25 49 L 26 53 C 10 65 10 68 33 60 C 60 51 90 28 86 25 L 70 30 L 69 28 C 81 22 91 19 92 25 C 93 37 20 85 4 74 Z|1",
                "4|-1|1|0 0 3.5 7.8 48 48|M 5 70 C 19 79 85 35 91 24 C 87 41 19 82 5 74 Z|1",
                "-1|6|1.65|0 0 3.5 7.8 48 48|M 8 69 C 26 70 78 38 88 27",
                "-1|7|1|0 0 3.5 7.8 48 48|M 24 65 C 37 60 62 47 73 38",
                "-1|4|0.95|0 0 3.5 7.8 48 48|M 12 53 L 18 48 M 70 65 L 86 53 M 76 65 L 82 60 M 12 80 L 24 78",
                "5|-1|1|0 0 6 6 48 48|M 15 29 L 24 19 L 22 26 Z M 71 76 L 80 71 L 74 79 Z M 38 9 L 46 7 L 43 10 Z"
            ]}
        case "♪ Spotify":
            return {nombre:nombre, paleta:"0A1816 15362E 225342 209C60 35DF80 B4FADB E7FFF3", capas:[
                "1|3|1.2|0 -1 1.8 5 48 48|M 13 16 L 82 11 L 87 78 L 17 85 Z|1",
                "0|4|1.5|0 -1 1.8 5 48 48|M 79 46 C 79 63.12 65.12 77 48 77 C 30.88 77 17 63.12 17 46 C 17 28.88 30.88 15 48 15 C 65.12 15 79 28.88 79 46 Z|1",
                "-1|2|0.8|0 -1 1.8 5 48 48|M 66 46 C 66 55.94 57.94 64 48 64 C 38.06 64 30 55.94 30 46 C 30 36.06 38.06 28 48 28 C 57.94 28 66 36.06 66 46 Z",
                "-1|2|0.8|0 -1 1.8 5 48 48|M 69 46 C 69 57.6 59.6 67 48 67 C 36.4 67 27 57.6 27 46 C 27 34.4 36.4 25 48 25 C 59.6 25 69 34.4 69 46 Z",
                "-1|2|0.8|0 -1 1.8 5 48 48|M 72 46 C 72 59.25 61.25 70 48 70 C 34.75 70 24 59.25 24 46 C 24 32.75 34.75 22 48 22 C 61.25 22 72 32.75 72 46 Z",
                "-1|2|0.8|0 -1 1.8 5 48 48|M 75 46 C 75 60.91 62.91 73 48 73 C 33.09 73 21 60.91 21 46 C 21 31.09 33.09 19 48 19 C 62.91 19 75 31.09 75 46 Z",
                "4|5|1|0 -1 1.8 5 48 48|M 61 46 C 61 53.18 55.18 59 48 59 C 40.82 59 35 53.18 35 46 C 35 38.82 40.82 33 48 33 C 55.18 33 61 38.82 61 46 Z|1",
                "0|5|1|0 -1 1.8 5 48 48|M 51 46 C 51 47.66 49.66 49 48 49 C 46.34 49 45 47.66 45 46 C 45 44.34 46.34 43 48 43 C 49.66 43 51 44.34 51 46 Z|1",
                "-1|6|1.25|0 -1 13 5.3 48 46|M 23 40 C 24 29 33 22 42 21 M 68 61 C 71 58 73 54 74 48",
                "3|4|1|0 -1 1.8 5 48 48|M 13 49 L 87 62 L 87 80 L 16 86 Z|1",
                "-1|6|2.8|0 0 0 1.2 22 70 0 0.2|M 22 66 L 22 74",
                "-1|5|2.8|0 0 0 1.31 28 70 0 0.2|M 28 62 L 28 78",
                "-1|5|2.8|0 0 0 1.42 34 70 0 0.2|M 34 64 L 34 76",
                "-1|6|2.8|0 0 0 1.53 40 70 0 0.2|M 40 60 L 40 80",
                "-1|5|2.8|0 0 0 1.64 46 70 0 0.2|M 46 63 L 46 77",
                "-1|5|2.8|0 0 0 1.75 52 70 0 0.2|M 52 65 L 52 75",
                "-1|6|2.8|0 0 0 1.8599999999999999 58 70 0 0.2|M 58 66 L 58 74",
                "-1|5|2.8|0 0 0 1.97 64 70 0 0.2|M 64 63 L 64 77",
                "-1|5|2.8|0 0 0 2.08 70 70 0 0.2|M 70 67 L 70 73",
                "-1|6|2.8|0 0 0 2.19 76 70 0 0.2|M 76 66 L 76 74",
                "-1|4|2.6|0 -1.1 2 4 71 30|M 65 38 L 65 24 L 76 21 L 76 34",
                "4|-1|1|0 -1.1 2 4 71 30|M 66 38 C 66 39.66 64.21 41 62 41 C 59.79 41 58 39.66 58 38 C 58 36.34 59.79 35 62 35 C 64.21 35 66 36.34 66 38 Z M 77 34 C 77 35.66 75.21 37 73 37 C 70.79 37 69 35.66 69 34 C 69 32.34 70.79 31 73 31 C 75.21 31 77 32.34 77 34 Z"
            ]}
        case "☆ Sky":
            return {nombre:nombre, paleta:"163955 286999 39A4D7 93E2FA FFF9E8 FFBB52 D87834", capas:[
                "-1|0|1.9|0 -1.7 -1.7 6 48 48|M 35 58 L 42 73 M 61 58 L 54 73",
                "2|0|1.7|0 -1.7 -1.7 6 48 48|M 48 9 C 16 9 10 39 36 61 L 60 61 C 86 39 80 9 48 9 Z|1",
                "4|1|1.3|0 -1.7 -1.7 6 48 48|M 48 9 C 27 9 24 40 40 61 L 56 61 C 72 40 69 9 48 9 Z|1",
                "5|6|1.25|0 -1.7 -1.7 6 48 48|M 48 10 C 40 12 38 38 45 60 L 51 60 C 58 38 56 12 48 10 Z|1",
                "-1|0|1.5|0 -1.7 -1.7 6 48 48|M 23 43 C 29 47 34 47 37 40 C 42 47 54 47 59 40 C 62 47 67 47 73 43",
                "-1|3|2.4|0 -1.7 -1.7 6 48 48|M 26 29 C 27 23 30 20 34 17",
                "-1|0|4|0 -1.7 -1.7 6 48 48|M 37 61 L 59 61",
                "6|0|1.6|0 -1.7 -1.7 6 48 48|M 39 70 L 57 70 L 55 81 L 41 81 Z|1",
                "-1|5|2|0 -1.7 -1.7 6 48 48|M 41 73 L 55 73 M 46 77 L 51 77",
                "4|1|1.25|2 0 0 5.73 22 59|M 6.67 61.92 C 5.21 58.27 8.13 54.62 11.78 55.35 C 13.24 48.05 25.65 48.05 27.11 54.62 C 32.22 52.43 35.14 55.35 34.41 59 C 38.06 58.27 39.52 62.65 35.87 63.38 L 9.59 63.38 C 7.4 63.38 6.67 62.65 6.67 61.92 Z|1",
                "4|1|1.25|2 0 0 5.72 74 68|M 58.88 70.88 C 57.44 67.28 60.32 63.68 63.92 64.4 C 65.36 57.2 77.6 57.2 79.04 63.68 C 84.08 61.52 86.96 64.4 86.24 68 C 89.84 67.28 91.28 71.6 87.68 72.32 L 61.76 72.32 C 59.6 72.32 58.88 71.6 58.88 70.88 Z|1",
                "4|1|1.25|2 0 0 5.44 78 23|M 68.76 24.76 C 67.88 22.56 69.64 20.36 71.84 20.8 C 72.72 16.4 80.2 16.4 81.08 20.36 C 84.16 19.04 85.92 20.8 85.48 23 C 87.68 22.56 88.56 25.2 86.36 25.64 L 70.52 25.64 C 69.2 25.64 68.76 25.2 68.76 24.76 Z|1",
                "6|-1|1|0 0 7 3.8 17 26 0.25 0.25|M 17 22.25 C 17.3 24.95 17.72 25.55 20 26 C 17.81 26.38 17.3 27.01 17 29.75 C 16.7 27.01 16.19 26.38 14 26 C 16.19 25.63 16.7 24.99 17 22.25 Z",
                "5|-1|1|0 0 7 3.8 66 79 0.25 0.25|M 66 75.88 C 66.25 78.13 66.6 78.63 68.5 79 C 66.67 79.31 66.25 79.84 66 82.13 C 65.75 79.84 65.33 79.31 63.5 79 C 65.33 78.69 65.75 78.16 66 75.88 Z"
            ]}
        case "✦ N I K A ✦":
            return {nombre:nombre, paleta:"5B1726 A42C25 DD4930 FA8523 FFC734 FFE981 FFF8BB FFFFF7 BBA4D7 E1D7F9", capas:[
                "3|1|1.3|0 0 0 40 48 44 0 0 1|M 38.32 18.87 C 36.28 9.03 46.44 9.98 47.8 3.8 C 55.28 8.04 49.52 10.66 53.24 17.31 L 45.7 22.12 Z M 54.94 17.98 C 59.07 8.82 66.73 15.56 71.46 11.36 C 75.03 19.19 68.83 17.92 67.93 25.48 L 59 24.95 Z M 68.91 27.03 C 77.63 22.05 79.87 32 86.17 31.38 C 84.45 39.81 80.18 35.15 75.01 40.73 L 68.1 35.05 Z M 74.89 42.56 C 84.88 43.66 80.84 53.03 86.29 56.23 C 79.95 62.04 79.24 55.75 71.77 57.23 L 69.52 48.57 Z M 70.6 58.64 C 78.03 65.4 69.26 70.61 71.79 76.4 C 63.24 77.37 66.37 71.87 59.45 68.67 L 62.72 60.35 Z M 57.68 69.13 C 59.72 78.97 49.56 78.02 48.2 84.2 C 40.72 79.96 46.48 77.34 42.76 70.69 L 50.3 65.88 Z M 41.06 70.02 C 36.93 79.18 29.27 72.44 24.54 76.64 C 20.97 68.81 27.17 70.08 28.07 62.52 L 37 63.05 Z M 27.09 60.97 C 18.37 65.95 16.13 56 9.83 56.62 C 11.55 48.19 15.82 52.85 20.99 47.27 L 27.9 52.95 Z M 21.11 45.44 C 11.12 44.34 15.16 34.97 9.71 31.77 C 16.05 25.96 16.76 32.25 24.23 30.77 L 26.48 39.43 Z M 25.4 29.36 C 17.97 22.6 26.74 17.39 24.21 11.6 C 32.76 10.63 29.63 16.13 36.55 19.33 L 33.28 27.65 Z|4 3 2 3 4",
                "5|-1|1|0 0 0 40 48 44 0 0 1|M 42.19 17.46 C 38.58 11.81 48.42 9.77 48.01 5.79 C 53.5 10.24 46.64 11.97 49.16 16.73 Z M 58.9 19.12 C 59.3 12.42 68.46 16.56 70.46 13.09 C 72.29 19.92 65.73 17.29 64.96 22.62 Z M 71.45 30.28 C 75.71 25.1 80.69 33.83 84.34 32.2 C 81.81 38.8 78.05 32.81 74.29 36.67 Z M 75.03 46.68 C 81.53 44.99 80.43 54.98 84.34 55.81 C 78.41 59.66 78.88 52.61 73.58 53.53 Z M 68.3 62.06 C 74.54 64.51 67.78 71.94 70.45 74.92 C 63.39 74.55 67.93 69.12 63.09 66.74 Z M 53.81 70.54 C 57.42 76.19 47.58 78.23 47.99 82.21 C 42.5 77.76 49.36 76.03 46.84 71.27 Z M 37.1 68.88 C 36.7 75.58 27.54 71.44 25.54 74.91 C 23.71 68.08 30.27 70.71 31.04 65.38 Z M 24.55 57.72 C 20.29 62.9 15.31 54.17 11.66 55.8 C 14.19 49.2 17.95 55.19 21.71 51.33 Z M 20.97 41.32 C 14.47 43.01 15.57 33.02 11.66 32.19 C 17.59 28.34 17.12 35.39 22.42 34.47 Z M 27.7 25.94 C 21.46 23.49 28.22 16.06 25.55 13.08 C 32.61 13.45 28.07 18.88 32.91 21.26 Z",
                "4|0|1.6|0 0 0 0 0 0|M 76 44 C 76 59.46 63.46 72 48 72 C 32.54 72 20 59.46 20 44 C 20 28.54 32.54 16 48 16 C 63.46 16 76 28.54 76 44 Z|6 4 3",
                "4|6|1.7|0 0 0 0 0 0|M 72.6 44 C 72.6 57.59 61.59 68.6 48 68.6 C 34.41 68.6 23.4 57.59 23.4 44 C 23.4 30.41 34.41 19.4 48 19.4 C 61.59 19.4 72.6 30.41 72.6 44 Z|5 4 3",
                "-1|6|1.55|0 0 0 0 0 0|M 28.21 35.6 C 30.01 31.36 33.12 27.81 37.09 25.47 C 41.06 23.14 45.67 22.14 50.25 22.62",
                "3|-1|1|0 0 0 0 0 0|M 35.3 46 C 35.3 47.1 33.6 48 31.5 48 C 29.4 48 27.7 47.1 27.7 46 C 27.7 44.9 29.4 44 31.5 44 C 33.6 44 35.3 44.9 35.3 46 Z M 60.7 46 C 60.7 47.1 62.4 48 64.5 48 C 66.6 48 68.3 47.1 68.3 46 C 68.3 44.9 66.6 44 64.5 44 C 62.4 44 60.7 44.9 60.7 46 Z",
                "-1|0|3.1|0 0 0 0 0 0|M 31 40 C 34 32 40 33 43 40 M 65 40 C 62 32 56 33 53 40",
                "-1|1|1.25|0 0 0 0 0 0|M 31 34 L 34 32 M 65 34 L 62 32",
                "1|0|1.35|0 0 0 0 0 0|M 28 46 C 34 50 62 50 68 46 C 64 70 33 70 28 46 Z|0 1 2",
                "7|-1|1|0 0 0 0 0 0|M 30 48 C 37 52 59 52 66 48 C 63 57 33 57 30 48 Z",
                "6|-1|1|0 0 0 0 0 0|M 36 58 C 43 60 53 60 60 58 C 54 65 42 65 36 58 Z",
                "7|0|1.25|0.45 -1.15 0 5.5 48 73|M 47 75 C 37 62 35 73 27 61 C 22 53 6 55 6 68 C 6 79 15 79 19 75 C 25 88 38 86 47 75 Z M 49 75 C 59 62 61 73 69 61 C 74 53 90 55 90 68 C 90 79 81 79 77 75 C 71 88 58 86 49 75 Z|7 7 9 8",
                "-1|8|1.6|0.45 -1.15 0 5.5 48 73|M 41 74 C 27 71 29 82 18 73 C 12 66 25 62 23 71 M 10 72 C 5 60 23 56 26 67 M 55 74 C 69 71 67 82 78 73 C 84 66 71 62 73 71 M 86 72 C 91 60 73 56 70 67",
                "7|-1|1|0.45 -1.15 0 5.5 48 73|M 10 65 C 14 57 22 58 26 65 C 18 62 15 62 10 69 Z M 86 65 C 82 57 74 58 70 65 C 78 62 81 62 86 69 Z",
                "-1|1|1.3|0 0 0 0 0 0|M 14 80 C 22 89 33 82 38 90 M 82 80 C 74 89 63 82 58 90",
                "2|-1|1|0 0 0 3.8 9 22 0.23 0.23|M 9 18.4 C 9.43 21.17 9.65 21.57 11.95 22 C 9.65 22.43 9.43 22.83 9 25.6 C 8.57 22.83 8.35 22.43 6.05 22 C 8.35 21.57 8.57 21.17 9 18.4 Z",
                "2|-1|1|0 0 0 4.43 86 27 0.23 0.23|M 86 24 C 86.36 26.31 86.54 26.64 88.46 27 C 86.54 27.36 86.36 27.69 86 30 C 85.64 27.69 85.46 27.36 83.54 27 C 85.46 26.64 85.64 26.31 86 24 Z",
                "2|-1|1|0 0 0 5.06 48 86 0.23 0.23|M 48 82.55 C 48.41 85.21 48.62 85.59 50.83 86 C 48.62 86.41 48.41 86.79 48 89.45 C 47.59 86.79 47.38 86.41 45.17 86 C 47.38 85.59 47.59 85.21 48 82.55 Z"
            ]}
        case "◓ Pokémon":
            return {nombre:nombre, paleta:"231D3D 47385F 806488 B4552C EE9F42 FFD779 FFF3C4 FFFFF1 E3373D 137A79 5CD3BE 8EE2F3", capas:[
                "3|0|1.65|0 0 0 0 0 0|M 5 24 L 39 16 L 48 21 L 57 16 L 91 24 L 90 81 L 59 76 L 48 82 L 37 76 L 6 81 Z|8 3 1",
                "5|0|1|0 0 0 0 0 0|M 9 22 L 37 15 L 48 21 L 48 78 L 35 72 L 9 76 Z M 87 22 L 59 15 L 48 21 L 48 78 L 61 72 L 87 76 Z",
                "6|1|1.2|0 0 0 0 0 0|M 10 19 C 21 19 34 9 48 20 L 48 74 C 34 63 23 73 10 72 Z M 86 19 C 75 19 62 9 48 20 L 48 74 C 62 63 73 73 86 72 Z|7 6 5",
                "6|-1|1|0 0 0 0 0 0|M 50 21 C 62 12 70 19 86 19 L 86 67 C 70 66 60 62 50 71 Z",
                "-1|3|0.8|0 0 0 0 0 0|M 14 21 C 25 20 33 13 44 20 M 14 70 C 22 71 32 64 43 70 M 16 28 L 37 24 M 17 31 L 28 29 M 82 21 C 71 20 63 13 52 20 M 82 70 C 74 71 64 64 53 70 M 80 28 L 59 24 M 79 31 L 68 29",
                "-1|0|1.45|0 0 0 0 0 0|M 48 20 L 48 74",
                "-1|3|1.8|0 0 0 0 0 0|M 46 24 L 50 24 M 46 61 L 50 61 M 46 67 L 50 67",
                "9|-1|1|0 0 0 0 0 0|M 13 54 L 23 35 L 29 47 L 34 42 L 42 56 L 13 58 Z",
                "10|-1|1|0 0 0 0 0 0|M 15 54 L 23 35 L 22 47 L 28 54 Z M 29 51 L 34 42 L 38 50 Z",
                "7|-1|1|0 0 0 0 0 0|M 19 43 L 23 35 L 27 44 L 23 41 Z",
                "4|-1|1|0 0 0 0 0 0|M 35 36 C 35 37.66 33.66 39 32 39 C 30.34 39 29 37.66 29 36 C 29 34.34 30.34 33 32 33 C 33.66 33 35 34.34 35 36 Z",
                "-1|1|1.1|0 0 0 0 0 0|M 15 62 L 34 59 M 16 66 L 27 64 M 64 42 L 80 40 M 69 46 L 78 45 M 67 56 L 81 55 M 73 60 L 81 59 M 61 31 L 65 32",
                "8|0|0.95|0 0 0 0 0 0|M 69 16 L 78 17 L 78 37 L 73 33 L 69 37 Z|3 8 3",
                "-1|0|8|0.96 -0.64 1.9 6.6 49 43|M 59 56 L 77 80",
                "-1|3|4.85|0.96 -0.64 1.9 6.6 49 43|M 59 56 L 77 80",
                "-1|5|1.5|0.96 -0.64 1.9 6.6 49 43|M 65 62 L 77 78 M 71 77 L 77 73",
                "3|0|1.6|0.96 -0.64 1.9 6.6 49 43|M 66.3 44 C 66.3 54.11 58.11 62.3 48 62.3 C 37.89 62.3 29.7 54.11 29.7 44 C 29.7 33.89 37.89 25.7 48 25.7 C 58.11 25.7 66.3 33.89 66.3 44 Z|5 3 1 4",
                "11|0|1.5|0.96 -0.64 1.9 6.6 49 43|M 63.2 44 C 63.2 52.39 56.39 59.2 48 59.2 C 39.61 59.2 32.8 52.39 32.8 44 C 32.8 35.61 39.61 28.8 48 28.8 C 56.39 28.8 63.2 35.61 63.2 44 Z|1",
                "7|1|1.2|0.96 -0.64 1.9 6.6 49 43|M 59.8 44 C 59.8 50.52 54.52 55.8 48 55.8 C 41.48 55.8 36.2 50.52 36.2 44 C 36.2 37.48 41.48 32.2 48 32.2 C 54.52 32.2 59.8 37.48 59.8 44 Z|1",
                "8|-1|1|0.96 -0.64 1.9 6.6 49 43|M 36.3 44 C 36.3 39.82 38.53 35.96 42.15 33.87 C 45.77 31.78 50.23 31.78 53.85 33.87 C 57.47 35.96 59.7 39.82 59.7 44 Z",
                "-1|0|2.4|0.96 -0.64 1.9 6.6 49 43|M 36 44 L 60 44",
                "7|0|1.8|0.96 -0.64 1.9 6.6 49 43|M 52.4 44 C 52.4 46.43 50.43 48.4 48 48.4 C 45.57 48.4 43.6 46.43 43.6 44 C 43.6 41.57 45.57 39.6 48 39.6 C 50.43 39.6 52.4 41.57 52.4 44 Z|1",
                "-1|7|1.53|0.96 -0.64 1.9 6.6 49 43|M 34.58 42.11 C 35.09 38.47 37.06 35.2 40.04 33.04 C 43.01 30.88 46.73 30.02 50.35 30.66",
                "-1|6|1|0.96 -0.64 1.9 6.6 49 43|M 58.93 57.02 C 56.14 59.36 52.67 60.75 49.04 60.97 C 45.4 61.19 41.79 60.24 38.74 58.26",
                "3|-1|1|0 0 0 3.8 18 11 0.23 0.23|M 18 8 C 18.36 10.31 18.54 10.64 20.46 11 C 18.54 11.36 18.36 11.69 18 14 C 17.64 11.69 17.46 11.36 15.54 11 C 17.46 10.64 17.64 10.31 18 8 Z",
                "3|-1|1|0 0 0 4.43 84 11 0.23 0.23|M 84 8.8 C 84.26 10.49 84.4 10.74 85.8 11 C 84.4 11.26 84.26 11.51 84 13.2 C 83.74 11.51 83.6 11.26 82.2 11 C 83.6 10.74 83.74 10.49 84 8.8 Z",
                "7|-1|1|0 0 0 3.7 36 34 0.23 0.23|M 36 30.5 C 36.42 33.2 36.63 33.58 38.87 34 C 36.63 34.42 36.42 34.8 36 37.5 C 35.58 34.8 35.37 34.42 33.13 34 C 35.37 33.58 35.58 33.2 36 30.5 Z"
            ]}
        case "⚓ One Piece":
            return {nombre:nombre, paleta:"263C53 476B75 8FA99A DAB875 F9E5BB 1E354D 575B54", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.8|0 0 0 0 0 0|M 77.00 49.00 C 77.00 65.02 64.02 78.00 48.00 78.00 C 31.98 78.00 19.00 65.02 19.00 49.00 C 19.00 32.98 31.98 20.00 48.00 20.00 C 64.02 20.00 77.00 32.98 77.00 49.00 Z",
                "-1|5|2.05|0 0 0 0 0 0|M 71.00 49.00 C 71.00 61.70 60.70 72.00 48.00 72.00 C 35.30 72.00 25.00 61.70 25.00 49.00 C 25.00 36.30 35.30 26.00 48.00 26.00 C 60.70 26.00 71.00 36.30 71.00 49.00 Z",
                "1|3|2|0 0 0 0 0 0|M 77.00 49.00 C 77.00 65.02 64.02 78.00 48.00 78.00 C 31.98 78.00 19.00 65.02 19.00 49.00 C 19.00 32.98 31.98 20.00 48.00 20.00 C 64.02 20.00 77.00 32.98 77.00 49.00 Z|1",
                "0|2|1.2|0 0 0 0 0 0|M 71.00 49.00 C 71.00 61.70 60.70 72.00 48.00 72.00 C 35.30 72.00 25.00 61.70 25.00 49.00 C 25.00 36.30 35.30 26.00 48.00 26.00 C 60.70 26.00 71.00 36.30 71.00 49.00 Z|1",
                "-1|2|1.3|0 0 0 0 0 0|M 70.00 49.00 L 73.00 49.00",
                "-1|2|1.3|0 0 0 0 0 0|M 68.33 57.42 L 71.10 58.57",
                "-1|2|1.3|0 0 0 0 0 0|M 63.56 64.56 L 65.68 66.68",
                "-1|2|1.3|0 0 0 0 0 0|M 56.42 69.33 L 57.57 72.10",
                "-1|2|1.3|0 0 0 0 0 0|M 48.00 71.00 L 48.00 74.00",
                "-1|2|1.3|0 0 0 0 0 0|M 39.58 69.33 L 38.43 72.10",
                "-1|2|1.3|0 0 0 0 0 0|M 32.44 64.56 L 30.32 66.68",
                "-1|2|1.3|0 0 0 0 0 0|M 27.67 57.42 L 24.90 58.57",
                "-1|2|1.3|0 0 0 0 0 0|M 26.00 49.00 L 23.00 49.00",
                "-1|2|1.3|0 0 0 0 0 0|M 27.67 40.58 L 24.90 39.43",
                "-1|2|1.3|0 0 0 0 0 0|M 32.44 33.44 L 30.32 31.32",
                "-1|2|1.3|0 0 0 0 0 0|M 39.58 28.67 L 38.43 25.90",
                "-1|2|1.3|0 0 0 0 0 0|M 48.00 27.00 L 48.00 24.00",
                "-1|2|1.3|0 0 0 0 0 0|M 56.42 28.67 L 57.57 25.90",
                "-1|2|1.3|0 0 0 0 0 0|M 63.56 33.44 L 65.68 31.32",
                "-1|2|1.3|0 0 0 0 0 0|M 68.33 40.58 L 71.10 39.43",
                "4|-1|1|0 0 22 6 48 49|M 61 24 L 52 53 L 35 73 L 44 46 Z",
                "3|-1|1|0 0 22 6 48 49|M 61 24 L 48 49 L 44 46 Z|1",
                "1|-1|1|0 0 22 6 48 49|M 35 73 L 48 49 L 52 53 Z|1",
                "3|6|0.45|0 0 22 6 48 49|M 51.00 49.00 C 51.00 50.66 49.66 52.00 48.00 52.00 C 46.34 52.00 45.00 50.66 45.00 49.00 C 45.00 47.34 46.34 46.00 48.00 46.00 C 49.66 46.00 51.00 47.34 51.00 49.00 Z|1",
                "-1|3|2|0 0 0 0 48 48|M 54.00 15.00 C 54.00 17.21 51.76 19.00 49.00 19.00 C 46.24 19.00 44.00 17.21 44.00 15.00 C 44.00 12.79 46.24 11.00 49.00 11.00 C 51.76 11.00 54.00 12.79 54.00 15.00 Z"
            ]}
        case "➰ Naruto":
            return {nombre:nombre, paleta:"121C32 243456 476393 889DB5 D3E0E7 FFF7DC F5952E CB4121", capas:[
                "7|6|1.3|0 -0.8 0 6 48 48|M 82 44 C 82 62.78 66.78 78 48 78 C 29.22 78 14 62.78 14 44 C 14 25.22 29.22 10 48 10 C 66.78 10 82 25.22 82 44 Z|1",
                "6|-1|1|0 -0.8 0 6 48 48|M 77 44 C 77 60.02 64.02 73 48 73 C 31.98 73 19 60.02 19 44 C 19 27.98 31.98 15 48 15 C 64.02 15 77 27.98 77 44 Z|1",
                "1|3|1.2|1 0.9 3 5 65 56|M 68 51 C 85 60 63 77 84 81 C 66 86 56 72 68 51 Z M 64 54 C 66 78 35 68 32 86 C 25 77 42 65 64 54 Z|1",
                "1|0|2|0 -0.8 0 6 48 48|M 9 29 C 31 22 65 22 87 29 L 86 63 C 65 57 31 57 10 63 Z|1",
                "-1|2|1.85|0 -0.8 0 6 48 48|M 12 34 L 18 37 M 12 55 L 19 50 M 78 36 L 85 32 M 76 52 L 84 56",
                "3|0|1.65|0 -0.8 0 6 48 48|M 19 34 C 19 30 77 30 77 34 L 77 54 C 77 57 19 57 19 54 Z|1",
                "4|-1|1|0 -0.8 0 6 48 48|M 20 34 C 35 31 61 31 76 34 L 74 46 C 56 42 37 44 20 52 Z|1",
                "-1|5|1.2|0 -0.8 0 6 48 48|M 24 34 C 40 32 56 32 72 34",
                "1|-1|1|0 -0.8 0 6 48 48|M 25.55 37 C 25.55 37.86 24.86 38.55 24 38.55 C 23.14 38.55 22.45 37.86 22.45 37 C 22.45 36.14 23.14 35.45 24 35.45 C 24.86 35.45 25.55 36.14 25.55 37 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 25.55 44 C 25.55 44.86 24.86 45.55 24 45.55 C 23.14 45.55 22.45 44.86 22.45 44 C 22.45 43.14 23.14 42.45 24 42.45 C 24.86 42.45 25.55 43.14 25.55 44 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 25.55 51 C 25.55 51.86 24.86 52.55 24 52.55 C 23.14 52.55 22.45 51.86 22.45 51 C 22.45 50.14 23.14 49.45 24 49.45 C 24.86 49.45 25.55 50.14 25.55 51 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 73.55 37 C 73.55 37.86 72.86 38.55 72 38.55 C 71.14 38.55 70.45 37.86 70.45 37 C 70.45 36.14 71.14 35.45 72 35.45 C 72.86 35.45 73.55 36.14 73.55 37 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 73.55 44 C 73.55 44.86 72.86 45.55 72 45.55 C 71.14 45.55 70.45 44.86 70.45 44 C 70.45 43.14 71.14 42.45 72 42.45 C 72.86 42.45 73.55 43.14 73.55 44 Z|1",
                "1|-1|1|0 -0.8 0 6 48 48|M 73.55 51 C 73.55 51.86 72.86 52.55 72 52.55 C 71.14 52.55 70.45 51.86 70.45 51 C 70.45 50.14 71.14 49.45 72 49.45 C 72.86 49.45 73.55 50.14 73.55 51 Z|1",
                "-1|0|2.55|0 -0.8 0 6 48 48|M 58 34 C 57 40 43 32 39 42 C 36 52 51 55 54 46 C 57 39 46 37 44 43 C 43 47 48 49 50 45 M 39 43 L 33 51 L 46 51",
                "-1|5|1.15|0 -0.8 0 6 48 48|M 26 54 L 47 54 M 57 54 L 68 54",
                "5|-1|1|0 -0.8 0 6 48 48|M 67 30.25 C 67.38 33.67 67.91 34.43 70.8 35 C 68.03 35.48 67.38 36.28 67 39.75 C 66.62 36.28 65.97 35.48 63.2 35 C 65.97 34.52 66.62 33.72 67 30.25 Z"
            ]}
        case "☀ F E N I X ☀":
            return {nombre:nombre, paleta:"63243B 9A2D35 D34628 F97A29 FFBE3E FFF099 FFFFF0", capas:[
                "1|0|1.05|0 -1.2 0 4.6 48 46|M 44 44 C 46 63 29 66 27 82 C 35 78 39 75 43 70 C 40 77 44 85 48 91 C 53 81 65 79 66 66 C 58 73 58 61 54 54 Z|1",
                "3|-1|1|0 -1.2 0 4.6 48 46|M 44 52 C 51 64 35 68 33 77 C 47 69 44 80 48 86 C 50 76 63 76 57 66 C 53 62 57 57 52 54 Z|1",
                "5|-1|1|0 -1.2 0 4.6 48 46|M 49 59 C 51 68 42 70 48 81 C 49 73 59 71 49 59 Z|1",
                "2|0|1.25|0 -1.2 0 4.6 48 46 0.025 0.035|M 46 48 C 31 44 29 22 9 10 C 12 23 10 29 21 38 L 6 31 C 9 44 17 51 28 54 L 14 53 C 22 65 36 66 46 57 Z|1",
                "3|-1|1|0 -1.2 0 4.6 48 46 0.025 0.035|M 43 51 C 29 43 28 28 14 18 C 17 34 24 40 34 47 L 11 36 C 16 48 27 52 38 55 L 20 56 C 25 61 37 63 43 57 Z|1",
                "4|-1|1|0 -1.2 0 4.6 48 46 0.025 0.035|M 46 53 C 34 50 32 36 26 33 C 27 40 29 43 35 49 L 21 45 C 27 52 37 54 42 55 L 29 58 C 35 61 43 59 46 56 Z|1",
                "-1|5|1.1|0 -1.2 0 4.6 48 46 0.025 0.035|M 15 20 C 23 30 22 33 27 37 M 13 40 L 21 47 M 25 58 L 31 59",
                "2|0|1.25|0 -1.2 0 4.6 48 46 0.025 0.035|M 50 48 C 65 44 67 22 87 10 C 84 23 86 29 75 38 L 90 31 C 87 44 79 51 68 54 L 82 53 C 74 65 60 66 50 57 Z|1",
                "3|-1|1|0 -1.2 0 4.6 48 46 0.025 0.035|M 53 51 C 67 43 68 28 82 18 C 79 34 72 40 62 47 L 85 36 C 80 48 69 52 58 55 L 76 56 C 71 61 59 63 53 57 Z|1",
                "4|-1|1|0 -1.2 0 4.6 48 46 0.025 0.035|M 50 53 C 62 50 64 36 70 33 C 69 40 67 43 61 49 L 75 45 C 69 52 59 54 54 55 L 67 58 C 61 61 53 59 50 56 Z|1",
                "-1|5|1.1|0 -1.2 0 4.6 48 46 0.025 0.035|M 81 20 C 73 30 74 33 69 37 M 83 40 L 75 47 M 71 58 L 65 59",
                "3|0|1.15|0 -1.2 0 4.6 48 46|M 43 50 C 42 43 47 39 44 30 L 38 20 L 48 25 L 49 15 L 53 24 C 60 23 63 26 67 31 L 58 31 C 50 35 61 49 53 57 L 47 63 L 39 52 Z|1",
                "5|-1|1|0 -1.2 0 4.6 48 46|M 46 33 L 53 26 L 63 29 L 56 31 C 48 38 57 49 47 58 C 43 47 53 43 46 33 Z|1",
                "0|-1|1|0 -1.2 0 4.6 48 46|M 52 27 L 57 28 L 54 30 Z",
                "3|-1|1|0 -2.1 3 4 48 45|M 32 12.2 L 32.84 15.16 L 35.8 16 L 32.84 16.84 L 32 19.8 L 31.16 16.84 L 28.2 16 L 31.16 15.16 Z M 74 66.6 L 74.75 69.25 L 77.4 70 L 74.75 70.75 L 74 73.4 L 73.25 70.75 L 70.6 70 L 73.25 69.25 Z M 18 70 L 18.44 71.56 L 20 72 L 18.44 72.44 L 18 74 L 17.56 72.44 L 16 72 L 17.56 71.56 Z"
            ]}
        case "⛏ Minecraft":
            return {nombre:nombre, paleta:"35443C 566344 83834E A7B95C E6DC96 373C32 635F32", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "1|-1|1|0 0 0 0 0 0|M 18 52 L 32 59 L 32 75 L 18 68 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 32 59 L 46 52 L 46 68 L 32 75 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 18 52 L 32 45 L 46 52 L 32 59 Z|1",
                "1|-1|1|0 0 0 0 0 0|M 38 44 L 52 51 L 52 72 L 38 65 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 52 51 L 66 44 L 66 65 L 52 72 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 38 44 L 52 37 L 66 44 L 52 51 Z|1",
                "1|-1|1|0 0 0 0 0 0|M 48 61 L 62 68 L 62 81 L 48 74 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 62 68 L 76 61 L 76 74 L 62 81 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 48 61 L 62 54 L 76 61 L 62 68 Z|1",
                "1|-1|1|0 0 0 0 0 0|M 29 66 L 43 73 L 43 88 L 29 81 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 43 73 L 57 66 L 57 81 L 43 88 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 29 66 L 43 59 L 57 66 L 43 73 Z|1",
                "4|-1|1|0 -2 0 4 48 48|M 46 24 L 52 21 L 59 24 L 52 28 Z",
                "2|-1|1|0 -2 0 4 48 48|M 46 24 L 52 28 L 52 34 L 46 30 Z|1",
                "3|-1|1|0 -2 0 4 48 48|M 52 28 L 59 24 L 59 30 L 52 34 Z|1"
            ]}
        case "▣ Matrix":
            return {nombre:nombre, paleta:"010E0B 082921 085434 119855 32ED77 A1FFB7 ECFFE7 52AF8D", capas:[
                "-1|2|1.2|0 2 0 4 12 7|M 12 8.2 L 13.66 7 L 13.66 10.9 M 12 13 L 15.2 13 L 15.2 16.96 L 12 16.96 Z M 12 19 L 15.2 19 L 13.6 23.14 L 13.6 18.4 M 12 26.2 L 13.66 25 L 13.66 28.9 M 12 31 L 15.2 31 L 15.2 34.96 L 12 34.96 Z",
                "-1|3|0.95|0 2 0 5 12 7|M 12 59.2 L 13.66 58 L 13.66 61.9 M 12 64 L 15.2 64 L 15.2 67.96 L 12 67.96 Z",
                "-1|3|1.2|0 2 0 4.3 22 14|M 22 14 L 25.2 14 L 25.2 17.96 L 22 17.96 Z M 22 20 L 25.2 20 L 23.6 24.14 L 23.6 19.4 M 22 27.2 L 23.66 26 L 23.66 29.9 M 22 32 L 25.2 32 L 25.2 35.96 L 22 35.96 Z M 22 38 L 25.2 38 L 23.6 42.14 L 23.6 37.4",
                "-1|3|0.95|0 2 0 5.2 22 14|M 22 65 L 25.2 65 L 25.2 68.96 L 22 68.96 Z M 22 71 L 25.2 71 L 23.6 75.14 L 23.6 70.4 M 22 78.2 L 23.66 77 L 23.66 80.9",
                "-1|4|1.2|0 2 0 4.6 32 7|M 32 7 L 35.2 7 L 33.6 11.14 L 33.6 6.4 M 32 14.2 L 33.66 13 L 33.66 16.9 M 32 19 L 35.2 19 L 35.2 22.96 L 32 22.96 Z M 32 25 L 35.2 25 L 33.6 29.14 L 33.6 24.4 M 32 32.2 L 33.66 31 L 33.66 34.9",
                "-1|3|0.95|0 2 0 5.4 32 7|M 32 58 L 35.2 58 L 33.6 62.14 L 33.6 57.4 M 32 65.2 L 33.66 64 L 33.66 67.9 M 32 70 L 35.2 70 L 35.2 73.96 L 32 73.96 Z M 32 76 L 35.2 76 L 33.6 80.14 L 33.6 75.4",
                "-1|2|1.2|0 2 0 4.9 42 14|M 42 15.2 L 43.66 14 L 43.66 17.9 M 42 20 L 45.2 20 L 45.2 23.96 L 42 23.96 Z M 42 26 L 45.2 26 L 43.6 30.14 L 43.6 25.4 M 42 33.2 L 43.66 32 L 43.66 35.9 M 42 38 L 45.2 38 L 45.2 41.96 L 42 41.96 Z",
                "-1|3|0.95|0 2 0 5.6 42 14|M 42 66.2 L 43.66 65 L 43.66 68.9 M 42 71 L 45.2 71 L 45.2 74.96 L 42 74.96 Z",
                "-1|3|1.2|0 2 0 5.2 52 7|M 52 7 L 55.2 7 L 55.2 10.96 L 52 10.96 Z M 52 13 L 55.2 13 L 53.6 17.14 L 53.6 12.4 M 52 20.2 L 53.66 19 L 53.66 22.9 M 52 25 L 55.2 25 L 55.2 28.96 L 52 28.96 Z M 52 31 L 55.2 31 L 53.6 35.14 L 53.6 30.4",
                "-1|3|0.95|0 2 0 5.8 52 7|M 52 58 L 55.2 58 L 55.2 61.96 L 52 61.96 Z M 52 64 L 55.2 64 L 53.6 68.14 L 53.6 63.4 M 52 71.2 L 53.66 70 L 53.66 73.9",
                "-1|4|1.2|0 2 0 5.5 62 14|M 62 14 L 65.2 14 L 63.6 18.14 L 63.6 13.4 M 62 21.2 L 63.66 20 L 63.66 23.9 M 62 26 L 65.2 26 L 65.2 29.96 L 62 29.96 Z M 62 32 L 65.2 32 L 63.6 36.14 L 63.6 31.4 M 62 39.2 L 63.66 38 L 63.66 41.9",
                "-1|3|0.95|0 2 0 6 62 14|M 62 65 L 65.2 65 L 63.6 69.14 L 63.6 64.4 M 62 72.2 L 63.66 71 L 63.66 74.9 M 62 77 L 65.2 77 L 65.2 80.96 L 62 80.96 Z M 62 83 L 65.2 83 L 63.6 87.14 L 63.6 82.4",
                "-1|2|1.2|0 2 0 5.8 72 7|M 72 8.2 L 73.66 7 L 73.66 10.9 M 72 13 L 75.2 13 L 75.2 16.96 L 72 16.96 Z M 72 19 L 75.2 19 L 73.6 23.14 L 73.6 18.4 M 72 26.2 L 73.66 25 L 73.66 28.9 M 72 31 L 75.2 31 L 75.2 34.96 L 72 34.96 Z",
                "-1|3|0.95|0 2 0 6.2 72 7|M 72 59.2 L 73.66 58 L 73.66 61.9 M 72 64 L 75.2 64 L 75.2 67.96 L 72 67.96 Z",
                "-1|3|1.2|0 2 0 6.1 82 14|M 82 14 L 85.2 14 L 85.2 17.96 L 82 17.96 Z M 82 20 L 85.2 20 L 83.6 24.14 L 83.6 19.4 M 82 27.2 L 83.66 26 L 83.66 29.9 M 82 32 L 85.2 32 L 85.2 35.96 L 82 35.96 Z M 82 38 L 85.2 38 L 83.6 42.14 L 83.6 37.4",
                "-1|3|0.95|0 2 0 6.4 82 14|M 82 65 L 85.2 65 L 85.2 68.96 L 82 68.96 Z M 82 71 L 85.2 71 L 83.6 75.14 L 83.6 70.4 M 82 78.2 L 83.66 77 L 83.66 80.9",
                "-1|5|2.3|0 0 0 0 0 0|M 39 42 C 43 36 53 36 57 42 M 41 49 C 46 43 50 43 55 49",
                "1|5|1|0 0 0 0 0 0|M 3 36 L 12 36 L 14 44 L 4 43 Z M 93 36 L 84 36 L 82 44 L 92 43 Z",
                "0|4|2.25|0 0 0 0 0 0|M 8 38 C 13 30 35 29 43 39 C 47 46 38 65 26 66 C 13 67 6 54 8 38 Z M 88 38 C 83 30 61 29 53 39 C 49 46 58 65 70 66 C 83 67 90 54 88 38 Z|1",
                "1|-1|1|0 0 0 0 0 0|M 11 40 C 18 33 32 33 40 40 C 31 38 26 56 17 59 C 13 54 11 47 11 40 Z M 85 40 C 78 33 64 33 56 40 C 65 38 70 56 79 59 C 83 54 85 47 85 40 Z",
                "-1|3|1.05|0 0 0 0 0 0|M 15 39.88 L 16.2 39 L 16.2 41.86 M 15 43.4 L 17.3 43.4 L 17.3 46.3 L 15 46.3 Z M 15 47.8 L 17.3 47.8 L 16.15 50.84 L 16.15 47.36 M 81 39.88 L 79.8 39 L 79.8 41.86 M 81 43.4 L 78.7 43.4 L 78.7 46.3 L 81 46.3 Z M 81 47.8 L 78.7 47.8 L 79.85 50.84 L 79.85 47.36",
                "-1|5|1.05|0 0 0 0 0 0|M 21 41 L 23.3 41 L 23.3 43.9 L 21 43.9 Z M 21 45.4 L 23.3 45.4 L 22.15 48.44 L 22.15 44.96 M 21 50.68 L 22.2 49.8 L 22.2 52.66 M 21 54.2 L 23.3 54.2 L 23.3 57.1 L 21 57.1 Z M 75 41 L 72.7 41 L 72.7 43.9 L 75 43.9 Z M 75 45.4 L 72.7 45.4 L 73.85 48.44 L 73.85 44.96 M 75 50.68 L 73.8 49.8 L 73.8 52.66 M 75 54.2 L 72.7 54.2 L 72.7 57.1 L 75 57.1 Z",
                "-1|4|1.05|0 0 0 0 0 0|M 27 39 L 29.3 39 L 28.15 42.04 L 28.15 38.56 M 27 44.28 L 28.2 43.4 L 28.2 46.26 M 27 47.8 L 29.3 47.8 L 29.3 50.7 L 27 50.7 Z M 27 52.2 L 29.3 52.2 L 28.15 55.24 L 28.15 51.76 M 27 57.48 L 28.2 56.6 L 28.2 59.46 M 69 39 L 66.7 39 L 67.85 42.04 L 67.85 38.56 M 69 44.28 L 67.8 43.4 L 67.8 46.26 M 69 47.8 L 66.7 47.8 L 66.7 50.7 L 69 50.7 Z M 69 52.2 L 66.7 52.2 L 67.85 55.24 L 67.85 51.76 M 69 57.48 L 67.8 56.6 L 67.8 59.46",
                "-1|3|1.05|0 0 0 0 0 0|M 33 41.88 L 34.2 41 L 34.2 43.86 M 33 45.4 L 35.3 45.4 L 35.3 48.3 L 33 48.3 Z M 33 49.8 L 35.3 49.8 L 34.15 52.84 L 34.15 49.36 M 63 41.88 L 61.8 41 L 61.8 43.86 M 63 45.4 L 60.7 45.4 L 60.7 48.3 L 63 48.3 Z M 63 49.8 L 60.7 49.8 L 61.85 52.84 L 61.85 49.36",
                "-1|6|1.2|0 0 0 0 0 0|M 12 38 C 18 33 33 32 39 37 M 17 61 C 22 66 31 64 33 61 M 84 38 C 78 33 63 32 57 37 M 79 61 C 74 66 65 64 63 61",
                "5|-1|1|0 0 0 0 0 0|M 21 34 L 29 34 L 14 51 L 12 47 Z M 75 34 L 67 34 L 82 51 L 84 47 Z",
                "6|-1|1|0 0 0 3.7 75 35 0.23 0.23|M 75 31.1 C 75.47 34.1 75.7 34.53 78.2 35 C 75.7 35.47 75.47 35.9 75 38.9 C 74.53 35.9 74.3 35.47 71.8 35 C 74.3 34.53 74.53 34.1 75 31.1 Z",
                "5|-1|1|0 0 0 3.7 20 61 0.23 0.23|M 20 58 C 20.36 60.31 20.54 60.64 22.46 61 C 20.54 61.36 20.36 61.69 20 64 C 19.64 61.69 19.46 61.36 17.54 61 C 19.46 60.64 19.64 60.31 20 58 Z"
            ]}
        case "⌖ Valorant":
            return {nombre:nombre, paleta:"070F20 141B32 382343 662339 C32844 FF405A FF8C83 FFD9AF 74EADB F9FEFF", capas:[
                "1|5|1.1|0 0 0 0 0 0|M 8 68 L 48 49 L 88 68 L 88 74 L 48 92 L 8 74 Z|2 1 0",
                "3|-1|1|0 0 0 0 0 0|M 9 70 L 47 85 L 47 90 L 9 73 Z M 87 70 L 49 85 L 49 90 L 87 73 Z",
                "-1|6|1|0 0 0 0 0 0|M 14 75 L 30 82 M 66 82 L 82 75",
                "-1|8|1.15|0 0 0 0 0 0|M 42 88 L 48 91 L 54 88",
                "0|6|1|0 0 0 0 0 0|M 8 68 L 48 49 L 88 68 L 48 85 Z|3 0 2",
                "2|5|0.7|0 0 0 0 0 0|M 14 68 L 37 57 L 29 67 L 43 80 Z M 82 68 L 59 57 L 67 67 L 53 80 Z",
                "-1|5|1|0 0 0 0 0 0|M 28 66 L 23 68 L 37 74 M 17 70 L 30 76 M 68 66 L 73 68 L 59 74 M 79 70 L 66 76",
                "3|-1|1|0 0 0 0 0 0|M 65 69 C 65 71.76 57.39 74 48 74 C 38.61 74 31 71.76 31 69 C 31 66.24 38.61 64 48 64 C 57.39 64 65 66.24 65 69 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 61 69 C 61 70.99 55.18 72.6 48 72.6 C 40.82 72.6 35 70.99 35 69 C 35 67.01 40.82 65.4 48 65.4 C 55.18 65.4 61 67.01 61 69 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 56 69 C 56 69.94 52.42 70.7 48 70.7 C 43.58 70.7 40 69.94 40 69 C 40 68.06 43.58 67.3 48 67.3 C 52.42 67.3 56 68.06 56 69 Z|1",
                "-1|7|0.85|0 0 0 0 0 0|M 45 69 L 51 69",
                "5|6|1.5|0 -2.1 0 4.8 48 42|M 48 8 L 70 49 L 48 64 L 26 49 Z|7 5 4 3",
                "5|-1|1|0 -2.1 0 4.8 48 42|M 48 9 L 48 63 L 27 49 Z",
                "3|-1|1|0 -2.1 0 4.8 48 42|M 27 49 L 48 44 L 69 49 L 48 63 Z",
                "6|-1|1|0 -2.1 0 4.8 48 42|M 48 10 L 45 28 L 29 47 Z",
                "1|7|1.26|0 -2.1 0 4.8 48 42|M 48 18 L 63 47 L 48 57 L 33 47 Z",
                "5|6|1|0 -2.1 0 4.8 48 42|M 48 28 L 57 46 L 48 52 L 39 46 Z|6 5 4 2",
                "7|-1|1|0 -2.1 0 4.8 48 42|M 48 28 L 48 46 L 40 45 Z",
                "3|-1|1|0 -2.1 0 4.8 48 42|M 40 46 L 48 44 L 56 46 L 48 52 Z",
                "-1|9|1.16|0 -2.1 0 4.8 48 42|M 48 10 L 61 35 M 32 52 L 46 62 M 41 44 L 47 32",
                "-1|4|1.25|0 -2.1 0 4.8 48 42|M 53 22 L 66 48 L 57 53",
                "9|-1|1|0 -2.1 0 4.8 48 42|M 48 6.5 C 48.42 9.2 48.63 9.58 50.87 10 C 48.63 10.42 48.42 10.8 48 13.5 C 47.58 10.8 47.37 10.42 45.13 10 C 47.37 9.58 47.58 9.2 48 6.5 Z",
                "-1|4|2|0 0 0 0 0 0|M 12 49 L 12 34 L 22 28 M 28 29 L 34 18 M 84 49 L 84 34 L 74 28 M 68 29 L 62 18",
                "-1|8|0.95|0 0 0 0 0 0|M 16 46 L 16 37 L 22 34 M 32 14 L 36 12 M 80 46 L 80 37 L 74 34 M 64 14 L 60 12",
                "5|-1|1|0 0 0 0 0 0|M 9 54 L 16 51 L 9 59 Z M 87 54 L 80 51 L 87 59 Z",
                "7|-1|1|0 0 0 3.8 66 47 0.23 0.23|M 66 44 C 66.36 46.31 66.54 46.64 68.46 47 C 66.54 47.36 66.36 47.69 66 50 C 65.64 47.69 65.46 47.36 63.54 47 C 65.46 46.64 65.64 46.31 66 44 Z",
                "7|-1|1|0 0 0 4.43 28 48 0.23 0.23|M 28 45.5 C 28.3 47.42 28.45 47.7 30.05 48 C 28.45 48.3 28.3 48.58 28 50.5 C 27.7 48.58 27.55 48.3 25.95 48 C 27.55 47.7 27.7 47.42 28 45.5 Z"
            ]}
        case "★ Brawl":
            return {nombre:nombre, paleta:"101D36 254890 357DD7 73DFFF A85A30 F8AB3D FFE877 FFFFF0", capas:[
                "1|3|1.25|0 -1 1.7 5.6 48 46|M 43 23 L 11 15 L 18 26 L 6 24 L 20 42 L 11 43 L 30 55 L 22 60 L 41 71 Z M 53 23 L 85 15 L 78 26 L 90 24 L 76 42 L 85 43 L 66 55 L 74 60 L 55 71 Z|1",
                "-1|3|1.35|0 -1 1.7 5.6 48 46|M 14 29 L 32 35 M 19 46 L 32 48 M 17 21 L 32 27 M 82 29 L 64 35 M 77 46 L 64 48 M 79 21 L 64 27",
                "4|6|1.2|0 -1 1.7 5.6 48 46|M 29 32 L 26 78 L 47 69 L 70 81 L 65 30 Z|1",
                "2|3|1.1|0 -1 1.7 5.6 48 46|M 35 41 L 33 81 L 48 73 L 63 81 L 60 41 Z|1",
                "5|7|1.35|0 -1 1.7 5.6 48 46|M 21 25 L 48 13 L 75 25 L 70 51 L 48 69 L 26 51 Z|1",
                "1|4|1|0 -1 1.7 5.6 48 46|M 27 29 L 48 19 L 69 29 L 65 48 L 48 62 L 31 48 Z|1",
                "6|4|1.1|0 -1 1.7 5.6 48 46|M 48 22 L 54 34 L 68 35 L 57 44 L 60 57 L 48 50 L 36 57 L 39 44 L 28 35 L 42 34 Z|1",
                "5|-1|1|0 -1 1.7 5.6 48 46|M 48 22 L 48 41 L 36 57 L 48 50 L 60 57 L 48 41 L 68 35 L 54 34 Z|1",
                "-1|7|1.4|0 -1 1.7 5.6 48 46|M 32 35 L 43 35 L 47 26 M 37 22 L 48 16 L 59 22",
                "6|-1|1|0 -1.5 3 4.4 48 48|M 16 66 L 16.88 69.12 L 20 70 L 16.88 70.88 L 16 74 L 15.12 70.88 L 12 70 L 15.12 69.12 Z M 82 62 L 82.66 64.34 L 85 65 L 82.66 65.66 L 82 68 L 81.34 65.66 L 79 65 L 81.34 64.34 Z M 69 9.5 L 69.55 11.45 L 71.5 12 L 69.55 12.55 L 69 14.5 L 68.45 12.55 L 66.5 12 L 68.45 11.45 Z"
            ]}
        case "✦ Discord":
            return {nombre:nombre, paleta:"181D3B 333F81 5260DB 8394FF C5CEFF F4F7FF 69E8B0", capas:[
                "1|4|1.3|0 -1.3 -1.75 5.4 48 49|M 15 41 C 15 15 76 8 81 39 C 87 59 71 73 47 73 L 26 84 L 29 70 C 20 65 12 56 15 41 Z|1",
                "2|-1|1|0 -1.3 -1.75 5.4 48 49|M 16 42 C 20 13 79 16 79 43 C 82 64 58 67 46 68 L 31 76 L 33 67 C 21 63 15 56 16 42 Z|1",
                "-1|0|7|0 -1.3 -1.75 5.4 48 49|M 15 47 C 12 1 82 1 81 47",
                "-1|5|4.2|0 -1.3 -1.75 5.4 48 49|M 15 47 C 12 1 82 1 81 47",
                "3|0|1.35|0 -1.3 -1.75 5.4 48 49|M 9 44 C 6 46 6 59 10 63 L 21 65 L 21 41 Z M 87 44 C 90 46 90 59 86 63 L 75 65 L 75 41 Z|1",
                "5|0|1|0 -1.3 -1.75 5.4 48 49|M 17 42 C 17 38 24 38 24 42 L 24 62 C 24 68 17 68 17 62 Z M 79 42 C 79 38 72 38 72 42 L 72 62 C 72 68 79 68 79 62 Z|1",
                "-1|4|2.1|0 -1.3 -1.75 5.4 48 49|M 82 61 C 82 74 74 78 59 78",
                "6|0|1|0 -1.3 -1.75 5.4 48 49|M 62 78 C 62 79.66 59.31 81 56 81 C 52.69 81 50 79.66 50 78 C 50 76.34 52.69 75 56 75 C 59.31 75 62 76.34 62 78 Z|1",
                "-1|5|3.8|0 -1.3 -1.75 1.7 33 47 0 0.24|M 33 43 L 33 51",
                "-1|5|3.8|0 -1.3 -1.75 1.3 40 47 0 0.24|M 40 38 L 40 56",
                "-1|5|3.8|0 -1.3 -1.75 1.55 47 47 0 0.24|M 47 33 L 47 61",
                "-1|5|3.8|0 -1.3 -1.75 1.89 54 47 0 0.24|M 54 39 L 54 55",
                "-1|5|3.8|0 -1.3 -1.75 1.48 61 47 0 0.24|M 61 42 L 61 52",
                "6|-1|1|0 -1 2.5 4 48 40|M 16 17.7 L 16.73 20.27 L 19.3 21 L 16.73 21.73 L 16 24.3 L 15.27 21.73 L 12.7 21 L 15.27 20.27 Z M 81 15.8 L 81.7 18.3 L 84.2 19 L 81.7 19.7 L 81 22.2 L 80.3 19.7 L 77.8 19 L 80.3 18.3 Z"
            ]}
        case "✦ E C L I P S E ✦":
            return {nombre:nombre, paleta:"26283B 4F466F 8C77A5 E3AD7F FFF0BA 1C1E2C 574334", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.15|3.6 0.7 0 7 48 48|M 66.00 45.00 C 66.00 57.15 56.15 67.00 44.00 67.00 C 31.85 67.00 22.00 57.15 22.00 45.00 C 22.00 32.85 31.85 23.00 44.00 23.00 C 56.15 23.00 66.00 32.85 66.00 45.00 Z",
                "-1|3|1.3|0 0 0 0 0 0|M 77.00 47.00 L 80.00 47.00",
                "-1|3|1.3|0 0 0 0 0 0|M 75.25 56.92 L 78.07 57.94",
                "-1|3|1.3|0 0 0 0 0 0|M 70.22 65.64 L 72.51 67.57",
                "-1|3|1.3|0 0 0 0 0 0|M 62.50 72.11 L 64.00 74.71",
                "-1|3|1.3|0 0 0 0 0 0|M 53.04 75.56 L 53.56 78.51",
                "-1|3|1.3|0 0 0 0 0 0|M 42.96 75.56 L 42.44 78.51",
                "-1|3|1.3|0 0 0 0 0 0|M 33.50 72.11 L 32.00 74.71",
                "-1|3|1.3|0 0 0 0 0 0|M 25.78 65.64 L 23.49 67.57",
                "-1|3|1.3|0 0 0 0 0 0|M 20.75 56.92 L 17.93 57.94",
                "-1|3|1.3|0 0 0 0 0 0|M 19.00 47.00 L 16.00 47.00",
                "-1|3|1.3|0 0 0 0 0 0|M 20.75 37.08 L 17.93 36.06",
                "-1|3|1.3|0 0 0 0 0 0|M 25.78 28.36 L 23.49 26.43",
                "-1|3|1.3|0 0 0 0 0 0|M 33.50 21.89 L 32.00 19.29",
                "-1|3|1.3|0 0 0 0 0 0|M 42.96 18.44 L 42.44 15.49",
                "-1|3|1.3|0 0 0 0 0 0|M 53.04 18.44 L 53.56 15.49",
                "-1|3|1.3|0 0 0 0 0 0|M 62.50 21.89 L 64.00 19.29",
                "-1|3|1.3|0 0 0 0 0 0|M 70.22 28.36 L 72.51 26.43",
                "-1|3|1.3|0 0 0 0 0 0|M 75.25 37.08 L 78.07 36.06",
                "3|4|1.8|0 0 0 0 0 0|M 72.00 47.00 C 72.00 60.25 61.25 71.00 48.00 71.00 C 34.75 71.00 24.00 60.25 24.00 47.00 C 24.00 33.75 34.75 23.00 48.00 23.00 C 61.25 23.00 72.00 33.75 72.00 47.00 Z|1",
                "0|1|1.3|3.6 0.7 0 7 48 48|M 66.00 45.00 C 66.00 57.15 56.15 67.00 44.00 67.00 C 31.85 67.00 22.00 57.15 22.00 45.00 C 22.00 32.85 31.85 23.00 44.00 23.00 C 56.15 23.00 66.00 32.85 66.00 45.00 Z|1",
                "4|-1|1|0 0 0 0 48 48|M 69 50 L 70.15 53.9 L 74 55 L 70.15 56.25 L 69 60 L 67.8 56.2 L 64 55 L 67.8 53.75 Z",
                "-1|1|0.85|0 0 0 0 48 48|M 84.00 47.00 C 84.00 66.88 67.88 83.00 48.00 83.00 C 28.12 83.00 12.00 66.88 12.00 47.00 C 12.00 27.12 28.12 11.00 48.00 11.00 C 67.88 11.00 84.00 27.12 84.00 47.00 Z"
            ]}
        case "✦ C O S M O S ✦":
            return {nombre:nombre, paleta:"171332 332660 594094 8668D3 D49CFF FDC897 FFF1CB 72D7EE", capas:[
                "1|4|1|0 -1.3 1.6 6.6 48 49|M 89.72 32.14 C 92.41 38.8 75.91 51.74 52.87 61.05 C 29.83 70.36 8.97 72.51 6.28 65.86 C 3.59 59.2 20.09 46.26 43.13 36.95 C 66.17 27.64 87.03 25.49 89.72 32.14 Z|1",
                "0|2|0.8|0 -1.3 1.6 6.6 48 49|M 85.09 34.02 C 86.95 38.62 71.85 49.07 51.37 57.34 C 30.89 65.62 12.77 68.59 10.91 63.98 C 9.05 59.38 24.15 48.93 44.63 40.66 C 65.11 32.38 83.23 29.41 85.09 34.02 Z|1",
                "3|4|1.3|0 -1.3 1.6 6.6 48 49|M 75 47 C 75 61.91 62.91 74 48 74 C 33.09 74 21 61.91 21 47 C 21 32.09 33.09 20 48 20 C 62.91 20 75 32.09 75 47 Z|1",
                "2|-1|1|0 -1.3 1.6 6.6 48 49|M 24 35 C 39 35 55 20 57 22 C 70 23 78 42 74 55 C 67 79 34 80 24 59 C 44 72 65 50 64 34 C 51 34 38 44 24 35 Z|1",
                "4|-1|1|0 -1.3 1.6 6.6 48 49|M 22 41 C 32 45 64 32 65 26 L 70 31 C 66 38 30 49 21 46 Z M 27 63 C 38 67 67 57 75 47 C 74 65 40 75 31 68 Z|1",
                "-1|7|1.35|0 -1.3 1.6 6.6 48 49|M 31 30 C 32 32 50 27 53 23 M 24 52 C 31 54 56 47 64 41",
                "5|6|0.75|0 -1.3 1.6 6.6 48 49|M 6.28 65.86 C 17.28 79.75 91.46 49.78 89.72 32.14 C 95.18 53.66 17.3 85.13 6.28 65.86 Z|1",
                "-1|4|0.9|0 -1.3 1.6 6.6 48 49|M 11.31 70.3 C 32.88 80.99 88.5 53.13 90.29 36.23",
                "7|6|0.8|1 -1.6 4 7 48 48|M 80.3 69 C 80.3 72.48 77.48 75.3 74 75.3 C 70.52 75.3 67.7 72.48 67.7 69 C 67.7 65.52 70.52 62.7 74 62.7 C 77.48 62.7 80.3 65.52 80.3 69 Z|1",
                "6|-1|1|0 -0.8 3 5 48 48 0.04 0.04|M 18 18 L 18.88 21.12 L 22 22 L 18.88 22.88 L 18 26 L 17.12 22.88 L 14 22 L 17.12 21.12 Z M 70 9.6 L 70.75 12.25 L 73.4 13 L 70.75 13.75 L 70 16.4 L 69.25 13.75 L 66.6 13 L 69.25 12.25 Z M 83 43.6 L 83.53 45.47 L 85.4 46 L 83.53 46.53 L 83 48.4 L 82.47 46.53 L 80.6 46 L 82.47 45.47 Z M 32 78 L 32.66 80.34 L 35 81 L 32.66 81.66 L 32 84 L 31.34 81.66 L 29 81 L 31.34 80.34 Z",
                "4|-1|1|0 0 0 0 0 0|M 11.2 36 C 11.2 36.66 10.66 37.2 10 37.2 C 9.34 37.2 8.8 36.66 8.8 36 C 8.8 35.34 9.34 34.8 10 34.8 C 10.66 34.8 11.2 35.34 11.2 36 Z M 52.5 11 C 52.5 11.83 51.83 12.5 51 12.5 C 50.17 12.5 49.5 11.83 49.5 11 C 49.5 10.17 50.17 9.5 51 9.5 C 51.83 9.5 52.5 10.17 52.5 11 Z M 54.5 83 C 54.5 83.83 53.83 84.5 53 84.5 C 52.17 84.5 51.5 83.83 51.5 83 C 51.5 82.17 52.17 81.5 53 81.5 C 53.83 81.5 54.5 82.17 54.5 83 Z M 86.3 59 C 86.3 59.72 85.72 60.3 85 60.3 C 84.28 60.3 83.7 59.72 83.7 59 C 83.7 58.28 84.28 57.7 85 57.7 C 85.72 57.7 86.3 58.28 86.3 59 Z"
            ]}
        case "♦ P R E M I U M ♦":
            return {nombre:nombre, engranajeRGB:true, paleta:"FF425E FFB447 98EF59 35E5D2 528CFF CF65FF", capas:[
                "0|-1|1|0 0 0 0 0 0|M 66.4605 33.6998 C 67.764 35.0857 68.865 36.819 69.762 38.8987 C 70.659 40.9793 71.208 42.9697 71.4105 44.8688 L 76.125 44.8688 L 76.125 51.0945 L 71.412 51.0945 C 71.2087 53.0258 70.659 55.0312 69.762 57.1118 C 68.865 59.1923 67.7647 60.9232 66.4605 62.3063 L 69.7905 65.649 L 65.6715 69.7365 L 62.2418 66.3697 C 60.8483 67.6388 59.1202 68.6962 57.0585 69.5408 C 54.9975 70.3852 53.0152 70.9087 51.1133 71.1105 L 51.1133 76.107 L 44.8508 76.107 L 44.8508 71.1157 C 42.9285 70.911 40.9395 70.3882 38.8837 69.546 C 36.828 68.7037 35.1015 67.6575 33.7028 66.4065 L 30.3068 69.7365 L 26.2095 65.652 L 29.5035 62.3077 C 28.194 60.9345 27.0847 59.2065 26.175 57.1245 C 25.2645 55.0425 24.708 53.0325 24.504 51.0945 L 19.875 51.0945 L 19.875 44.8688 L 24.5055 44.8688 C 24.708 42.963 25.2645 40.9688 26.175 38.8875 C 27.0847 36.8055 28.194 35.0738 29.5035 33.6923 L 26.2095 30.276 L 30.3045 26.1915 L 33.7687 29.5575 C 35.1457 28.3148 36.8573 27.2775 38.9032 26.4465 C 40.9492 25.6163 42.9323 25.1085 44.8508 24.9247 L 44.8508 19.893 L 51.1133 19.893 L 51.1133 24.93 C 52.989 25.1115 54.9578 25.6253 57.0203 26.4697 C 59.0828 27.315 60.7995 28.356 62.1713 29.5935 L 65.6745 26.1915 L 69.7905 30.2843 Z M 64.7227 47.982 C 64.7227 45.6112 64.2975 43.383 63.447 41.2973 C 62.5965 39.2115 61.4228 37.4093 59.9273 35.8905 C 58.431 34.371 56.658 33.171 54.6067 32.2905 C 52.5555 31.41 50.3407 30.969 47.964 30.969 C 45.5648 30.969 43.3485 31.4085 41.316 32.286 C 39.2835 33.1635 37.5195 34.3612 36.0255 35.8785 C 34.5307 37.3965 33.36 39.1942 32.5125 41.2732 C 31.665 43.3515 31.2405 45.588 31.2405 47.982 C 31.2405 50.4075 31.665 52.6598 32.5125 54.738 C 33.36 56.817 34.5315 58.6148 36.0262 60.1328 C 37.5203 61.65 39.2797 62.8455 41.3032 63.72 C 43.3275 64.5938 45.5475 65.031 47.964 65.031 C 50.3588 65.031 52.5772 64.5923 54.6195 63.7155 C 56.6617 62.8387 58.431 61.6402 59.9273 60.1215 C 61.4235 58.602 62.5965 56.7997 63.447 54.714 C 64.2975 52.6283 64.7227 50.3843 64.7227 47.982 Z M 47.964 52.7602 C 47.289 52.7602 46.6688 52.6328 46.1032 52.3785 C 45.5378 52.1235 45.0442 51.786 44.6235 51.3653 C 44.2027 50.9445 43.8637 50.4413 43.6073 49.857 C 43.3508 49.272 43.2218 48.6472 43.2218 47.982 C 43.2218 47.3242 43.3485 46.7078 43.6013 46.131 C 43.8547 45.555 44.196 45.045 44.625 44.6018 C 45.054 44.1585 45.5535 43.8083 46.1227 43.5517 C 46.692 43.296 47.3055 43.1677 47.964 43.1677 C 48.6135 43.1677 49.239 43.2997 49.839 43.563 C 50.4382 43.8263 50.955 44.1743 51.387 44.6063 C 51.819 45.0383 52.1655 45.5505 52.425 46.1415 C 52.6845 46.7325 52.8143 47.346 52.8143 47.982 C 52.8143 48.6247 52.6852 49.2398 52.4273 49.8263 C 52.17 50.4128 51.8197 50.9205 51.3765 51.3495 C 50.9333 51.7777 50.4202 52.1205 49.8375 52.3762 C 49.2548 52.632 48.6307 52.7602 47.964 52.7602 Z"
            ]}
        case "☀ Retrowave":
            return {nombre:nombre, paleta:"0C0D2C 201348 56236F BB318F FF458F FF9468 FFE6AA 66EEFF 5163C8 E6FEFF", capas:[
                "2|-1|1|0 0 0 0 0 0|M 2 80 L 28 61 L 71 61 L 94 80 L 72 85 L 23 85 Z|1",
                "-1|4|1|0 0 0 0 0 0|M 6 81 L 90 81 M 23 86 L 73 86",
                "0|8|1.25|0 0 0 0 0 0|M 12 56 L 26 56 L 26 77 C 26 81 11 81 11 77 Z M 84 56 L 70 56 L 70 77 C 70 81 85 81 85 77 Z",
                "2|7|1.5|0 0 0 0 0 0|M 8 54 L 19 44 L 29 27 C 35 24 61 24 67 27 L 77 44 L 88 54 L 86 69 L 74 75 L 22 75 L 10 69 Z|1",
                "1|4|1.3|0 0 0 0 0 0|M 23 44 L 31 29 L 65 29 L 73 44 Z|1",
                "-1|5|1.55|0 0 0 0 0 0|M 33 31 L 63 31",
                "-1|5|1.55|0 0 0 0 0 0|M 31 34.4 L 65 34.4",
                "-1|3|1.55|0 0 0 0 0 0|M 29 37.8 L 67 37.8",
                "-1|3|1.55|0 0 0 0 0 0|M 27 41.2 L 69 41.2",
                "8|-1|1|0 0 0 0 0 0|M 9 51 L 19 44 L 29 27 L 27 40 L 22 46 L 36 50 Z M 87 51 L 77 44 L 67 27 L 69 40 L 74 46 L 60 50 Z",
                "3|7|1|0 0 0 0 0 0|M 13 44 L 5 44 L 5 48 L 13 49 Z M 83 44 L 91 44 L 91 48 L 83 49 Z",
                "0|4|1.4|0 0 0 0 0 0|M 8 52 L 88 52 L 85 68 L 11 68 Z|1",
                "4|5|1.1|0 0 0 0 0 0|M 12 55 L 37 55 L 38 62 L 14 62 Z M 84 55 L 59 55 L 58 62 L 82 62 Z|1",
                "-1|2|1.3|0 0 0 0 0 0|M 17 55 L 18 62 M 79 55 L 78 62",
                "-1|2|1.3|0 0 0 0 0 0|M 22 55 L 23 62 M 74 55 L 73 62",
                "-1|2|1.3|0 0 0 0 0 0|M 27 55 L 28 62 M 69 55 L 68 62",
                "-1|2|1.3|0 0 0 0 0 0|M 32 55 L 33 62 M 64 55 L 63 62",
                "-1|6|1.35|0 0 0 0 0 0|M 14 56 L 36 56 M 16 59 L 36 59 M 82 56 L 60 56 M 80 59 L 60 59",
                "6|0|0.8|0 0 0 0 0 0|M 42 57 L 54 57 L 54 62 L 42 62 Z",
                "-1|0|0.8|0 0 0 0 0 0|M 45 59 L 51 59 M 46 60.5 L 50 60.5",
                "1|8|1.2|0 0 0 0 0 0|M 10 65 L 86 65 L 83 71 L 68 76 L 28 76 L 13 71 Z|1",
                "-1|7|1.6|0 0 0 0 0 0|M 12 66 L 84 66 M 26 73 L 70 73",
                "0|5|1|0 0 0 0 0 0|M 17 70 L 27 70 L 29 74 L 18 74 Z M 79 70 L 69 70 L 67 74 L 78 74 Z",
                "-1|7|1.8|0 0 0 0 0 0|M 14 46 L 82 46 M 21 49 L 75 49",
                "8|1|0.95|0 0 0 0 0 0|M 14 43 L 82 43 L 79 46 L 17 46 Z",
                "-1|4|2|0 0 0 0 0 0|M 13 43 L 83 43",
                "9|-1|1|0 0 0 3.7 75 43 0.23 0.23|M 75 39 C 75.48 42.08 75.72 42.52 78.28 43 C 75.72 43.48 75.48 43.92 75 47 C 74.52 43.92 74.28 43.48 71.72 43 C 74.28 42.52 74.52 42.08 75 39 Z",
                "9|-1|1|0 0 0 4.4 19 57 0.23 0.23|M 19 54 C 19.36 56.31 19.54 56.64 21.46 57 C 19.54 57.36 19.36 57.69 19 60 C 18.64 57.69 18.46 57.36 16.54 57 C 18.46 56.64 18.64 56.31 19 54 Z",
                "-1|3|1.1|0 0 0 0 0 0|M 7 34 L 19 34 M 2 38 L 11 38 M 79 33 L 89 33 M 82 37 L 94 37",
                "5|-1|1|0 0 0 3.8 12 21 0.23 0.23|M 12 18 C 12.36 20.31 12.54 20.64 14.46 21 C 12.54 21.36 12.36 21.69 12 24 C 11.64 21.69 11.46 21.36 9.54 21 C 11.46 20.64 11.64 20.31 12 18 Z",
                "5|-1|1|0 0 0 4.43 74 17 0.23 0.23|M 74 13 C 74.48 16.08 74.72 16.52 77.28 17 C 74.72 17.48 74.48 17.92 74 21 C 73.52 17.92 73.28 17.48 70.72 17 C 73.28 16.52 73.52 16.08 74 13 Z",
                "5|-1|1|0 0 0 5.06 84 22 0.23 0.23|M 84 20 C 84.24 21.54 84.36 21.76 85.64 22 C 84.36 22.24 84.24 22.46 84 24 C 83.76 22.46 83.64 22.24 82.36 22 C 83.64 21.76 83.76 21.54 84 20 Z",
                "5|-1|1|0 0 0 5.69 36 12 0.23 0.23|M 36 10 C 36.24 11.54 36.36 11.76 37.64 12 C 36.36 12.24 36.24 12.46 36 14 C 35.76 12.46 35.64 12.24 34.36 12 C 35.64 11.76 35.76 11.54 36 10 Z"
            ]}
        case "◆ Cyberpunk":
            return {nombre:nombre, paleta:"090F26 191739 35225C 592D99 E63786 FF69BA E9A916 FFE548 18DDE9 B3FBFF FFF6CC", capas:[
                "7|-1|1|0 0 0 0 0 0|M 7 17 L 45 7 L 30 15 L 73 10 L 30 26 L 26 30 L 5 31 L 21 25 Z",
                "1|8|1.45|0 0 0 0 0 0|M 10 48 C 12 8 65 2 80 35 L 88 43 L 81 52 L 84 69 L 71 82 L 42 77 L 22 68 L 16 54 Z|1",
                "6|0|1.5|0 0 0 0 0 0|M 12 46 C 12 13 53 5 73 25 L 81 35 L 52 33 L 43 46 L 33 47 L 28 38 Z|1",
                "7|-1|1|0 0 0 0 0 0|M 16 39 C 22 18 47 10 66 23 L 40 23 L 31 34 Z",
                "0|-1|1|0 0 0 0 0 0|M 41 17 L 56 17 L 70 30 L 56 28 Z",
                "-1|10|1.2|0 0 0 0 0 0|M 18 33 C 25 22 36 18 48 18 M 56 31 L 74 33",
                "0|5|1.55|0 0 0 0 0 0|M 44 36 L 82 36 L 90 44 L 79 57 L 53 58 L 38 50 Z|1",
                "4|-1|1|0 0 0 0 0 0|M 48 39 L 82 39 L 86 44 L 77 53 L 54 51 L 43 46 Z|1",
                "5|-1|1|0 0 0 0 0 0|M 52 41 L 79 41 L 75 44 L 50 45 Z",
                "-1|9|1.3|0 0 0 0 0 0|M 45 46 L 77 48 L 84 43",
                "2|8|1.4|0 0 0 0 0 0|M 45 50 L 66 59 L 78 57 L 84 70 L 70 84 L 50 78 L 35 62 Z",
                "7|0|1.3|0 0 0 0 0 0|M 41 58 L 60 66 L 79 61 L 80 68 L 69 79 L 52 73 Z|1",
                "-1|0|2.3|0 0 0 0 0 0|M 55 68 L 58 72 M 61 69 L 64 74 M 67 68 L 70 73",
                "2|7|1.6|0 0 0 0 0 0|M 45 52 C 45 60.84 37.84 68 29 68 C 20.16 68 13 60.84 13 52 C 13 43.16 20.16 36 29 36 C 37.84 36 45 43.16 45 52 Z|1",
                "0|4|1.3|0 0 0 0 0 0|M 41 52 C 41 58.63 35.63 64 29 64 C 22.37 64 17 58.63 17 52 C 17 45.37 22.37 40 29 40 C 35.63 40 41 45.37 41 52 Z|1",
                "-1|8|2|0 0 0 0 0 0|M 37 52 C 37 56.42 33.42 60 29 60 C 24.58 60 21 56.42 21 52 C 21 47.58 24.58 44 29 44 C 33.42 44 37 47.58 37 52 Z",
                "7|-1|1|0 0 0 0 0 0|M 30 46 L 24 53 L 29 53 L 27 58 L 35 50 L 30 50 Z",
                "3|8|1.1|0 0 0 0 0 0|M 17 52 L 6 46 L 6 28 L 12 35 L 12 43 L 22 48 Z",
                "-1|5|1.6|0 0 0 0 0 0|M 7 69 L 20 69 L 28 77 L 40 77 M 4 76 L 18 76 M 30 82 L 46 82",
                "9|-1|1|0 0 0 3.7 72 41 0.23 0.23|M 72 37.4 C 72.43 40.17 72.65 40.57 74.95 41 C 72.65 41.43 72.43 41.83 72 44.6 C 71.57 41.83 71.35 41.43 69.05 41 C 71.35 40.57 71.57 40.17 72 37.4 Z",
                "10|-1|1|0 0 0 3.7 24 39 0.23 0.23|M 24 36.45 C 24.31 38.41 24.46 38.69 26.09 39 C 24.46 39.31 24.31 39.59 24 41.55 C 23.69 39.59 23.54 39.31 21.91 39 C 23.54 38.69 23.69 38.41 24 36.45 Z"
            ]}
        case "⛩ King of Curses":
            return {nombre:nombre, paleta:"2A202F 5B3545 A53247 D9504D F9D6B0 201621 571E1C", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.15|0 0 0 0 0 0|M 71.00 38.00 C 71.00 50.70 60.70 61.00 48.00 61.00 C 35.30 61.00 25.00 50.70 25.00 38.00 C 25.00 25.30 35.30 15.00 48.00 15.00 C 60.70 15.00 71.00 25.30 71.00 38.00 Z",
                "-1|5|1.85|0 0 0 0 0 0|M 18 75 L 32 64 L 63 64 L 79 75 L 76 79 L 19 79 Z",
                "-1|5|2.05|0 0 0 0 0 0|M 17 30 C 32 33 64 33 80 25 L 76 34 C 59 40 35 40 21 36 Z",
                "1|6|0.45|0 0 0 0 0 0|M 71.00 38.00 C 71.00 50.70 60.70 61.00 48.00 61.00 C 35.30 61.00 25.00 50.70 25.00 38.00 C 25.00 25.30 35.30 15.00 48.00 15.00 C 60.70 15.00 71.00 25.30 71.00 38.00 Z|1",
                "0|-1|1|0 0 0 0 0 0|M 18 75 L 32 64 L 63 64 L 79 75 L 76 79 L 19 79 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 32 39 L 37 39 L 37 68 L 32 68 Z|1",
                "2|-1|1|0 0 0 0 0 0|M 59 39 L 64 39 L 64 68 L 59 68 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 26 40 L 69 40 L 69 44 L 26 44 Z|1",
                "2|3|1.2|0 0 0 0 0 0|M 17 30 C 32 33 64 33 80 25 L 76 34 C 59 40 35 40 21 36 Z|1",
                "-1|0|2|0 0 0 0 0 0|M 43 35 L 43 44 M 51 34 L 52 43",
                "3|-1|1|-1.5 1.2 -4 3.6 48 48|M 18 62 L 61 21 L 33 52 Z|1",
                "4|-1|1|-1.5 1.2 -4 3.6 48 48|M 36 69 L 77 39 L 53 61 Z"
            ]}
        case "Personalizado":
            return {nombre:nombre, paleta:"3D7EBE 2A3142 FFFFFF 6FB0E0 E6E6E6 316090 37526A", capas:[
                "6|-1|1|0 0 0 0 0 0|M 72.00 83.00 C 72.00 84.88 61.25 86.40 48.00 86.40 C 34.75 86.40 24.00 84.88 24.00 83.00 C 24.00 81.12 34.75 79.60 48.00 79.60 C 61.25 79.60 72.00 81.12 72.00 83.00 Z",
                "5|-1|1|0 0 0 0 0 0|M 65.00 83.50 C 65.00 84.44 57.39 85.20 48.00 85.20 C 38.61 85.20 31.00 84.44 31.00 83.50 C 31.00 82.56 38.61 81.80 48.00 81.80 C 57.39 81.80 65.00 82.56 65.00 83.50 Z",
                "-1|5|2.8|0 0 0 0 0 0|M 21 62 C 13 43 26 23 44 20 C 63 15 80 27 81 40 C 82 49 69 46 65 52 C 61 61 73 66 60 73 C 44 83 28 75 21 62 Z",
                "-1|5|2.15|0 0 0 0 0 0|M 34.20 51.00 C 34.20 53.32 32.32 55.20 30.00 55.20 C 27.68 55.20 25.80 53.32 25.80 51.00 C 25.80 48.68 27.68 46.80 30.00 46.80 C 32.32 46.80 34.20 48.68 34.20 51.00 Z",
                "-1|5|2.15|0 0 0 0 0 0|M 67.20 32.00 C 67.20 34.32 65.32 36.20 63.00 36.20 C 60.68 36.20 58.80 34.32 58.80 32.00 C 58.80 29.68 60.68 27.80 63.00 27.80 C 65.32 27.80 67.20 29.68 67.20 32.00 Z",
                "-1|5|2.25|0.8 -0.7 6 4 48 51|M 42 55 C 37.1608 56.5259 31.4408 64.3259 31 70 C 35.7292 68.6241 41.7792 60.3741 42 55 Z",
                "2|1|2|0 0 0 0 0 0|M 21 62 C 13 43 26 23 44 20 C 63 15 80 27 81 40 C 82 49 69 46 65 52 C 61 61 73 66 60 73 C 44 83 28 75 21 62 Z|1",
                "1|6|0.45|0 0 0 0 0 0|M 34.20 51.00 C 34.20 53.32 32.32 55.20 30.00 55.20 C 27.68 55.20 25.80 53.32 25.80 51.00 C 25.80 48.68 27.68 46.80 30.00 46.80 C 32.32 46.80 34.20 48.68 34.20 51.00 Z|1",
                "3|6|0.45|0 0 0 0 0 0|M 38.20 36.00 C 38.20 38.32 36.32 40.20 34.00 40.20 C 31.68 40.20 29.80 38.32 29.80 36.00 C 29.80 33.68 31.68 31.80 34.00 31.80 C 36.32 31.80 38.20 33.68 38.20 36.00 Z|1",
                "4|-1|1.3|0 0 0 0 0 0|M 52.20 29.00 C 52.20 31.32 50.32 33.20 48.00 33.20 C 45.68 33.20 43.80 31.32 43.80 29.00 C 43.80 26.68 45.68 24.80 48.00 24.80 C 50.32 24.80 52.20 26.68 52.20 29.00 Z",
                "0|-1|1.3|0 0 0 0 0 0|M 67.20 32.00 C 67.20 34.32 65.32 36.20 63.00 36.20 C 60.68 36.20 58.80 34.32 58.80 32.00 C 58.80 29.68 60.68 27.80 63.00 27.80 C 65.32 27.80 67.20 29.68 67.20 32.00 Z|1",
                "4|-1|1|0.8 -0.7 6 4 48 51|M 35 65 L 41 51 L 70 22 L 74 26 L 46 57 Z",
                "0|-1|1.4|0.8 -0.7 6 4 48 51|M 42 55 C 37.1608 56.5259 31.4408 64.3259 31 70 C 35.7292 68.6241 41.7792 60.3741 42 55 Z|1",
                "-1|1|1.8|0.8 -0.7 6 4 48 51|M 47 49 L 52 53"
            ]}
    }
    return 0
}



GenerarDatosVisualesTema(nombre) {
    switch nombre {
        case "Plantas vs Zombis":
            return {id:nombre, particula:"M 12 2 C 17 5 20 10 14 15 L 12 22 L 10 15 C 4 10 7 5 12 2 Z M 12 7 L 12 16 M 3 15 L 5 13 L 7 15 L 5 17 Z", vx:[-10,10], vy:[-14,5], spin:0.031, sway:2.2,
                escena:{nombre:nombre, paleta:"173A2B 41794A 9BC86A F4BE55 FFF1AB 736D81 B2B2A2", opacidades:[112,128,142,164,182,120,145], capas:[
                "0|-1|1|0 0 0 0 0 0|M 0 96 L 0 86 L 20 80 L 46 86 L 76 79 L 96 87 L 96 96 Z|1",
                "1|-1|1|0 0 0 0 0 0|M 0 91 L 20 86 L 46 92 L 76 86 L 96 91 L 96 96 Z|1",
                "-1|2|0.75|0 0 0 0 0 0|M 0 92 L 20 88 L 46 94 L 76 88 L 96 93",
                "5|0|0.7|0 0 0 0 0 0|M 71 84 L 71 72 C 71 66 77 64 81 68 C 83 69 84 73 84 76 L 84 87 Z|1",
                "-1|6|0.85|0 0 0 0 0 0|M 75 73 L 81 74 M 78 70 L 78 79",
                "1|-1|1|0 0 5 5 17 86|M 17 87 L 16 77 L 18 76 L 20 87 Z M 17 80 C 9 79 9 74 9 74 C 17 73 19 77 17 80 Z M 17 82 C 20 75 27 75 27 75 C 26 82 22 83 17 82 Z|1",
                "3|1|0.75|0 0 5 5 17 86|M 20.1 73 C 20.1 74.71 18.71 76.1 17 76.1 C 15.29 76.1 13.9 74.71 13.9 73 C 13.9 71.29 15.29 69.9 17 69.9 C 18.71 69.9 20.1 71.29 20.1 73 Z|1",
                "4|-1|1|0.3 -0.2 3 5.5 48 88|M 7 86.7 L 7.33 87.68 L 8.3 88 L 7.33 88.33 L 7 89.3 L 6.68 88.33 L 5.7 88 L 6.68 87.68 Z M 54 85.5 L 54.38 86.63 L 55.5 87 L 54.38 87.38 L 54 88.5 L 53.63 87.38 L 52.5 87 L 53.63 86.63 Z"
                ]}}
        case "TikTok":
            return {id:nombre, particula:"M 3 13 L 7 13 L 10 5 L 14 19 L 17 12 L 21 12 M 6 6 L 9 3 M 16 21 L 20 18", vx:[-16,16], vy:[-8,12], spin:0.045, sway:2.8,
                escena:{nombre:nombre, paleta:"171626 2B324F 23D6D1 FF476F F4F4FC 845BD4 9FA8C8", opacidades:[105,122,162,158,180,127,147], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 L 13 86 L 33 91 L 62 85 L 96 89 L 96 96 Z|1",
                "-1|2|0.8|0 0 0 0 0 0|M 0 91 L 14 86 L 32 91 L 63 85 L 96 89",
                "-1|3|0.75|0 0 0 0 0 0|M 0 94 L 22 91 L 44 94 L 73 88 L 96 92",
                "-1|2|0.9|0.3 -0.2 0 3.2 48 78|M 4 79 L 8 79 L 11 73 L 14 83 L 18 76 L 24 76 M 74 77 L 80 77 L 84 70 L 88 82 L 91 76 L 96 76",
                "3|-1|1|0 -0.4 3 3.2 48 86|M 8 87 L 12 85 L 13 89 L 9 90 Z M 86 85 L 90 83 L 91 87 L 87 88 Z",
                "5|-1|1|0 0 0 0 0 0|M 5 96 L 8 94 L 34 94 L 36 96 Z M 61 96 L 63 94 L 89 94 L 92 96 Z|1",
                "4|-1|1|0 -0.5 2 3.6 48 88|M 16 86.6 L 16.35 87.65 L 17.4 88 L 16.35 88.35 L 16 89.4 L 15.65 88.35 L 14.6 88 L 15.65 87.65 Z M 81 88.5 L 81.38 89.63 L 82.5 90 L 81.38 90.38 L 81 91.5 L 80.63 90.38 L 79.5 90 L 80.63 89.63 Z"
                ]}}
        case "Sal Marina":
            return {id:nombre, particula:"M 12 2 C 8 8 3 12 5 17 C 8 24 19 24 20 17 C 22 12 16 8 12 2 Z M 8 16 C 8 19 10 20 12 20", vx:[-11, 9], vy:[-18, 3], spin:0.018, sway:1.25,
                escena:{nombre:nombre, paleta:"244955 4E8B94 8BD1C9 DFF8EF BFF0DD", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 93 C 20 84 26 98 43 90 C 58 84 68 95 96 87 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 4.7 48 96|M 0 94 C 18 88 30 98 47 92 C 65 86 77 94 96 90",
                "3|-1|1|0 0 5 3.8 51 93|M 25.00 85.80 L 25.31 86.68 L 26.20 87.00 L 25.31 87.32 L 25.00 88.20 L 24.69 87.32 L 23.80 87.00 L 24.69 86.68 Z M 71.00 85.40 L 71.42 86.57 L 72.60 87.00 L 71.42 87.43 L 71.00 88.60 L 70.58 87.43 L 69.40 87.00 L 70.58 86.57 Z"
                ]}}
        case "Alba":
            return {id:nombre, particula:"M 3 18 L 10 3 L 20 6 L 15 21 Z M 8 17 L 14 8", vx:[-9, 13], vy:[-10, 8], spin:0.022, sway:1.48,
                escena:{nombre:nombre, paleta:"D78F81 EAAD72 FFB75D C35F47 774266", opacidades:[60,82,87,104,97], capas:[
                    "2|-1|1|0 0 0 0 0 0|M 88 22 C 88 28.08 85.31 33 82 33 C 78.69 33 76 28.08 76 22 C 76 15.92 78.69 11 82 11 C 85.31 11 88 15.92 88 22 Z|1",
                    "0|-1|1|0 0 0 0 0 0|M 0 71 L 10 44 L 24 70 L 32 56 L 48 87 L 76 56 L 83 67 L 91 38 L 96 53 L 96 96 L 0 96 Z",
                    "1|-1|1|0 0 0 0 0 0|M 0 80 L 10 56 L 24 77 L 32 67 L 48 87 L 76 66 L 83 77 L 91 49 L 96 53 L 96 96 L 0 96 Z",
                    "2|-1|1|0 0 0 0 0 0|M 0 89 L 10 68 L 24 84 L 32 78 L 48 87 L 76 76 L 83 87 L 91 60 L 96 53 L 96 96 L 0 96 Z",
                    "-1|4|0.72|1.2 0.3 0 6 85 81|M 77 81 L 93 81 M 81.8 83.2 L 89.8 83.2",
                    "-1|3|0.72|1.2 0.3 0 7 10 88|M 3 88 L 17 88 M 7.2 90.2 L 14.2 90.2"
                ]}}
        case "Caliza":
            return {id:nombre, particula:"M 2 17 L 10 4 L 21 5 L 23 10 L 15 20 L 6 21 Z M 6 16 L 14 11 L 22 10", vx:[-7, 17], vy:[-2, 13], spin:0.026, sway:1.71,
                escena:{nombre:nombre, paleta:"463C39 827367 B1A296 E2D6C1 F8EEDF", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 L 26 88 L 44 92 L 67 86 L 96 90 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.02 48 96|M 0 94 L 26 90 L 44 94 L 67 89 L 96 92",
                "3|-1|1|0 0 5 4.5 51 93|M 39.00 83.80 L 39.31 84.68 L 40.20 85.00 L 39.31 85.32 L 39.00 86.20 L 38.69 85.32 L 37.80 85.00 L 38.69 84.68 Z M 77.00 85.40 L 77.42 86.57 L 78.60 87.00 L 77.42 87.43 L 77.00 88.60 L 76.58 87.43 L 75.40 87.00 L 76.58 86.57 Z"
                ]}}
        case "Nenúfar":
            return {id:nombre, particula:"M 12 22 C 1 17 2 7 12 2 C 21 9 22 17 12 22 Z M 12 19 L 12 9", vx:[-5, 21], vy:[6, 18], spin:0.03, sway:1.94,
                escena:{nombre:nombre, paleta:"1F4D48 43826D 87B37C C3758E FFE0DA", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 C 18 90 32 96 56 91 C 75 86 89 94 96 91 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.18 48 96|M 0 94 C 20 91 33 97 55 94 C 70 91 87 95 96 94",
                "3|-1|1|0 0 5 4.85 51 93|M 46.00 85.80 L 46.31 86.68 L 47.20 87.00 L 46.31 87.32 L 46.00 88.20 L 45.69 87.32 L 44.80 87.00 L 45.69 86.68 Z M 80.00 85.40 L 80.42 86.57 L 81.60 87.00 L 80.42 87.43 L 80.00 88.60 L 79.58 87.43 L 78.40 87.00 L 79.58 86.57 Z"
                ]}}
        case "Pizarra":
            return {id:nombre, particula:"M 2 20 L 5 16 L 17 4 L 20 7 L 8 19 Z M 13 6 L 17 9", vx:[-3, 9], vy:[-18, 23], spin:0.034, sway:2.17,
                escena:{nombre:nombre, paleta:"283A4D 51677F 8098A5 C0D4D9 F1F5E9", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 L 22 86 L 45 91 L 68 87 L 96 91 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.34 48 96|M 0 94 L 24 88 L 45 94 L 70 90 L 96 93",
                "3|-1|1|0 0 5 5.2 51 93|M 53.00 84.80 L 53.31 85.68 L 54.20 86.00 L 53.31 86.32 L 53.00 87.20 L 52.69 86.32 L 51.80 86.00 L 52.69 85.68 Z M 71.00 85.40 L 71.42 86.57 L 72.60 87.00 L 71.42 87.43 L 71.00 88.60 L 70.58 87.43 L 69.40 87.00 L 70.58 86.57 Z"
                ]}}
        case "Cobre Verde":
            return {id:nombre, particula:"M 12 2 L 23 10 L 14 22 L 3 17 L 4 7 Z M 12 2 L 14 22 M 4 7 L 20 11", vx:[-1, 13], vy:[-10, 3], spin:0.038, sway:2.4,
                escena:{nombre:nombre, paleta:"214741 4B8F77 76BA9B CC8F60 F2C585", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 C 18 86 29 91 43 89 C 63 86 82 91 96 88 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.5 48 96|M 1 94 C 20 88 35 94 49 91 C 70 90 83 94 96 92",
                "3|-1|1|0 0 5 5.55 51 93|M 25.00 83.80 L 25.31 84.68 L 26.20 85.00 L 25.31 85.32 L 25.00 86.20 L 24.69 85.32 L 23.80 85.00 L 24.69 84.68 Z M 74.00 85.40 L 74.42 86.57 L 75.60 87.00 L 74.42 87.43 L 74.00 88.60 L 73.58 87.43 L 72.40 87.00 L 73.58 86.57 Z"
                ]}}
        case "Siroco":
            return {id:nombre, particula:"M 2 15 C 9 18 16 7 22 7 C 20 14 11 22 2 19 Z M 6 12 L 14 7", vx:[-11, 17], vy:[-2, 8], spin:0.042, sway:2.63,
                escena:{nombre:nombre, paleta:"48251F 925147 CE794E EEB982 FFE4B0", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 93 C 16 95 22 84 42 87 C 64 92 72 83 96 91 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.66 48 96|M 0 95 C 18 96 27 88 43 90 C 67 94 74 87 96 92",
                "3|-1|1|0 0 5 5.9 51 93|M 32.00 85.80 L 32.31 86.68 L 33.20 87.00 L 32.31 87.32 L 32.00 88.20 L 31.69 87.32 L 30.80 87.00 L 31.69 86.68 Z M 77.00 85.40 L 77.42 86.57 L 78.60 87.00 L 77.42 87.43 L 77.00 88.60 L 76.58 87.43 L 75.40 87.00 L 76.58 86.57 Z"
                ]}}
        case "Tinta Azul":
            return {id:nombre, particula:"M 12 2 C 17 10 23 13 19 19 C 17 24 6 24 4 18 C 4 13 8 10 12 2 Z M 7 16 L 9 20", vx:[-9, 21], vy:[6, 13], spin:0.046, sway:2.86,
                escena:{nombre:nombre, paleta:"151B36 3D4F89 6F84BC A7C0EB E6F1FB", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 93 C 22 90 37 96 52 91 C 67 87 85 92 96 87 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.82 48 96|M 0 94 C 26 90 32 98 55 93 C 72 90 85 93 96 90",
                "3|-1|1|0 0 5 6.25 51 93|M 39.00 84.80 L 39.31 85.68 L 40.20 86.00 L 39.31 86.32 L 39.00 87.20 L 38.69 86.32 L 37.80 86.00 L 38.69 85.68 Z M 80.00 85.40 L 80.42 86.57 L 81.60 87.00 L 80.42 87.43 L 80.00 88.60 L 79.58 87.43 L 78.40 87.00 L 79.58 86.57 Z"
                ]}}
        case "Ascua":
            return {id:nombre, particula:"M 12 1 L 16 10 L 21 13 L 16 22 L 8 21 L 3 15 L 7 10 Z", vx:[-7, 9], vy:[-18, 18], spin:0.05, sway:3.09,
                escena:{nombre:nombre, paleta:"300D17 8A2830 C6493F F47B44 FFC877", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 93 L 15 88 L 30 91 L 47 86 L 64 92 L 81 85 L 96 93 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 5.98 48 96|M 3 95 L 18 89 L 31 93 L 47 88 L 65 94 L 81 87 L 94 94",
                "3|-1|1|0 0 5 6.6 51 93|M 46.00 83.80 L 46.31 84.68 L 47.20 85.00 L 46.31 85.32 L 46.00 86.20 L 45.69 85.32 L 44.80 85.00 L 45.69 84.68 Z M 71.00 85.40 L 71.42 86.57 L 72.60 87.00 L 71.42 87.43 L 71.00 88.60 L 70.58 87.43 L 69.40 87.00 L 70.58 86.57 Z"
                ]}}
        case "Obsidiana":
            return {id:nombre, particula:"M 12 2 L 22 10 L 16 23 L 5 17 L 3 10 Z M 12 2 L 12 14 L 22 10", vx:[-5, 13], vy:[-10, 23], spin:0.054, sway:3.32,
                escena:{nombre:nombre, paleta:"141626 26354D 4C6687 91ACCC D5EEFE", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 94 L 11 84 L 18 91 L 33 83 L 42 92 L 57 88 L 65 93 L 78 84 L 96 91 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 6.14 48 96|M 0 96 L 11 86 L 18 94 L 33 85 L 42 95 L 57 90 L 65 95 L 78 86 L 96 93",
                "3|-1|1|0 0 5 6.95 51 93|M 53.00 85.80 L 53.31 86.68 L 54.20 87.00 L 53.31 87.32 L 53.00 88.20 L 52.69 87.32 L 51.80 87.00 L 52.69 86.68 Z M 74.00 85.40 L 74.42 86.57 L 75.60 87.00 L 74.42 87.43 L 74.00 88.60 L 73.58 87.43 L 72.40 87.00 L 73.58 86.57 Z"
                ]}}
        case "Sol Negro":
            return {id:nombre, particula:"M 3 13 C 4 5 11 2 19 6 C 14 5 9 10 9 15 C 10 19 14 21 18 20 C 11 24 3 20 3 13 Z", vx:[-3, 17], vy:[-2, 3], spin:0.058, sway:3.55,
                escena:{nombre:nombre, paleta:"490F26 7B1228 BF2917 FF7322 FFE584", opacidades:[55,68,74,95,148], capas:[
                    "-1|0|0.38|0 0 2 10 48 48|M 31 103.43 C 20.48 91.99 14 70.86 14 48 C 14 25.14 20.48 4.01 31 -7.43 M 65 103.43 C 75.52 91.99 82 70.86 82 48 C 82 25.14 75.52 4.01 65 -7.43",
                    "-1|1|0.38|0 0 2 11 48 48|M 29.5 106.89 C 18.05 94.74 11 72.29 11 48 C 11 23.71 18.05 1.26 29.5 -10.89 M 66.5 106.89 C 77.95 94.74 85 72.29 85 48 C 85 23.71 77.95 1.26 66.5 -10.89",
                    "-1|2|0.38|0 0 2 12 48 48|M 28 110.35 C 15.62 97.49 8 73.72 8 48 C 8 22.28 15.62 -1.49 28 -14.35 M 68 110.35 C 80.38 97.49 88 73.72 88 48 C 88 22.28 80.38 -1.49 68 -14.35",
                    "-1|3|0.38|0 0 2 13 48 48|M 26.5 113.82 C 13.2 100.24 5 75.15 5 48 C 5 20.85 13.2 -4.24 26.5 -17.82 M 69.5 113.82 C 82.8 100.24 91 75.15 91 48 C 91 20.85 82.8 -4.24 69.5 -17.82",
                    "4|-1|1|0 0 0 3.8 5 54 0.23 0.23|M 5 52.4 C 5.19 53.63 5.29 53.81 6.31 54 C 5.29 54.19 5.19 54.37 5 55.6 C 4.81 54.37 4.71 54.19 3.69 54 C 4.71 53.81 4.81 53.63 5 52.4 Z",
                    "4|-1|1|0 0 0 4.43 18 87 0.23 0.23|M 18 85.7 C 18.16 86.7 18.23 86.84 19.07 87 C 18.23 87.16 18.16 87.3 18 88.3 C 17.84 87.3 17.77 87.16 16.93 87 C 17.77 86.84 17.84 86.7 18 85.7 Z",
                    "4|-1|1|0 0 0 5.06 85 65 0.23 0.23|M 85 62.8 C 85.26 64.49 85.4 64.74 86.8 65 C 85.4 65.26 85.26 65.51 85 67.2 C 84.74 65.51 84.6 65.26 83.2 65 C 84.6 64.74 84.74 64.49 85 62.8 Z",
                    "4|-1|1|0 0 0 5.69 88 25 0.23 0.23|M 88 23.4 C 88.19 24.63 88.29 24.81 89.31 25 C 88.29 25.19 88.19 25.37 88 26.6 C 87.81 25.37 87.71 25.19 86.69 25 C 87.71 24.81 87.81 24.63 88 23.4 Z"
                ]}}
        case "Leviatán":
            return {id:nombre, particula:"M 4 18 C 4 10 13 7 22 4 C 20 13 14 20 6 22 Z M 6 20 L 17 9", vx:[-1, 21], vy:[6, 8], spin:0.062, sway:3.78,
                escena:{nombre:nombre, paleta:"09273A 1C626D 459A9B 76E5D2 CFFFF6", opacidades:[144, 157, 166, 179, 187], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 L 16 84 L 29 92 L 41 87 L 57 91 L 77 82 L 96 90 L 96 96 Z|1",
                "-1|2|0.75|0 0 2.3 6.46 48 96|M 0 95 C 25 78 26 100 48 93 C 65 84 79 91 96 86",
                "3|-1|1|0 0 5 7.65 51 93|M 32.00 83.80 L 32.31 84.68 L 33.20 85.00 L 32.31 85.32 L 32.00 86.20 L 31.69 85.32 L 30.80 85.00 L 31.69 84.68 Z M 80.00 85.40 L 80.42 86.57 L 81.60 87.00 L 80.42 87.43 L 80.00 88.60 L 79.58 87.43 L 78.40 87.00 L 79.58 86.57 Z",
                "0|2|0.75|1.4 0.4 0 7 48 96|M 2 96 L 2 92 C 18 85 23 95 39 94 C 59 92 70 82 95 86 L 96 96 Z",
                "-1|3|0.85|0 0 3.8 5.4 48 96|M 6 94 C 8 91 8 87 9 83 M 6 94 C 5 88 1 88 1 86 M 86 96 C 84 90 86 85 91 81 M 86 96 C 88 91 93 91 96 89",
                "-1|2|0.95|-1.4 -0.45 0 6.6 48 88|M 30 88 C 34 85 37 85 40 86 L 44 84 L 44 88 L 40 87 C 36 90 33 90 30 88 Z M 59 83 C 62 81 66 81 68 82 L 71 81 L 71 84 L 68 83 C 64 85 61 85 59 83 Z"
                ]}}
        case "Estrella Rota":
            return {id:nombre, particula:"M 12 1 L 15 7 L 22 9 L 17 14 L 19 22 L 12 18 L 5 22 L 7 14 L 2 9 L 9 7 Z", vx:[-11, 9], vy:[-18, 13], spin:0.066, sway:4.01,
                escena:{nombre:nombre, paleta:"402556 6B327E 8E55B2 ED96D3 FFE5A2", opacidades:[95,108,124,145,166], capas:[
                    "-1|1|0.32|0 2 1 9 48 48|M -3 85 C 18 51 74 71 100 8",
                    "-1|2|0.32|0 2 1 10 48 48|M -3 92 C 18 58 74 78 100 15",
                    "-1|3|0.32|0 2 1 11 48 48|M -3 99 C 18 65 74 85 100 22",
                    "4|-1|1|0 0 0 3.8 6 23 0.23 0.23|M 6 21.7 C 6.16 22.7 6.23 22.84 7.07 23 C 6.23 23.16 6.16 23.3 6 24.3 C 5.84 23.3 5.77 23.16 4.93 23 C 5.77 22.84 5.84 22.7 6 21.7 Z",
                    "4|-1|1|0 0 0 4.43 27 14 0.23 0.23|M 27 12.5 C 27.18 13.65 27.27 13.82 28.23 14 C 27.27 14.18 27.18 14.35 27 15.5 C 26.82 14.35 26.73 14.18 25.77 14 C 26.73 13.82 26.82 13.65 27 12.5 Z",
                    "4|-1|1|0 0 0 5.06 69 32 0.23 0.23|M 69 30.9 C 69.13 31.75 69.2 31.87 69.9 32 C 69.2 32.13 69.13 32.25 69 33.1 C 68.87 32.25 68.8 32.13 68.1 32 C 68.8 31.87 68.87 31.75 69 30.9 Z",
                    "4|-1|1|0 0 0 5.69 92 8 0.23 0.23|M 92 6.4 C 92.19 7.63 92.29 7.81 93.31 8 C 92.29 8.19 92.19 8.37 92 9.6 C 91.81 8.37 91.71 8.19 90.69 8 C 91.71 7.81 91.81 7.63 92 6.4 Z",
                    "4|-1|1|0 0 0 6.32 82 21 0.23 0.23|M 82 20.25 C 82.09 20.83 82.14 20.91 82.61 21 C 82.14 21.09 82.09 21.17 82 21.75 C 81.91 21.17 81.86 21.09 81.39 21 C 81.86 20.91 81.91 20.83 82 20.25 Z",
                    "4|-1|1|0 0 0 3.8 14 61 0.23 0.23|M 14 58.2 C 14.34 60.36 14.5 60.66 16.3 61 C 14.5 61.34 14.34 61.64 14 63.8 C 13.66 61.64 13.5 61.34 11.7 61 C 13.5 60.66 13.66 60.36 14 58.2 Z",
                    "4|-1|1|0 0 0 4.43 34 82 0.23 0.23|M 34 80 C 34.24 81.54 34.36 81.76 35.64 82 C 34.36 82.24 34.24 82.46 34 84 C 33.76 82.46 33.64 82.24 32.36 82 C 33.64 81.76 33.76 81.54 34 80 Z",
                    "4|-1|1|0 0 0 5.06 82 65 0.23 0.23|M 82 62.4 C 82.31 64.4 82.47 64.69 84.13 65 C 82.47 65.31 82.31 65.6 82 67.6 C 81.69 65.6 81.53 65.31 79.87 65 C 81.53 64.69 81.69 64.4 82 62.4 Z",
                    "4|-1|1|0 0 0 5.69 79 76 0.23 0.23|M 79 74.7 C 79.16 75.7 79.23 75.84 80.07 76 C 79.23 76.16 79.16 76.3 79 77.3 C 78.84 76.3 78.77 76.16 77.93 76 C 78.77 75.84 78.84 75.7 79 74.7 Z",
                    "4|-1|1|0 0 0 6.32 88 41 0.23 0.23|M 88 37.7 C 88.4 40.24 88.59 40.6 90.71 41 C 88.59 41.4 88.4 41.76 88 44.3 C 87.6 41.76 87.41 41.4 85.29 41 C 87.41 40.6 87.6 40.24 88 37.7 Z",
                    "1|3|0.4|0.7 -1 7 6 4 85|M 3 85 L 4 81 L 6 87 L 4 88 Z|1",
                    "1|3|0.4|0.7 -1 7 7 12 73.02|M 11 73.02 L 12 69.02 L 14 75.02 L 12 76.02 Z|1",
                    "1|3|0.4|0.7 -1 7 8 24 76.14|M 23 76.14 L 24 72.14 L 26 78.14 L 24 79.14 Z|1",
                    "1|3|0.4|0.7 -1 7 9 42 52.17|M 41 52.17 L 42 48.17 L 44 54.17 L 42 55.17 Z|1",
                    "1|3|0.4|0.7 -1 7 10 59 61.69|M 58 61.69 L 59 57.69 L 61 63.69 L 59 64.69 Z|1",
                    "1|3|0.4|0.7 -1 7 11 73 38.24|M 72 38.24 L 73 34.24 L 75 40.24 L 73 41.24 Z|1",
                    "1|3|0.4|0.7 -1 7 12 81 40.43|M 80 40.43 L 81 36.43 L 83 42.43 L 81 43.43 Z|1",
                    "1|3|0.4|0.7 -1 7 13 89 29.6|M 88 29.6 L 89 25.6 L 91 31.6 L 89 32.6 Z|1"
                ]}}
        case "Pergamino":
            return {id:nombre, particula:"M 3 6 L 15 3 L 21 9 L 21 18 L 9 22 L 3 17 Z M 15 3 L 15 10 L 21 9 M 3 17 L 11 14", vx:[-12, 9], vy:[17, 34], spin:0.043, sway:2.1,
                escena:{nombre:nombre, paleta:"F9ECCF B89A71 AF6347 74513B 44352C", opacidades:[112, 146, 146, 162, 165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 C 18 86 26 97 48 92 C 71 88 86 94 96 89 L 96 96 Z|1",
                "-1|3|0.56|1.1 0.45 0 4.9 48 64|M 0 94 C 16 90 25 98 48 94 C 61 92 77 91 96 93",
                "-1|2|0.56|0 0 0 0 0 0|M 8 96 L 18 90 L 23 91 L 15 96 M 75 96 L 86 89 L 92 88",
                "2|-1|1|0.5 1.1 0 4.3 48 64|M 71.00 85.75 L 71.33 86.66 L 72.25 87.00 L 71.33 87.34 L 71.00 88.25 L 70.67 87.34 L 69.75 87.00 L 70.67 86.66 Z"
                ]}}
        case "Limón":
            return {id:nombre, particula:"M 19 3 C 10 5 4 11 5 17 C 7 24 18 22 20 15 C 21 11 20 6 19 3 Z M 9 18 L 16 9", vx:[-18, 15], vy:[11, 29], spin:0.054, sway:3.8,
                escena:{nombre:nombre, paleta:"FFF0A1 E5B641 AD7930 729258 42593A", opacidades:[112, 146, 146, 162, 165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 94 C 17 89 32 97 50 93 C 71 87 88 91 96 93 L 96 96 Z|1",
                "-1|3|0.75|0 0 0 0 0 0|M 5 96 C 13 90 19 87 25 85 M 91 96 C 87 91 82 90 76 87",
                "3|4|0.56|0.6 0.7 0 5.4 48 64|M 11 92 C 11 87 18 85 21 86 C 18 91 13 93 11 92 Z M 81 91 C 82 87 88 87 91 88 C 89 92 84 93 81 91 Z",
                "2|-1|1|0 1.2 0 4.5 48 64|M 21.65 88.00 C 21.65 88.91 20.91 89.65 20.00 89.65 C 19.09 89.65 18.35 88.91 18.35 88.00 C 18.35 87.09 19.09 86.35 20.00 86.35 C 20.91 86.35 21.65 87.09 21.65 88.00 Z M 79.70 89.00 C 79.70 89.94 78.94 90.70 78.00 90.70 C 77.06 90.70 76.30 89.94 76.30 89.00 C 76.30 88.06 77.06 87.30 78.00 87.30 C 78.94 87.30 79.70 88.06 79.70 89.00 Z"
                ]}}
        case "Porcelana":
            return {id:nombre, particula:"M 2 17 L 8 5 L 20 3 L 22 10 L 17 21 L 10 22 Z M 8 5 L 13 13 L 22 10 M 13 13 L 10 22", vx:[-6, 17], vy:[9, 27], spin:-0.036, sway:1.65,
                escena:{nombre:nombre, paleta:"F0F6FA B4CDE2 81A8C9 47739A 304B67", opacidades:[112, 146, 146, 162, 165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 L 23 92 L 26 89 L 43 89 L 46 92 L 66 92 L 70 89 L 87 89 L 90 92 L 96 92 L 96 96 Z|1",
                "-1|3|0.6|0.8 0.6 0 6.3 48 64|M 0 94 L 14 94 C 22 86 28 87 36 94 L 56 94 C 65 86 72 87 81 94 L 96 94",
                "-1|4|0.56|0 0 0 0 0 0|M 7 96 L 19 96 M 40 96 L 57 96 M 85 96 L 94 96",
                "2|-1|1|0 1.5 0 4.5 48 64|M 49.00 85.88 L 49.29 86.70 L 50.12 87.00 L 49.29 87.30 L 49.00 88.12 L 48.71 87.30 L 47.88 87.00 L 48.71 86.70 Z"
                ]}}
        case "Escarcha":
            return {id:nombre, particula:"M 12 2 L 12 22 M 3 7 L 21 17 M 3 17 L 21 7 M 8 4 L 12 8 L 16 4 M 8 20 L 12 16 L 16 20", vx:[-8,12], vy:[12,23], spin:0.013, sway:2.4,
                escena:{nombre:nombre, paleta:"D8EEF7 B0D6E4 70AABE 3F7A91 336B85", opacidades:[112,146,146,162,165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 L 18 88 L 29 92 L 39 90 L 65 92 L 83 89 L 96 94 L 96 96 Z|1",
                "-1|3|0.6|0 0 0 0 0 0|M 0 94 L 18 90 L 29 94 M 39 91 L 45 96 M 65 94 L 82 90 L 96 95",
                "2|4|0.56|0.5 1 0 5.2 48 64|M 11 92 L 15 85 L 20 90 L 17 94 Z M 81 91 L 86 83 L 91 91 L 86 94 Z",
                "3|-1|1|1.1 1.2 0 4 48 64|M 64.00 85.80 L 64.31 86.68 L 65.20 87.00 L 64.31 87.32 L 64.00 88.20 L 63.69 87.32 L 62.80 87.00 L 63.69 86.68 Z"
                ]}}
        case "Malva":
            return {id:nombre, particula:"M 7 3 L 16 5 L 23 15 L 18 21 L 7 19 L 1 11 Z M 7 3 L 7 19 M 16 5 L 18 21", vx:[9, 28], vy:[19, 35], spin:0.018, sway:1.25,
                escena:{nombre:nombre, paleta:"FBEAF3 D5B6D7 A877AE 825C91 513B61", opacidades:[112, 146, 146, 162, 165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 L 20 87 L 31 92 L 44 91 L 57 86 L 74 93 L 88 89 L 96 92 L 96 96 Z|1",
                "-1|3|0.65|1.5 0.6 0 5.9 48 64|M 1 94 L 20 89 L 31 95 L 44 93 L 57 88 L 74 95 L 88 91 L 96 94",
                "-1|4|0.6|0.25 1.1 0 3.3 48 64|M 12 85 L 10 88 M 29 86 L 27 89 M 64 84 L 62 87 M 86 83 L 84 86",
                "-1|2|0.56|0 0 0 0 0 0|M 10 96 L 22 94 M 70 96 L 82 95"
                ]}}
        case "Nácar":
            return {id:nombre, particula:"M 2 16 C 1 7 11 2 18 3 C 21 9 21 16 12 22 L 8 20 Z M 7 17 C 8 12 12 8 17 7", vx:[-17, 15], vy:[-25, -10], spin:0.04, sway:4.3,
                escena:{nombre:nombre, paleta:"FAE8DB E0B7AA B78180 A86D78 6B475C", opacidades:[112, 146, 146, 162, 165], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 93 C 21 86 32 93 46 92 C 60 88 80 87 96 93 L 96 96 Z|1",
                "-1|3|0.6|1.5 1 0 6.1 48 64|M 0 95 C 18 91 32 96 47 94 C 60 92 81 89 96 94",
                "-1|2|0.65|0 0 0 0 0 0|M 20 95 C 26 88 34 88 38 91 M 67 94 C 72 89 78 89 84 90",
                "4|-1|1|0.5 1.3 0 4.8 48 64|M 33.00 86.90 L 33.29 87.70 L 34.10 88.00 L 33.29 88.30 L 33.00 89.10 L 32.71 88.30 L 31.90 88.00 L 32.71 87.70 Z M 82.00 86.80 L 82.31 87.68 L 83.20 88.00 L 82.31 88.32 L 82.00 89.20 L 81.69 88.32 L 80.80 88.00 L 81.69 87.68 Z"
                ]}}
        case "Faro de Sal":
            return {id:nombre, particula:"M 12 2 C 10 8 4 12 4 17 C 4 23 20 24 20 17 C 20 13 14 7 12 2 Z M 8 17 L 11 20", vx:[-11, 13], vy:[-22, -9], spin:0.012, sway:1.7,
                escena:{nombre:nombre, paleta:"132C39 537F88 EEF7EC A2E6D6 719FB6", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 90 C 20 81 30 98 52 90 C 68 84 79 80 96 90 L 96 96 Z|1",
                "-1|3|0.94|1.6 0 0 5.2 48 64|M 0 93 C 20 88 30 99 50 93 C 65 88 79 85 96 93 M 0 96 C 17 89 30 100 48 96",
                "1|2|0.65|0 0 0 0 0 0|M 79 93 L 80 80 L 84 80 L 85 93 Z M 79 80 L 82 77 L 85 80 Z",
                "-1|2|0.85|0 0 0 0 0 0|M 82 81 L 69 84 M 83 81 L 96 84",
                "4|-1|1|0 1.8 0 4.2 48 64|M 18.00 86.80 L 18.31 87.68 L 19.20 88.00 L 18.31 88.32 L 18.00 89.20 L 17.69 88.32 L 16.80 88.00 L 17.69 87.68 Z"
                ]}}
        case "Estación Niebla":
            return {id:nombre, particula:"M 3 6 L 21 6 L 21 9 C 17 9 17 15 21 15 L 21 18 L 3 18 L 3 15 C 7 15 7 9 3 9 Z M 12 9 L 12 11 M 12 13 L 12 15", vx:[16, 31], vy:[-5, 9], spin:0.018, sway:0.75,
                escena:{nombre:nombre, paleta:"1F354C 677E98 DCEAF0 B6CEE2 90A9BE", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 87 L 26 87 L 29 84 L 47 84 L 49 87 L 96 87 L 96 96 Z|1",
                "-1|2|0.85|0 0 0 0 0 0|M 32 91 L 43 84 M 64 91 L 52 84 M 0 94 L 96 94 M 0 96 L 96 96",
                "3|-1|1|0 0 0 0 0 0|M 12 92 L 12 78 L 14 78 L 14 81 L 12.6 81 L 12.6 92 Z M 84 92 L 84 80 L 86 80 L 86 82 L 84.6 82 L 84.6 92 Z",
                "-1|4|0.9|4 0 0 6.4 48 64|M 0 89 C 18 86 37 92 56 88 C 65 86 84 89 96 87 M 0 91 C 18 87 28 93 47 91"
                ]}}
        case "Vitral Ámbar":
            return {id:nombre, particula:"M 12 2 L 20 7 L 21 16 L 12 22 L 5 17 L 3 8 Z M 3 8 L 15 11 L 12 22 M 15 11 L 20 7", vx:[-14, 4], vy:[12, 31], spin:0.042, sway:2.1,
                escena:{nombre:nombre, paleta:"442A36 99633E FFEBC0 F1B55E B9624A", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 94 L 15 83 L 28 95 L 40 87 L 53 94 L 65 82 L 81 92 L 96 85 L 96 96 Z|1",
                "4|3|0.56|0 0 0 0 0 0|M 4 96 L 15 84 L 24 95 Z M 55 96 L 65 84 L 76 94 Z M 87 95 L 96 87 L 96 96 Z",
                "4|-1|1|0 1.8 0 4.4 48 64|M 15.00 84.30 L 15.44 85.54 L 16.70 86.00 L 15.44 86.46 L 15.00 87.70 L 14.56 86.46 L 13.30 86.00 L 14.56 85.54 Z",
                "4|-1|1|0 1.8 0 5.2 48 64|M 56.00 88.50 L 56.39 89.59 L 57.50 90.00 L 56.39 90.41 L 56.00 91.50 L 55.61 90.41 L 54.50 90.00 L 55.61 89.59 Z",
                "4|-1|1|0 1.8 0 5.1 48 64|M 73.00 81.80 L 73.31 82.68 L 74.20 83.00 L 73.31 83.32 L 73.00 84.20 L 72.69 83.32 L 71.80 83.00 L 72.69 82.68 Z"
                ]}}
        case "Mandarina":
            return {id:nombre, particula:"M 12 3 C 10 9 4 12 5 17 C 7 24 18 22 19 16 C 20 11 15 8 12 3 Z M 10 12 C 8 15 9 18 13 19", vx:[-4, 9], vy:[18, 33], spin:0.045, sway:2.8,
                escena:{nombre:nombre, paleta:"38523D 80402E FFF0C9 FFC06B EA8351", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 90 C 18 87 24 94 46 91 C 66 87 76 87 96 91 L 96 96 Z|1",
                "-1|4|0.94|0 0 0 0 0 0|M 0 95 C 2 88 11 87 18 85 M 96 95 C 92 88 85 87 79 85",
                "3|1|0.94|0 1.2 0 4 48 64|M 19.20 89.00 C 19.20 90.22 18.22 91.20 17.00 91.20 C 15.78 91.20 14.80 90.22 14.80 89.00 C 14.80 87.78 15.78 86.80 17.00 86.80 C 18.22 86.80 19.20 87.78 19.20 89.00 Z M 85.20 89.00 C 85.20 90.22 84.22 91.20 83.00 91.20 C 81.78 91.20 80.80 90.22 80.80 89.00 C 80.80 87.78 81.78 86.80 83.00 86.80 C 84.22 86.80 85.20 87.78 85.20 89.00 Z",
                "4|-1|1|0 1.8 0 3.8 48 64|M 65.00 89.80 L 65.31 90.68 L 66.20 91.00 L 65.31 91.32 L 65.00 92.20 L 64.69 91.32 L 63.80 91.00 L 64.69 90.68 Z"
                ]}}
        case "Barranco Índigo":
            return {id:nombre, particula:"M 10 2 L 15 8 L 18 20 L 12 23 L 5 18 L 6 10 Z M 10 2 L 12 23 M 6 10 L 15 8", vx:[-18, 18], vy:[-18, -7], spin:-0.045, sway:2.1,
                escena:{nombre:nombre, paleta:"292541 505074 DAD7F6 D2C8FF 998ECC", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 86 L 14 82 L 31 93 L 53 91 L 68 85 L 83 88 L 96 83 L 96 96 Z|1",
                "-1|4|0.85|0 0 0 0 0 0|M 0 90 L 14 86 L 31 95 L 54 92 L 68 89 L 84 90 L 96 87",
                "3|2|0.65|0 0 0 0 0 0|M 10 91 L 13 83 L 17 92 Z M 81 92 L 85 82 L 89 91 Z",
                "4|-1|1|0 1.8 0 4 48 64|M 43.00 89.80 L 43.31 90.68 L 44.20 91.00 L 43.31 91.32 L 43.00 92.20 L 42.69 91.32 L 41.80 91.00 L 42.69 90.68 Z"
                ]}}
        case "Invernadero":
            return {id:nombre, particula:"M 12 2 C 4 4 6 12 12 12 C 18 12 20 4 12 2 Z M 12 12 C 6 12 4 20 12 22 C 19 20 18 14 12 12 Z", vx:[-9, 11], vy:[-28, -13], spin:0.016, sway:4.1,
                escena:{nombre:nombre, paleta:"102E32 315659 68A6A1 B4DFCC C9A671 E4EDD2 528C5D AA7270", opacidades:[128, 140, 147, 165, 172, 171, 153, 155], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 89 L 14 82 L 29 89 L 29 95 L 70 95 L 70 86 L 85 79 L 96 86 L 96 96 Z|1",
                "-1|2|0.65|0 0 0 0 0 0|M 0 90 L 14 83 L 29 90 M 6 88 L 6 95 M 15 83 L 15 95 M 23 87 L 23 95 M 70 88 L 85 80 L 96 87 M 77 85 L 77 95 M 85 81 L 85 95 M 92 85 L 92 95",
                "6|3|0.5|0 0 6 4 31 96|M 31 96 C 31 90 34 85 38 84 C 38 89 34 92 31 96 Z M 31 94 C 27 90 26 87 26 85 C 30 86 32 91 31 94 Z|1",
                "6|3|0.5|0 0 -5 4.8 65 96|M 65 96 C 64 91 60 88 56 87 C 56 91 61 94 65 96 Z M 65 96 C 65 89 68 85 72 84 C 72 89 68 93 65 96 Z|1"
                ]}}
        case "Arcilla Rosa":
            return {id:nombre, particula:"M 12 21 C 17 20 23 17 22 10 C 20 9 18 9 16 10 C 13 4 8 3 4 4 C 2 10 5 18 12 21 Z M 12 21 L 11 13", vx:[8, 19], vy:[15, 26], spin:0.051, sway:2.1,
                escena:{nombre:nombre, paleta:"843940 A75360 A4626D F4B181 F4CAAC", opacidades:[95,108,124,145,166], capas:[
                    "-1|2|0.68|0 0 0 0 0 0|M 66 81 L 66 45 C 66 33 74 33 74 45 L 74 81",
                    "-1|2|0.68|0 0 0 0 0 0|M 77 81 L 77 25 C 77 13 85 13 85 25 L 85 81",
                    "-1|2|0.68|0 0 0 0 0 0|M 88 81 L 88 45 C 88 33 96 33 96 45 L 96 81",
                    "0|-1|1|0 0 0 0 0 0|M 0 68 L 45 81 L 96 81 L 96 96 L 0 96 Z",
                    "-1|3|0.38|0 0 0 0 0 0|M 0 83 L 95 83 M 0 87 L 95 87",
                    "4|-1|1|0 0 0 3.8 6 53 0.23 0.23|M 6 50.6 C 6.29 52.45 6.43 52.71 7.97 53 C 6.43 53.29 6.29 53.55 6 55.4 C 5.71 53.55 5.57 53.29 4.03 53 C 5.57 52.71 5.71 52.45 6 50.6 Z",
                    "4|-1|1|0 0 0 4.43 83 25 0.23 0.23|M 83 22.7 C 83.28 24.47 83.41 24.72 84.89 25 C 83.41 25.28 83.28 25.53 83 27.3 C 82.72 25.53 82.59 25.28 81.11 25 C 82.59 24.72 82.72 24.47 83 22.7 Z",
                    "4|-1|1|0 0 0 5.06 72 70 0.23 0.23|M 72 68.55 C 72.17 69.67 72.26 69.83 73.19 70 C 72.26 70.17 72.17 70.33 72 71.45 C 71.83 70.33 71.74 70.17 70.81 70 C 71.74 69.83 71.83 69.67 72 68.55 Z"
                ]}}
        case "Brújula Polar":
            return {id:nombre, particula:"M 12 1 L 14 10 L 23 12 L 14 14 L 12 23 L 10 14 L 1 12 L 10 10 Z M 6 6 L 9 9 M 15 15 L 18 18", vx:[-4, 12], vy:[-20, -9], spin:0.022, sway:1.3,
                escena:{nombre:nombre, paleta:"193348 486B88 E7F4FA A5E3F0 80A1BB", opacidades:[120, 152, 132, 162, 174], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 88 L 18 84 L 29 91 L 48 86 L 63 91 L 84 83 L 96 90 L 96 96 Z|1",
                "-1|3|0.65|0 0 0 0 0 0|M 0 92 L 18 88 L 28 94 L 48 89 L 62 94 L 84 87 L 96 93 M 53 93 L 56 96 M 15 90 L 19 96",
                "4|-1|1|0 1.8 0 4.6 48 64|M 21.00 84.40 L 21.42 85.57 L 22.60 86.00 L 21.42 86.43 L 21.00 87.60 L 20.58 86.43 L 19.40 86.00 L 20.58 85.57 Z",
                "4|-1|1|0 1.8 0 4.4 48 64|M 83.00 83.25 L 83.45 84.53 L 84.75 85.00 L 83.45 85.47 L 83.00 86.75 L 82.55 85.47 L 81.25 85.00 L 82.55 84.53 Z"
                ]}}
        case "Luciérnaga":
            return {id:nombre, particula:"M 12 2 L 14 9 L 21 10 L 15 14 L 16 21 L 12 17 L 7 21 L 9 14 L 3 10 L 10 9 Z M 3 5 L 6 7 M 18 17 L 21 20", vx:[-22, 22], vy:[-13, 11], spin:0.012, sway:5.5,
                escena:{nombre:nombre, paleta:"19362F 497971 92B8A0 CA8547 EFD060 FFF4B0 594F28 292F2B", opacidades:[138, 159, 165, 184, 207, 215, 132, 140], capas:[
                "0|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 C 17 85 27 93 47 94 C 67 95 78 85 96 87 L 96 96 Z|1",
                "-1|2|0.75|0 0 4 4.4 16 96|M 16 96 C 16 91 14 86 12 81 M 16 96 C 19 88 22 87 25 85 M 16 96 L 10 90",
                "-1|1|0.85|0 0 -4 5 82 96|M 81 96 C 84 90 87 81 87 78 M 82 96 C 77 90 76 88 73 87 M 83 96 L 91 86",
                "4|-1|1|1.3 1.1 0 3 26 84 0.42 0.42|M 27.35 84.00 C 27.35 84.75 26.75 85.35 26.00 85.35 C 25.25 85.35 24.65 84.75 24.65 84.00 C 24.65 83.25 25.25 82.65 26.00 82.65 C 26.75 82.65 27.35 83.25 27.35 84.00 Z",
                "5|-1|1|-1.3 1.4 0 3.8 69 87 0.5 0.5|M 70.10 87.00 C 70.10 87.61 69.61 88.10 69.00 88.10 C 68.39 88.10 67.90 87.61 67.90 87.00 C 67.90 86.39 68.39 85.90 69.00 85.90 C 69.61 85.90 70.10 86.39 70.10 87.00 Z"
                ]}}
        case "Laca Turquesa":
            return {id:nombre, particula:"M 12 21 L 2 9 C 6 3 18 2 22 9 Z M 12 21 L 8 7 M 12 21 L 16 7", vx:[-25, 5], vy:[14, 31], spin:-0.035, sway:2.25,
                escena:{nombre:nombre, paleta:"104C52 0F686A 298987 81CDC1 E8C176", opacidades:[95,108,124,145,166], capas:[
                    "-1|2|0.36|0 0 0 0 0 0|M -2 86 L -1.98 85.49 L -1.9 84.99 L -1.78 84.52 L -1.62 84.08 L -1.41 83.69 L -1.18 83.36 L -0.91 83.1 L -0.62 82.9 L -0.31 82.78 L 0 82.74 L 0.31 82.78 L 0.62 82.9 L 0.91 83.1 L 1.18 83.36 L 1.41 83.69 L 1.62 84.08 L 1.78 84.52 L 1.9 84.99 L 1.98 85.49 L 2 86 M 14 86 L 14.02 85.49 L 14.1 84.99 L 14.22 84.52 L 14.38 84.08 L 14.59 83.69 L 14.82 83.36 L 15.09 83.1 L 15.38 82.9 L 15.69 82.78 L 16 82.74 L 16.31 82.78 L 16.62 82.9 L 16.91 83.1 L 17.18 83.36 L 17.41 83.69 L 17.62 84.08 L 17.78 84.52 L 17.9 84.99 L 17.98 85.49 L 18 86 M 30 86 L 30.02 85.49 L 30.1 84.99 L 30.22 84.52 L 30.38 84.08 L 30.59 83.69 L 30.82 83.36 L 31.09 83.1 L 31.38 82.9 L 31.69 82.78 L 32 82.74 L 32.31 82.78 L 32.62 82.9 L 32.91 83.1 L 33.18 83.36 L 33.41 83.69 L 33.62 84.08 L 33.78 84.52 L 33.9 84.99 L 33.98 85.49 L 34 86 M 46 86 L 46.02 85.49 L 46.1 84.99 L 46.22 84.52 L 46.38 84.08 L 46.59 83.69 L 46.82 83.36 L 47.09 83.1 L 47.38 82.9 L 47.69 82.78 L 48 82.74 L 48.31 82.78 L 48.62 82.9 L 48.91 83.1 L 49.18 83.36 L 49.41 83.69 L 49.62 84.08 L 49.78 84.52 L 49.9 84.99 L 49.98 85.49 L 50 86 M 62 86 L 62.02 85.49 L 62.1 84.99 L 62.22 84.52 L 62.38 84.08 L 62.59 83.69 L 62.82 83.36 L 63.09 83.1 L 63.38 82.9 L 63.69 82.78 L 64 82.74 L 64.31 82.78 L 64.62 82.9 L 64.91 83.1 L 65.18 83.36 L 65.41 83.69 L 65.62 84.08 L 65.78 84.52 L 65.9 84.99 L 65.98 85.49 L 66 86 M 78 86 L 78.02 85.49 L 78.1 84.99 L 78.22 84.52 L 78.38 84.08 L 78.59 83.69 L 78.82 83.36 L 79.09 83.1 L 79.38 82.9 L 79.69 82.78 L 80 82.74 L 80.31 82.78 L 80.62 82.9 L 80.91 83.1 L 81.18 83.36 L 81.41 83.69 L 81.62 84.08 L 81.78 84.52 L 81.9 84.99 L 81.98 85.49 L 82 86 M 94 86 L 94.02 85.49 L 94.1 84.99 L 94.22 84.52 L 94.38 84.08 L 94.59 83.69 L 94.82 83.36 L 95.09 83.1 L 95.38 82.9 L 95.69 82.78 L 96 82.74 L 96.31 82.78 L 96.62 82.9 L 96.91 83.1 L 97.18 83.36 L 97.41 83.69 L 97.62 84.08 L 97.78 84.52 L 97.9 84.99 L 97.98 85.49 L 98 86",
                    "-1|2|0.36|0 0 0 0 0 0|M -4 86 L -3.95 84.98 L -3.8 83.99 L -3.56 83.04 L -3.24 82.17 L -2.83 81.39 L -2.35 80.73 L -1.82 80.19 L -1.24 79.8 L -0.63 79.56 L 0 79.48 L 0.63 79.56 L 1.24 79.8 L 1.82 80.19 L 2.35 80.73 L 2.83 81.39 L 3.24 82.17 L 3.56 83.04 L 3.8 83.99 L 3.95 84.98 L 4 86 M 12 86 L 12.05 84.98 L 12.2 83.99 L 12.44 83.04 L 12.76 82.17 L 13.17 81.39 L 13.65 80.73 L 14.18 80.19 L 14.76 79.8 L 15.37 79.56 L 16 79.48 L 16.63 79.56 L 17.24 79.8 L 17.82 80.19 L 18.35 80.73 L 18.83 81.39 L 19.24 82.17 L 19.56 83.04 L 19.8 83.99 L 19.95 84.98 L 20 86 M 28 86 L 28.05 84.98 L 28.2 83.99 L 28.44 83.04 L 28.76 82.17 L 29.17 81.39 L 29.65 80.73 L 30.18 80.19 L 30.76 79.8 L 31.37 79.56 L 32 79.48 L 32.63 79.56 L 33.24 79.8 L 33.82 80.19 L 34.35 80.73 L 34.83 81.39 L 35.24 82.17 L 35.56 83.04 L 35.8 83.99 L 35.95 84.98 L 36 86 M 44 86 L 44.05 84.98 L 44.2 83.99 L 44.44 83.04 L 44.76 82.17 L 45.17 81.39 L 45.65 80.73 L 46.18 80.19 L 46.76 79.8 L 47.37 79.56 L 48 79.48 L 48.63 79.56 L 49.24 79.8 L 49.82 80.19 L 50.35 80.73 L 50.83 81.39 L 51.24 82.17 L 51.56 83.04 L 51.8 83.99 L 51.95 84.98 L 52 86 M 60 86 L 60.05 84.98 L 60.2 83.99 L 60.44 83.04 L 60.76 82.17 L 61.17 81.39 L 61.65 80.73 L 62.18 80.19 L 62.76 79.8 L 63.37 79.56 L 64 79.48 L 64.63 79.56 L 65.24 79.8 L 65.82 80.19 L 66.35 80.73 L 66.83 81.39 L 67.24 82.17 L 67.56 83.04 L 67.8 83.99 L 67.95 84.98 L 68 86 M 76 86 L 76.05 84.98 L 76.2 83.99 L 76.44 83.04 L 76.76 82.17 L 77.17 81.39 L 77.65 80.73 L 78.18 80.19 L 78.76 79.8 L 79.37 79.56 L 80 79.48 L 80.63 79.56 L 81.24 79.8 L 81.82 80.19 L 82.35 80.73 L 82.83 81.39 L 83.24 82.17 L 83.56 83.04 L 83.8 83.99 L 83.95 84.98 L 84 86 M 92 86 L 92.05 84.98 L 92.2 83.99 L 92.44 83.04 L 92.76 82.17 L 93.17 81.39 L 93.65 80.73 L 94.18 80.19 L 94.76 79.8 L 95.37 79.56 L 96 79.48 L 96.63 79.56 L 97.24 79.8 L 97.82 80.19 L 98.35 80.73 L 98.83 81.39 L 99.24 82.17 L 99.56 83.04 L 99.8 83.99 L 99.95 84.98 L 100 86",
                    "-1|2|0.36|0 0 0 0 0 0|M -6 86 L -5.93 84.47 L -5.71 82.98 L -5.35 81.56 L -4.85 80.25 L -4.24 79.08 L -3.53 78.09 L -2.72 77.29 L -1.85 76.7 L -0.94 76.34 L 0 76.22 L 0.94 76.34 L 1.85 76.7 L 2.72 77.29 L 3.53 78.09 L 4.24 79.08 L 4.85 80.25 L 5.35 81.56 L 5.71 82.98 L 5.93 84.47 L 6 86 M 10 86 L 10.07 84.47 L 10.29 82.98 L 10.65 81.56 L 11.15 80.25 L 11.76 79.08 L 12.47 78.09 L 13.28 77.29 L 14.15 76.7 L 15.06 76.34 L 16 76.22 L 16.94 76.34 L 17.85 76.7 L 18.72 77.29 L 19.53 78.09 L 20.24 79.08 L 20.85 80.25 L 21.35 81.56 L 21.71 82.98 L 21.93 84.47 L 22 86 M 26 86 L 26.07 84.47 L 26.29 82.98 L 26.65 81.56 L 27.15 80.25 L 27.76 79.08 L 28.47 78.09 L 29.28 77.29 L 30.15 76.7 L 31.06 76.34 L 32 76.22 L 32.94 76.34 L 33.85 76.7 L 34.72 77.29 L 35.53 78.09 L 36.24 79.08 L 36.85 80.25 L 37.35 81.56 L 37.71 82.98 L 37.93 84.47 L 38 86 M 42 86 L 42.07 84.47 L 42.29 82.98 L 42.65 81.56 L 43.15 80.25 L 43.76 79.08 L 44.47 78.09 L 45.28 77.29 L 46.15 76.7 L 47.06 76.34 L 48 76.22 L 48.94 76.34 L 49.85 76.7 L 50.72 77.29 L 51.53 78.09 L 52.24 79.08 L 52.85 80.25 L 53.35 81.56 L 53.71 82.98 L 53.93 84.47 L 54 86 M 58 86 L 58.07 84.47 L 58.29 82.98 L 58.65 81.56 L 59.15 80.25 L 59.76 79.08 L 60.47 78.09 L 61.28 77.29 L 62.15 76.7 L 63.06 76.34 L 64 76.22 L 64.94 76.34 L 65.85 76.7 L 66.72 77.29 L 67.53 78.09 L 68.24 79.08 L 68.85 80.25 L 69.35 81.56 L 69.71 82.98 L 69.93 84.47 L 70 86 M 74 86 L 74.07 84.47 L 74.29 82.98 L 74.65 81.56 L 75.15 80.25 L 75.76 79.08 L 76.47 78.09 L 77.28 77.29 L 78.15 76.7 L 79.06 76.34 L 80 76.22 L 80.94 76.34 L 81.85 76.7 L 82.72 77.29 L 83.53 78.09 L 84.24 79.08 L 84.85 80.25 L 85.35 81.56 L 85.71 82.98 L 85.93 84.47 L 86 86 M 90 86 L 90.07 84.47 L 90.29 82.98 L 90.65 81.56 L 91.15 80.25 L 91.76 79.08 L 92.47 78.09 L 93.28 77.29 L 94.15 76.7 L 95.06 76.34 L 96 76.22 L 96.94 76.34 L 97.85 76.7 L 98.72 77.29 L 99.53 78.09 L 100.24 79.08 L 100.85 80.25 L 101.35 81.56 L 101.71 82.98 L 101.93 84.47 L 102 86",
                    "-1|4|0.36|0 0 0 0 0 0|M -8 86 L -7.9 83.96 L -7.61 81.97 L -7.13 80.08 L -6.47 78.34 L -5.66 76.78 L -4.7 75.45 L -3.63 74.38 L -2.47 73.6 L -1.25 73.12 L 0 72.96 L 1.25 73.12 L 2.47 73.6 L 3.63 74.38 L 4.7 75.45 L 5.66 76.78 L 6.47 78.34 L 7.13 80.08 L 7.61 81.97 L 7.9 83.96 L 8 86 M 8 86 L 8.1 83.96 L 8.39 81.97 L 8.87 80.08 L 9.53 78.34 L 10.34 76.78 L 11.3 75.45 L 12.37 74.38 L 13.53 73.6 L 14.75 73.12 L 16 72.96 L 17.25 73.12 L 18.47 73.6 L 19.63 74.38 L 20.7 75.45 L 21.66 76.78 L 22.47 78.34 L 23.13 80.08 L 23.61 81.97 L 23.9 83.96 L 24 86 M 24 86 L 24.1 83.96 L 24.39 81.97 L 24.87 80.08 L 25.53 78.34 L 26.34 76.78 L 27.3 75.45 L 28.37 74.38 L 29.53 73.6 L 30.75 73.12 L 32 72.96 L 33.25 73.12 L 34.47 73.6 L 35.63 74.38 L 36.7 75.45 L 37.66 76.78 L 38.47 78.34 L 39.13 80.08 L 39.61 81.97 L 39.9 83.96 L 40 86 M 40 86 L 40.1 83.96 L 40.39 81.97 L 40.87 80.08 L 41.53 78.34 L 42.34 76.78 L 43.3 75.45 L 44.37 74.38 L 45.53 73.6 L 46.75 73.12 L 48 72.96 L 49.25 73.12 L 50.47 73.6 L 51.63 74.38 L 52.7 75.45 L 53.66 76.78 L 54.47 78.34 L 55.13 80.08 L 55.61 81.97 L 55.9 83.96 L 56 86 M 56 86 L 56.1 83.96 L 56.39 81.97 L 56.87 80.08 L 57.53 78.34 L 58.34 76.78 L 59.3 75.45 L 60.37 74.38 L 61.53 73.6 L 62.75 73.12 L 64 72.96 L 65.25 73.12 L 66.47 73.6 L 67.63 74.38 L 68.7 75.45 L 69.66 76.78 L 70.47 78.34 L 71.13 80.08 L 71.61 81.97 L 71.9 83.96 L 72 86 M 72 86 L 72.1 83.96 L 72.39 81.97 L 72.87 80.08 L 73.53 78.34 L 74.34 76.78 L 75.3 75.45 L 76.37 74.38 L 77.53 73.6 L 78.75 73.12 L 80 72.96 L 81.25 73.12 L 82.47 73.6 L 83.63 74.38 L 84.7 75.45 L 85.66 76.78 L 86.47 78.34 L 87.13 80.08 L 87.61 81.97 L 87.9 83.96 L 88 86 M 88 86 L 88.1 83.96 L 88.39 81.97 L 88.87 80.08 L 89.53 78.34 L 90.34 76.78 L 91.3 75.45 L 92.37 74.38 L 93.53 73.6 L 94.75 73.12 L 96 72.96 L 97.25 73.12 L 98.47 73.6 L 99.63 74.38 L 100.7 75.45 L 101.66 76.78 L 102.47 78.34 L 103.13 80.08 L 103.61 81.97 L 103.9 83.96 L 104 86",
                    "-1|2|0.36|0 0 0 0 0 0|M 6 99 L 6.02 98.49 L 6.1 97.99 L 6.22 97.52 L 6.38 97.08 L 6.59 96.69 L 6.82 96.36 L 7.09 96.1 L 7.38 95.9 L 7.69 95.78 L 8 95.74 L 8.31 95.78 L 8.62 95.9 L 8.91 96.1 L 9.18 96.36 L 9.41 96.69 L 9.62 97.08 L 9.78 97.52 L 9.9 97.99 L 9.98 98.49 L 10 99 M 22 99 L 22.02 98.49 L 22.1 97.99 L 22.22 97.52 L 22.38 97.08 L 22.59 96.69 L 22.82 96.36 L 23.09 96.1 L 23.38 95.9 L 23.69 95.78 L 24 95.74 L 24.31 95.78 L 24.62 95.9 L 24.91 96.1 L 25.18 96.36 L 25.41 96.69 L 25.62 97.08 L 25.78 97.52 L 25.9 97.99 L 25.98 98.49 L 26 99 M 38 99 L 38.02 98.49 L 38.1 97.99 L 38.22 97.52 L 38.38 97.08 L 38.59 96.69 L 38.82 96.36 L 39.09 96.1 L 39.38 95.9 L 39.69 95.78 L 40 95.74 L 40.31 95.78 L 40.62 95.9 L 40.91 96.1 L 41.18 96.36 L 41.41 96.69 L 41.62 97.08 L 41.78 97.52 L 41.9 97.99 L 41.98 98.49 L 42 99 M 54 99 L 54.02 98.49 L 54.1 97.99 L 54.22 97.52 L 54.38 97.08 L 54.59 96.69 L 54.82 96.36 L 55.09 96.1 L 55.38 95.9 L 55.69 95.78 L 56 95.74 L 56.31 95.78 L 56.62 95.9 L 56.91 96.1 L 57.18 96.36 L 57.41 96.69 L 57.62 97.08 L 57.78 97.52 L 57.9 97.99 L 57.98 98.49 L 58 99 M 70 99 L 70.02 98.49 L 70.1 97.99 L 70.22 97.52 L 70.38 97.08 L 70.59 96.69 L 70.82 96.36 L 71.09 96.1 L 71.38 95.9 L 71.69 95.78 L 72 95.74 L 72.31 95.78 L 72.62 95.9 L 72.91 96.1 L 73.18 96.36 L 73.41 96.69 L 73.62 97.08 L 73.78 97.52 L 73.9 97.99 L 73.98 98.49 L 74 99 M 86 99 L 86.02 98.49 L 86.1 97.99 L 86.22 97.52 L 86.38 97.08 L 86.59 96.69 L 86.82 96.36 L 87.09 96.1 L 87.38 95.9 L 87.69 95.78 L 88 95.74 L 88.31 95.78 L 88.62 95.9 L 88.91 96.1 L 89.18 96.36 L 89.41 96.69 L 89.62 97.08 L 89.78 97.52 L 89.9 97.99 L 89.98 98.49 L 90 99 M 102 99 L 102.02 98.49 L 102.1 97.99 L 102.22 97.52 L 102.38 97.08 L 102.59 96.69 L 102.82 96.36 L 103.09 96.1 L 103.38 95.9 L 103.69 95.78 L 104 95.74 L 104.31 95.78 L 104.62 95.9 L 104.91 96.1 L 105.18 96.36 L 105.41 96.69 L 105.62 97.08 L 105.78 97.52 L 105.9 97.99 L 105.98 98.49 L 106 99",
                    "-1|2|0.36|0 0 0 0 0 0|M 4 99 L 4.05 97.98 L 4.2 96.99 L 4.44 96.04 L 4.76 95.17 L 5.17 94.39 L 5.65 93.73 L 6.18 93.19 L 6.76 92.8 L 7.37 92.56 L 8 92.48 L 8.63 92.56 L 9.24 92.8 L 9.82 93.19 L 10.35 93.73 L 10.83 94.39 L 11.24 95.17 L 11.56 96.04 L 11.8 96.99 L 11.95 97.98 L 12 99 M 20 99 L 20.05 97.98 L 20.2 96.99 L 20.44 96.04 L 20.76 95.17 L 21.17 94.39 L 21.65 93.73 L 22.18 93.19 L 22.76 92.8 L 23.37 92.56 L 24 92.48 L 24.63 92.56 L 25.24 92.8 L 25.82 93.19 L 26.35 93.73 L 26.83 94.39 L 27.24 95.17 L 27.56 96.04 L 27.8 96.99 L 27.95 97.98 L 28 99 M 36 99 L 36.05 97.98 L 36.2 96.99 L 36.44 96.04 L 36.76 95.17 L 37.17 94.39 L 37.65 93.73 L 38.18 93.19 L 38.76 92.8 L 39.37 92.56 L 40 92.48 L 40.63 92.56 L 41.24 92.8 L 41.82 93.19 L 42.35 93.73 L 42.83 94.39 L 43.24 95.17 L 43.56 96.04 L 43.8 96.99 L 43.95 97.98 L 44 99 M 52 99 L 52.05 97.98 L 52.2 96.99 L 52.44 96.04 L 52.76 95.17 L 53.17 94.39 L 53.65 93.73 L 54.18 93.19 L 54.76 92.8 L 55.37 92.56 L 56 92.48 L 56.63 92.56 L 57.24 92.8 L 57.82 93.19 L 58.35 93.73 L 58.83 94.39 L 59.24 95.17 L 59.56 96.04 L 59.8 96.99 L 59.95 97.98 L 60 99 M 68 99 L 68.05 97.98 L 68.2 96.99 L 68.44 96.04 L 68.76 95.17 L 69.17 94.39 L 69.65 93.73 L 70.18 93.19 L 70.76 92.8 L 71.37 92.56 L 72 92.48 L 72.63 92.56 L 73.24 92.8 L 73.82 93.19 L 74.35 93.73 L 74.83 94.39 L 75.24 95.17 L 75.56 96.04 L 75.8 96.99 L 75.95 97.98 L 76 99 M 84 99 L 84.05 97.98 L 84.2 96.99 L 84.44 96.04 L 84.76 95.17 L 85.17 94.39 L 85.65 93.73 L 86.18 93.19 L 86.76 92.8 L 87.37 92.56 L 88 92.48 L 88.63 92.56 L 89.24 92.8 L 89.82 93.19 L 90.35 93.73 L 90.83 94.39 L 91.24 95.17 L 91.56 96.04 L 91.8 96.99 L 91.95 97.98 L 92 99 M 100 99 L 100.05 97.98 L 100.2 96.99 L 100.44 96.04 L 100.76 95.17 L 101.17 94.39 L 101.65 93.73 L 102.18 93.19 L 102.76 92.8 L 103.37 92.56 L 104 92.48 L 104.63 92.56 L 105.24 92.8 L 105.82 93.19 L 106.35 93.73 L 106.83 94.39 L 107.24 95.17 L 107.56 96.04 L 107.8 96.99 L 107.95 97.98 L 108 99",
                    "-1|2|0.36|0 0 0 0 0 0|M 2 99 L 2.07 97.47 L 2.29 95.98 L 2.65 94.56 L 3.15 93.25 L 3.76 92.08 L 4.47 91.09 L 5.28 90.29 L 6.15 89.7 L 7.06 89.34 L 8 89.22 L 8.94 89.34 L 9.85 89.7 L 10.72 90.29 L 11.53 91.09 L 12.24 92.08 L 12.85 93.25 L 13.35 94.56 L 13.71 95.98 L 13.93 97.47 L 14 99 M 18 99 L 18.07 97.47 L 18.29 95.98 L 18.65 94.56 L 19.15 93.25 L 19.76 92.08 L 20.47 91.09 L 21.28 90.29 L 22.15 89.7 L 23.06 89.34 L 24 89.22 L 24.94 89.34 L 25.85 89.7 L 26.72 90.29 L 27.53 91.09 L 28.24 92.08 L 28.85 93.25 L 29.35 94.56 L 29.71 95.98 L 29.93 97.47 L 30 99 M 34 99 L 34.07 97.47 L 34.29 95.98 L 34.65 94.56 L 35.15 93.25 L 35.76 92.08 L 36.47 91.09 L 37.28 90.29 L 38.15 89.7 L 39.06 89.34 L 40 89.22 L 40.94 89.34 L 41.85 89.7 L 42.72 90.29 L 43.53 91.09 L 44.24 92.08 L 44.85 93.25 L 45.35 94.56 L 45.71 95.98 L 45.93 97.47 L 46 99 M 50 99 L 50.07 97.47 L 50.29 95.98 L 50.65 94.56 L 51.15 93.25 L 51.76 92.08 L 52.47 91.09 L 53.28 90.29 L 54.15 89.7 L 55.06 89.34 L 56 89.22 L 56.94 89.34 L 57.85 89.7 L 58.72 90.29 L 59.53 91.09 L 60.24 92.08 L 60.85 93.25 L 61.35 94.56 L 61.71 95.98 L 61.93 97.47 L 62 99 M 66 99 L 66.07 97.47 L 66.29 95.98 L 66.65 94.56 L 67.15 93.25 L 67.76 92.08 L 68.47 91.09 L 69.28 90.29 L 70.15 89.7 L 71.06 89.34 L 72 89.22 L 72.94 89.34 L 73.85 89.7 L 74.72 90.29 L 75.53 91.09 L 76.24 92.08 L 76.85 93.25 L 77.35 94.56 L 77.71 95.98 L 77.93 97.47 L 78 99 M 82 99 L 82.07 97.47 L 82.29 95.98 L 82.65 94.56 L 83.15 93.25 L 83.76 92.08 L 84.47 91.09 L 85.28 90.29 L 86.15 89.7 L 87.06 89.34 L 88 89.22 L 88.94 89.34 L 89.85 89.7 L 90.72 90.29 L 91.53 91.09 L 92.24 92.08 L 92.85 93.25 L 93.35 94.56 L 93.71 95.98 L 93.93 97.47 L 94 99 M 98 99 L 98.07 97.47 L 98.29 95.98 L 98.65 94.56 L 99.15 93.25 L 99.76 92.08 L 100.47 91.09 L 101.28 90.29 L 102.15 89.7 L 103.06 89.34 L 104 89.22 L 104.94 89.34 L 105.85 89.7 L 106.72 90.29 L 107.53 91.09 L 108.24 92.08 L 108.85 93.25 L 109.35 94.56 L 109.71 95.98 L 109.93 97.47 L 110 99",
                    "-1|4|0.36|0 0 0 0 0 0|M 0 99 L 0.1 96.96 L 0.39 94.97 L 0.87 93.08 L 1.53 91.34 L 2.34 89.78 L 3.3 88.45 L 4.37 87.38 L 5.53 86.6 L 6.75 86.12 L 8 85.96 L 9.25 86.12 L 10.47 86.6 L 11.63 87.38 L 12.7 88.45 L 13.66 89.78 L 14.47 91.34 L 15.13 93.08 L 15.61 94.97 L 15.9 96.96 L 16 99 M 16 99 L 16.1 96.96 L 16.39 94.97 L 16.87 93.08 L 17.53 91.34 L 18.34 89.78 L 19.3 88.45 L 20.37 87.38 L 21.53 86.6 L 22.75 86.12 L 24 85.96 L 25.25 86.12 L 26.47 86.6 L 27.63 87.38 L 28.7 88.45 L 29.66 89.78 L 30.47 91.34 L 31.13 93.08 L 31.61 94.97 L 31.9 96.96 L 32 99 M 32 99 L 32.1 96.96 L 32.39 94.97 L 32.87 93.08 L 33.53 91.34 L 34.34 89.78 L 35.3 88.45 L 36.37 87.38 L 37.53 86.6 L 38.75 86.12 L 40 85.96 L 41.25 86.12 L 42.47 86.6 L 43.63 87.38 L 44.7 88.45 L 45.66 89.78 L 46.47 91.34 L 47.13 93.08 L 47.61 94.97 L 47.9 96.96 L 48 99 M 48 99 L 48.1 96.96 L 48.39 94.97 L 48.87 93.08 L 49.53 91.34 L 50.34 89.78 L 51.3 88.45 L 52.37 87.38 L 53.53 86.6 L 54.75 86.12 L 56 85.96 L 57.25 86.12 L 58.47 86.6 L 59.63 87.38 L 60.7 88.45 L 61.66 89.78 L 62.47 91.34 L 63.13 93.08 L 63.61 94.97 L 63.9 96.96 L 64 99 M 64 99 L 64.1 96.96 L 64.39 94.97 L 64.87 93.08 L 65.53 91.34 L 66.34 89.78 L 67.3 88.45 L 68.37 87.38 L 69.53 86.6 L 70.75 86.12 L 72 85.96 L 73.25 86.12 L 74.47 86.6 L 75.63 87.38 L 76.7 88.45 L 77.66 89.78 L 78.47 91.34 L 79.13 93.08 L 79.61 94.97 L 79.9 96.96 L 80 99 M 80 99 L 80.1 96.96 L 80.39 94.97 L 80.87 93.08 L 81.53 91.34 L 82.34 89.78 L 83.3 88.45 L 84.37 87.38 L 85.53 86.6 L 86.75 86.12 L 88 85.96 L 89.25 86.12 L 90.47 86.6 L 91.63 87.38 L 92.7 88.45 L 93.66 89.78 L 94.47 91.34 L 95.13 93.08 L 95.61 94.97 L 95.9 96.96 L 96 99 M 96 99 L 96.1 96.96 L 96.39 94.97 L 96.87 93.08 L 97.53 91.34 L 98.34 89.78 L 99.3 88.45 L 100.37 87.38 L 101.53 86.6 L 102.75 86.12 L 104 85.96 L 105.25 86.12 L 106.47 86.6 L 107.63 87.38 L 108.7 88.45 L 109.66 89.78 L 110.47 91.34 L 111.13 93.08 L 111.61 94.97 L 111.9 96.96 L 112 99",
                    "-1|4|0.4|0 0 0 0 0 0|M 72 1 C 70 14 79 22 89 20 C 96 19 95 6 89 9 C 83 11 88 16 90 14",
                    "3|-1|1|0 0 0 3.8 6 49 0.23 0.23|M 6 46.4 C 6.31 48.4 6.47 48.69 8.13 49 C 6.47 49.31 6.31 49.6 6 51.6 C 5.69 49.6 5.53 49.31 3.87 49 C 5.53 48.69 5.69 48.4 6 46.4 Z",
                    "3|-1|1|0 0 0 4.43 83 36 0.23 0.23|M 83 32.9 C 83.37 35.29 83.56 35.63 85.54 36 C 83.56 36.37 83.37 36.71 83 39.1 C 82.63 36.71 82.44 36.37 80.46 36 C 82.44 35.63 82.63 35.29 83 32.9 Z",
                    "3|-1|1|0 0 0 5.06 75 30 0.23 0.23|M 75 28.5 C 75.18 29.66 75.27 29.82 76.23 30 C 75.27 30.18 75.18 30.34 75 31.5 C 74.82 30.34 74.73 30.18 73.77 30 C 74.73 29.82 74.82 29.66 75 28.5 Z"
                ]}}
        case "Hotel Umbral":
            return {id:nombre, particula:"M 8 2 C 1 2 1 12 8 12 C 14 12 14 2 8 2 Z M 8 12 L 21 22 M 15 17 L 18 14 M 19 20 L 22 17", vx:[-10, 15], vy:[-25, -9], spin:0.047, sway:2.2,
                escena:{nombre:nombre, paleta:"472038 662C49 995263 D28D5F FFD590", opacidades:[95,108,124,145,166], capas:[
                    "-1|2|0.43|0 0 0 0 0 0|M 3 0 L 3 68 L 13 83 L 13 96 M 3 33 L 10 22 L 10 0 M 93 0 L 93 68 L 83 83 L 83 96 M 93 33 L 86 22 L 86 0",
                    "-1|3|0.43|0 0 0 0 0 0|M 6 0 L 6 68 L 16 83 L 16 96 M 6 33 L 13 22 L 13 0 M 90 0 L 90 68 L 80 83 L 80 96 M 90 33 L 83 22 L 83 0",
                    "-1|4|0.43|0 0 0 0 0 0|M 9 0 L 9 68 L 19 83 L 19 96 M 9 33 L 16 22 L 16 0 M 87 0 L 87 68 L 77 83 L 77 96 M 87 33 L 80 22 L 80 0",
                    "-1|2|0.44|0 0 0 0 0 0|M 21 96 L 21 69 C 21 19 75 19 75 69 L 75 96",
                    "-1|3|0.44|0 0 0 0 0 0|M 24 96 L 24 69 C 24 19 72 19 72 69 L 72 96",
                    "-1|4|0.44|0 0 0 0 0 0|M 27 96 L 27 69 C 27 19 69 19 69 69 L 69 96",
                    "3|4|0.47|0 0 0 0 0 0|M 13 38 L 17 48 L 13 58 L 9 48 Z M 83 38 L 79 48 L 83 58 L 87 48 Z",
                    "4|-1|1|0 0 0 3.8 13 48 0.23 0.23|M 13 45 C 13.36 47.31 13.54 47.64 15.46 48 C 13.54 48.36 13.36 48.69 13 51 C 12.64 48.69 12.46 48.36 10.54 48 C 12.46 47.64 12.64 47.31 13 45 Z",
                    "4|-1|1|0 0 0 4.43 83 48 0.23 0.23|M 83 45 C 83.36 47.31 83.54 47.64 85.46 48 C 83.54 48.36 83.36 48.69 83 51 C 82.64 48.69 82.46 48.36 80.54 48 C 82.46 47.64 82.64 47.31 83 45 Z",
                    "4|-1|1|0 0 0 5.06 48 27 0.23 0.23|M 48 25 C 48.24 26.54 48.36 26.76 49.64 27 C 48.36 27.24 48.24 27.46 48 29 C 47.76 27.46 47.64 27.24 46.36 27 C 47.64 26.76 47.76 26.54 48 25 Z"
                ]}}
        case "Atlas Hundido":
            return {id:nombre, particula:"M 2 7 L 8 4 L 15 7 L 22 4 L 22 17 L 15 20 L 8 17 L 2 20 Z M 8 4 L 8 17 M 15 7 L 15 20", vx:[-12, 9], vy:[-30, -14], spin:0.053, sway:3.75,
                escena:{nombre:nombre, paleta:"1A4565 18607A 2A848E 79DAC8 E6BA77", opacidades:[95,108,124,145,166], capas:[
                    "-1|0|0.53|0 0.8 0 9 40 77|M -3 52 C 8 93 16 48 26 72 C 36 94 49 75 61 98",
                    "-1|1|0.53|0 0.8 0 10 40 77|M -4.3 58 C 6.7 99 14.7 54 24.7 78 C 34.7 100 47.7 81 59.7 104",
                    "-1|2|0.53|0 0.8 0 11 40 77|M -5.6 64 C 5.4 105 13.4 60 23.4 84 C 33.4 106 46.4 87 58.4 110",
                    "-1|0|0.53|0 0.8 0 12 40 77|M -6.9 70 C 4.1 111 12.1 66 22.1 90 C 32.1 112 45.1 93 57.1 116",
                    "-1|1|0.53|0 0.8 0 13 40 77|M -8.2 76 C 2.8 117 10.8 72 20.8 96 C 30.8 118 43.8 99 55.8 122",
                    "-1|2|0.36|0 0 0 0 0 0|M 89 29 C 89 36.19 85.87 42.02 82 42.02 C 78.13 42.02 75 36.19 75 29 C 75 21.81 78.13 15.98 82 15.98 C 85.87 15.98 89 21.81 89 29 Z",
                    "-1|3|0.36|0 0 0 0 0 0|M 92 29 C 92 39.27 87.52 47.6 82 47.6 C 76.48 47.6 72 39.27 72 29 C 72 18.73 76.48 10.4 82 10.4 C 87.52 10.4 92 18.73 92 29 Z",
                    "-1|2|0.36|0 0 0 0 0 0|M 95 29 C 95 42.35 89.18 53.18 82 53.18 C 74.82 53.18 69 42.35 69 29 C 69 15.65 74.82 4.82 82 4.82 C 89.18 4.82 95 15.65 95 29 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 82 0 L 84 26 L 97 29 L 84 32 L 82 57 L 80 32 L 67 29 L 80 26 Z",
                    "-1|3|0.3|0 0 0 0 0 0|M 72 10 L 92 48 M 72 48 L 92 10",
                    "4|-1|1|0 0 0 0 0 0|M 48.45 72 C 48.45 72.25 48.25 72.45 48 72.45 C 47.75 72.45 47.55 72.25 47.55 72 C 47.55 71.75 47.75 71.55 48 71.55 C 48.25 71.55 48.45 71.75 48.45 72 Z",
                    "4|-1|1|0 0 0 0 0 0|M 52.95 67.76 C 52.95 68.01 52.75 68.21 52.5 68.21 C 52.25 68.21 52.05 68.01 52.05 67.76 C 52.05 67.52 52.25 67.31 52.5 67.31 C 52.75 67.31 52.95 67.52 52.95 67.76 Z",
                    "4|-1|1|0 0 0 0 0 0|M 57.45 65.26 C 57.45 65.5 57.25 65.71 57 65.71 C 56.75 65.71 56.55 65.5 56.55 65.26 C 56.55 65.01 56.75 64.81 57 64.81 C 57.25 64.81 57.45 65.01 57.45 65.26 Z",
                    "4|-1|1|0 0 0 0 0 0|M 61.95 65.5 C 61.95 65.75 61.75 65.95 61.5 65.95 C 61.25 65.95 61.05 65.75 61.05 65.5 C 61.05 65.25 61.25 65.05 61.5 65.05 C 61.75 65.05 61.95 65.25 61.95 65.5 Z",
                    "4|-1|1|0 0 0 0 0 0|M 66.45 68.39 C 66.45 68.64 66.25 68.84 66 68.84 C 65.75 68.84 65.55 68.64 65.55 68.39 C 65.55 68.14 65.75 67.94 66 67.94 C 66.25 67.94 66.45 68.14 66.45 68.39 Z",
                    "4|-1|1|0 0 0 0 0 0|M 70.95 72.76 C 70.95 73.01 70.75 73.21 70.5 73.21 C 70.25 73.21 70.05 73.01 70.05 72.76 C 70.05 72.51 70.25 72.31 70.5 72.31 C 70.75 72.31 70.95 72.51 70.95 72.76 Z",
                    "4|-1|1|0 0 0 0 0 0|M 75.45 76.81 C 75.45 77.06 75.25 77.26 75 77.26 C 74.75 77.26 74.55 77.06 74.55 76.81 C 74.55 76.57 74.75 76.36 75 76.36 C 75.25 76.36 75.45 76.57 75.45 76.81 Z",
                    "4|-1|1|0 0 0 0 0 0|M 79.95 78.91 C 79.95 79.16 79.75 79.36 79.5 79.36 C 79.25 79.36 79.05 79.16 79.05 78.91 C 79.05 78.66 79.25 78.46 79.5 78.46 C 79.75 78.46 79.95 78.66 79.95 78.91 Z",
                    "4|-1|1|0 0 0 0 0 0|M 84.45 78.18 C 84.45 78.43 84.25 78.63 84 78.63 C 83.75 78.63 83.55 78.43 83.55 78.18 C 83.55 77.94 83.75 77.73 84 77.73 C 84.25 77.73 84.45 77.94 84.45 78.18 Z"
                ]}}
        case "Corona de Polen":
            return {id:nombre, particula:"M 12 3 L 20 7 L 22 14 L 17 21 L 8 21 L 2 15 L 4 7 Z M 12 7 L 15 12 L 12 17 L 9 12 Z", vx:[-8, 20], vy:[-37, -17], spin:0.031, sway:4.35,
                escena:{nombre:nombre, paleta:"30231E 686036 BD9042 F3CC69 FFF2B0", opacidades:[125, 138, 169, 182, 178], capas:[
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 90 C 13 80 22 89 33 92 C 44 96 51 96 63 91 C 77 84 88 82 96 88 L 96 96 Z|1",
                "-1|2|1|0 0 0 0 0 0|M 4 96 C 9 91 16 90 23 78 M 92 96 C 87 90 79 89 73 77 M 15 88 L 10 82 M 80 86 L 86 79",
                "2|3|0.5|0 0 0 0 0 0|M 13 90 C 8 88 6 84 7 81 C 12 82 15 86 13 90 Z M 18 85 C 17 81 20 78 24 77 C 23 82 21 84 18 85 Z M 78 84 C 73 83 71 78 72 75 C 77 78 79 80 78 84 Z M 82 88 C 83 83 87 81 91 81 C 89 85 86 88 82 88 Z|1",
                "3|-1|1|0.6 1.2 0 5 48 64|M 31.00 81.60 L 31.36 82.62 L 32.40 83.00 L 31.36 83.38 L 31.00 84.40 L 30.64 83.38 L 29.60 83.00 L 30.64 82.62 Z M 67.00 80.30 L 67.44 81.54 L 68.70 82.00 L 67.44 82.46 L 67.00 83.70 L 66.56 82.46 L 65.30 82.00 L 66.56 81.54 Z M 50.00 85.80 L 50.31 86.68 L 51.20 87.00 L 50.31 87.32 L 50.00 88.20 L 49.69 87.32 L 48.80 87.00 L 49.69 86.68 Z"
                ]}}
        case "Kitsune":
            return {id:nombre, particula:"M 12 1 C 12 8 21 9 21 16 C 21 23 11 25 6 21 C 2 17 6 13 9 10 C 8 15 11 16 13 13 C 15 10 14 6 12 1 Z M 13 17 C 11 18 10 21 13 22", vx:[-16, 11], vy:[-42, -17], spin:0.026, sway:2.4,
                escena:{nombre:nombre, paleta:"211323 7F3748 E47755 FFC57A FFF0D7", capas:[
                "0|-1|1|0 0 0 0 0 0|M 0 96 L 0 88 C 14 78 28 96 49 89 C 68 81 83 80 96 89 L 96 96 Z",
                "3|-1|1|0 0 0 0 0 0|M 85.60 77.00 C 85.60 80.09 83.09 82.60 80.00 82.60 C 76.91 82.60 74.40 80.09 74.40 77.00 C 74.40 73.91 76.91 71.40 80.00 71.40 C 83.09 71.40 85.60 73.91 85.60 77.00 Z",
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 92 C 18 88 23 96 49 93 C 67 90 83 89 96 92 L 96 96 Z",
                "2|3|0.65|0 0 0 0 0 0|M 31 93 L 31 80 L 28 80 L 29 78 L 45 78 L 46 80 L 43 80 L 43 93 L 41 93 L 41 84 L 33 84 L 33 93 Z",
                "-1|4|0.65|0 0 0 0 0 0|M 26 76 C 31 79 42 79 48 76 M 29 81 L 45 81 M 54 92 C 66 92 70 90 88 91",
                "3|-1|1|0 2.4 12 4.2 9 83|M 9.00 81.35 L 9.43 82.55 L 10.65 83.00 L 9.43 83.45 L 9.00 84.65 L 8.57 83.45 L 7.35 83.00 L 8.57 82.55 Z",
                "3|-1|1|0 2.4 12 5.1 21 88|M 21.00 86.35 L 21.43 87.55 L 22.65 88.00 L 21.43 88.45 L 21.00 89.65 L 20.57 88.45 L 19.35 88.00 L 20.57 87.55 Z",
                "3|-1|1|0 2.4 12 3.8 53 86|M 53.00 84.35 L 53.43 85.55 L 54.65 86.00 L 53.43 86.45 L 53.00 87.65 L 52.57 86.45 L 51.35 86.00 L 52.57 85.55 Z",
                "3|-1|1|0 2.4 12 4.7 67 82|M 67.00 80.35 L 67.43 81.55 L 68.65 82.00 L 67.43 82.45 L 67.00 83.65 L 66.57 82.45 L 65.35 82.00 L 66.57 81.55 Z",
                "3|-1|1|0 2.4 12 4.0 86 86|M 86.00 84.35 L 86.43 85.55 L 87.65 86.00 L 86.43 86.45 L 86.00 87.65 L 85.57 86.45 L 84.35 86.00 L 85.57 85.55 Z"
                ]}}
        case "Jardín de Jade":
            return {id:nombre, particula:"M 3 21 C 14 19 22 13 21 3 C 10 4 4 10 3 21 Z M 3 21 L 16 8 M 9 15 L 9 9 M 13 11 L 18 11", vx:[-13, 17], vy:[16, 34], spin:0.043, sway:3.8,
                escena:{nombre:nombre, paleta:"11261F 1A483A 42936D 93E9AE E6FFDF", capas:[
                "0|-1|1|0 0 0 0 0 0|M 0 96 L 0 90 C 8 86 15 86 23 90 C 39 95 50 90 64 91 C 80 86 88 88 96 92 L 96 96 Z",
                "-1|2|0.66|0 0 0 0 0 0|M 2 93 C 20 90 27 99 44 93 C 52 90 71 91 80 93 C 87 95 92 92 95 92",
                "-1|4|0.33|0 0 0 0 0 0|M 25 95 C 32 96 42 92 47 93 M 58 94 C 65 93 71 94 78 95",
                "-1|1|1.05|0.35 0 1.8 4.24 6 94|M 6 94 L 5.2 76 M 5.6 86 L 10 81 M 5.4 82 L 3 78",
                "3|-1|1|0 0 0 0 0 0|M 9 83 C 10 80 11 80 12 80 C 12 83 11 84 9 83 Z",
                "-1|2|1.05|0.35 0 1.8 4.44 11 94|M 11 94 L 10.2 69 M 10.6 86 L 15 81 M 10.4 82 L 8 78",
                "3|-1|1|0 0 0 0 0 0|M 14 83 C 15 80 16 80 17 80 C 17 83 16 84 14 83 Z",
                "-1|2|1.05|0.35 0 1.8 4.68 17 94|M 17 94 L 16.2 80 M 16.6 86 L 21 81 M 16.4 82 L 14 78",
                "3|-1|1|0 0 0 0 0 0|M 20 83 C 21 80 22 80 23 80 C 23 83 22 84 20 83 Z",
                "-1|1|1.05|0.35 0 1.8 7.48 87 94|M 87 94 L 86.2 75 M 86.6 86 L 91 81 M 86.4 82 L 84 78",
                "3|-1|1|0 0 0 0 0 0|M 90 83 C 91 80 92 80 93 80 C 93 83 92 84 90 83 Z",
                "-1|2|1.05|0.35 0 1.8 7.640000000000001 91 94|M 91 94 L 90.2 69 M 90.6 86 L 95 81 M 90.4 82 L 88 78",
                "3|-1|1|0 0 0 0 0 0|M 94 83 C 95 80 96 80 97 80 C 97 83 96 84 94 83 Z"
                ]}}
        case "Cobre Orbital":
            return {id:nombre, particula:"M 1 16 C 5 5 15 3 23 8 C 19 13 14 18 1 16 Z M 12 9 C 17 9 17 15 12 15 C 7 15 7 9 12 9 Z", vx:[28, 52], vy:[-9, 9], spin:0.014, sway:0.65,
                escena:{nombre:nombre, paleta:"23171B 673A37 A75B49 EF9C6A FFD8AD", capas:[
                "0|1|0.65|0 0 0 0 0 0|M 0 96 L 0 87 L 15 87 L 25 90 L 63 90 L 74 83 L 88 83 L 96 88 L 96 96 Z",
                "-1|2|0.7|0 0 0 0 0 0|M 0 94 L 21 94 L 30 91 L 63 91 L 74 85 L 96 85 M 0 90 L 11 90 L 20 93 M 56 94 L 66 94 L 72 91 L 92 91 L 96 94",
                "-1|3|0.7|0 0 0 0 0 0|M 0 96 L 24 96 L 32 94 L 47 94 M 75 87 L 85 87 L 89 88 L 96 88",
                "4|-1|1|1.2 0 0 3.1125 15 87|M 15.76 87.00 C 15.76 87.42 15.42 87.76 15.00 87.76 C 14.58 87.76 14.24 87.42 14.24 87.00 C 14.24 86.58 14.58 86.24 15.00 86.24 C 15.42 86.24 15.76 86.58 15.76 87.00 Z",
                "4|-1|1|1.2 0 0 3.7791666666666663 47 94|M 47.76 94.00 C 47.76 94.42 47.42 94.76 47.00 94.76 C 46.58 94.76 46.24 94.42 46.24 94.00 C 46.24 93.58 46.58 93.24 47.00 93.24 C 47.42 93.24 47.76 93.58 47.76 94.00 Z",
                "4|-1|1|1.2 0 0 4.341666666666667 74 85|M 74.76 85.00 C 74.76 85.42 74.42 85.76 74.00 85.76 C 73.58 85.76 73.24 85.42 73.24 85.00 C 73.24 84.58 73.58 84.24 74.00 84.24 C 74.42 84.24 74.76 84.58 74.76 85.00 Z",
                "4|-1|1|1.2 0 0 4.6125 87 91|M 87.76 91.00 C 87.76 91.42 87.42 91.76 87.00 91.76 C 86.58 91.76 86.24 91.42 86.24 91.00 C 86.24 90.58 86.58 90.24 87.00 90.24 C 87.42 90.24 87.76 90.58 87.76 91.00 Z",
                "4|-1|1|1.2 0 0 4.175 66 94|M 66.76 94.00 C 66.76 94.42 66.42 94.76 66.00 94.76 C 65.58 94.76 65.24 94.42 65.24 94.00 C 65.24 93.58 65.58 93.24 66.00 93.24 C 66.42 93.24 66.76 93.58 66.76 94.00 Z"
                ]}}
        case "Tinta Lunar":
            return {id:nombre, particula:"M 13 2 C 4 5 5 17 16 15 C 10 20 4 15 4 10 C 4 6 8 2 13 2 Z M 17 6 L 17 12 M 14 9 L 20 9 M 12 17 L 10 21 L 14 21 Z", vx:[-6,8], vy:[8,18], spin:0.009, sway:2.5,
                escena:{nombre:nombre, paleta:"151B30 2C3C67 B7CEF7 9AA7E9 ECF2FF", opacidades:[118,130,133,165,182], capas:[
                "0|-1|1|0 0 0 0 0 0|M 0 96 L 0 88 C 17 79 27 91 39 83 C 51 76 62 94 77 84 C 84 79 91 81 96 86 L 96 96 Z",
                "1|-1|1|0 0 0 0 0 0|M 0 96 L 0 91 C 15 86 27 88 36 90 C 49 93 58 82 70 87 C 78 91 87 87 96 90 L 96 96 Z",
                "-1|3|0.75|1.4 0 0 5.2 48 94|M 0 92 C 15 90 26 95 44 92 C 57 90 68 90 80 93 C 86 94 91 92 96 91 M 5 95 C 21 92 29 97 41 95 M 50 96 C 61 93 76 96 83 95",
                "4|-1|1|0 1.4 7 4.4 80 78|M 80.00 70.00 L 80.78 72.19 L 83.00 73.00 L 80.78 73.81 L 80.00 76.00 L 79.22 73.81 L 77.00 73.00 L 79.22 72.19 Z M 73.00 76.60 L 73.36 77.62 L 74.40 78.00 L 73.36 78.38 L 73.00 79.40 L 72.64 78.38 L 71.60 78.00 L 72.64 77.62 Z M 17.00 79.60 L 17.36 80.62 L 18.40 81.00 L 17.36 81.38 L 17.00 82.40 L 16.64 81.38 L 15.60 81.00 L 16.64 80.62 Z"
                ]}}
        case "Monocromo":
            return {id:nombre, particula:"M 2 2 L 12 2 L 12 12 L 2 12 Z M 12 12 L 22 12 L 22 22 L 12 22 Z", vx:[2, 22], vy:[6, 20], spin:0.03, sway:1,
                escena:{nombre:nombre, paleta:"A6A8AF A8AEBA C9D0D8 747474 5A5A5A", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 69.00 L 4.00 69.00 L 4.00 69.00 L 11.00 69.00 L 11.00 84.00 L 18.00 84.00 L 18.00 78.00 L 25.00 78.00 L 25.00 81.00 L 32.00 81.00 L 32.00 87.00 L 39.00 87.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 84.00 L 67.00 84.00 L 67.00 81.00 L 74.00 81.00 L 74.00 84.00 L 81.00 84.00 L 81.00 81.00 L 88.00 81.00 L 88.00 78.00 L 95.00 78.00 L 95.00 69.00 L 102.00 69.00 L 102.00 72.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 69.00 L 4.00 69.00 L 4.00 69.00 L 11.00 69.00 L 11.00 84.00 L 18.00 84.00 L 18.00 78.00 L 25.00 78.00 L 25.00 81.00 L 32.00 81.00 L 32.00 87.00 L 39.00 87.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 84.00 L 67.00 84.00 L 67.00 81.00 L 74.00 81.00 L 74.00 84.00 L 81.00 84.00 L 81.00 81.00 L 88.00 81.00 L 88.00 78.00 L 95.00 78.00 L 95.00 69.00 L 102.00 69.00 L 102.00 72.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 90.00 L 4.00 90.00 L 4.00 81.00 L 11.00 81.00 L 11.00 84.00 L 18.00 84.00 L 18.00 90.00 L 25.00 90.00 L 25.00 87.00 L 32.00 87.00 L 32.00 93.00 L 39.00 93.00 L 39.00 90.00 L 46.00 90.00 L 46.00 90.00 L 53.00 90.00 L 53.00 90.00 L 60.00 90.00 L 60.00 90.00 L 67.00 90.00 L 67.00 93.00 L 74.00 93.00 L 74.00 87.00 L 81.00 87.00 L 81.00 90.00 L 88.00 90.00 L 88.00 84.00 L 95.00 84.00 L 95.00 84.00 L 102.00 84.00 L 102.00 72.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 90.00 L 4.00 90.00 L 4.00 81.00 L 11.00 81.00 L 11.00 84.00 L 18.00 84.00 L 18.00 90.00 L 25.00 90.00 L 25.00 87.00 L 32.00 87.00 L 32.00 93.00 L 39.00 93.00 L 39.00 90.00 L 46.00 90.00 L 46.00 90.00 L 53.00 90.00 L 53.00 90.00 L 60.00 90.00 L 60.00 90.00 L 67.00 90.00 L 67.00 93.00 L 74.00 93.00 L 74.00 87.00 L 81.00 87.00 L 81.00 90.00 L 88.00 90.00 L 88.00 84.00 L 95.00 84.00 L 95.00 84.00 L 102.00 84.00 L 102.00 72.00",
                    "-1|4|0.44|1.12 0.6 0 8.05 48 48|M 12.70 10.70 L 15.00 10.70 L 15.00 13.00 L 12.70 13.00 Z M 15.00 13.00 L 17.30 13.00 L 17.30 15.30 L 15.00 15.30 Z",
                    "-1|2|0.44|0 0 0 0 0 0|M 78.00 79.00 L 81.00 79.00 L 81.00 82.00 L 78.00 82.00 Z M 81.00 82.00 L 84.00 82.00 L 84.00 85.00 L 81.00 85.00 Z"
                ]}}
        case "Atardecer":
            return {id:nombre, particula:"M 11 2 L 11 16 L 3 16 Z M 14 6 L 21 16 L 14 16 Z M 2 20 L 22 20", vx:[-12, 18], vy:[-17, 3], spin:0.014, sway:1.8,
                escena:{nombre:nombre, paleta:"D5A1A0 ECA28C FBC595 A97B84 976673", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -9 78 C 13 70.0 27 86.0 48 78 C 65 70.0 89 83.6 108 76 L 108 103 L -9 103 Z",
                    "-1|3|0.34|0 0 0 0 0 0|M -9 78 C 13 70.0 27 86.0 48 78 C 65 70.0 89 83.6 108 76",
                    "1|-1|1|2.33 0.6 0 6.62 48 48|M -9 87 C 13 80.8 23 93.2 48 87 C 65 80.8 89 91.4 108 85 L 108 103 L -9 103 Z",
                    "-1|4|0.34|2.33 0.6 0 6.62 48 48|M -9 87 C 13 80.8 23 93.2 48 87 C 65 80.8 89 91.4 108 85",
                    "2|-1|1|0 0 0 0 0 0|M -9 93 C 13 88.5 34 97.5 48 93 C 65 88.5 89 96.1 108 91 L 108 103 L -9 103 Z",
                    "-1|3|0.34|0 0 0 0 0 0|M -9 93 C 13 88.5 34 97.5 48 93 C 65 88.5 89 96.1 108 91",
                    "2|-1|1|0 0 0 0 0 0|M 14.24 21.40 C 14.24 22.90 13.24 24.12 12.00 24.12 C 10.76 24.12 9.76 22.90 9.76 21.40 C 9.76 19.90 10.76 18.68 12.00 18.68 C 13.24 18.68 14.24 19.90 14.24 21.40 Z",
                    "-1|4|0.44|2.33 0.6 0 6.62 48 48|M 11.77 10.70 L 11.77 13.92 L 9.93 13.92 Z M 12.46 11.62 L 14.07 13.92 L 12.46 13.92 Z M 9.70 14.84 L 14.30 14.84",
                    "-1|2|0.44|0 0 0 0 0 0|M 83.70 31.00 L 83.70 35.20 L 81.30 35.20 Z M 84.60 32.20 L 86.70 35.20 L 84.60 35.20 Z M 81.00 36.40 L 87.00 36.40"
                ]}}
        case "Melocotón":
            return {id:nombre, particula:"M 3 19 C 0 7 11 4 22 3 C 20 14 14 21 3 19 Z M 3 19 L 16 8", vx:[-14, 18], vy:[11, 31], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"DAB1A8 F2B29D FFCFB6 B2827E A26A67", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 93 C 10 74 14 90 27 73",
                    "1|3|0.32|0 0 0 0 0 0|M 6 86 C 9 74 16 79 14 74 C 14 82 10 86 6 86 Z",
                    "2|3|0.32|3.34 0.6 0 7.92 48 48|M 13 84 C 16 72 23 77 21 72 C 21 80 17 84 13 84 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 20 82 C 23 70 30 75 28 70 C 28 78 24 82 20 82 Z",
                    "-1|2|1|0 0 0 0 0 0|M 96 29 C 86 10 82 26 69 9",
                    "1|3|0.32|0 0 0 0 0 0|M 90 22 C 87 10 80 15 82 10 C 82 18 86 22 90 22 Z",
                    "2|3|0.32|3.34 0.6 0 7.92 48 48|M 83 20 C 80 8 73 13 75 8 C 75 16 79 20 83 20 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 76 18 C 73 6 66 11 68 6 C 68 14 72 18 76 18 Z",
                    "-1|4|0.44|3.34 0.6 0 7.92 48 48|M 82.93 14.61 C 82.24 11.85 84.77 11.16 87.30 10.93 C 86.84 13.46 85.46 15.07 82.93 14.61 Z M 82.93 14.61 L 85.92 12.08",
                    "-1|2|0.44|0 0 0 0 0 0|M 8.30 84.10 C 7.40 80.50 10.70 79.60 14.00 79.30 C 13.40 82.60 11.60 84.70 8.30 84.10 Z M 8.30 84.10 L 12.20 80.80"
                ]}}
        case "Desierto":
            return {id:nombre, particula:"M 1 17 C 7 17 10 5 15 7 C 18 8 19 14 23 14 M 2 21 C 10 20 12 13 16 13", vx:[29, 63], vy:[-9, 4], spin:0.009, sway:1,
                escena:{nombre:nombre, paleta:"BF7133 C98045 D59543 E6AF56 A55B2B", opacidades:[68,86,94,105,116], capas:[
                    "3|-1|1|0 0 0 0 0 0|M 90 22 C 90 30.84 85.97 38 81 38 C 76.03 38 72 30.84 72 22 C 72 13.16 76.03 6 81 6 C 85.97 6 90 13.16 90 22 Z|1",
                    "3|4|0.3|1.5 1 0 9 48 48|M -3 72 C 19 33 47 106 69 69 C 81 52 93 66 99 68 L 99 100 L -3 100 Z|1",
                    "2|4|0.3|1.5 1 0 10 48 48|M -3 81 C 19 42 47 115 69 78 C 81 61 93 75 99 77 L 99 100 L -3 100 Z|1",
                    "1|4|0.3|1.5 1 0 11 48 48|M -3 90 C 19 51 47 124 69 87 C 81 70 93 84 99 86 L 99 100 L -3 100 Z|1",
                    "-1|4|0.4|0 0 0 0 0 0|M 69 27 L 90 27 M 75 31 L 93 31 M 7 44 L 23 44 M 14 48 L 19 48 M 34 81 L 38 81 M 44 87 L 55 87"
                ]}}
        case "Tropical":
            return {id:nombre, particula:"M 3 22 C 1 10 10 2 22 2 C 21 12 15 19 3 22 Z M 3 22 L 18 6 M 9 16 L 8 11 M 11 14 L 17 15", vx:[-15, 17], vy:[12, 32], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"13705B 189A85 68C6AE DC7B45 FFCC67", opacidades:[56,65,72,104,122], capas:[
                    "0|0|0.41|0.4 0 1 7 48 96|M -3 100 C -1 75 2 45 17 27 L 13 43 L 20 38 C 15 69 7 71 5 86 Z M 99 100 C 97 75 94 45 79 27 L 83 43 L 76 38 C 81 69 89 71 91 86 Z|1",
                    "1|0|0.41|0.4 0 2 8 48 96|M 2 117 C 4 92 7 62 22 44 L 18 60 L 25 55 C 20 86 12 88 10 103 Z M 94 117 C 92 92 89 62 74 44 L 78 60 L 71 55 C 76 86 84 88 86 103 Z|1",
                    "2|0|0.41|0.4 0 3 9 48 96|M 7 134 C 9 109 12 79 27 61 L 23 77 L 30 72 C 25 103 17 105 15 120 Z M 89 134 C 87 109 84 79 69 61 L 73 77 L 66 72 C 71 103 79 105 81 120 Z|1",
                    "-1|1|0.54|0 0 0 0 0 0|M 70 0 C 71 14 86 28 96 21 M 77 0 C 76 10 87 19 97 14",
                    "3|-1|1|0 0 0 3.8 88 22 0.23 0.23|M 88 20 C 88.24 21.54 88.36 21.76 89.64 22 C 88.36 22.24 88.24 22.46 88 24 C 87.76 22.46 87.64 22.24 86.36 22 C 87.64 21.76 87.76 21.54 88 20 Z",
                    "3|-1|1|0 0 0 4.43 9 72 0.23 0.23|M 9 70.7 C 9.16 71.7 9.23 71.84 10.07 72 C 9.23 72.16 9.16 72.3 9 73.3 C 8.84 72.3 8.77 72.16 7.93 72 C 8.77 71.84 8.84 71.7 9 70.7 Z"
                ]}}
        case "Naranja":
            return {id:nombre, particula:"M 3 4 L 21 4 C 20 16 15 20 12 22 C 6 19 4 13 3 4 Z M 8 5 L 12 18 L 17 5", vx:[-7, 12], vy:[6, 24], spin:0.023, sway:1.2,
                escena:{nombre:nombre, paleta:"E1AD87 F6B56F FFCF85 967456 805C3D", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 99 C 10 80 14 96 27 79",
                    "1|3|0.36|0 0 0 0 0 0|M 8.10 92.00 C 8.10 93.99 7.16 95.60 6.00 95.60 C 4.84 95.60 3.90 93.99 3.90 92.00 C 3.90 90.01 4.84 88.40 6.00 88.40 C 7.16 88.40 8.10 90.01 8.10 92.00 Z",
                    "2|3|0.36|0 0 0 0 0 0|M 15.45 90.00 C 15.45 91.99 14.35 93.60 13.00 93.60 C 11.65 93.60 10.55 91.99 10.55 90.00 C 10.55 88.01 11.65 86.40 13.00 86.40 C 14.35 86.40 15.45 88.01 15.45 90.00 Z",
                    "1|3|0.36|0 0 0 0 0 0|M 22.80 88.00 C 22.80 89.99 21.55 91.60 20.00 91.60 C 18.45 91.60 17.20 89.99 17.20 88.00 C 17.20 86.01 18.45 84.40 20.00 84.40 C 21.55 84.40 22.80 86.01 22.80 88.00 Z",
                    "-1|2|1|0 0 0 0 0 0|M 96 20 C 86 1 82 17 69 0",
                    "1|3|0.36|0 0 0 0 0 0|M 92.10 13.00 C 92.10 14.99 91.16 16.60 90.00 16.60 C 88.84 16.60 87.90 14.99 87.90 13.00 C 87.90 11.01 88.84 9.40 90.00 9.40 C 91.16 9.40 92.10 11.01 92.10 13.00 Z",
                    "2|3|0.36|0 0 0 0 0 0|M 85.45 11.00 C 85.45 12.99 84.35 14.60 83.00 14.60 C 81.65 14.60 80.55 12.99 80.55 11.00 C 80.55 9.01 81.65 7.40 83.00 7.40 C 84.35 7.40 85.45 9.01 85.45 11.00 Z",
                    "1|3|0.36|0 0 0 0 0 0|M 78.80 9.00 C 78.80 10.99 77.55 12.60 76.00 12.60 C 74.45 12.60 73.20 10.99 73.20 9.00 C 73.20 7.01 74.45 5.40 76.00 5.40 C 77.55 5.40 78.80 7.01 78.80 9.00 Z",
                    "-1|4|0.44|1.4 0.6 0 7.88 48 48|M 82.93 11.16 L 87.07 11.16 C 86.84 13.92 85.69 14.84 85.00 15.30 C 83.62 14.61 83.16 13.23 82.93 11.16 Z M 84.08 11.39 L 85.00 14.38 L 86.15 11.39",
                    "-1|2|0.44|0 0 0 0 0 0|M 8.30 79.60 L 13.70 79.60 C 13.40 83.20 11.90 84.40 11.00 85.00 C 9.20 84.10 8.60 82.30 8.30 79.60 Z M 9.80 79.90 L 11.00 83.80 L 12.50 79.90"
                ]}}
        case "Mostaza":
            return {id:nombre, particula:"M 12 22 L 12 3 M 12 17 C 5 18 2 13 3 9 C 9 9 11 12 12 17 M 12 13 C 17 13 21 7 21 5 C 16 5 13 8 12 13", vx:[-19, 13], vy:[16, 36], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"997B3D D19A26 E7B539 B8802C FFF2A4", opacidades:[72,65,57,90,140], capas:[
                    "-1|0|0.7|0 0 0 0 0 0|M -3 60 C 25 86 65 43 100 66",
                    "-1|1|0.7|0 0 0 0 0 0|M -3 68 C 25 94 65 51 100 74",
                    "-1|2|0.7|0 0 0 0 0 0|M -3 76 C 25 102 65 59 100 82",
                    "-1|0|0.7|0 0 0 0 0 0|M -3 84 C 25 110 65 67 100 90",
                    "-1|3|0.63|0 0 1.8 6 48 92|M 0 100 L 7 55 M 5 65 L 1 56 M 6 62 L 11 55 M 4 74 L 1 67 M 4 72 L 11 63 M 96 100 L 89 55 M 91 65 L 95 56 M 90 62 L 85 55 M 92 74 L 95 67 M 92 72 L 85 63",
                    "-1|3|0.63|0 0 1.8 7 48 92|M 5 110 L 12 65 M 10 75 L 6 66 M 11 72 L 16 65 M 9 84 L 6 77 M 9 82 L 16 73 M 91 110 L 84 65 M 86 75 L 90 66 M 85 72 L 80 65 M 87 84 L 90 77 M 87 82 L 80 73",
                    "-1|3|0.63|0 0 1.8 8 48 92|M 10 120 L 17 75 M 15 85 L 11 76 M 16 82 L 21 75 M 14 94 L 11 87 M 14 92 L 21 83 M 86 120 L 79 75 M 81 85 L 85 76 M 80 82 L 75 75 M 82 94 L 85 87 M 82 92 L 75 83"
                ]}}
        case "Miel":
            return {id:nombre, particula:"M 12 1 L 22 7 L 22 17 L 12 23 L 2 17 L 2 7 Z M 12 7 C 21 15 6 21 9 13 Z", vx:[-5, 11], vy:[3, 13], spin:0.015, sway:2,
                escena:{nombre:nombre, paleta:"F5C45B F1B546 E5A042 A96728 FFF0B4", opacidades:[54,61,83,98,133], capas:[
                    "0|3|0.25|0 0 0 0 0 0|M 8.76 29.28 L 3 34.57 L -2.76 29.28 L -2.76 18.71 L 3 13.43 L 8.76 18.71 Z M 87.24 29.28 L 93 34.57 L 98.76 29.28 L 98.76 18.71 L 93 13.43 L 87.24 18.71 Z",
                    "1|3|0.25|0 0 0 0 0 0|M 14.76 43.29 L 9 48.57 L 3.24 43.29 L 3.24 32.71 L 9 27.43 L 14.76 32.71 Z M 81.24 43.29 L 87 48.57 L 92.76 43.29 L 92.76 32.71 L 87 27.43 L 81.24 32.71 Z",
                    "2|3|0.25|0 0 0 0 0 0|M 8.76 57.29 L 3 62.57 L -2.76 57.29 L -2.76 46.71 L 3 41.43 L 8.76 46.71 Z M 87.24 57.29 L 93 62.57 L 98.76 57.29 L 98.76 46.71 L 93 41.43 L 87.24 46.71 Z",
                    "0|3|0.25|0 0 0 0 0 0|M 14.76 71.29 L 9 76.57 L 3.24 71.29 L 3.24 60.71 L 9 55.43 L 14.76 60.71 Z M 81.24 71.29 L 87 76.57 L 92.76 71.29 L 92.76 60.71 L 87 55.43 L 81.24 60.71 Z",
                    "1|3|0.25|0 0 0 0 0 0|M 8.76 85.29 L 3 90.57 L -2.76 85.29 L -2.76 74.71 L 3 69.43 L 8.76 74.71 Z M 87.24 85.29 L 93 90.57 L 98.76 85.29 L 98.76 74.71 L 93 69.43 L 87.24 74.71 Z",
                    "4|-1|1|0 0 0 3.7 91 54 0.23 0.23|M 91 50 C 91.48 53.08 91.72 53.52 94.28 54 C 91.72 54.48 91.48 54.92 91 58 C 90.52 54.92 90.28 54.48 87.72 54 C 90.28 53.52 90.52 53.08 91 50 Z",
                    "4|-1|1|0 0 0 3.7 8 66 0.23 0.23|M 8 63 C 8.36 65.31 8.54 65.64 10.46 66 C 8.54 66.36 8.36 66.69 8 69 C 7.64 66.69 7.46 66.36 5.54 66 C 7.46 65.64 7.64 65.31 8 63 Z"
                ]}}
        case "Vainilla":
            return {id:nombre, particula:"M 12 11 C 4 2 20 0 12 11 C 20 2 25 15 12 11 C 26 17 14 24 12 11 C 13 25 0 19 12 11 C 0 17 0 5 12 11", vx:[-15, 17], vy:[12, 32], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"A5AE5A B5B861 D69D47 E0B451 FFFDF0", opacidades:[84,82,80,96,167], capas:[
                    "-1|0|0.55|0 0 0 0 0 0|M -3 37 C 18 51 4 87 27 101 M 13 82 C 11 63 24 65 23 48 M 99 37 C 78 51 92 87 69 101 M 83 82 C 85 63 72 65 73 48",
                    "0|-1|1|0.56 -0.52 0 8 48 70|M 11 70 C 10 58 2 62 1 43 C 11 44 11 58 11 70 Z M 16 79 C 18 65 25 78 30 58 C 31 71 26 79 16 79 Z M 85 70 C 86 58 94 62 95 43 C 85 44 85 58 85 70 Z M 80 79 C 78 65 71 78 66 58 C 65 71 70 79 80 79 Z|1",
                    "1|-1|1|0.56 -0.52 0 9 48 70|M 15 83 C 14 71 6 75 5 56 C 15 57 15 71 15 83 Z M 20 92 C 22 78 29 91 34 71 C 35 84 30 92 20 92 Z M 81 83 C 82 71 90 75 91 56 C 81 57 81 71 81 83 Z M 76 92 C 74 78 67 91 62 71 C 61 84 66 92 76 92 Z|1",
                    "0|-1|1|0.56 -0.52 0 10 48 70|M 19 96 C 18 84 10 88 9 69 C 19 70 19 84 19 96 Z M 24 105 C 26 91 33 104 38 84 C 39 97 34 105 24 105 Z M 77 96 C 78 84 86 88 87 69 C 77 70 77 84 77 96 Z M 72 105 C 70 91 63 104 58 84 C 57 97 62 105 72 105 Z|1",
                    "4|3|0.26|0 0.6 3 7 78 16|M 78 16 C 74 12 81.6 9.6 78 16 Z M 78 16 C 80.57 10.96 85.2 17.45 78 16 Z M 78 16 C 83.59 16.88 78.85 23.29 78 16 Z M 78 16 C 78.88 21.59 71.33 19.06 78 16 Z M 78 16 C 72.96 18.57 73.03 10.6 78 16 Z",
                    "2|-1|1|0 0 0 0 0 0|M 78.76 16 C 78.76 16.42 78.42 16.76 78 16.76 C 77.58 16.76 77.24 16.42 77.24 16 C 77.24 15.58 77.58 15.24 78 15.24 C 78.42 15.24 78.76 15.58 78.76 16 Z",
                    "4|3|0.26|0 0.6 3 7 86 27|M 86 27 C 82 23 89.6 20.6 86 27 Z M 86 27 C 88.57 21.96 93.2 28.45 86 27 Z M 86 27 C 91.59 27.88 86.85 34.29 86 27 Z M 86 27 C 86.88 32.59 79.33 30.06 86 27 Z M 86 27 C 80.96 29.57 81.03 21.6 86 27 Z",
                    "2|-1|1|0 0 0 0 0 0|M 86.76 27 C 86.76 27.42 86.42 27.76 86 27.76 C 85.58 27.76 85.24 27.42 85.24 27 C 85.24 26.58 85.58 26.24 86 26.24 C 86.42 26.24 86.76 26.58 86.76 27 Z",
                    "4|3|0.26|0 0.6 3 7 9 73|M 9 73 C 5 69 12.6 66.6 9 73 Z M 9 73 C 11.57 67.96 16.2 74.45 9 73 Z M 9 73 C 14.59 73.88 9.85 80.29 9 73 Z M 9 73 C 9.88 78.59 2.33 76.06 9 73 Z M 9 73 C 3.96 75.57 4.03 67.6 9 73 Z",
                    "2|-1|1|0 0 0 0 0 0|M 9.76 73 C 9.76 73.42 9.42 73.76 9 73.76 C 8.58 73.76 8.24 73.42 8.24 73 C 8.24 72.58 8.58 72.24 9 72.24 C 9.42 72.24 9.76 72.58 9.76 73 Z"
                ]}}
        case "Bambú":
            return {id:nombre, particula:"M 2 21 L 21 3 M 7 16 C 4 6 6 3 8 2 C 10 7 10 12 7 16 M 13 11 C 15 11 22 9 23 13 C 19 16 15 14 13 11", vx:[-26, -7], vy:[5, 23], spin:0.025, sway:2.1,
                escena:{nombre:nombre, paleta:"B1C0A1 B2C891 CEE0AA 8A927B 747D64", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 86 C 10 67 14 83 27 66",
                    "-1|1|1.2|1.43 0.6 0 8.47 48 48|M 3 96 L 4 62",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 3 77 L 7 77",
                    "-1|2|1.2|1.43 0.6 0 8.47 48 48|M 7 96 L 9 56",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 7 80 L 11 80",
                    "-1|3|1.2|1.43 0.6 0 8.47 48 48|M 11 96 L 14 50",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 11 83 L 15 83",
                    "-1|2|1|0 0 0 0 0 0|M 96 26 C 86 7 82 23 69 6",
                    "-1|1|1.2|1.43 0.6 0 8.47 48 48|M 93 96 L 92 62",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 93 77 L 89 77",
                    "-1|2|1.2|1.43 0.6 0 8.47 48 48|M 89 96 L 87 56",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 89 80 L 85 80",
                    "-1|3|1.2|1.43 0.6 0 8.47 48 48|M 85 96 L 82 50",
                    "-1|4|0.5|1.43 0.6 0 8.47 48 48|M 85 83 L 81 83",
                    "-1|4|0.44|1.43 0.6 0 8.47 48 48|M 77.70 15.07 L 82.07 10.93 M 78.85 13.92 C 78.16 11.62 78.62 10.93 79.08 10.70 C 79.54 11.85 79.54 13.00 78.85 13.92 M 80.23 12.77 C 80.69 12.77 82.30 12.31 82.53 13.23 C 81.61 13.92 80.69 13.46 80.23 12.77",
                    "-1|2|0.44|0 0 0 0 0 0|M 13.00 84.70 L 18.70 79.30 M 14.50 83.20 C 13.60 80.20 14.20 79.30 14.80 79.00 C 15.40 80.50 15.40 82.00 14.50 83.20 M 16.30 81.70 C 16.90 81.70 19.00 81.10 19.30 82.30 C 18.10 83.20 16.90 82.60 16.30 81.70"
                ]}}
        case "Verde":
            return {id:nombre, particula:"M 12 23 L 12 2 M 12 7 L 7 4 M 12 10 L 18 5 M 12 14 L 4 8 M 12 18 L 22 10 M 12 21 L 2 16", vx:[-14, 18], vy:[11, 31], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"55905B 73AA56 94C956 368672 E0FAB4", opacidades:[53,64,76,88,128], capas:[
                    "0|3|0.27|0 0 -1.4 8 48 96|M -9 97 C -7 73 12 72 10 44 C -3 55 -10 66 -9 97 Z M 105 97 C 103 73 84 72 86 44 C 99 55 106 66 105 97 Z|1",
                    "1|3|0.27|0 0 1.2 9 48 96|M -5 104 C -3 80 16 79 14 51 C 1 62 -6 73 -5 104 Z M 101 104 C 99 80 80 79 82 51 C 95 62 102 73 101 104 Z|1",
                    "2|3|0.27|0 0 -1.4 10 48 96|M -1 111 C 1 87 20 86 18 58 C 5 69 -2 80 -1 111 Z M 97 111 C 95 87 76 86 78 58 C 91 69 98 80 97 111 Z|1",
                    "0|3|0.27|0 0 1.2 11 48 96|M 3 118 C 5 94 24 93 22 65 C 9 76 2 87 3 118 Z M 93 118 C 91 94 72 93 74 65 C 87 76 94 87 93 118 Z|1",
                    "1|3|0.27|0 0 -1.4 12 48 96|M 7 125 C 9 101 28 100 26 72 C 13 83 6 94 7 125 Z M 89 125 C 87 101 68 100 70 72 C 83 83 90 94 89 125 Z|1",
                    "2|3|0.27|0 0 1.2 13 48 96|M 11 132 C 13 108 32 107 30 79 C 17 90 10 101 11 132 Z M 85 132 C 83 108 64 107 66 79 C 79 90 86 101 85 132 Z|1"
                ]}}
        case "Menta":
            return {id:nombre, particula:"M 2 22 L 21 3 L 20 10 L 23 10 L 17 14 L 20 15 L 11 20 L 7 17 Z M 7 17 L 16 8", vx:[-15, 17], vy:[12, 32], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"B3C8BD B0CFBE CBE8D7 83938A 6A7E74", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 93 C 10 74 14 90 27 73",
                    "1|3|0.32|0 0 0 0 0 0|M 6 86 C 9 74 16 79 14 74 C 14 82 10 86 6 86 Z",
                    "2|3|0.32|3.6 0.6 0 8.08 48 48|M 13 84 C 16 72 23 77 21 72 C 21 80 17 84 13 84 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 20 82 C 23 70 30 75 28 70 C 28 78 24 82 20 82 Z",
                    "-1|2|1|0 0 0 0 0 0|M 96 20 C 86 1 82 17 69 0",
                    "1|3|0.32|0 0 0 0 0 0|M 90 13 C 87 1 80 6 82 1 C 82 9 86 13 90 13 Z",
                    "2|3|0.32|3.6 0.6 0 8.08 48 48|M 83 11 C 80 -1 73 4 75 -1 C 75 7 79 11 83 11 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 76 9 C 73 -3 66 2 68 -3 C 68 5 72 9 76 9 Z",
                    "-1|4|0.44|3.6 0.6 0 8.08 48 48|M 82.70 15.30 L 87.07 10.93 L 86.84 12.54 L 87.53 12.54 L 86.15 13.46 L 86.84 13.69 L 84.77 14.84 L 83.85 14.15 Z M 83.85 14.15 L 85.92 12.08",
                    "-1|2|0.44|0 0 0 0 0 0|M 8.00 85.00 L 13.70 79.30 L 13.40 81.40 L 14.30 81.40 L 12.50 82.60 L 13.40 82.90 L 10.70 84.40 L 9.50 83.50 Z M 9.50 83.50 L 12.20 80.80"
                ]}}
        case "Agua":
            return {id:nombre, particula:"M 12 1 C 15 7 21 11 21 16 C 21 24 3 24 3 16 C 3 12 9 6 12 1 Z M 8 13 C 6 15 7 18 9 19", vx:[-11,13], vy:[-35,-13], spin:0.013, sway:3.8,
                escena:{nombre:nombre, paleta:"BCE7E9 83C9D7 4FB7C0 247E94 135A75", opacidades:[118,130,133,165,182], capas:[
                "0|-1|1|0 0 0 0 0 0|M -9 57 C 13 47.0 23 67.0 48 57 C 65 47.0 89 64.0 108 55 L 108 103 L -9 103 Z",
                "-1|3|0.34|0 0 0 0 0 0|M -9 57 C 13 47.0 23 67.0 48 57 C 65 47.0 89 64.0 108 55",
                "1|-1|1|3.37 0.6 0 7.44 48 48|M -9 77 C 13 69.2 31 84.8 48 77 C 65 69.2 89 82.5 108 75 L 108 103 L -9 103 Z",
                "-1|4|0.34|3.37 0.6 0 7.44 48 48|M -9 77 C 13 69.2 31 84.8 48 77 C 65 69.2 89 82.5 108 75",
                "2|-1|1|0 0 0 0 0 0|M -9 91 C 13 85.4 23 96.6 48 91 C 65 85.4 89 94.9 108 89 L 108 103 L -9 103 Z",
                "-1|3|0.34|0 0 0 0 0 0|M -9 91 C 13 85.4 23 96.6 48 91 C 65 85.4 89 94.9 108 89",
                "-1|4|0.44|3.37 0.6 0 7.44 48 48|M 91.00 10.47 C 91.69 11.85 93.07 12.77 93.07 13.92 C 93.07 15.76 88.93 15.76 88.93 13.92 C 88.93 13.00 90.31 11.62 91.00 10.47 Z M 90.08 13.23 C 89.62 13.69 89.85 14.38 90.31 14.61",
                "-1|2|0.44|0 0 0 0 0 0|M 5.00 78.70 C 5.90 80.50 7.70 81.70 7.70 83.20 C 7.70 85.60 2.30 85.60 2.30 83.20 C 2.30 82.00 4.10 80.20 5.00 78.70 Z M 3.80 82.30 C 3.20 82.90 3.50 83.80 4.10 84.10"
                ]}}
        case "Polar":
            return {id:nombre, particula:"M 4 17 C 7 9 17 9 20 17 C 22 24 14 21 12 20 C 9 21 2 24 4 17 Z M 4 9 L 3 6 M 9 7 L 9 3 M 15 7 L 16 3 M 20 10 L 21 7", vx:[9, 26], vy:[6, 30], spin:0.03, sway:1.5,
                escena:{nombre:nombre, paleta:"B4C7D5 BCD4E2 DAEBF4 6B7E93 50647D", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 81.00 L 4.00 81.73 L 11.00 80.82 L 18.00 78.00 L 25.00 84.67 L 32.00 84.62 L 39.00 85.19 L 46.00 84.77 L 53.00 85.89 L 60.00 86.17 L 67.00 81.70 L 74.00 81.38 L 81.00 81.77 L 88.00 83.24 L 95.00 84.10 L 102.00 68.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 81.00 L 4.00 81.73 L 11.00 80.82 L 18.00 78.00 L 25.00 84.67 L 32.00 84.62 L 39.00 85.19 L 46.00 84.77 L 53.00 85.89 L 60.00 86.17 L 67.00 81.70 L 74.00 81.38 L 81.00 81.77 L 88.00 83.24 L 95.00 84.10 L 102.00 68.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 75.00 L 4.00 85.04 L 11.00 83.23 L 18.00 84.00 L 25.00 86.93 L 32.00 92.16 L 39.00 90.72 L 46.00 91.78 L 53.00 91.68 L 60.00 91.13 L 67.00 91.55 L 74.00 89.75 L 81.00 88.39 L 88.00 79.73 L 95.00 79.39 L 102.00 76.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 75.00 L 4.00 85.04 L 11.00 83.23 L 18.00 84.00 L 25.00 86.93 L 32.00 92.16 L 39.00 90.72 L 46.00 91.78 L 53.00 91.68 L 60.00 91.13 L 67.00 91.55 L 74.00 89.75 L 81.00 88.39 L 88.00 79.73 L 95.00 79.39 L 102.00 76.00",
                    "-1|4|0.44|1.84 0.6 0 7.84 48 48|M 78.16 14.15 C 78.85 12.31 81.15 12.31 81.84 14.15 C 82.30 15.76 80.46 15.07 80.00 14.84 C 79.31 15.07 77.70 15.76 78.16 14.15 Z M 78.16 12.31 L 77.93 11.62 M 79.31 11.85 L 79.31 10.93 M 80.69 11.85 L 80.92 10.93 M 81.84 12.54 L 82.07 11.85",
                    "-1|2|0.44|0 0 0 0 0 0|M 13.60 83.50 C 14.50 81.10 17.50 81.10 18.40 83.50 C 19.00 85.60 16.60 84.70 16.00 84.40 C 15.10 84.70 13.00 85.60 13.60 83.50 Z M 13.60 81.10 L 13.30 80.20 M 15.10 80.50 L 15.10 79.30 M 16.90 80.50 L 17.20 79.30 M 18.40 81.40 L 18.70 80.50"
                ]}}
        case "Nube":
            return {id:nombre, particula:"M 3 14 C 0 11 3 8 6 9 C 8 2 15 3 17 9 C 23 8 25 15 19 15 L 5 15 Z M 5 19 L 16 19 M 15 11 L 18 11", vx:[12,26], vy:[-3,3], spin:0, sway:1.55,
                escena:{nombre:nombre, paleta:"A7C9E6 C2DAEF D7EAF7 FFFFFF 76A7CE", opacidades:[85,120,158,195,150], capas:[
                "1|-1|1|1.1 0 0 8 48 84|M 0 85 C 12 86 8 75 19 77 C 22 64 42 70 41 81 C 48 77 54 80 56 85 C 64 80 69 83 71 86 C 76 73 91 72 96 81 L 96 96 L 0 96 Z|1",
                "3|-1|1|0 0 0 0 0 0|M 0 93 C 7 85 13 89 17 89 C 24 78 34 82 40 90 C 61 92 70 79 79 87 C 83 81 91 83 96 86 L 96 96 L 0 96 Z|1",
                "-1|4|0.6|1 0 0 6 46 74|M 5 81 L 15 81 C 21 81 20 77 17 78 M 67 72 L 86 72 C 90 72 91 69 87 69"
                ]}}
        case "Hielo":
            return {id:nombre, particula:"M 12 1 L 21 9 L 16 22 L 7 22 L 3 9 Z M 12 1 L 9 9 L 11 22 M 3 9 L 21 9 M 9 9 L 16 22", vx:[-14, 8], vy:[7, 19], spin:0.037, sway:1.1,
                escena:{nombre:nombre, paleta:"8BD1E8 618DD0 8A80CB 356C99 FFFFFF", opacidades:[80,47,43,69,166], capas:[
                    "0|4|0.5|0 0 0 0 0 0|M -5 99 L 1 35 L 9 61 L 5 99 Z M 101 99 L 95 35 L 87 61 L 91 99 Z",
                    "1|4|0.5|0 0 0 0 0 0|M 2 110 L 8 46 L 16 72 L 12 110 Z M 94 110 L 88 46 L 80 72 L 84 110 Z",
                    "2|4|0.5|0 0 0 0 0 0|M 9 121 L 15 57 L 23 83 L 19 121 Z M 87 121 L 81 57 L 73 83 L 77 121 Z",
                    "0|4|0.5|0 0 0 0 0 0|M 16 132 L 22 68 L 30 94 L 26 132 Z M 80 132 L 74 68 L 66 94 L 70 132 Z",
                    "1|4|0.5|0 0 0 0 0 0|M 23 143 L 29 79 L 37 105 L 33 143 Z M 73 143 L 67 79 L 59 105 L 63 143 Z",
                    "3|-1|1|0 0 0 3.8 11 34 0.23 0.23|M 11 32 C 11.24 33.54 11.36 33.76 12.64 34 C 11.36 34.24 11.24 34.46 11 36 C 10.76 34.46 10.64 34.24 9.36 34 C 10.64 33.76 10.76 33.54 11 32 Z",
                    "3|-1|1|0 0 0 4.43 77 62 0.23 0.23|M 77 60 C 77.24 61.54 77.36 61.76 78.64 62 C 77.36 62.24 77.24 62.46 77 64 C 76.76 62.46 76.64 62.24 75.36 62 C 76.64 61.76 76.76 61.54 77 60 Z",
                    "3|-1|1|0 0 0 5.06 90 30 0.23 0.23|M 90 27 C 90.36 29.31 90.54 29.64 92.46 30 C 90.54 30.36 90.36 30.69 90 33 C 89.64 30.69 89.46 30.36 87.54 30 C 89.46 29.64 89.64 29.31 90 27 Z"
                ]}}
        case "Lila":
            return {id:nombre, particula:"M 12 9 C 5 0 0 2 2 12 C 4 20 9 20 12 12 C 15 20 21 18 22 10 C 23 2 18 1 12 9 Z M 12 5 L 12 21", vx:[-13, 9], vy:[-7, 11], spin:0.013, sway:3.1,
                escena:{nombre:nombre, paleta:"BAA1E6 C2A1D7 926CC6 7953AD 643586", opacidades:[87,101,93,76,108], capas:[
                    "-1|3|0.5|0 0 0 0 0 0|M 2 96 C 11 73 4 58 15 44 M 94 96 C 85 73 92 58 81 44",
                    "0|-1|1|0 0 0 0 0 0|M 7 77 C 8 67 18 65 19 58 C 21 68 12 75 7 77 Z M 8 70 C 5 67 1 65 2 57 C 7 58 10 62 8 70 Z M 89 77 C 88 67 78 65 77 58 C 75 68 84 75 89 77 Z M 88 70 C 91 67 95 65 94 57 C 89 58 86 62 88 70 Z",
                    "-1|3|0.5|0 0 0 0 0 0|M 8 108 C 17 85 10 70 21 56 M 88 108 C 79 85 86 70 75 56",
                    "1|-1|1|0 0 0 0 0 0|M 13 89 C 14 79 24 77 25 70 C 27 80 18 87 13 89 Z M 14 82 C 11 79 7 77 8 69 C 13 70 16 74 14 82 Z M 83 89 C 82 79 72 77 71 70 C 69 80 78 87 83 89 Z M 82 82 C 85 79 89 77 88 69 C 83 70 80 74 82 82 Z",
                    "-1|3|0.5|0 0 0 0 0 0|M 14 120 C 23 97 16 82 27 68 M 82 120 C 73 97 80 82 69 68",
                    "2|-1|1|0 0 0 0 0 0|M 19 101 C 20 91 30 89 31 82 C 33 92 24 99 19 101 Z M 20 94 C 17 91 13 89 14 81 C 19 82 22 86 20 94 Z M 77 101 C 76 91 66 89 65 82 C 63 92 72 99 77 101 Z M 76 94 C 79 91 83 89 82 81 C 77 82 74 86 76 94 Z",
                    "4|-1|1|0 0 0 3.8 9 22 0.23 0.23|M 9 20 C 9.24 21.54 9.36 21.76 10.64 22 C 9.36 22.24 9.24 22.46 9 24 C 8.76 22.46 8.64 22.24 7.36 22 C 8.64 21.76 8.76 21.54 9 20 Z",
                    "4|-1|1|0 0 0 4.43 77 21 0.23 0.23|M 77 17.4 C 77.43 20.17 77.65 20.57 79.95 21 C 77.65 21.43 77.43 21.83 77 24.6 C 76.57 21.83 76.35 21.43 74.05 21 C 76.35 20.57 76.57 20.17 77 17.4 Z",
                    "4|-1|1|0 0 0 5.06 83 14 0.23 0.23|M 83 12.5 C 83.18 13.65 83.27 13.82 84.23 14 C 83.27 14.18 83.18 14.35 83 15.5 C 82.82 14.35 82.73 14.18 81.77 14 C 82.73 13.82 82.82 13.65 83 12.5 Z",
                    "4|-1|1|0 0 0 5.69 63 68 0.23 0.23|M 63 66.4 C 63.19 67.63 63.29 67.81 64.31 68 C 63.29 68.19 63.19 68.37 63 69.6 C 62.81 68.37 62.71 68.19 61.69 68 C 62.71 67.81 62.81 67.63 63 66.4 Z",
                    "4|-1|1|0 0 0 6.32 38 83 0.23 0.23|M 38 80.4 C 38.31 82.4 38.47 82.69 40.13 83 C 38.47 83.31 38.31 83.6 38 85.6 C 37.69 83.6 37.53 83.31 35.87 83 C 37.53 82.69 37.69 82.4 38 80.4 Z"
                ]}}
        case "Lavanda":
            return {id:nombre, particula:"M 6 23 L 16 3 M 8 18 L 4 12 M 10 15 L 16 15 M 12 12 L 8 8 M 14 8 L 20 8 M 15 5 L 13 2", vx:[-17, 15], vy:[14, 34], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"9F71C0 AE89C1 7B68BA 5F4F97 F4E3FF", opacidades:[59,72,61,80,150], capas:[
                    "-1|0|2|0 0 0 0 0 0|M 0 99 L 44 70 M 96 99 L 52 70",
                    "-1|1|2|0 0 0 0 0 0|M 6 99 L 44 70 M 90 99 L 52 70",
                    "-1|2|2|0 0 0 0 0 0|M 12 99 L 44 70 M 84 99 L 52 70",
                    "-1|0|2|0 0 0 0 0 0|M 18 99 L 44 70 M 78 99 L 52 70",
                    "-1|1|2|0 0 0 0 0 0|M 24 99 L 44 70 M 72 99 L 52 70",
                    "-1|2|2|0 0 0 0 0 0|M 30 99 L 44 70 M 66 99 L 52 70",
                    "-1|0|2|0 0 0 0 0 0|M 36 99 L 44 70 M 60 99 L 52 70",
                    "-1|1|2|0 0 0 0 0 0|M 42 99 L 44 70 M 54 99 L 52 70",
                    "-1|3|0.44|0 0 0 0 0 0|M 4 91 L 2 46 M 92 91 L 94 46",
                    "0|-1|1|0.56 0 0 6 4 62|M 3.5 46 C 3.5 49.31 2.83 52 2 52 C 1.17 52 0.5 49.31 0.5 46 C 0.5 42.69 1.17 40 2 40 C 2.83 40 3.5 42.69 3.5 46 Z M 92.5 46 C 92.5 49.31 93.17 52 94 52 C 94.83 52 95.5 49.31 95.5 46 C 95.5 42.69 94.83 40 94 40 C 93.17 40 92.5 42.69 92.5 46 Z",
                    "-1|3|0.44|0 0 0 0 0 0|M 9 91 L 7 55 M 87 91 L 89 55",
                    "1|-1|1|0.56 0 0 7 9 62|M 8.5 55 C 8.5 58.31 7.83 61 7 61 C 6.17 61 5.5 58.31 5.5 55 C 5.5 51.69 6.17 49 7 49 C 7.83 49 8.5 51.69 8.5 55 Z M 87.5 55 C 87.5 58.31 88.17 61 89 61 C 89.83 61 90.5 58.31 90.5 55 C 90.5 51.69 89.83 49 89 49 C 88.17 49 87.5 51.69 87.5 55 Z",
                    "-1|3|0.44|0 0 0 0 0 0|M 14 91 L 12 64 M 82 91 L 84 64",
                    "2|-1|1|0.56 0 0 8 14 62|M 13.5 64 C 13.5 67.31 12.83 70 12 70 C 11.17 70 10.5 67.31 10.5 64 C 10.5 60.69 11.17 58 12 58 C 12.83 58 13.5 60.69 13.5 64 Z M 82.5 64 C 82.5 67.31 83.17 70 84 70 C 84.83 70 85.5 67.31 85.5 64 C 85.5 60.69 84.83 58 84 58 C 83.17 58 82.5 60.69 82.5 64 Z"
                ]}}
        case "Sakura":
            return {id:nombre, particula:"M 12 21 C 5 15 1 9 4 5 C 6 2 10 1 12 6 C 14 1 18 2 20 5 C 23 9 19 15 12 21 Z M 12 13 L 12 19", vx:[-13, 19], vy:[10, 30], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"87425E F699AD F8C1CA C64E76 FFFBF2", opacidades:[73,83,96,98,165], capas:[
                    "-1|0|0.66|0 0 0 0 0 0|M 96 35 L 83 20 L 80 7 L 73 0 M 84 21 L 69 16 M 0 61 L 11 76 L 24 82 M 10 73 L 9 55",
                    "2|3|0.26|0 0 0 0 0 0|M 83 19 C 79.2 15.2 86.42 12.92 83 19 Z M 83 19 C 85.44 14.21 89.84 20.37 83 19 Z M 83 19 C 88.31 19.84 83.81 25.93 83 19 Z M 83 19 C 83.84 24.31 76.66 21.91 83 19 Z M 83 19 C 78.21 21.44 78.27 13.87 83 19 Z",
                    "2|3|0.26|0 0 0 0 0 0|M 70 16 C 66.2 12.2 73.42 9.92 70 16 Z M 70 16 C 72.44 11.21 76.84 17.37 70 16 Z M 70 16 C 75.31 16.84 70.81 22.93 70 16 Z M 70 16 C 70.84 21.31 63.66 18.91 70 16 Z M 70 16 C 65.21 18.44 65.27 10.87 70 16 Z",
                    "2|3|0.26|0 0 0 0 0 0|M 91 28 C 87.2 24.2 94.42 21.92 91 28 Z M 91 28 C 93.44 23.21 97.84 29.37 91 28 Z M 91 28 C 96.31 28.84 91.81 34.93 91 28 Z M 91 28 C 91.84 33.31 84.66 30.91 91 28 Z M 91 28 C 86.21 30.44 86.27 22.87 91 28 Z",
                    "2|3|0.26|0 0 0 0 0 0|M 10 70 C 6.2 66.2 13.42 63.92 10 70 Z M 10 70 C 12.44 65.21 16.84 71.37 10 70 Z M 10 70 C 15.31 70.84 10.81 76.93 10 70 Z M 10 70 C 10.84 75.31 3.66 72.91 10 70 Z M 10 70 C 5.21 72.44 5.27 64.87 10 70 Z",
                    "2|3|0.26|0 0 0 0 0 0|M 21 82 C 17.2 78.2 24.42 75.92 21 82 Z M 21 82 C 23.44 77.21 27.84 83.37 21 82 Z M 21 82 C 26.31 82.84 21.81 88.93 21 82 Z M 21 82 C 21.84 87.31 14.66 84.91 21 82 Z M 21 82 C 16.21 84.44 16.27 76.87 21 82 Z",
                    "1|3|0.31|1 5 14 6 4 9|M 5.5 6.4 C 0.9 8.37 1.13 11.96 2.5 11.6 C 3.73 13.46 5.73 10 5.5 6.4 Z",
                    "1|3|0.31|1 5 14 6.6 16 50|M 17.5 47.4 C 12.9 49.37 13.13 52.96 14.5 52.6 C 15.73 54.46 17.73 51 17.5 47.4 Z",
                    "1|3|0.31|1 5 14 7.2 28 18|M 29.5 15.4 C 24.9 17.37 25.13 20.96 26.5 20.6 C 27.73 22.46 29.73 19 29.5 15.4 Z",
                    "1|3|0.31|1 5 14 7.8 40 59|M 41.5 56.4 C 36.9 58.37 37.13 61.96 38.5 61.6 C 39.73 63.46 41.73 60 41.5 56.4 Z",
                    "1|3|0.31|1 5 14 8.4 52 27|M 53.5 24.4 C 48.9 26.37 49.13 29.96 50.5 29.6 C 51.73 31.46 53.73 28 53.5 24.4 Z",
                    "1|3|0.31|1 5 14 9 64 68|M 65.5 65.4 C 60.9 67.37 61.13 70.96 62.5 70.6 C 63.73 72.46 65.73 69 65.5 65.4 Z",
                    "1|3|0.31|1 5 14 9.6 76 36|M 77.5 33.4 C 72.9 35.37 73.13 38.96 74.5 38.6 C 75.73 40.46 77.73 37 77.5 33.4 Z",
                    "1|3|0.31|1 5 14 10.2 88 77|M 89.5 74.4 C 84.9 76.37 85.13 79.96 86.5 79.6 C 87.73 81.46 89.73 78 89.5 74.4 Z"
                ]}}
        case "Rosa":
            return {id:nombre, particula:"M 15 12 C 13 7 7 9 8 14 C 10 21 22 17 20 9 C 17 0 4 1 2 11 C 0 22 13 25 21 19", vx:[-7, 12], vy:[6, 24], spin:0.023, sway:1.2,
                escena:{nombre:nombre, paleta:"D5A9B8 E5A9B8 F7C4CB 9F617C 8C4664", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 83 C 10 64 14 80 27 63",
                    "1|3|0.36|0 0 0 0 0 0|M 8.10 76.00 C 8.10 77.99 7.16 79.60 6.00 79.60 C 4.84 79.60 3.90 77.99 3.90 76.00 C 3.90 74.01 4.84 72.40 6.00 72.40 C 7.16 72.40 8.10 74.01 8.10 76.00 Z",
                    "2|3|0.36|0 0 0 0 0 0|M 15.45 74.00 C 15.45 75.99 14.35 77.60 13.00 77.60 C 11.65 77.60 10.55 75.99 10.55 74.00 C 10.55 72.01 11.65 70.40 13.00 70.40 C 14.35 70.40 15.45 72.01 15.45 74.00 Z",
                    "1|3|0.36|0 0 0 0 0 0|M 22.80 72.00 C 22.80 73.99 21.55 75.60 20.00 75.60 C 18.45 75.60 17.20 73.99 17.20 72.00 C 17.20 70.01 18.45 68.40 20.00 68.40 C 21.55 68.40 22.80 70.01 22.80 72.00 Z",
                    "-1|2|1|0 0 0 0 0 0|M 96 24 C 86 5 82 21 69 4",
                    "1|3|0.36|0 0 0 0 0 0|M 92.10 17.00 C 92.10 18.99 91.16 20.60 90.00 20.60 C 88.84 20.60 87.90 18.99 87.90 17.00 C 87.90 15.01 88.84 13.40 90.00 13.40 C 91.16 13.40 92.10 15.01 92.10 17.00 Z",
                    "2|3|0.36|0 0 0 0 0 0|M 85.45 15.00 C 85.45 16.99 84.35 18.60 83.00 18.60 C 81.65 18.60 80.55 16.99 80.55 15.00 C 80.55 13.01 81.65 11.40 83.00 11.40 C 84.35 11.40 85.45 13.01 85.45 15.00 Z",
                    "1|3|0.36|0 0 0 0 0 0|M 78.80 13.00 C 78.80 14.99 77.55 16.60 76.00 16.60 C 74.45 16.60 73.20 14.99 73.20 13.00 C 73.20 11.01 74.45 9.40 76.00 9.40 C 77.55 9.40 78.80 11.01 78.80 13.00 Z",
                    "-1|4|0.44|2.47 0.6 0 6.43 48 48|M 15.69 13.00 C 15.23 11.85 13.85 12.31 14.08 13.46 C 14.54 15.07 17.30 14.15 16.84 12.31 C 16.15 10.24 13.16 10.47 12.70 12.77 C 12.24 15.30 15.23 15.99 17.07 14.61",
                    "-1|2|0.44|0 0 0 0 0 0|M 81.90 82.00 C 81.30 80.50 79.50 81.10 79.80 82.60 C 80.40 84.70 84.00 83.50 83.40 81.10 C 82.50 78.40 78.60 78.70 78.00 81.70 C 77.40 85.00 81.30 85.90 83.70 84.10"
                ]}}
        case "Chicle":
            return {id:nombre, particula:"M 10 3 C 24 -1 27 21 13 22 C 0 24 -2 6 10 3 Z M 8 7 C 5 8 5 12 8 12 C 12 12 12 6 8 7 Z", vx:[-12, 12], vy:[-34, -12], spin:0.013, sway:3.8,
                escena:{nombre:nombre, paleta:"F15C99 9960BE 56A8B4 D24C94 FFFDFE", opacidades:[53,58,68,85,168], capas:[
                    "0|3|0.43|0.4 -2 0 6 4 14|M 6 14 C 6 15.88 5.1 17.4 4 17.4 C 2.9 17.4 2 15.88 2 14 C 2 12.12 2.9 10.6 4 10.6 C 5.1 10.6 6 12.12 6 14 Z|1",
                    "-1|4|0.59|0.4 -2 0 6 4 14|M 2.57 13.78 C 2.59 13.21 2.73 12.66 2.96 12.25 C 3.19 11.83 3.5 11.57 3.82 11.5",
                    "1|3|0.43|0.4 -2 0 7 12 33|M 15 33 C 15 35.82 13.66 38.1 12 38.1 C 10.34 38.1 9 35.82 9 33 C 9 30.18 10.34 27.9 12 27.9 C 13.66 27.9 15 30.18 15 33 Z|1",
                    "-1|4|0.59|0.4 -2 0 7 12 33|M 9.85 32.67 C 9.89 31.81 10.1 31 10.45 30.37 C 10.79 29.75 11.25 29.35 11.74 29.25",
                    "2|3|0.43|0.4 -2 0 8 19 52|M 23 52 C 23 55.76 21.21 58.8 19 58.8 C 16.79 58.8 15 55.76 15 52 C 15 48.24 16.79 45.2 19 45.2 C 21.21 45.2 23 48.24 23 52 Z|1",
                    "-1|4|0.59|0.4 -2 0 8 19 52|M 16.13 51.56 C 16.19 50.41 16.47 49.33 16.93 48.5 C 17.39 47.67 17.99 47.14 18.65 47",
                    "0|3|0.43|0.4 -2 0 9 28 71|M 33 71 C 33 75.69 30.76 79.5 28 79.5 C 25.24 79.5 23 75.69 23 71 C 23 66.31 25.24 62.5 28 62.5 C 30.76 62.5 33 66.31 33 71 Z|1",
                    "-1|4|0.59|0.4 -2 0 9 28 71|M 24.41 70.45 C 24.49 69.01 24.84 67.66 25.41 66.62 C 25.98 65.59 26.74 64.92 27.56 64.75",
                    "1|3|0.43|0.4 -2 0 10 68 18|M 70 18 C 70 19.88 69.1 21.4 68 21.4 C 66.9 21.4 66 19.88 66 18 C 66 16.12 66.9 14.6 68 14.6 C 69.1 14.6 70 16.12 70 18 Z|1",
                    "-1|4|0.59|0.4 -2 0 10 68 18|M 66.57 17.78 C 66.59 17.21 66.73 16.66 66.96 16.25 C 67.19 15.83 67.5 15.57 67.82 15.5",
                    "2|3|0.43|0.4 -2 0 11 83 37|M 86 37 C 86 39.82 84.66 42.1 83 42.1 C 81.34 42.1 80 39.82 80 37 C 80 34.18 81.34 31.9 83 31.9 C 84.66 31.9 86 34.18 86 37 Z|1",
                    "-1|4|0.59|0.4 -2 0 11 83 37|M 80.85 36.67 C 80.89 35.81 81.1 35 81.45 34.37 C 81.79 33.75 82.25 33.35 82.74 33.25",
                    "0|3|0.43|0.4 -2 0 12 90 56|M 94 56 C 94 59.76 92.21 62.8 90 62.8 C 87.79 62.8 86 59.76 86 56 C 86 52.24 87.79 49.2 90 49.2 C 92.21 49.2 94 52.24 94 56 Z|1",
                    "-1|4|0.59|0.4 -2 0 12 90 56|M 87.13 55.56 C 87.19 54.41 87.47 53.33 87.93 52.5 C 88.39 51.67 88.99 51.14 89.65 51",
                    "1|3|0.43|0.4 -2 0 13 93 75|M 98 75 C 98 79.69 95.76 83.5 93 83.5 C 90.24 83.5 88 79.69 88 75 C 88 70.31 90.24 66.5 93 66.5 C 95.76 66.5 98 70.31 98 75 Z|1",
                    "-1|4|0.59|0.4 -2 0 13 93 75|M 89.41 74.45 C 89.49 73.01 89.84 71.66 90.41 70.62 C 90.98 69.59 91.74 68.92 92.56 68.75"
                ]}}
        case "Noche":
            return {id:nombre, particula:"M 13 2 C 5 11 10 21 21 18 C 9 31 -8 13 13 2 Z M 18 4 L 18 11 M 15 8 L 22 8", vx:[-11, 11], vy:[-9, 9], spin:0.013, sway:3.1,
                escena:{nombre:nombre, paleta:"223160 346398 5187AC 84ACD8 FCD683", opacidades:[95,108,124,145,166], capas:[
                    "-1|3|0.3|0 0 0 0 0 0|M 3 32 L 8 16 L 16 28 L 24 21 L 29 34",
                    "4|-1|1|0 0 0 0 0 0|M 3.6 32 C 3.6 32.33 3.33 32.6 3 32.6 C 2.67 32.6 2.4 32.33 2.4 32 C 2.4 31.67 2.67 31.4 3 31.4 C 3.33 31.4 3.6 31.67 3.6 32 Z",
                    "4|-1|1|0 0 0 0 0 0|M 8.6 16 C 8.6 16.33 8.33 16.6 8 16.6 C 7.67 16.6 7.4 16.33 7.4 16 C 7.4 15.67 7.67 15.4 8 15.4 C 8.33 15.4 8.6 15.67 8.6 16 Z",
                    "4|-1|1|0 0 0 0 0 0|M 16.6 28 C 16.6 28.33 16.33 28.6 16 28.6 C 15.67 28.6 15.4 28.33 15.4 28 C 15.4 27.67 15.67 27.4 16 27.4 C 16.33 27.4 16.6 27.67 16.6 28 Z",
                    "4|-1|1|0 0 0 0 0 0|M 24.6 21 C 24.6 21.33 24.33 21.6 24 21.6 C 23.67 21.6 23.4 21.33 23.4 21 C 23.4 20.67 23.67 20.4 24 20.4 C 24.33 20.4 24.6 20.67 24.6 21 Z",
                    "4|-1|1|0 0 0 0 0 0|M 29.6 34 C 29.6 34.33 29.33 34.6 29 34.6 C 28.67 34.6 28.4 34.33 28.4 34 C 28.4 33.67 28.67 33.4 29 33.4 C 29.33 33.4 29.6 33.67 29.6 34 Z",
                    "-1|3|0.3|0 0 0 0 0 0|M 93 63 L 88 79 L 80 67 L 72 74 L 67 61",
                    "4|-1|1|0 0 0 0 0 0|M 93.6 63 C 93.6 63.33 93.33 63.6 93 63.6 C 92.67 63.6 92.4 63.33 92.4 63 C 92.4 62.67 92.67 62.4 93 62.4 C 93.33 62.4 93.6 62.67 93.6 63 Z",
                    "4|-1|1|0 0 0 0 0 0|M 88.6 79 C 88.6 79.33 88.33 79.6 88 79.6 C 87.67 79.6 87.4 79.33 87.4 79 C 87.4 78.67 87.67 78.4 88 78.4 C 88.33 78.4 88.6 78.67 88.6 79 Z",
                    "4|-1|1|0 0 0 0 0 0|M 80.6 67 C 80.6 67.33 80.33 67.6 80 67.6 C 79.67 67.6 79.4 67.33 79.4 67 C 79.4 66.67 79.67 66.4 80 66.4 C 80.33 66.4 80.6 66.67 80.6 67 Z",
                    "4|-1|1|0 0 0 0 0 0|M 72.6 74 C 72.6 74.33 72.33 74.6 72 74.6 C 71.67 74.6 71.4 74.33 71.4 74 C 71.4 73.67 71.67 73.4 72 73.4 C 72.33 73.4 72.6 73.67 72.6 74 Z",
                    "4|-1|1|0 0 0 0 0 0|M 67.6 61 C 67.6 61.33 67.33 61.6 67 61.6 C 66.67 61.6 66.4 61.33 66.4 61 C 66.4 60.67 66.67 60.4 67 60.4 C 67.33 60.4 67.6 60.67 67.6 61 Z",
                    "4|-1|1|0 0 0 3.8 6 23 0.23 0.23|M 6 21.7 C 6.16 22.7 6.23 22.84 7.07 23 C 6.23 23.16 6.16 23.3 6 24.3 C 5.84 23.3 5.77 23.16 4.93 23 C 5.77 22.84 5.84 22.7 6 21.7 Z",
                    "4|-1|1|0 0 0 4.43 27 14 0.23 0.23|M 27 12.5 C 27.18 13.65 27.27 13.82 28.23 14 C 27.27 14.18 27.18 14.35 27 15.5 C 26.82 14.35 26.73 14.18 25.77 14 C 26.73 13.82 26.82 13.65 27 12.5 Z",
                    "4|-1|1|0 0 0 5.06 69 32 0.23 0.23|M 69 30.9 C 69.13 31.75 69.2 31.87 69.9 32 C 69.2 32.13 69.13 32.25 69 33.1 C 68.87 32.25 68.8 32.13 68.1 32 C 68.8 31.87 68.87 31.75 69 30.9 Z",
                    "4|-1|1|0 0 0 5.69 92 8 0.23 0.23|M 92 6.4 C 92.19 7.63 92.29 7.81 93.31 8 C 92.29 8.19 92.19 8.37 92 9.6 C 91.81 8.37 91.71 8.19 90.69 8 C 91.71 7.81 91.81 7.63 92 6.4 Z",
                    "4|-1|1|0 0 0 6.32 82 21 0.23 0.23|M 82 20.25 C 82.09 20.83 82.14 20.91 82.61 21 C 82.14 21.09 82.09 21.17 82 21.75 C 81.91 21.17 81.86 21.09 81.39 21 C 81.86 20.91 81.91 20.83 82 20.25 Z",
                    "-1|1|1.2|0 0 0 0 0 0|M 0 57 C 16 50 17 94 43 98 M 12 74 L 22 71"
                ]}}
        case "Ceniza":
            return {id:nombre, particula:"M 3 6 L 13 3 L 20 8 L 17 17 L 8 22 L 1 15 Z M 4 14 L 12 8 L 18 13 M 12 8 L 13 4", vx:[-20, 14], vy:[-49, -18], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"3E3F45 6B696D 846050 9D9D9D BB9D6F", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 73.00 L 4.00 82.63 L 11.00 84.41 L 18.00 83.00 L 25.00 83.84 L 32.00 84.31 L 39.00 85.89 L 46.00 84.97 L 53.00 84.00 L 60.00 83.30 L 67.00 85.20 L 74.00 83.75 L 81.00 84.26 L 88.00 84.04 L 95.00 84.10 L 102.00 71.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 73.00 L 4.00 82.63 L 11.00 84.41 L 18.00 83.00 L 25.00 83.84 L 32.00 84.31 L 39.00 85.89 L 46.00 84.97 L 53.00 84.00 L 60.00 83.30 L 67.00 85.20 L 74.00 83.75 L 81.00 84.26 L 88.00 84.04 L 95.00 84.10 L 102.00 71.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 82.00 L 4.00 78.78 L 11.00 82.51 L 18.00 89.56 L 25.00 87.76 L 32.00 89.70 L 39.00 91.42 L 46.00 92.39 L 53.00 92.74 L 60.00 92.43 L 67.00 88.40 L 74.00 89.75 L 81.00 83.41 L 88.00 90.83 L 95.00 83.29 L 102.00 82.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 82.00 L 4.00 78.78 L 11.00 82.51 L 18.00 89.56 L 25.00 87.76 L 32.00 89.70 L 39.00 91.42 L 46.00 92.39 L 53.00 92.74 L 60.00 92.43 L 67.00 88.40 L 74.00 89.75 L 81.00 83.41 L 88.00 90.83 L 95.00 83.29 L 102.00 82.00",
                    "2|3|0.42|0 0 0 0 0 0|M 2.28 96.00 L 7.00 82.00 L 11.72 93.00 L 8.00 97.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 7 82 L 8 97",
                    "2|3|0.42|0 0 0 0 0 0|M 11.69 85.00 L 15.00 71.00 L 18.31 82.00 L 16.00 86.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 15 71 L 16 86",
                    "2|3|0.42|0 0 0 0 0 0|M 78.67 86.00 L 83.00 72.00 L 87.33 83.00 L 84.00 87.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 83 72 L 84 87",
                    "2|3|0.42|0 0 0 0 0 0|M 87.92 85.00 L 91.00 71.00 L 94.08 82.00 L 92.00 86.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 91 71 L 92 86",
                    "-1|4|0.44|2.48 0.6 0 5.52 48 48|M 12.93 11.62 L 15.23 10.93 L 16.84 12.08 L 16.15 14.15 L 14.08 15.30 L 12.47 13.69 Z M 13.16 13.46 L 15.00 12.08 L 16.38 13.23 M 15.00 12.08 L 15.23 11.16",
                    "-1|2|0.44|0 0 0 0 0 0|M 78.30 80.20 L 81.30 79.30 L 83.40 80.80 L 82.50 83.50 L 79.80 85.00 L 77.70 82.90 Z M 78.60 82.60 L 81.00 80.80 L 82.80 82.30 M 81.00 80.80 L 81.30 79.60"
                ]}}
        case "Sangre":
            return {id:nombre, particula:"M 12 1 L 22 16 L 12 23 L 2 16 Z M 12 1 L 15 15 L 12 23 L 8 15 Z M 2 16 L 22 16", vx:[-8, 14], vy:[1, 13], spin:0.037, sway:1.1,
                escena:{nombre:nombre, paleta:"630B2D 890A32 A30D31 ED3754 FFA68A", opacidades:[44,71,79,107,130], capas:[
                    "-1|1|1.6|0 0 0 2.1 48 68 0 0.07|M -3 78 L 7 78 L 12 69 L 16 90 L 22 52 L 27 78 L 70 78 L 75 60 L 79 87 L 85 49 L 89 78 L 99 78",
                    "-1|2|1.6|0 0 0 2.1 48 68 0 0.07|M -3 75 L 7 75 L 12 66 L 16 87 L 22 49 L 27 75 L 70 75 L 75 57 L 79 84 L 85 46 L 89 75 L 99 75",
                    "-1|3|0.4|0 0 0 2.1 48 68 0 0.07|M -3 72 L 7 72 L 12 63 L 16 84 L 22 46 L 27 72 L 70 72 L 75 54 L 79 81 L 85 43 L 89 72 L 99 72",
                    "2|3|0.38|0 2 0 8 6 18|M 6 11 C 4 16 1 23 6 23 C 11 23 8 17 6 11 Z|1",
                    "2|3|0.38|0 2 0 8 14 26|M 14 19 C 12 24 9 31 14 31 C 19 31 16 25 14 19 Z|1",
                    "2|3|0.38|0 2 0 8 82 25|M 82 18 C 80 23 77 30 82 30 C 87 30 84 24 82 18 Z|1",
                    "2|3|0.38|0 2 0 9 91 34|M 91 27 C 89 32 86 39 91 39 C 96 39 93 33 91 27 Z|1"
                ]}}
        case "Rojo":
            return {id:nombre, particula:"M 22 2 L 19 9 L 12 12 L 2 21 L 8 11 L 14 7 Z M 5 22 L 12 16", vx:[-16, 18], vy:[-53, -22], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"701838 922441 DA3034 FF8032 FFECA4", opacidades:[56,65,66,100,147], capas:[
                    "-1|0|0.38|1 0 3 9 48 48|M 29.5 94.77 C 18.65 85.62 11.71 69.09 11.05 50.83 C 10.39 32.57 16.12 15.06 26.25 4.31 C 36.39 -6.43 49.56 -8.97 61.26 -2.41 C 72.96 4.14 81.59 18.89 84.19 36.77 C 86.8 54.66 83.02 73.25 74.16 86.18",
                    "-1|1|0.38|1 0 3 10 48 48|M 28 99.1 C 16.27 89.11 8.76 71.04 8.05 51.09 C 7.35 31.14 13.53 12.01 24.49 0.27 C 35.45 -11.48 49.69 -14.24 62.33 -7.08 C 74.98 0.08 84.31 16.19 87.13 35.73 C 89.94 55.28 85.86 75.59 76.28 89.72",
                    "-1|2|0.38|1 0 3 11 48 48|M 26.5 103.43 C 13.89 92.59 5.82 72.99 5.06 51.35 C 4.3 29.71 10.95 8.96 22.73 -3.78 C 34.51 -16.52 49.82 -19.52 63.41 -11.75 C 77 -3.98 87.03 13.5 90.06 34.69 C 93.09 55.89 88.7 77.93 78.41 93.25",
                    "-1|3|0.38|1 0 3 12 48 48|M 25 107.76 C 11.51 96.07 2.88 74.94 2.06 51.61 C 1.25 28.28 8.36 5.91 20.96 -7.82 C 33.56 -21.56 49.94 -24.79 64.48 -16.42 C 79.03 -8.04 89.76 10.8 92.99 33.65 C 96.23 56.51 91.54 80.27 80.53 96.79",
                    "-1|3|0.52|0 0 0 0 0 0|M 9 83 L 16 76",
                    "4|-1|1|0 0 0 3.7 16 76 0.23 0.23|M 16 73.9 C 16.25 75.52 16.38 75.75 17.72 76 C 16.38 76.25 16.25 76.48 16 78.1 C 15.75 76.48 15.62 76.25 14.28 76 C 15.62 75.75 15.75 75.52 16 73.9 Z",
                    "-1|3|0.52|0 0 0 0 0 0|M 73 26 L 80 19",
                    "4|-1|1|0 0 0 3.7 80 19 0.23 0.23|M 80 16.9 C 80.25 18.52 80.38 18.75 81.72 19 C 80.38 19.25 80.25 19.48 80 21.1 C 79.75 19.48 79.62 19.25 78.28 19 C 79.62 18.75 79.75 18.52 80 16.9 Z"
                ]}}
        case "Magma":
            return {id:nombre, particula:"M 5 4 L 15 1 L 22 7 L 21 16 L 13 23 L 2 20 L 1 11 Z M 5 4 L 12 10 L 9 15 L 17 17 L 21 16", vx:[-20, 14], vy:[-49, -18], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"4E192A 72222A AD3024 F25822 FFB646", opacidades:[95,108,124,145,166], capas:[
                    "-1|1|3|0 0 0 0 0 0|M 0 64 L 9 73 L 18 70 L 21 82 L 32 88 L 34 96 M 21 82 L 14 88 L 13 96 M 9 73 L 7 80 L 0 84",
                    "-1|2|1.45|0 0 0 0 0 0|M 0 64 L 9 73 L 18 70 L 21 82 L 32 88 L 34 96 M 21 82 L 14 88 L 13 96 M 9 73 L 7 80 L 0 84",
                    "-1|3|0.41|0 0 0 0 0 0|M 0 64 L 9 73 L 18 70 L 21 82 L 32 88 L 34 96 M 21 82 L 14 88 L 13 96 M 9 73 L 7 80 L 0 84",
                    "-1|1|3|0 0 0 0 0 0|M 73 0 L 75 14 L 82 24 L 77 39 L 87 48 L 92 66 L 99 72 M 82 24 L 87 20 L 94 28 L 97 25 M 87 48 L 90 39 L 97 44",
                    "-1|2|1.45|0 0 0 0 0 0|M 73 0 L 75 14 L 82 24 L 77 39 L 87 48 L 92 66 L 99 72 M 82 24 L 87 20 L 94 28 L 97 25 M 87 48 L 90 39 L 97 44",
                    "-1|3|0.41|0 0 0 0 0 0|M 73 0 L 75 14 L 82 24 L 77 39 L 87 48 L 92 66 L 99 72 M 82 24 L 87 20 L 94 28 L 97 25 M 87 48 L 90 39 L 97 44",
                    "-1|1|3|0 0 0 0 0 0|M 44 97 L 56 83 L 70 81 L 74 74 L 83 78 L 91 72 L 98 77 M 70 81 L 78 94 L 87 97",
                    "-1|2|1.45|0 0 0 0 0 0|M 44 97 L 56 83 L 70 81 L 74 74 L 83 78 L 91 72 L 98 77 M 70 81 L 78 94 L 87 97",
                    "-1|3|0.41|0 0 0 0 0 0|M 44 97 L 56 83 L 70 81 L 74 74 L 83 78 L 91 72 L 98 77 M 70 81 L 78 94 L 87 97",
                    "4|-1|1|0 0 0 3.8 21 82 0.23 0.23|M 21 80.1 C 21.23 81.56 21.34 81.77 22.56 82 C 21.34 82.23 21.23 82.44 21 83.9 C 20.77 82.44 20.66 82.23 19.44 82 C 20.66 81.77 20.77 81.56 21 80.1 Z",
                    "4|-1|1|0 0 0 4.43 77 39 0.23 0.23|M 77 36.7 C 77.28 38.47 77.41 38.72 78.89 39 C 77.41 39.28 77.28 39.53 77 41.3 C 76.72 39.53 76.59 39.28 75.11 39 C 76.59 38.72 76.72 38.47 77 36.7 Z",
                    "4|-1|1|0 0 0 5.06 70 81 0.23 0.23|M 70 79.1 C 70.23 80.56 70.34 80.77 71.56 81 C 70.34 81.23 70.23 81.44 70 82.9 C 69.77 81.44 69.66 81.23 68.44 81 C 69.66 80.77 69.77 80.56 70 79.1 Z",
                    "4|-1|1|0 0 0 5.69 87 48 0.23 0.23|M 87 46.6 C 87.17 47.68 87.25 47.83 88.15 48 C 87.25 48.17 87.17 48.32 87 49.4 C 86.83 48.32 86.75 48.17 85.85 48 C 86.75 47.83 86.83 47.68 87 46.6 Z"
                ]}}
        case "Cobre":
            return {id:nombre, particula:"M 5 4 C 22 -2 28 16 14 22 C 0 26 -2 11 8 7 C 20 3 23 16 13 18 C 6 19 5 11 11 11", vx:[6, 28], vy:[-3, 10], spin:0.008, sway:0.7,
                escena:{nombre:nombre, paleta:"472E24 784E37 8E6445 884C2F BA9E74", capas:[
                    "-1|1|0.49|0 0 0 0 0 0|M 0 24 L 3 24 L 8 17 L 13 17",
                    "4|-1|1|0 0 0 0 0 0|M 13.47 17.00 C 13.47 17.47 13.26 17.86 13.00 17.86 C 12.74 17.86 12.53 17.47 12.53 17.00 C 12.53 16.53 12.74 16.14 13.00 16.14 C 13.26 16.14 13.47 16.53 13.47 17.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 5 24 L 6.30 24",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 29 L 6 29 L 11 22 L 16 22",
                    "4|-1|1|0 0 0 0 0 0|M 16.47 22.00 C 16.47 22.47 16.26 22.86 16.00 22.86 C 15.74 22.86 15.53 22.47 15.53 22.00 C 15.53 21.53 15.74 21.14 16.00 21.14 C 16.26 21.14 16.47 21.53 16.47 22.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 0 91 L 9 91 L 14 88 L 19 88",
                    "4|-1|1|0 0 0 0 0 0|M 19.47 88.00 C 19.47 88.47 19.26 88.86 19.00 88.86 C 18.74 88.86 18.53 88.47 18.53 88.00 C 18.53 87.53 18.74 87.14 19.00 87.14 C 19.26 87.14 19.47 87.53 19.47 88.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 11 91 L 12.30 91",
                    "-1|1|0.49|0 0 0 0 0 0|M 0 79 L 12 79 L 17 74 L 22 74",
                    "4|-1|1|0 0 0 0 0 0|M 22.47 74.00 C 22.47 74.47 22.26 74.86 22.00 74.86 C 21.74 74.86 21.53 74.47 21.53 74.00 C 21.53 73.53 21.74 73.14 22.00 73.14 C 22.26 73.14 22.47 73.53 22.47 74.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 82 L 15 82 L 20 75 L 25 75",
                    "4|-1|1|0 0 0 0 0 0|M 25.47 75.00 C 25.47 75.47 25.26 75.86 25.00 75.86 C 24.74 75.86 24.53 75.47 24.53 75.00 C 24.53 74.53 24.74 74.14 25.00 74.14 C 25.26 74.14 25.47 74.53 25.47 75.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 17 82 L 18.30 82",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 16 L 93 16 L 88 9 L 83 9",
                    "4|-1|1|0 0 0 0 0 0|M 83.47 9.00 C 83.47 9.47 83.26 9.86 83.00 9.86 C 82.74 9.86 82.53 9.47 82.53 9.00 C 82.53 8.53 82.74 8.14 83.00 8.14 C 83.26 8.14 83.47 8.53 83.47 9.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 91 16 L 89.70 16",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 24 L 90 24 L 85 21 L 80 21",
                    "4|-1|1|0 0 0 0 0 0|M 80.47 21.00 C 80.47 21.47 80.26 21.86 80.00 21.86 C 79.74 21.86 79.53 21.47 79.53 21.00 C 79.53 20.53 79.74 20.14 80.00 20.14 C 80.26 20.14 80.47 20.53 80.47 21.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 96 89 L 87 89 L 82 84 L 77 84",
                    "4|-1|1|0 0 0 0 0 0|M 77.47 84.00 C 77.47 84.47 77.26 84.86 77.00 84.86 C 76.74 84.86 76.53 84.47 76.53 84.00 C 76.53 83.53 76.74 83.14 77.00 83.14 C 77.26 83.14 77.47 83.53 77.47 84.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 85 89 L 83.70 89",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 87 L 84 87 L 79 80 L 74 80",
                    "4|-1|1|0 0 0 0 0 0|M 74.47 80.00 C 74.47 80.47 74.26 80.86 74.00 80.86 C 73.74 80.86 73.53 80.47 73.53 80.00 C 73.53 79.53 73.74 79.14 74.00 79.14 C 74.26 79.14 74.47 79.53 74.47 80.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 86 L 81 86 L 76 83 L 71 83",
                    "4|-1|1|0 0 0 0 0 0|M 71.47 83.00 C 71.47 83.47 71.26 83.86 71.00 83.86 C 70.74 83.86 70.53 83.47 70.53 83.00 C 70.53 82.53 70.74 82.14 71.00 82.14 C 71.26 82.14 71.47 82.53 71.47 83.00 Z",
                    "-1|4|0.68|1.49 0.6 0 7.71 48 48|M 79 86 L 77.70 86",
                    "-1|4|0.44|1.49 0.6 0 7.71 48 48|M 83.39 11.16 C 87.30 9.78 88.68 13.92 85.46 15.30 C 82.24 16.22 81.78 12.77 84.08 11.85 C 86.84 10.93 87.53 13.92 85.23 14.38 C 83.62 14.61 83.39 12.77 84.77 12.77",
                    "-1|2|0.44|0 0 0 0 0 0|M 8.90 79.60 C 14.00 77.80 15.80 83.20 11.60 85.00 C 7.40 86.20 6.80 81.70 9.80 80.50 C 13.40 79.30 14.30 83.20 11.30 83.80 C 9.20 84.10 8.90 81.70 10.70 81.70"
                ]}}
        case "Cafe":
            return {id:nombre, particula:"M 5 8 C 10 0 21 0 22 8 C 24 17 13 25 6 21 C 1 19 1 14 5 8 Z M 5 20 C 5 9 17 15 20 4", vx:[-16, 16], vy:[13, 33], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"412E22 705034 836648 998260 B39D7E", capas:[
                    "-1|2|1|0 0 0 0 0 0|M 0 94 C 10 75 14 91 27 74",
                    "1|3|0.32|0 0 0 0 0 0|M 6 87 C 9 75 16 80 14 75 C 14 83 10 87 6 87 Z",
                    "2|3|0.32|3.19 0.6 0 8.14 48 48|M 13 85 C 16 73 23 78 21 73 C 21 81 17 85 13 85 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 20 83 C 23 71 30 76 28 71 C 28 79 24 83 20 83 Z",
                    "-1|2|1|0 0 0 0 0 0|M 96 27 C 86 8 82 24 69 7",
                    "1|3|0.32|0 0 0 0 0 0|M 90 20 C 87 8 80 13 82 8 C 82 16 86 20 90 20 Z",
                    "2|3|0.32|3.19 0.6 0 8.14 48 48|M 83 18 C 80 6 73 11 75 6 C 75 14 79 18 83 18 Z",
                    "1|3|0.32|0 0 0 0 0 0|M 76 16 C 73 4 66 9 68 4 C 68 12 72 16 76 16 Z",
                    "-1|4|0.44|3.19 0.6 0 8.14 48 48|M 83.39 12.08 C 84.54 10.24 87.07 10.24 87.30 12.08 C 87.76 14.15 85.23 15.99 83.62 15.07 C 82.47 14.61 82.47 13.46 83.39 12.08 Z M 83.39 14.84 C 83.39 12.31 86.15 13.69 86.84 11.16",
                    "-1|2|0.44|0 0 0 0 0 0|M 8.90 80.80 C 10.40 78.40 13.70 78.40 14.00 80.80 C 14.60 83.50 11.30 85.90 9.20 84.70 C 7.70 84.10 7.70 82.60 8.90 80.80 Z M 8.90 84.40 C 8.90 81.10 12.50 82.90 13.40 79.60"
                ]}}
        case "Bosque":
            return {id:nombre, particula:"M 12 1 C 20 6 23 13 18 20 C 14 25 7 22 5 18 C 1 11 6 3 12 1 Z M 6 9 L 12 12 L 18 8 M 5 15 L 12 18 L 20 13", vx:[3, 20], vy:[12, 36], spin:0.03, sway:1.5,
                escena:{nombre:nombre, paleta:"2C3324 46583B 6B6C4D 5C792E ADA080", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 70.00 L 4.00 72.78 L 11.00 84.41 L 18.00 85.22 L 25.00 82.17 L 32.00 80.93 L 39.00 86.36 L 46.00 87.19 L 53.00 83.58 L 60.00 82.26 L 67.00 82.75 L 74.00 82.80 L 81.00 83.02 L 88.00 69.76 L 95.00 73.39 L 102.00 74.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 70.00 L 4.00 72.78 L 11.00 84.41 L 18.00 85.22 L 25.00 82.17 L 32.00 80.93 L 39.00 86.36 L 46.00 87.19 L 53.00 83.58 L 60.00 82.26 L 67.00 82.75 L 74.00 82.80 L 81.00 83.02 L 88.00 69.76 L 95.00 73.39 L 102.00 74.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 73.00 L 4.00 72.51 L 11.00 86.10 L 18.00 82.89 L 25.00 83.60 L 32.00 87.86 L 39.00 90.01 L 46.00 90.77 L 53.00 91.89 L 60.00 87.48 L 67.00 88.05 L 74.00 90.69 L 81.00 86.53 L 88.00 83.69 L 95.00 82.31 L 102.00 71.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 73.00 L 4.00 72.51 L 11.00 86.10 L 18.00 82.89 L 25.00 83.60 L 32.00 87.86 L 39.00 90.01 L 46.00 90.77 L 53.00 91.89 L 60.00 87.48 L 67.00 88.05 L 74.00 90.69 L 81.00 86.53 L 88.00 83.69 L 95.00 82.31 L 102.00 71.00",
                    "-1|4|0.44|3.62 0.6 0 6.59 48 48|M 91.00 10.47 C 92.84 11.62 93.53 13.23 92.38 14.84 C 91.46 15.99 89.85 15.30 89.39 14.38 C 88.47 12.77 89.62 10.93 91.00 10.47 Z M 89.62 12.31 L 91.00 13.00 L 92.38 12.08 M 89.39 13.69 L 91.00 14.38 L 92.84 13.23",
                    "-1|2|0.44|0 0 0 0 0 0|M 5.00 78.70 C 7.40 80.20 8.30 82.30 6.80 84.40 C 5.60 85.90 3.50 85.00 2.90 83.80 C 1.70 81.70 3.20 79.30 5.00 78.70 Z M 3.20 81.10 L 5.00 82.00 L 6.80 80.80 M 2.90 82.90 L 5.00 83.80 L 7.40 82.30"
                ]}}
        case "Dorado":
            return {id:nombre, particula:"M 12 2 L 15 6 L 20 4 L 19 10 L 23 12 L 18 15 L 20 20 L 14 19 L 12 23 L 9 18 L 4 20 L 6 14 L 1 12 L 6 9 L 5 4 L 10 6 Z M 9 12 L 12 8 L 16 12 L 12 16 Z", vx:[-5, 11], vy:[-11, 5], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"614223 A36623 A7833F F3BB57 FFF5BA", opacidades:[75,70,78,105,143], capas:[
                    "-1|0|0.48|0 0 0 0 0 0|M 0.35 25.01 C 3.84 25.28 7.01 29.53 8.72 36.22 C 10.43 42.92 10.43 51.08 8.72 57.78 C 7.01 64.47 3.84 68.72 0.35 68.99 M 95.65 25.01 C 92.16 25.28 88.99 29.53 87.28 36.22 C 85.57 42.92 85.57 51.08 87.28 57.78 C 88.99 64.47 92.16 68.72 95.65 68.99",
                    "-1|1|0.48|0 0 0 0 0 0|M 0.45 19.02 C 4.99 19.36 9.11 24.76 11.33 33.28 C 13.56 41.8 13.56 52.2 11.33 60.72 C 9.11 69.24 4.99 74.64 0.45 74.98 M 95.55 19.02 C 91.01 19.36 86.89 24.76 84.67 33.28 C 82.44 41.8 82.44 52.2 84.67 60.72 C 86.89 69.24 91.01 74.64 95.55 74.98",
                    "-1|2|0.48|0 0 0 0 0 0|M 0.56 13.02 C 6.14 13.43 11.21 20 13.95 30.34 C 16.68 40.69 16.68 53.31 13.95 63.66 C 11.21 74 6.14 80.57 0.56 80.98 M 95.44 13.02 C 89.86 13.43 84.79 20 82.05 30.34 C 79.32 40.69 79.32 53.31 82.05 63.66 C 84.79 74 89.86 80.57 95.44 80.98",
                    "-1|0|0.48|0 0 0 0 0 0|M 0.66 7.02 C 7.29 7.51 13.32 15.24 16.56 27.4 C 19.81 39.57 19.81 54.43 16.56 66.6 C 13.32 78.76 7.29 86.49 0.66 86.98 M 95.34 7.02 C 88.71 7.51 82.68 15.24 79.44 27.4 C 76.19 39.57 76.19 54.43 79.44 66.6 C 82.68 78.76 88.71 86.49 95.34 86.98",
                    "-1|3|0.53|0 0 0 0 0 0|M 11 15 L 14 18 M 85 15 L 82 18",
                    "-1|3|0.53|0 0 0 0 0 0|M 12 30 L 15 33 M 84 30 L 81 33",
                    "-1|3|0.53|0 0 0 0 0 0|M 11 45 L 14 48 M 85 45 L 82 48",
                    "-1|3|0.53|0 0 0 0 0 0|M 12 60 L 15 63 M 84 60 L 81 63",
                    "-1|3|0.53|0 0 0 0 0 0|M 11 75 L 14 78 M 85 75 L 82 78",
                    "4|-1|1|0 0 0 3.8 10 46 0.23 0.23|M 10 43 C 10.36 45.31 10.54 45.64 12.46 46 C 10.54 46.36 10.36 46.69 10 49 C 9.64 46.69 9.46 46.36 7.54 46 C 9.46 45.64 9.64 45.31 10 43 Z",
                    "4|-1|1|0 0 0 4.43 84 71 0.23 0.23|M 84 68.8 C 84.26 70.49 84.4 70.74 85.8 71 C 84.4 71.26 84.26 71.51 84 73.2 C 83.74 71.51 83.6 71.26 82.2 71 C 83.6 70.74 83.74 70.49 84 68.8 Z",
                    "4|-1|1|0 0 0 5.06 74 17 0.23 0.23|M 74 15.2 C 74.22 16.59 74.32 16.78 75.48 17 C 74.32 17.22 74.22 17.41 74 18.8 C 73.78 17.41 73.68 17.22 72.52 17 C 73.68 16.78 73.78 16.59 74 15.2 Z",
                    "4|-1|1|0 0 0 5.69 24 80 0.23 0.23|M 24 78 C 24.24 79.54 24.36 79.76 25.64 80 C 24.36 80.24 24.24 80.46 24 82 C 23.76 80.46 23.64 80.24 22.36 80 C 23.64 79.76 23.76 79.54 24 78 Z"
                ]}}
        case "Veneno":
            return {id:nombre, particula:"M 4 20 L 20 20 L 13 15 L 13 6 L 17 6 L 17 3 L 7 3 L 7 6 L 11 6 L 11 15 Z M 8 17 L 16 17", vx:[-12, 12], vy:[-34, -12], spin:0.013, sway:3.8,
                escena:{nombre:nombre, paleta:"283720 516D2E 6F833C 789B03 A7B677", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -9 57 C 13 46.0 26 68.0 48 57 C 65 46.0 89 64.7 108 55 L 108 103 L -9 103 Z",
                    "-1|3|0.34|0 0 0 0 0 0|M -9 57 C 13 46.0 26 68.0 48 57 C 65 46.0 89 64.7 108 55",
                    "1|-1|1|2.09 0.6 0 6.96 48 48|M -9 77 C 13 68.4 28 85.6 48 77 C 65 68.4 89 83.0 108 75 L 108 103 L -9 103 Z",
                    "-1|4|0.34|2.09 0.6 0 6.96 48 48|M -9 77 C 13 68.4 28 85.6 48 77 C 65 68.4 89 83.0 108 75",
                    "2|-1|1|0 0 0 0 0 0|M -9 91 C 13 84.8 34 97.2 48 91 C 65 84.8 89 95.3 108 89 L 108 103 L -9 103 Z",
                    "-1|3|0.34|0 0 0 0 0 0|M -9 91 C 13 84.8 34 97.2 48 91 C 65 84.8 89 95.3 108 89",
                    "-1|4|0.44|2.09 0.6 0 6.96 48 48|M 6.16 14.84 L 9.84 14.84 L 8.23 13.69 L 8.23 11.62 L 9.15 11.62 L 9.15 10.93 L 6.85 10.93 L 6.85 11.62 L 7.77 11.62 L 7.77 13.69 Z M 7.08 14.15 L 8.92 14.15",
                    "-1|2|0.44|0 0 0 0 0 0|M 85.60 84.40 L 90.40 84.40 L 88.30 82.90 L 88.30 80.20 L 89.50 80.20 L 89.50 79.30 L 86.50 79.30 L 86.50 80.20 L 87.70 80.20 L 87.70 82.90 Z M 86.80 83.50 L 89.20 83.50"
                ]}}
        case "Neon":
            return {id:nombre, particula:"M 1 18 L 5 18 L 9 6 L 14 18 L 18 6 L 23 6 M 3 22 L 21 22", vx:[6, 28], vy:[-3, 10], spin:0.008, sway:0.7,
                escena:{nombre:nombre, paleta:"0D290C 206514 329521 239A0D 97B775", capas:[
                    "-1|1|0.49|0 0 0 0 0 0|M 0 10 L 3 10 L 8 7 L 13 7",
                    "4|-1|1|0 0 0 0 0 0|M 13.47 7.00 C 13.47 7.47 13.26 7.86 13.00 7.86 C 12.74 7.86 12.53 7.47 12.53 7.00 C 12.53 6.53 12.74 6.14 13.00 6.14 C 13.26 6.14 13.47 6.53 13.47 7.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 5 10 L 6.30 10",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 23 L 6 23 L 11 20 L 16 20",
                    "4|-1|1|0 0 0 0 0 0|M 16.47 20.00 C 16.47 20.47 16.26 20.86 16.00 20.86 C 15.74 20.86 15.53 20.47 15.53 20.00 C 15.53 19.53 15.74 19.14 16.00 19.14 C 16.26 19.14 16.47 19.53 16.47 20.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 0 89 L 9 89 L 14 84 L 19 84",
                    "4|-1|1|0 0 0 0 0 0|M 19.47 84.00 C 19.47 84.47 19.26 84.86 19.00 84.86 C 18.74 84.86 18.53 84.47 18.53 84.00 C 18.53 83.53 18.74 83.14 19.00 83.14 C 19.26 83.14 19.47 83.53 19.47 84.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 11 89 L 12.30 89",
                    "-1|1|0.49|0 0 0 0 0 0|M 0 88 L 12 88 L 17 83 L 22 83",
                    "4|-1|1|0 0 0 0 0 0|M 22.47 83.00 C 22.47 83.47 22.26 83.86 22.00 83.86 C 21.74 83.86 21.53 83.47 21.53 83.00 C 21.53 82.53 21.74 82.14 22.00 82.14 C 22.26 82.14 22.47 82.53 22.47 83.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 91 L 15 91 L 20 88 L 25 88",
                    "4|-1|1|0 0 0 0 0 0|M 25.47 88.00 C 25.47 88.47 25.26 88.86 25.00 88.86 C 24.74 88.86 24.53 88.47 24.53 88.00 C 24.53 87.53 24.74 87.14 25.00 87.14 C 25.26 87.14 25.47 87.53 25.47 88.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 17 91 L 18.30 91",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 17 L 93 17 L 88 14 L 83 14",
                    "4|-1|1|0 0 0 0 0 0|M 83.47 14.00 C 83.47 14.47 83.26 14.86 83.00 14.86 C 82.74 14.86 82.53 14.47 82.53 14.00 C 82.53 13.53 82.74 13.14 83.00 13.14 C 83.26 13.14 83.47 13.53 83.47 14.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 91 17 L 89.70 17",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 21 L 90 21 L 85 18 L 80 18",
                    "4|-1|1|0 0 0 0 0 0|M 80.47 18.00 C 80.47 18.47 80.26 18.86 80.00 18.86 C 79.74 18.86 79.53 18.47 79.53 18.00 C 79.53 17.53 79.74 17.14 80.00 17.14 C 80.26 17.14 80.47 17.53 80.47 18.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 96 90 L 87 90 L 82 83 L 77 83",
                    "4|-1|1|0 0 0 0 0 0|M 77.47 83.00 C 77.47 83.47 77.26 83.86 77.00 83.86 C 76.74 83.86 76.53 83.47 76.53 83.00 C 76.53 82.53 76.74 82.14 77.00 82.14 C 77.26 82.14 77.47 82.53 77.47 83.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 85 90 L 83.70 90",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 82 L 84 82 L 79 77 L 74 77",
                    "4|-1|1|0 0 0 0 0 0|M 74.47 77.00 C 74.47 77.47 74.26 77.86 74.00 77.86 C 73.74 77.86 73.53 77.47 73.53 77.00 C 73.53 76.53 73.74 76.14 74.00 76.14 C 74.26 76.14 74.47 76.53 74.47 77.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 88 L 81 88 L 76 83 L 71 83",
                    "4|-1|1|0 0 0 0 0 0|M 71.47 83.00 C 71.47 83.47 71.26 83.86 71.00 83.86 C 70.74 83.86 70.53 83.47 70.53 83.00 C 70.53 82.53 70.74 82.14 71.00 82.14 C 71.26 82.14 71.47 82.53 71.47 83.00 Z",
                    "-1|4|0.68|3.3 0.6 0 6.5 48 48|M 79 88 L 77.70 88",
                    "-1|4|0.44|3.3 0.6 0 6.5 48 48|M 82.47 14.38 L 83.39 14.38 L 84.31 11.62 L 85.46 14.38 L 86.38 11.62 L 87.53 11.62 M 82.93 15.30 L 87.07 15.30",
                    "-1|2|0.44|0 0 0 0 0 0|M 7.70 83.80 L 8.90 83.80 L 10.10 80.20 L 11.60 83.80 L 12.80 80.20 L 14.30 80.20 M 8.30 85.00 L 13.70 85.00"
                ]}}
        case "Jungla":
            return {id:nombre, particula:"M 3 21 C 3 8 8 4 22 2 C 21 14 17 20 3 21 Z M 2 22 L 17 7 M 10 14 L 10 9 M 12 12 L 18 12", vx:[-19, 13], vy:[16, 36], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"0C482F 116141 34934E 85B853 F8D46B", opacidades:[95,108,124,145,166], capas:[
                    "-1|1|0.65|0.55 0 0.7 7 49 0|M 2 -1 C 0 25 6 45 13 29 C 17 21 18 9 18 -1 M 94 -1 C 96 25 90 45 83 29 C 79 21 78 9 78 -1",
                    "-1|1|0.65|0.55 0 0.7 8 49 0|M 7 3 C 5 29 11 49 18 33 C 22 25 23 13 23 3 M 89 3 C 91 29 85 49 78 33 C 74 25 73 13 73 3",
                    "-1|1|0.65|0.55 0 0.7 9 49 0|M 12 7 C 10 33 16 53 23 37 C 27 29 28 17 28 7 M 84 7 C 86 33 80 53 73 37 C 69 29 68 17 68 7",
                    "0|3|0.31|0 0 1.5 8 48 96|M 20 97 C 5 99.85 -2.8 79.9 -4 60.9 L 3.8 66.6 L -2.8 51.4 C 7.4 57.1 13.4 62.8 12.8 74.2 L 8 71.35 L 14 79.9 L 15.8 74.2 Z M 76 97 C 91 99.85 98.8 79.9 100 60.9 L 92.2 66.6 L 98.8 51.4 C 88.6 57.1 82.6 62.8 83.2 74.2 L 88 71.35 L 82 79.9 L 80.2 74.2 Z|1",
                    "1|3|0.31|0 0 1.5 9 48 96|M 24 97 C 9 99.43 1.2 82.42 0 66.22 L 7.8 71.08 L 1.2 58.12 C 11.4 62.98 17.4 67.84 16.8 77.56 L 12 75.13 L 18 82.42 L 19.8 77.56 Z M 72 97 C 87 99.43 94.8 82.42 96 66.22 L 88.2 71.08 L 94.8 58.12 C 84.6 62.98 78.6 67.84 79.2 77.56 L 84 75.13 L 78 82.42 L 76.2 77.56 Z|1",
                    "2|3|0.31|0 0 1.5 10 48 96|M 28 97 C 13 99.01 5.2 84.94 4 71.54 L 11.8 75.56 L 5.2 64.84 C 15.4 68.86 21.4 72.88 20.8 80.92 L 16 78.91 L 22 84.94 L 23.8 80.92 Z M 68 97 C 83 99.01 90.8 84.94 92 71.54 L 84.2 75.56 L 90.8 64.84 C 80.6 68.86 74.6 72.88 75.2 80.92 L 80 78.91 L 74 84.94 L 72.2 80.92 Z|1",
                    "0|3|0.31|0 0 1.5 11 48 96|M 32 97 C 17 98.59 9.2 87.46 8 76.86 L 15.8 80.04 L 9.2 71.56 C 19.4 74.74 25.4 77.92 24.8 84.28 L 20 82.69 L 26 87.46 L 27.8 84.28 Z M 64 97 C 79 98.59 86.8 87.46 88 76.86 L 80.2 80.04 L 86.8 71.56 C 76.6 74.74 70.6 77.92 71.2 84.28 L 76 82.69 L 70 87.46 L 68.2 84.28 Z|1",
                    "4|-1|1|0 0 0 3.8 6 53 0.23 0.23|M 6 50.9 C 6.25 52.52 6.38 52.75 7.72 53 C 6.38 53.25 6.25 53.48 6 55.1 C 5.75 53.48 5.62 53.25 4.28 53 C 5.62 52.75 5.75 52.52 6 50.9 Z",
                    "4|-1|1|0 0 0 4.43 16 74 0.23 0.23|M 16 72.6 C 16.17 73.68 16.25 73.83 17.15 74 C 16.25 74.17 16.17 74.32 16 75.4 C 15.83 74.32 15.75 74.17 14.85 74 C 15.75 73.83 15.83 73.68 16 72.6 Z",
                    "4|-1|1|0 0 0 5.06 74 21 0.23 0.23|M 74 19.6 C 74.17 20.68 74.25 20.83 75.15 21 C 74.25 21.17 74.17 21.32 74 22.4 C 73.83 21.32 73.75 21.17 72.85 21 C 73.75 20.83 73.83 20.68 74 19.6 Z",
                    "4|-1|1|0 0 0 5.69 83 62 0.23 0.23|M 83 60.1 C 83.23 61.56 83.34 61.77 84.56 62 C 83.34 62.23 83.23 62.44 83 63.9 C 82.77 62.44 82.66 62.23 81.44 62 C 82.66 61.77 82.77 61.56 83 60.1 Z"
                ]}}
        case "Cyber":
            return {id:nombre, particula:"M 2 21 L 2 14 L 9 14 L 9 5 L 14 5 L 14 16 L 22 16 L 22 2 M 5 22 L 20 22", vx:[9, 31], vy:[-6, 7], spin:0.008, sway:0.7,
                escena:{nombre:nombre, paleta:"162C30 21595A 337A6B 019951 8FB6A1", capas:[
                    "-1|1|0.49|0 0 0 0 0 0|M 0 23 L 3 23 L 8 16 L 13 16",
                    "4|-1|1|0 0 0 0 0 0|M 13.47 16.00 C 13.47 16.47 13.26 16.86 13.00 16.86 C 12.74 16.86 12.53 16.47 12.53 16.00 C 12.53 15.53 12.74 15.14 13.00 15.14 C 13.26 15.14 13.47 15.53 13.47 16.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 5 23 L 6.30 23",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 17 L 6 17 L 11 14 L 16 14",
                    "4|-1|1|0 0 0 0 0 0|M 16.47 14.00 C 16.47 14.47 16.26 14.86 16.00 14.86 C 15.74 14.86 15.53 14.47 15.53 14.00 C 15.53 13.53 15.74 13.14 16.00 13.14 C 16.26 13.14 16.47 13.53 16.47 14.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 0 100 L 9 100 L 14 93 L 19 93",
                    "4|-1|1|0 0 0 0 0 0|M 19.47 93.00 C 19.47 93.47 19.26 93.86 19.00 93.86 C 18.74 93.86 18.53 93.47 18.53 93.00 C 18.53 92.53 18.74 92.14 19.00 92.14 C 19.26 92.14 19.47 92.53 19.47 93.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 11 100 L 12.30 100",
                    "-1|1|0.49|0 0 0 0 0 0|M 0 89 L 12 89 L 17 84 L 22 84",
                    "4|-1|1|0 0 0 0 0 0|M 22.47 84.00 C 22.47 84.47 22.26 84.86 22.00 84.86 C 21.74 84.86 21.53 84.47 21.53 84.00 C 21.53 83.53 21.74 83.14 22.00 83.14 C 22.26 83.14 22.47 83.53 22.47 84.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 0 84 L 15 84 L 20 81 L 25 81",
                    "4|-1|1|0 0 0 0 0 0|M 25.47 81.00 C 25.47 81.47 25.26 81.86 25.00 81.86 C 24.74 81.86 24.53 81.47 24.53 81.00 C 24.53 80.53 24.74 80.14 25.00 80.14 C 25.26 80.14 25.47 80.53 25.47 81.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 17 84 L 18.30 84",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 26 L 93 26 L 88 21 L 83 21",
                    "4|-1|1|0 0 0 0 0 0|M 83.47 21.00 C 83.47 21.47 83.26 21.86 83.00 21.86 C 82.74 21.86 82.53 21.47 82.53 21.00 C 82.53 20.53 82.74 20.14 83.00 20.14 C 83.26 20.14 83.47 20.53 83.47 21.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 91 26 L 89.70 26",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 22 L 90 22 L 85 15 L 80 15",
                    "4|-1|1|0 0 0 0 0 0|M 80.47 15.00 C 80.47 15.47 80.26 15.86 80.00 15.86 C 79.74 15.86 79.53 15.47 79.53 15.00 C 79.53 14.53 79.74 14.14 80.00 14.14 C 80.26 14.14 80.47 14.53 80.47 15.00 Z",
                    "-1|3|0.49|0 0 0 0 0 0|M 96 92 L 87 92 L 82 85 L 77 85",
                    "4|-1|1|0 0 0 0 0 0|M 77.47 85.00 C 77.47 85.47 77.26 85.86 77.00 85.86 C 76.74 85.86 76.53 85.47 76.53 85.00 C 76.53 84.53 76.74 84.14 77.00 84.14 C 77.26 84.14 77.47 84.53 77.47 85.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 85 92 L 83.70 92",
                    "-1|1|0.49|0 0 0 0 0 0|M 96 84 L 84 84 L 79 77 L 74 77",
                    "4|-1|1|0 0 0 0 0 0|M 74.47 77.00 C 74.47 77.47 74.26 77.86 74.00 77.86 C 73.74 77.86 73.53 77.47 73.53 77.00 C 73.53 76.53 73.74 76.14 74.00 76.14 C 74.26 76.14 74.47 76.53 74.47 77.00 Z",
                    "-1|2|0.49|0 0 0 0 0 0|M 96 81 L 81 81 L 76 78 L 71 78",
                    "4|-1|1|0 0 0 0 0 0|M 71.47 78.00 C 71.47 78.47 71.26 78.86 71.00 78.86 C 70.74 78.86 70.53 78.47 70.53 78.00 C 70.53 77.53 70.74 77.14 71.00 77.14 C 71.26 77.14 71.47 77.53 71.47 78.00 Z",
                    "-1|4|0.68|1.88 0.6 0 8.47 48 48|M 79 81 L 77.70 81",
                    "-1|4|0.44|1.88 0.6 0 8.47 48 48|M 77.70 15.07 L 77.70 13.46 L 79.31 13.46 L 79.31 11.39 L 80.46 11.39 L 80.46 13.92 L 82.30 13.92 L 82.30 10.70 M 78.39 15.30 L 81.84 15.30",
                    "-1|2|0.44|0 0 0 0 0 0|M 13.00 84.70 L 13.00 82.60 L 15.10 82.60 L 15.10 79.90 L 16.60 79.90 L 16.60 83.20 L 19.00 83.20 L 19.00 79.00 M 13.90 85.00 L 18.40 85.00"
                ]}}
        case "Esmeralda":
            return {id:nombre, particula:"M 3 7 L 8 2 L 17 2 L 22 8 L 19 19 L 11 23 L 3 17 Z M 8 9 L 12 6 L 17 10 L 15 16 L 10 17 Z", vx:[-14, 8], vy:[7, 19], spin:0.037, sway:1.1,
                escena:{nombre:nombre, paleta:"103A2E 216A51 437E5E 948303 9AB791", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 80.00 L 4.00 75.46 L 11.00 77.23 L 18.00 79.67 L 25.00 80.93 L 32.00 81.86 L 39.00 83.55 L 46.00 85.18 L 53.00 84.63 L 60.00 86.96 L 67.00 85.55 L 74.00 84.22 L 81.00 81.77 L 88.00 84.83 L 95.00 72.42 L 102.00 80.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 80.00 L 4.00 75.46 L 11.00 77.23 L 18.00 79.67 L 25.00 80.93 L 32.00 81.86 L 39.00 83.55 L 46.00 85.18 L 53.00 84.63 L 60.00 86.96 L 67.00 85.55 L 74.00 84.22 L 81.00 81.77 L 88.00 84.83 L 95.00 72.42 L 102.00 80.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 80.00 L 4.00 82.36 L 11.00 86.82 L 18.00 85.67 L 25.00 84.85 L 32.00 92.16 L 39.00 92.12 L 46.00 90.37 L 53.00 92.74 L 60.00 90.35 L 67.00 92.60 L 74.00 88.33 L 81.00 87.77 L 88.00 89.24 L 95.00 89.13 L 102.00 72.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 80.00 L 4.00 82.36 L 11.00 86.82 L 18.00 85.67 L 25.00 84.85 L 32.00 92.16 L 39.00 92.12 L 46.00 90.37 L 53.00 92.74 L 60.00 90.35 L 67.00 92.60 L 74.00 88.33 L 81.00 87.77 L 88.00 89.24 L 95.00 89.13 L 102.00 72.00",
                    "2|3|0.42|0 0 0 0 0 0|M 3.75 95.00 L 7.00 81.00 L 10.25 92.00 L 8.00 96.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 7 81 L 8 96",
                    "2|3|0.42|0 0 0 0 0 0|M 12.59 88.00 L 15.00 74.00 L 17.41 85.00 L 16.00 89.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 15 74 L 16 89",
                    "2|3|0.42|0 0 0 0 0 0|M 80.22 89.00 L 83.00 75.00 L 85.78 86.00 L 84.00 90.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 83 75 L 84 90",
                    "2|3|0.42|0 0 0 0 0 0|M 87.43 90.00 L 91.00 76.00 L 94.57 87.00 L 92.00 91.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 91 76 L 92 91",
                    "-1|4|0.44|1.5 0.6 0 5.93 48 48|M 77.93 11.85 L 79.08 10.70 L 81.15 10.70 L 82.30 12.08 L 81.61 14.61 L 79.77 15.53 L 77.93 14.15 Z M 79.08 12.31 L 80.00 11.62 L 81.15 12.54 L 80.69 13.92 L 79.54 14.15 Z",
                    "-1|2|0.44|0 0 0 0 0 0|M 13.30 80.50 L 14.80 79.00 L 17.50 79.00 L 19.00 80.80 L 18.10 84.10 L 15.70 85.30 L 13.30 83.50 Z M 14.80 81.10 L 16.00 80.20 L 17.50 81.40 L 16.90 83.20 L 15.40 83.50 Z"
                ]}}
        case "Tundra":
            return {id:nombre, particula:"M 12 1 L 12 23 M 2 6 L 22 18 M 2 18 L 22 6 M 8 4 L 12 8 L 16 4 M 8 20 L 12 16 L 16 20", vx:[9, 26], vy:[6, 30], spin:0.03, sway:1.5,
                escena:{nombre:nombre, paleta:"254868 33738A 669AAA 80CFDA D4FFFF", opacidades:[95,108,124,145,166], capas:[
                    "0|3|0.37|0 0 0 0 0 0|M -3 69 C 22 49 43 102 66 66 C 80 49 85 72 99 59 L 99 99 L -3 99 Z|1",
                    "1|3|0.37|0 0 0 0 0 0|M -3 80 C 22 60 43 113 66 77 C 80 60 85 83 99 70 L 99 99 L -3 99 Z|1",
                    "2|3|0.37|0 0 0 0 0 0|M -3 91 C 22 71 43 124 66 88 C 80 71 85 94 99 81 L 99 99 L -3 99 Z|1",
                    "4|-1|1|1 4 0 7 0 0|M 0.36 6 C 0.36 6.2 0.2 6.36 0 6.36 C -0.2 6.36 -0.36 6.2 -0.36 6 C -0.36 5.8 -0.2 5.64 0 5.64 C 0.2 5.64 0.36 5.8 0.36 6 Z",
                    "4|-1|1|1 4 0 8 0 0|M 37.49 23 C 37.49 23.27 37.27 23.49 37 23.49 C 36.73 23.49 36.51 23.27 36.51 23 C 36.51 22.73 36.73 22.51 37 22.51 C 37.27 22.51 37.49 22.73 37.49 23 Z",
                    "4|-1|1|1 4 0 9 0 0|M 74.62 40 C 74.62 40.34 74.34 40.62 74 40.62 C 73.66 40.62 73.38 40.34 73.38 40 C 73.38 39.66 73.66 39.38 74 39.38 C 74.34 39.38 74.62 39.66 74.62 40 Z",
                    "4|-1|1|1 4 0 10 0 0|M 16.36 57 C 16.36 57.2 16.2 57.36 16 57.36 C 15.8 57.36 15.64 57.2 15.64 57 C 15.64 56.8 15.8 56.64 16 56.64 C 16.2 56.64 16.36 56.8 16.36 57 Z",
                    "4|-1|1|1 4 0 7 0 0|M 53.49 9 C 53.49 9.27 53.27 9.49 53 9.49 C 52.73 9.49 52.51 9.27 52.51 9 C 52.51 8.73 52.73 8.51 53 8.51 C 53.27 8.51 53.49 8.73 53.49 9 Z",
                    "4|-1|1|1 4 0 8 0 0|M 90.62 26 C 90.62 26.34 90.34 26.62 90 26.62 C 89.66 26.62 89.38 26.34 89.38 26 C 89.38 25.66 89.66 25.38 90 25.38 C 90.34 25.38 90.62 25.66 90.62 26 Z",
                    "4|-1|1|1 4 0 9 0 0|M 32.36 43 C 32.36 43.2 32.2 43.36 32 43.36 C 31.8 43.36 31.64 43.2 31.64 43 C 31.64 42.8 31.8 42.64 32 42.64 C 32.2 42.64 32.36 42.8 32.36 43 Z",
                    "4|-1|1|1 4 0 10 0 0|M 69.49 60 C 69.49 60.27 69.27 60.49 69 60.49 C 68.73 60.49 68.51 60.27 68.51 60 C 68.51 59.73 68.73 59.51 69 59.51 C 69.27 59.51 69.49 59.73 69.49 60 Z",
                    "4|-1|1|1 4 0 7 0 0|M 11.62 12 C 11.62 12.34 11.34 12.62 11 12.62 C 10.66 12.62 10.38 12.34 10.38 12 C 10.38 11.66 10.66 11.38 11 11.38 C 11.34 11.38 11.62 11.66 11.62 12 Z",
                    "4|-1|1|1 4 0 8 0 0|M 48.36 29 C 48.36 29.2 48.2 29.36 48 29.36 C 47.8 29.36 47.64 29.2 47.64 29 C 47.64 28.8 47.8 28.64 48 28.64 C 48.2 28.64 48.36 28.8 48.36 29 Z",
                    "4|-1|1|1 4 0 9 0 0|M 85.49 46 C 85.49 46.27 85.27 46.49 85 46.49 C 84.73 46.49 84.51 46.27 84.51 46 C 84.51 45.73 84.73 45.51 85 45.51 C 85.27 45.51 85.49 45.73 85.49 46 Z",
                    "4|-1|1|1 4 0 10 0 0|M 27.62 63 C 27.62 63.34 27.34 63.62 27 63.62 C 26.66 63.62 26.38 63.34 26.38 63 C 26.38 62.66 26.66 62.38 27 62.38 C 27.34 62.38 27.62 62.66 27.62 63 Z"
                ]}}
        case "Submarino":
            return {id:nombre, particula:"M 5 18 C 3 13 5 7 10 4 M 8 20 C 4 12 10 5 17 5 M 13 21 C 9 15 14 8 21 9 M 16 19 L 22 13", vx:[-14, 11], vy:[-23, -1], spin:0.013, sway:2,
                escena:{nombre:nombre, paleta:"04648B 1C768C 4CACA5 48C8C9 F7CA76", opacidades:[55,68,71,107,164], capas:[
                    "0|-1|1|0.9 0 2 10 48 5|M 2 -1 L 8 -1 L 38 96 Z",
                    "0|-1|1|0.9 0 2 11 48 5|M 21 -1 L 27 -1 L 57 96 Z",
                    "0|-1|1|0.9 0 2 12 48 5|M 40 -1 L 46 -1 L 76 96 Z",
                    "0|-1|1|0.9 0 2 13 48 5|M 59 -1 L 65 -1 L 95 96 Z",
                    "-1|3|0.36|1 -3 0 4 83 44|M 86 22 C 86 22.94 85.55 23.7 85 23.7 C 84.45 23.7 84 22.94 84 22 C 84 21.06 84.45 20.3 85 20.3 C 85.55 20.3 86 21.06 86 22 Z",
                    "-1|3|0.36|1 -3 0 5 83 44|M 91.55 33 C 91.55 34.88 90.65 36.4 89.55 36.4 C 88.44 36.4 87.55 34.88 87.55 33 C 87.55 31.12 88.44 29.6 89.55 29.6 C 90.65 29.6 91.55 31.12 91.55 33 Z",
                    "-1|3|0.36|1 -3 0 6 83 44|M 82.22 44 C 82.22 44.94 81.77 45.7 81.22 45.7 C 80.66 45.7 80.22 44.94 80.22 44 C 80.22 43.06 80.66 42.3 81.22 42.3 C 81.77 42.3 82.22 43.06 82.22 44 Z",
                    "-1|3|0.36|1 -3 0 7 83 44|M 85.6 55 C 85.6 56.88 84.71 58.4 83.6 58.4 C 82.5 58.4 81.6 56.88 81.6 55 C 81.6 53.12 82.5 51.6 83.6 51.6 C 84.71 51.6 85.6 53.12 85.6 55 Z",
                    "-1|3|0.36|1 -3 0 8 83 44|M 90.95 66 C 90.95 66.94 90.5 67.7 89.95 67.7 C 89.39 67.7 88.95 66.94 88.95 66 C 88.95 65.06 89.39 64.3 89.95 64.3 C 90.5 64.3 90.95 65.06 90.95 66 Z",
                    "1|-1|1|0 0 0 0 0 0|M 0 80 L 9 72 L 23 90 L 43 85 L 61 91 L 89 73 L 96 81 L 96 96 L 0 96 Z|1",
                    "4|-1|1|0 0 0 3.8 10 76 0.23 0.23|M 10 74 C 10.24 75.54 10.36 75.76 11.64 76 C 10.36 76.24 10.24 76.46 10 78 C 9.76 76.46 9.64 76.24 8.36 76 C 9.64 75.76 9.76 75.54 10 74 Z",
                    "4|-1|1|0 0 0 4.43 77 85 0.23 0.23|M 77 83.4 C 77.19 84.63 77.29 84.81 78.31 85 C 77.29 85.19 77.19 85.37 77 86.6 C 76.81 85.37 76.71 85.19 75.69 85 C 76.71 84.81 76.81 84.63 77 83.4 Z"
                ]}}
        case "Profundo":
            return {id:nombre, particula:"M 2 11 C 3 2 20 1 22 11 Z M 6 12 C 12 18 0 16 7 23 M 11 12 C 17 17 6 17 12 23 M 16 12 C 22 17 11 17 17 22", vx:[-10,14], vy:[-36,-14], spin:0.013, sway:3.8,
                escena:{nombre:nombre, paleta:"0A203A 134668 27768B 50BBC8 98F4D6", opacidades:[118,130,133,165,182], capas:[
                "0|-1|1|0 0 0 0 0 0|M -9 57 C 13 38.0 29 76.0 48 57 C 65 38.0 89 70.3 108 55 L 108 103 L -9 103 Z",
                "-1|3|0.34|0 0 0 0 0 0|M -9 57 C 13 38.0 29 76.0 48 57 C 65 38.0 89 70.3 108 55",
                "1|-1|1|3.43 0.6 0 5.41 48 48|M -9 77 C 13 62.2 34 91.8 48 77 C 65 62.2 89 87.4 108 75 L 108 103 L -9 103 Z",
                "-1|4|0.34|3.43 0.6 0 5.41 48 48|M -9 77 C 13 62.2 34 91.8 48 77 C 65 62.2 89 87.4 108 75",
                "2|-1|1|0 0 0 0 0 0|M -9 91 C 13 80.4 32 101.6 48 91 C 65 80.4 89 98.4 108 89 L 108 103 L -9 103 Z",
                "-1|3|0.34|0 0 0 0 0 0|M -9 91 C 13 80.4 32 101.6 48 91 C 65 80.4 89 98.4 108 89",
                "-1|4|0.44|3.43 0.6 0 5.41 48 48|M 5.70 12.77 C 5.93 10.70 9.84 10.47 10.30 12.77 Z M 6.62 13.00 C 8.00 14.38 5.24 13.92 6.85 15.53 M 7.77 13.00 C 9.15 14.15 6.62 14.15 8.00 15.53 M 8.92 13.00 C 10.30 14.15 7.77 14.15 9.15 15.30",
                "-1|2|0.44|0 0 0 0 0 0|M 85.00 81.70 C 85.30 79.00 90.40 78.70 91.00 81.70 Z M 86.20 82.00 C 88.00 83.80 84.40 83.20 86.50 85.30 M 87.70 82.00 C 89.50 83.50 86.20 83.50 88.00 85.30 M 89.20 82.00 C 91.00 83.50 87.70 83.50 89.50 85.00"
                ]}}
        case "Océano":
            return {id:nombre, particula:"M 2 19 C 8 20 6 6 15 4 C 20 3 24 8 20 12 C 20 7 15 8 15 12 C 15 16 19 17 23 15 M 3 22 L 21 22", vx:[-15, 15], vy:[-14, 6], spin:0.014, sway:1.8,
                escena:{nombre:nombre, paleta:"13456A 166682 138C99 4ED5C6 BAFBE6", opacidades:[95,108,124,145,166], capas:[
                    "0|-1|1|3 1 0 9 48 80|M -8 71 C 18 62 37 92 62 76 C 78 66 84 54 106 64 L 106 105 L -8 105 Z|1",
                    "-1|2|0.49|3 1 0 9 48 80|M -8 71 C 18 62 37 92 62 76 C 78 66 84 54 106 64",
                    "1|-1|1|2 1 0 8 48 80|M -8 79 C 18 70 37 100 62 84 C 78 74 84 62 106 72 L 106 105 L -8 105 Z|1",
                    "-1|3|0.49|2 1 0 8 48 80|M -8 79 C 18 70 37 100 62 84 C 78 74 84 62 106 72",
                    "2|-1|1|1 1 0 7 48 80|M -8 87 C 18 78 37 108 62 92 C 78 82 84 70 106 80 L 106 105 L -8 105 Z|1",
                    "-1|4|0.49|1 1 0 7 48 80|M -8 87 C 18 78 37 108 62 92 C 78 82 84 70 106 80",
                    "3|-1|1|0 0 0 0 0 0|M 89 22 C 89 27.52 86.31 32 83 32 C 79.69 32 77 27.52 77 22 C 77 16.48 79.69 12 83 12 C 86.31 12 89 16.48 89 22 Z|1",
                    "-1|4|0.46|0 0 0 0 0 0|M 73 25 L 91 25 M 76 28 L 89 28 M 80 31 L 86 31",
                    "-1|3|0.47|1 0.9 1 6 70 12|M 61 11 C 62 10 63 10 64 12 C 65 10 66 10 67 11",
                    "-1|3|0.47|1 0.9 1 7 70 12|M 65 18 C 66 17 67 17 68 19 C 69 17 70 17 71 18",
                    "-1|3|0.47|1 0.9 1 8 70 12|M 69 11 C 70 10 71 10 72 12 C 73 10 74 10 75 11"
                ]}}
        case "Aurora":
            return {id:nombre, particula:"M 2 16 C 5 1 10 23 14 9 C 17 0 19 10 23 4 M 3 20 C 9 9 9 25 17 12 C 19 8 21 11 22 9", vx:[-21, 19], vy:[-10, 3], spin:0.015, sway:3.5,
                escena:{nombre:nombre, paleta:"244486 6245CA 148D91 18E9B3 B2FFF2", opacidades:[47,63,75,97,145], capas:[
                    "1|-1|1|1 1 -1 9 48 22|M -3 33 C 30 78 63 -23 100 8 C 79 -1 65 33 43 40 C 22 49 12 64 -3 33 Z|0 1 2 3",
                    "1|-1|1|1 1 0 10 48 22|M -3 43 C 30 88 63 -13 100 18 C 79 9 65 43 43 50 C 22 59 12 74 -3 43 Z|0 1 2 3",
                    "1|-1|1|1 1 1 11 48 22|M -3 53 C 30 98 63 -3 100 28 C 79 19 65 53 43 60 C 22 69 12 84 -3 53 Z|0 1 2 3",
                    "4|-1|1|0 0 0 3.8 6 23 0.23 0.23|M 6 21.7 C 6.16 22.7 6.23 22.84 7.07 23 C 6.23 23.16 6.16 23.3 6 24.3 C 5.84 23.3 5.77 23.16 4.93 23 C 5.77 22.84 5.84 22.7 6 21.7 Z",
                    "4|-1|1|0 0 0 4.43 27 14 0.23 0.23|M 27 12.5 C 27.18 13.65 27.27 13.82 28.23 14 C 27.27 14.18 27.18 14.35 27 15.5 C 26.82 14.35 26.73 14.18 25.77 14 C 26.73 13.82 26.82 13.65 27 12.5 Z",
                    "4|-1|1|0 0 0 5.06 69 32 0.23 0.23|M 69 30.9 C 69.13 31.75 69.2 31.87 69.9 32 C 69.2 32.13 69.13 32.25 69 33.1 C 68.87 32.25 68.8 32.13 68.1 32 C 68.8 31.87 68.87 31.75 69 30.9 Z",
                    "4|-1|1|0 0 0 5.69 92 8 0.23 0.23|M 92 6.4 C 92.19 7.63 92.29 7.81 93.31 8 C 92.29 8.19 92.19 8.37 92 9.6 C 91.81 8.37 91.71 8.19 90.69 8 C 91.71 7.81 91.81 7.63 92 6.4 Z",
                    "4|-1|1|0 0 0 6.32 82 21 0.23 0.23|M 82 20.25 C 82.09 20.83 82.14 20.91 82.61 21 C 82.14 21.09 82.09 21.17 82 21.75 C 81.91 21.17 81.86 21.09 81.39 21 C 81.86 20.91 81.91 20.83 82 20.25 Z",
                    "-1|3|0.72|1.2 0.3 0 7 78 79|M 66 79 L 90 79 M 73.2 81.2 L 85.2 81.2"
                ]}}
        case "Grafito":
            return {id:nombre, particula:"M 12 1 L 14 6 L 8 21 M 12 5 L 21 22 M 7 14 L 19 14 M 11 10 C 1 13 0 17 6 19", vx:[3, 23], vy:[5, 19], spin:0.03, sway:1,
                escena:{nombre:nombre, paleta:"3A4350 58616F 707B86 A4A8AE ACA9A5", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 78.00 L 4.00 78.00 L 4.00 84.00 L 11.00 84.00 L 11.00 72.00 L 18.00 72.00 L 18.00 84.00 L 25.00 84.00 L 25.00 87.00 L 32.00 87.00 L 32.00 84.00 L 39.00 84.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 81.00 L 67.00 81.00 L 67.00 81.00 L 74.00 81.00 L 74.00 81.00 L 81.00 81.00 L 81.00 81.00 L 88.00 81.00 L 88.00 78.00 L 95.00 78.00 L 95.00 84.00 L 102.00 84.00 L 102.00 78.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 78.00 L 4.00 78.00 L 4.00 84.00 L 11.00 84.00 L 11.00 72.00 L 18.00 72.00 L 18.00 84.00 L 25.00 84.00 L 25.00 87.00 L 32.00 87.00 L 32.00 84.00 L 39.00 84.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 81.00 L 67.00 81.00 L 67.00 81.00 L 74.00 81.00 L 74.00 81.00 L 81.00 81.00 L 81.00 81.00 L 88.00 81.00 L 88.00 78.00 L 95.00 78.00 L 95.00 84.00 L 102.00 84.00 L 102.00 78.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 78.00 L 4.00 78.00 L 4.00 87.00 L 11.00 87.00 L 11.00 84.00 L 18.00 84.00 L 18.00 87.00 L 25.00 87.00 L 25.00 93.00 L 32.00 93.00 L 32.00 87.00 L 39.00 87.00 L 39.00 93.00 L 46.00 93.00 L 46.00 90.00 L 53.00 90.00 L 53.00 90.00 L 60.00 90.00 L 60.00 90.00 L 67.00 90.00 L 67.00 93.00 L 74.00 93.00 L 74.00 84.00 L 81.00 84.00 L 81.00 93.00 L 88.00 93.00 L 88.00 78.00 L 95.00 78.00 L 95.00 81.00 L 102.00 81.00 L 102.00 84.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 78.00 L 4.00 78.00 L 4.00 87.00 L 11.00 87.00 L 11.00 84.00 L 18.00 84.00 L 18.00 87.00 L 25.00 87.00 L 25.00 93.00 L 32.00 93.00 L 32.00 87.00 L 39.00 87.00 L 39.00 93.00 L 46.00 93.00 L 46.00 90.00 L 53.00 90.00 L 53.00 90.00 L 60.00 90.00 L 60.00 90.00 L 67.00 90.00 L 67.00 93.00 L 74.00 93.00 L 74.00 84.00 L 81.00 84.00 L 81.00 93.00 L 88.00 93.00 L 88.00 78.00 L 95.00 78.00 L 95.00 81.00 L 102.00 81.00 L 102.00 84.00",
                    "-1|4|0.44|3.39 0.6 0 8.01 48 48|M 91.00 10.47 L 91.46 11.62 L 90.08 15.07 M 91.00 11.39 L 93.07 15.30 M 89.85 13.46 L 92.61 13.46 M 90.77 12.54 C 88.47 13.23 88.24 14.15 89.62 14.61",
                    "-1|2|0.44|0 0 0 0 0 0|M 5.00 78.70 L 5.60 80.20 L 3.80 84.70 M 5.00 79.90 L 7.70 85.00 M 3.50 82.60 L 7.10 82.60 M 4.70 81.40 C 1.70 82.30 1.40 83.50 3.20 84.10"
                ]}}
        case "Azul":
            return {id:nombre, particula:"M 1 9 L 23 2 L 17 22 L 11 15 L 7 18 L 8 12 Z M 8 12 L 23 2 L 11 15", vx:[-14, 11], vy:[-23, -1], spin:0.013, sway:2,
                escena:{nombre:nombre, paleta:"162E61 164C98 147BE6 2CCFFD D8FBFF", opacidades:[56,65,66,100,147], capas:[
                    "-1|0|0.38|1 0 3 9 48 48|M 29.5 94.77 C 18.65 85.62 11.71 69.09 11.05 50.83 C 10.39 32.57 16.12 15.06 26.25 4.31 C 36.39 -6.43 49.56 -8.97 61.26 -2.41 C 72.96 4.14 81.59 18.89 84.19 36.77 C 86.8 54.66 83.02 73.25 74.16 86.18",
                    "-1|1|0.38|1 0 3 10 48 48|M 28 99.1 C 16.27 89.11 8.76 71.04 8.05 51.09 C 7.35 31.14 13.53 12.01 24.49 0.27 C 35.45 -11.48 49.69 -14.24 62.33 -7.08 C 74.98 0.08 84.31 16.19 87.13 35.73 C 89.94 55.28 85.86 75.59 76.28 89.72",
                    "-1|2|0.38|1 0 3 11 48 48|M 26.5 103.43 C 13.89 92.59 5.82 72.99 5.06 51.35 C 4.3 29.71 10.95 8.96 22.73 -3.78 C 34.51 -16.52 49.82 -19.52 63.41 -11.75 C 77 -3.98 87.03 13.5 90.06 34.69 C 93.09 55.89 88.7 77.93 78.41 93.25",
                    "-1|3|0.38|1 0 3 12 48 48|M 25 107.76 C 11.51 96.07 2.88 74.94 2.06 51.61 C 1.25 28.28 8.36 5.91 20.96 -7.82 C 33.56 -21.56 49.94 -24.79 64.48 -16.42 C 79.03 -8.04 89.76 10.8 92.99 33.65 C 96.23 56.51 91.54 80.27 80.53 96.79",
                    "-1|3|0.52|0 0 0 0 0 0|M 9 83 L 16 76",
                    "4|-1|1|0 0 0 3.7 16 76 0.23 0.23|M 16 73.9 C 16.25 75.52 16.38 75.75 17.72 76 C 16.38 76.25 16.25 76.48 16 78.1 C 15.75 76.48 15.62 76.25 14.28 76 C 15.62 75.75 15.75 75.52 16 73.9 Z",
                    "-1|3|0.52|0 0 0 0 0 0|M 73 26 L 80 19",
                    "4|-1|1|0 0 0 3.7 80 19 0.23 0.23|M 80 16.9 C 80.25 18.52 80.38 18.75 81.72 19 C 80.38 19.25 80.25 19.48 80 21.1 C 79.75 19.48 79.62 19.25 78.28 19 C 79.62 18.75 79.75 18.52 80 16.9 Z"
                ]}}
        case "Glitch":
            return {id:nombre, particula:"M 1 3 L 17 3 L 17 8 L 6 8 L 6 12 L 23 12 M 1 14 L 12 14 L 12 21 L 21 21 M 20 3 L 23 3", vx:[-7, 3], vy:[21, 44], spin:0.005, sway:0.9,
                escena:{nombre:nombre, paleta:"311559 581953 713C91 13CFDF FF3987", opacidades:[60,54,57,79,86], capas:[
                    "0|-1|1|-3 0 0 4 0 0|M -6 4 L 6 4 L 6 7.7 L -6 7.7 Z",
                    "-1|3|0.45|4 0 0 2 0 0|M -6 4 L 2.76 4",
                    "1|-1|1|3 0 0 5 0 0|M 67 10 L 86 10 L 86 13.7 L 67 13.7 Z",
                    "-1|4|0.45|-4 0 0 3 0 0|M 67 10 L 80.87 10",
                    "2|-1|1|-3 0 0 6 0 0|M -6 16 L 20 16 L 20 19.7 L -6 19.7 Z",
                    "-1|3|0.45|4 0 0 4 0 0|M -6 16 L 12.98 16",
                    "0|-1|1|3 0 0 7 0 0|M 61 22 L 94 22 L 94 25.7 L 61 25.7 Z",
                    "-1|4|0.45|-4 0 0 5 0 0|M 61 22 L 85.09 22",
                    "1|-1|1|-3 0 0 4 0 0|M -6 28 L 12 28 L 12 31.7 L -6 31.7 Z",
                    "-1|3|0.45|4 0 0 2 0 0|M -6 28 L 7.14 28",
                    "2|-1|1|3 0 0 5 0 0|M 67 34 L 92 34 L 92 37.7 L 67 37.7 Z",
                    "-1|4|0.45|-4 0 0 3 0 0|M 67 34 L 85.25 34",
                    "0|-1|1|-3 0 0 6 0 0|M -6 40 L 26 40 L 26 43.7 L -6 43.7 Z",
                    "-1|3|0.45|4 0 0 4 0 0|M -6 40 L 17.36 40",
                    "1|-1|1|3 0 0 7 0 0|M 61 46 L 78 46 L 78 49.7 L 61 49.7 Z",
                    "-1|4|0.45|-4 0 0 5 0 0|M 61 46 L 73.41 46",
                    "2|-1|1|-3 0 0 4 0 0|M -6 52 L 18 52 L 18 55.7 L -6 55.7 Z",
                    "-1|3|0.45|4 0 0 2 0 0|M -6 52 L 11.52 52",
                    "0|-1|1|3 0 0 5 0 0|M 67 58 L 98 58 L 98 61.7 L 67 61.7 Z",
                    "-1|4|0.45|-4 0 0 3 0 0|M 67 58 L 89.63 58",
                    "1|-1|1|-3 0 0 6 0 0|M -6 64 L 10 64 L 10 67.7 L -6 67.7 Z",
                    "-1|3|0.45|4 0 0 4 0 0|M -6 64 L 5.68 64",
                    "2|-1|1|3 0 0 7 0 0|M 61 70 L 84 70 L 84 73.7 L 61 73.7 Z",
                    "-1|4|0.45|-4 0 0 5 0 0|M 61 70 L 77.79 70",
                    "0|-1|1|-3 0 0 4 0 0|M -6 76 L 24 76 L 24 79.7 L -6 79.7 Z",
                    "-1|3|0.45|4 0 0 2 0 0|M -6 76 L 15.9 76",
                    "1|-1|1|3 0 0 5 0 0|M 67 82 L 82 82 L 82 85.7 L 67 85.7 Z",
                    "-1|4|0.45|-4 0 0 3 0 0|M 67 82 L 77.95 82",
                    "2|-1|1|-3 0 0 6 0 0|M -6 88 L 16 88 L 16 91.7 L -6 91.7 Z",
                    "-1|3|0.45|4 0 0 4 0 0|M -6 88 L 10.06 88"
                ]}}
        case "Electrico":
            return {id:nombre, particula:"M 16 1 L 6 12 L 13 13 L 9 23 L 22 10 L 15 9 Z M 9 9 L 3 7 L 1 11", vx:[-15, 19], vy:[-54, -23], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"23376B 3F4580 4773C6 66D9FA FFF08F", opacidades:[95,108,124,145,166], capas:[
                    "0|-1|1|0 0 0 0 0 0|M -2 0 L 100 0 L 100 28 C 82 9 70 21 42 11 C 24 6 10 21 -2 18 Z|1",
                    "1|-1|1|0 0 0 0 0 0|M -2 0 L 100 0 L 100 21 C 82 6 70 21 42 11 C 24 6 10 21 -2 13 Z|1",
                    "2|-1|1|0 0 0 0 0 0|M -2 0 L 100 0 L 100 14 C 82 3 70 21 42 11 C 24 6 10 21 -2 8 Z|1",
                    "-1|2|1.6|0 0 0 0 0 0|M 85 12 L 74 34 L 82 32 L 68 64 L 84 38 L 79 40 L 91 16 M 0 60 L 8 68 L 6 75 L 23 94",
                    "-1|3|0.46|0 0 0 0 0 0|M 85 12 L 74 34 L 82 32 L 68 64 M 76 28 L 72 29 L 67 41 M 79 38 L 84 45 L 83 55 L 91 70 M 0 60 L 8 68 L 6 75 L 23 94",
                    "4|-1|1|0 0 0 3.8 73 34 0.23 0.23|M 73 31 C 73.36 33.31 73.54 33.64 75.46 34 C 73.54 34.36 73.36 34.69 73 37 C 72.64 34.69 72.46 34.36 70.54 34 C 72.46 33.64 72.64 33.31 73 31 Z",
                    "4|-1|1|0 0 0 4.43 8 68 0.23 0.23|M 8 65.6 C 8.29 67.45 8.43 67.71 9.97 68 C 8.43 68.29 8.29 68.55 8 70.4 C 7.71 68.55 7.57 68.29 6.03 68 C 7.57 67.71 7.71 67.45 8 65.6 Z",
                    "4|-1|1|0 0 0 5.06 83 55 0.23 0.23|M 83 53 C 83.24 54.54 83.36 54.76 84.64 55 C 83.36 55.24 83.24 55.46 83 57 C 82.76 55.46 82.64 55.24 81.36 55 C 82.64 54.76 82.76 54.54 83 53 Z",
                    "4|-1|1|0 0 0 5.69 60 13 0.23 0.23|M 60 11 C 60.24 12.54 60.36 12.76 61.64 13 C 60.36 13.24 60.24 13.46 60 15 C 59.76 13.46 59.64 13.24 58.36 13 C 59.64 12.76 59.76 12.54 60 11 Z"
                ]}}
        case "Abismo":
            return {id:nombre, particula:"M 2 13 C 5 6 16 2 22 6 C 22 14 10 22 4 22 M 3 19 C 1 12 10 4 18 2 M 11 14 L 16 11", vx:[-10, 6], vy:[-6, 10], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"291455 473196 7644E0 BA6FFC E6C5FF", opacidades:[66,66,79,87,135], capas:[
                    "-1|0|0.38|0 0 6 9 48 48|M 13.53 55.29 C 11.45 41.09 15.57 26.6 24.47 16.91 C 33.36 7.22 45.78 3.67 57.35 7.53 C 68.93 11.38 78.05 22.09 81.51 35.9 C 84.98 49.7 82.3 64.67 74.41 75.55",
                    "-1|1|0.38|0 0 6 10 48 48|M 9.15 43.82 C 10.24 28.51 17.21 14.77 27.91 6.86 C 38.61 -1.06 51.75 -2.19 63.24 3.82 C 74.73 9.82 83.19 22.23 86 37.2 C 88.81 52.17 85.62 67.89 77.43 79.49",
                    "-1|2|0.38|0 0 6 11 48 48|M 7.59 29.53 C 13.49 9.17 28.52 -4.79 45.75 -5.93 C 62.98 -7.06 79.08 4.85 86.65 24.33 C 94.21 43.8 91.77 67.07 80.45 83.43",
                    "-1|3|0.38|0 0 6 12 48 48|M 9.5 13.59 C 19.47 -4.59 36.48 -14.26 53.73 -11.55 C 70.98 -8.85 85.65 5.79 91.88 26.5 C 98.11 47.21 94.87 70.62 83.47 87.36",
                    "2|-1|1|0 0 4 8 48 48|M 92.6 48 C 92.6 48.33 92.33 48.6 92 48.6 C 91.67 48.6 91.4 48.33 91.4 48 C 91.4 47.67 91.67 47.4 92 47.4 C 92.33 47.4 92.6 47.67 92.6 48 Z",
                    "3|-1|1|0 0 4 8.5 48 48|M 86.71 68 C 86.71 68.33 86.44 68.6 86.11 68.6 C 85.77 68.6 85.51 68.33 85.51 68 C 85.51 67.67 85.77 67.4 86.11 67.4 C 86.44 67.4 86.71 67.67 86.71 68 Z",
                    "4|-1|1|0 0 4 9 48 48|M 70.6 82.64 C 70.6 82.97 70.33 83.24 70 83.24 C 69.67 83.24 69.4 82.97 69.4 82.64 C 69.4 82.31 69.67 82.04 70 82.04 C 70.33 82.04 70.6 82.31 70.6 82.64 Z",
                    "2|-1|1|0 0 4 9.5 48 48|M 48.6 88 C 48.6 88.33 48.33 88.6 48 88.6 C 47.67 88.6 47.4 88.33 47.4 88 C 47.4 87.67 47.67 87.4 48 87.4 C 48.33 87.4 48.6 87.67 48.6 88 Z",
                    "3|-1|1|0 0 4 10 48 48|M 26.6 82.64 C 26.6 82.97 26.33 83.24 26 83.24 C 25.67 83.24 25.4 82.97 25.4 82.64 C 25.4 82.31 25.67 82.04 26 82.04 C 26.33 82.04 26.6 82.31 26.6 82.64 Z",
                    "4|-1|1|0 0 4 10.5 48 48|M 10.49 68 C 10.49 68.33 10.23 68.6 9.89 68.6 C 9.56 68.6 9.29 68.33 9.29 68 C 9.29 67.67 9.56 67.4 9.89 67.4 C 10.23 67.4 10.49 67.67 10.49 68 Z",
                    "2|-1|1|0 0 4 11 48 48|M 4.6 48 C 4.6 48.33 4.33 48.6 4 48.6 C 3.67 48.6 3.4 48.33 3.4 48 C 3.4 47.67 3.67 47.4 4 47.4 C 4.33 47.4 4.6 47.67 4.6 48 Z",
                    "3|-1|1|0 0 4 11.5 48 48|M 10.49 28 C 10.49 28.33 10.23 28.6 9.89 28.6 C 9.56 28.6 9.29 28.33 9.29 28 C 9.29 27.67 9.56 27.4 9.89 27.4 C 10.23 27.4 10.49 27.67 10.49 28 Z",
                    "4|-1|1|0 0 4 12 48 48|M 26.6 13.36 C 26.6 13.69 26.33 13.96 26 13.96 C 25.67 13.96 25.4 13.69 25.4 13.36 C 25.4 13.03 25.67 12.76 26 12.76 C 26.33 12.76 26.6 13.03 26.6 13.36 Z",
                    "2|-1|1|0 0 4 12.5 48 48|M 48.6 8 C 48.6 8.33 48.33 8.6 48 8.6 C 47.67 8.6 47.4 8.33 47.4 8 C 47.4 7.67 47.67 7.4 48 7.4 C 48.33 7.4 48.6 7.67 48.6 8 Z",
                    "3|-1|1|0 0 4 13 48 48|M 70.6 13.36 C 70.6 13.69 70.33 13.96 70 13.96 C 69.67 13.96 69.4 13.69 69.4 13.36 C 69.4 13.03 69.67 12.76 70 12.76 C 70.33 12.76 70.6 13.03 70.6 13.36 Z",
                    "4|-1|1|0 0 4 13.5 48 48|M 86.71 28 C 86.71 28.33 86.44 28.6 86.11 28.6 C 85.77 28.6 85.51 28.33 85.51 28 C 85.51 27.67 85.77 27.4 86.11 27.4 C 86.44 27.4 86.71 27.67 86.71 28 Z"
                ]}}
        case "Vino":
            return {id:nombre, particula:"M 12 1 C 12 5 17 2 20 4 M 4 9 C 4 4 12 4 12 9 C 12 13 4 13 4 9 Z M 13 9 C 13 4 22 5 22 9 C 22 13 13 13 13 9 Z M 8 17 C 8 12 17 12 17 17 C 17 24 8 24 8 17 Z", vx:[-13, 19], vy:[10, 30], spin:0.035, sway:3,
                escena:{nombre:nombre, paleta:"47122C 762042 9B4564 C57E78 E9B576", opacidades:[95,108,124,145,166], capas:[
                    "0|-1|1|0 0 0 0 0 0|M -1 75 C 32 45 62 101 98 50 L 98 98 L -1 98 Z|1",
                    "-1|1|1.7|0 0 0 0 0 0|M -9 98 C 13 80 63 72 72 67",
                    "-1|2|1.7|0 0 0 0 0 0|M 6 98 C 23 80 63 72 72 67",
                    "-1|1|1.7|0 0 0 0 0 0|M 21 98 C 33 80 63 72 72 67",
                    "-1|2|1.7|0 0 0 0 0 0|M 36 98 C 43 80 63 72 72 67",
                    "-1|1|1.7|0 0 0 0 0 0|M 51 98 C 53 80 63 72 72 67",
                    "-1|2|1.7|0 0 0 0 0 0|M 66 98 C 63 80 63 72 72 67",
                    "-1|1|1.7|0 0 0 0 0 0|M 81 98 C 73 80 63 72 72 67",
                    "-1|3|0.64|0 0 0 0 0 0|M 60 -3 C 67 22 96 10 87 40 C 83 51 75 41 79 35 C 81 32 84 35 82 37 M 0 49 C 4 70 10 56 16 75",
                    "2|-1|1|0 0 0 0 0 0|M 78 14 C 61 17 71 36 60 33 C 59 25 64 11 78 14 Z M 85 22 C 92 23 96 33 97 41 C 91 38 84 37 85 22 Z",
                    "4|-1|1|0 0 0 3.8 73 16 0.23 0.23|M 73 14 C 73.24 15.54 73.36 15.76 74.64 16 C 73.36 16.24 73.24 16.46 73 18 C 72.76 16.46 72.64 16.24 71.36 16 C 72.64 15.76 72.76 15.54 73 14 Z",
                    "4|-1|1|0 0 0 4.43 8 63 0.23 0.23|M 8 61 C 8.24 62.54 8.36 62.76 9.64 63 C 8.36 63.24 8.24 63.46 8 65 C 7.76 63.46 7.64 63.24 6.36 63 C 7.64 62.76 7.76 62.54 8 61 Z",
                    "4|-1|1|0 0 0 5.06 86 42 0.23 0.23|M 86 40.4 C 86.19 41.63 86.29 41.81 87.31 42 C 86.29 42.19 86.19 42.37 86 43.6 C 85.81 42.37 85.71 42.19 84.69 42 C 85.71 41.81 85.81 41.63 86 40.4 Z"
                ]}}
        case "⚡ V O I D ⚡":
            return {id:nombre, particula:"M 1 2 L 11 5 L 10 11 L 4 14 Z M 14 5 L 23 12 L 16 22 L 12 15 Z M 2 19 L 8 17 L 10 21", vx:[-11,5], vy:[-5,11], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"130306 3A090A 811519 DF3034 FF7161", opacidades:[118,130,133,165,182], capas:[
                "1|-1|1|0 0 0 0 0 0|M 19.20 15.00 C 19.20 20.14 15.98 24.30 12.00 24.30 C 8.02 24.30 4.80 20.14 4.80 15.00 C 4.80 9.86 8.02 5.70 12.00 5.70 C 15.98 5.70 19.20 9.86 19.20 15.00 Z",
                "-1|2|0.37|0 0 0 0 0 0|M 4 15 C 4 10.04 20 10.04 20 15 C 20 19.96 4 19.96 4 15",
                "-1|3|0.37|0 0 0 0 0 0|M -1 15 C -1 6.94 25 6.94 25 15 C 25 23.06 -1 23.06 -1 15",
                "-1|2|0.37|0 0 8 7.85 12 15|M -8 15 C -8 2.60 32 2.60 32 15 C 32 27.40 -8 27.40 -8 15",
                "-1|3|0.37|0 0 0 0 0 0|M -16 15 C -16 -2.36 40 -2.36 40 15 C 40 32.36 -16 32.36 -16 15",
                "-1|3|0.57|2.43 0.6 0 7.85 48 48|M 72 83 C 79 77 92 97 99 83",
                "2|-1|1|0 0 0 0 0 0|M 19.36 73.99 C 19.36 74.34 19.15 74.62 18.90 74.62 C 18.65 74.62 18.44 74.34 18.44 73.99 C 18.44 73.65 18.65 73.37 18.90 73.37 C 19.15 73.37 19.36 73.65 19.36 73.99 Z",
                "3|-1|1|0 0 0 0 0 0|M 17.44 31.21 C 17.44 31.59 17.23 31.89 16.98 31.89 C 16.73 31.89 16.52 31.59 16.52 31.21 C 16.52 30.84 16.73 30.54 16.98 30.54 C 17.23 30.54 17.44 30.84 17.44 31.21 Z",
                "4|-1|1|0 0 0 0 0 0|M 76.07 66.59 C 76.07 66.92 75.89 67.19 75.65 67.19 C 75.42 67.19 75.23 66.92 75.23 66.59 C 75.23 66.26 75.42 65.99 75.65 65.99 C 75.89 65.99 76.07 66.26 76.07 66.59 Z",
                "2|-1|1|0 0 0 0 0 0|M 12.80 36.70 C 12.80 36.91 12.61 37.08 12.37 37.08 C 12.14 37.08 11.95 36.91 11.95 36.70 C 11.95 36.50 12.14 36.33 12.37 36.33 C 12.61 36.33 12.80 36.50 12.80 36.70 Z",
                "3|-1|1|0 0 0 0 0 0|M 95.02 85.37 C 95.02 85.73 94.87 86.02 94.68 86.02 C 94.49 86.02 94.34 85.73 94.34 85.37 C 94.34 85.01 94.49 84.71 94.68 84.71 C 94.87 84.71 95.02 85.01 95.02 85.37 Z",
                "4|-1|1|0 0 0 0 0 0|M 84.99 86.64 C 84.99 86.88 84.83 87.07 84.64 87.07 C 84.45 87.07 84.30 86.88 84.30 86.64 C 84.30 86.40 84.45 86.21 84.64 86.21 C 84.83 86.21 84.99 86.40 84.99 86.64 Z",
                "2|-1|1|0 0 0 0 0 0|M 89.47 64.72 C 89.47 65.18 89.12 65.56 88.69 65.56 C 88.25 65.56 87.90 65.18 87.90 64.72 C 87.90 64.26 88.25 63.88 88.69 63.88 C 89.12 63.88 89.47 64.26 89.47 64.72 Z",
                "-1|4|0.44|2.43 0.6 0 7.85 48 48|M 9.47 39.70 L 11.77 40.39 L 11.54 41.77 L 10.16 42.46 Z M 12.46 40.39 L 14.53 42.00 L 12.92 44.30 L 12.00 42.69 Z M 9.70 43.61 L 11.08 43.15 L 11.54 44.07",
                "-1|2|0.44|0 0 0 0 0 0|M 80.70 79.00 L 83.70 79.90 L 83.40 81.70 L 81.60 82.60 Z M 84.60 79.90 L 87.30 82.00 L 85.20 85.00 L 84.00 82.90 Z M 81.00 84.10 L 82.80 83.50 L 83.40 84.70"
                ]}}
        case "♪ Spotify":
            return {id:nombre, particula:"M 2 9 C 9 3 18 4 23 8 M 4 14 C 9 10 17 10 21 13 M 6 19 C 11 16 15 16 19 18 M 2 5 L 4 4", vx:[-4,6], vy:[18,41], spin:0.005, sway:0.9,
                escena:{nombre:nombre, paleta:"103627 1A593B 249F62 48E487 B6FFDC", opacidades:[118,130,133,165,182], capas:[
                "-1|1|0.72|0 0 0 0 0 0|M 0 11 L 3 11 L 8 8 L 13 8",
                "4|-1|1|0 0 0 0 0 0|M 13.47 8.00 C 13.47 8.47 13.26 8.86 13.00 8.86 C 12.74 8.86 12.53 8.47 12.53 8.00 C 12.53 7.53 12.74 7.14 13.00 7.14 C 13.26 7.14 13.47 7.53 13.47 8.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 5 11 L 6.30 11",
                "-1|2|0.72|0 0 0 0 0 0|M 0 28 L 6 28 L 11 21 L 16 21",
                "4|-1|1|0 0 0 0 0 0|M 16.47 21.00 C 16.47 21.47 16.26 21.86 16.00 21.86 C 15.74 21.86 15.53 21.47 15.53 21.00 C 15.53 20.53 15.74 20.14 16.00 20.14 C 16.26 20.14 16.47 20.53 16.47 21.00 Z",
                "-1|3|0.72|0 0 0 0 0 0|M 0 100 L 9 100 L 14 93 L 19 93",
                "4|-1|1|0 0 0 0 0 0|M 19.47 93.00 C 19.47 93.47 19.26 93.86 19.00 93.86 C 18.74 93.86 18.53 93.47 18.53 93.00 C 18.53 92.53 18.74 92.14 19.00 92.14 C 19.26 92.14 19.47 92.53 19.47 93.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 11 100 L 12.30 100",
                "-1|1|0.72|0 0 0 0 0 0|M 0 96 L 12 96 L 17 89 L 22 89",
                "4|-1|1|0 0 0 0 0 0|M 22.47 89.00 C 22.47 89.47 22.26 89.86 22.00 89.86 C 21.74 89.86 21.53 89.47 21.53 89.00 C 21.53 88.53 21.74 88.14 22.00 88.14 C 22.26 88.14 22.47 88.53 22.47 89.00 Z",
                "-1|2|0.72|0 0 0 0 0 0|M 0 86 L 15 86 L 20 81 L 25 81",
                "4|-1|1|0 0 0 0 0 0|M 25.47 81.00 C 25.47 81.47 25.26 81.86 25.00 81.86 C 24.74 81.86 24.53 81.47 24.53 81.00 C 24.53 80.53 24.74 80.14 25.00 80.14 C 25.26 80.14 25.47 80.53 25.47 81.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 17 86 L 18.30 86",
                "0|-1|1|0 0 0 0 0 0|M 0.00 84.00 L 2.70 84.00 L 2.70 96.00 L 0.00 96.00 Z",
                "1|-1|1|0 0 0 0 0 0|M 3.20 90.00 L 5.90 90.00 L 5.90 96.00 L 3.20 96.00 Z",
                "2|-1|1|0 0 0 0 0 0|M 6.40 79.00 L 9.10 79.00 L 9.10 96.00 L 6.40 96.00 Z",
                "0|-1|1|0 0 0 0 0 0|M 9.60 84.00 L 12.30 84.00 L 12.30 96.00 L 9.60 96.00 Z",
                "-1|1|0.72|0 0 0 0 0 0|M 96 17 L 93 17 L 88 10 L 83 10",
                "4|-1|1|0 0 0 0 0 0|M 83.47 10.00 C 83.47 10.47 83.26 10.86 83.00 10.86 C 82.74 10.86 82.53 10.47 82.53 10.00 C 82.53 9.53 82.74 9.14 83.00 9.14 C 83.26 9.14 83.47 9.53 83.47 10.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 91 17 L 89.70 17",
                "-1|2|0.72|0 0 0 0 0 0|M 96 20 L 90 20 L 85 13 L 80 13",
                "4|-1|1|0 0 0 0 0 0|M 80.47 13.00 C 80.47 13.47 80.26 13.86 80.00 13.86 C 79.74 13.86 79.53 13.47 79.53 13.00 C 79.53 12.53 79.74 12.14 80.00 12.14 C 80.26 12.14 80.47 12.53 80.47 13.00 Z",
                "-1|3|0.72|0 0 0 0 0 0|M 96 87 L 87 87 L 82 84 L 77 84",
                "4|-1|1|0 0 0 0 0 0|M 77.47 84.00 C 77.47 84.47 77.26 84.86 77.00 84.86 C 76.74 84.86 76.53 84.47 76.53 84.00 C 76.53 83.53 76.74 83.14 77.00 83.14 C 77.26 83.14 77.47 83.53 77.47 84.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 85 87 L 83.70 87",
                "-1|1|0.72|0 0 0 0 0 0|M 96 94 L 84 94 L 79 89 L 74 89",
                "4|-1|1|0 0 0 0 0 0|M 74.47 89.00 C 74.47 89.47 74.26 89.86 74.00 89.86 C 73.74 89.86 73.53 89.47 73.53 89.00 C 73.53 88.53 73.74 88.14 74.00 88.14 C 74.26 88.14 74.47 88.53 74.47 89.00 Z",
                "-1|2|0.72|0 0 0 0 0 0|M 96 88 L 81 88 L 76 83 L 71 83",
                "4|-1|1|0 0 0 0 0 0|M 71.47 83.00 C 71.47 83.47 71.26 83.86 71.00 83.86 C 70.74 83.86 70.53 83.47 70.53 83.00 C 70.53 82.53 70.74 82.14 71.00 82.14 C 71.26 82.14 71.47 82.53 71.47 83.00 Z",
                "-1|4|0.68|3.76 0.6 0 8.33 48 48|M 79 88 L 77.70 88",
                "0|-1|1|0 0 0 0 0 0|M 96.00 79.00 L 93.30 79.00 L 93.30 96.00 L 96.00 96.00 Z",
                "1|-1|1|0 0 0 0 0 0|M 92.80 80.00 L 90.10 80.00 L 90.10 96.00 L 92.80 96.00 Z",
                "2|-1|1|0 0 0 0 0 0|M 89.60 80.00 L 86.90 80.00 L 86.90 96.00 L 89.60 96.00 Z",
                "0|-1|1|0 0 0 0 0 0|M 86.40 76.00 L 83.70 76.00 L 83.70 96.00 L 86.40 96.00 Z",
                "-1|4|0.44|3.76 0.6 0 8.33 48 48|M 5.70 12.31 C 7.31 10.93 9.38 11.16 10.53 12.08 M 6.16 13.46 C 7.31 12.54 9.15 12.54 10.07 13.23 M 6.62 14.61 C 7.77 13.92 8.69 13.92 9.61 14.38 M 5.70 11.39 L 6.16 11.16",
                "-1|2|0.44|0 0 0 0 0 0|M 85.00 81.10 C 87.10 79.30 89.80 79.60 91.30 80.80 M 85.60 82.60 C 87.10 81.40 89.50 81.40 90.70 82.30 M 86.20 84.10 C 87.70 83.20 88.90 83.20 90.10 83.80 M 85.00 79.90 L 85.60 79.60"
                ]}}
        case "☆ Sky":
            return {id:nombre, particula:"M 12 1 L 22 9 L 12 17 L 2 9 Z M 12 1 L 12 17 C 21 20 8 20 15 23 M 2 9 L 22 9", vx:[14, 34], vy:[-17, -4], spin:0.009, sway:2.4,
                escena:{nombre:nombre, paleta:"84BBDC B1DCF3 FFFFFF 5792BB 5FA897 EFBA63 457EAD", opacidades:[122,158,218,153,167,212,150], capas:[
                    "3|0|0.25|0 -1.3 1 6.545454545454545 12 80|M 1.92 80 L 21.36 80 L 16.32 87.2 L 13.44 91.52 L 9.84 87.2 L 6.24 86.48 Z|1",
                    "0|-1|1|0 -1.3 1 6.545454545454545 12 80|M 4.08 80.72 L 13.44 90.08 L 9.84 82.16 Z",
                    "4|2|0.55|0 -1.3 1 6.545454545454545 12 80|M 22.08 80 C 22.08 81.2 17.57 82.16 12 82.16 C 6.43 82.16 1.92 81.2 1.92 80 C 1.92 78.8 6.43 77.84 12 77.84 C 17.57 77.84 22.08 78.8 22.08 80 Z|1",
                    "-1|6|0.78|0 -1.3 1 6.545454545454545 12 80|M 8.4 80 L 8.4 73.52",
                    "4|-1|1|0 -1.3 1 6.545454545454545 12 80|M 6.24 76.4 L 8.4 71.36 L 10.56 76.4 Z",
                    "-1|6|0.78|0 -1.3 1 6.545454545454545 12 80|M 13.44 80 L 13.44 69.92",
                    "4|-1|1|0 -1.3 1 6.545454545454545 12 80|M 11.28 72.8 L 13.44 67.76 L 15.6 72.8 Z",
                    "-1|6|0.78|0 -1.3 1 6.545454545454545 12 80|M 17.04 80 L 17.04 74.96",
                    "4|-1|1|0 -1.3 1 6.545454545454545 12 80|M 14.88 77.84 L 17.04 72.8 L 19.2 77.84 Z",
                    "3|0|0.25|0 -1.3 1 9.90909090909091 86 18|M 79.14 18 L 92.37 18 L 88.94 22.9 L 86.98 25.84 L 84.53 22.9 L 82.08 22.41 Z|1",
                    "0|-1|1|0 -1.3 1 9.90909090909091 86 18|M 80.61 18.49 L 86.98 24.86 L 84.53 19.47 Z",
                    "4|2|0.55|0 -1.3 1 9.90909090909091 86 18|M 92.86 18 C 92.86 18.81 89.79 19.47 86 19.47 C 82.21 19.47 79.14 18.81 79.14 18 C 79.14 17.19 82.21 16.53 86 16.53 C 89.79 16.53 92.86 17.19 92.86 18 Z|1",
                    "-1|6|0.78|0 -1.3 1 9.90909090909091 86 18|M 83.55 18 L 83.55 13.59",
                    "4|-1|1|0 -1.3 1 9.90909090909091 86 18|M 82.08 15.55 L 83.55 12.12 L 85.02 15.55 Z",
                    "-1|6|0.78|0 -1.3 1 9.90909090909091 86 18|M 86.98 18 L 86.98 11.14",
                    "4|-1|1|0 -1.3 1 9.90909090909091 86 18|M 85.51 13.1 L 86.98 9.67 L 88.45 13.1 Z",
                    "-1|6|0.78|0 -1.3 1 9.90909090909091 86 18|M 89.43 18 L 89.43 14.57",
                    "4|-1|1|0 -1.3 1 9.90909090909091 86 18|M 87.96 16.53 L 89.43 13.1 L 90.9 16.53 Z",
                    "3|0|0.25|0 -1.3 1 9.59090909090909 79 85|M 74.38 85 L 83.29 85 L 80.98 88.3 L 79.66 90.28 L 78.01 88.3 L 76.36 87.97 Z|1",
                    "0|-1|1|0 -1.3 1 9.59090909090909 79 85|M 75.37 85.33 L 79.66 89.62 L 78.01 85.99 Z",
                    "4|2|0.55|0 -1.3 1 9.59090909090909 79 85|M 83.62 85 C 83.62 85.55 81.55 85.99 79 85.99 C 76.45 85.99 74.38 85.55 74.38 85 C 74.38 84.45 76.45 84.01 79 84.01 C 81.55 84.01 83.62 84.45 83.62 85 Z|1",
                    "-1|6|0.78|0 -1.3 1 9.59090909090909 79 85|M 77.35 85 L 77.35 82.03",
                    "4|-1|1|0 -1.3 1 9.59090909090909 79 85|M 76.36 83.35 L 77.35 81.04 L 78.34 83.35 Z",
                    "-1|6|0.78|0 -1.3 1 9.59090909090909 79 85|M 79.66 85 L 79.66 80.38",
                    "4|-1|1|0 -1.3 1 9.59090909090909 79 85|M 78.67 81.7 L 79.66 79.39 L 80.65 81.7 Z",
                    "-1|6|0.78|0 -1.3 1 9.59090909090909 79 85|M 81.31 85 L 81.31 82.69",
                    "4|-1|1|0 -1.3 1 9.59090909090909 79 85|M 80.32 84.01 L 81.31 81.7 L 82.3 84.01 Z",
                    "1|-1|1|2 0 0 9.620000000000001 6 17|M -2.82 19.68 C -3.66 17.58 -1.98 15.48 0.12 15.9 C 0.96 11.7 8.1 11.7 8.94 15.48 C 11.88 14.22 13.56 15.9 13.14 18 C 15.24 17.58 16.08 20.1 13.98 20.52 L -1.14 20.52 C -2.4 20.52 -2.82 20.1 -2.82 19.68 Z",
                    "2|-1|1|2 0 0 9.620000000000001 6 17|M -2.82 18.68 C -3.66 16.58 -1.98 14.48 0.12 14.9 C 0.96 10.7 8.1 10.7 8.94 14.48 C 11.88 13.22 13.56 14.9 13.14 17 C 15.24 16.58 16.08 19.1 13.98 19.52 L -1.14 19.52 C -2.4 19.52 -2.82 19.1 -2.82 18.68 Z",
                    "1|-1|1|2 0 0 7.86 17 12|M 11.54 14.04 C 11.02 12.74 12.06 11.44 13.36 11.7 C 13.88 9.1 18.3 9.1 18.82 11.44 C 20.64 10.66 21.68 11.7 21.42 13 C 22.72 12.74 23.24 14.3 21.94 14.56 L 12.58 14.56 C 11.8 14.56 11.54 14.3 11.54 14.04 Z",
                    "2|-1|1|2 0 0 7.86 17 12|M 11.54 13.04 C 11.02 11.74 12.06 10.44 13.36 10.7 C 13.88 8.1 18.3 8.1 18.82 10.44 C 20.64 9.66 21.68 10.7 21.42 12 C 22.72 11.74 23.24 13.3 21.94 13.56 L 12.58 13.56 C 11.8 13.56 11.54 13.3 11.54 13.04 Z",
                    "1|-1|1|2 0 0 8.63 88 30|M 81.07 32.32 C 80.41 30.67 81.73 29.02 83.38 29.35 C 84.04 26.05 89.65 26.05 90.31 29.02 C 92.62 28.03 93.94 29.35 93.61 31 C 95.26 30.67 95.92 32.65 94.27 32.98 L 82.39 32.98 C 81.4 32.98 81.07 32.65 81.07 32.32 Z",
                    "2|-1|1|2 0 0 8.63 88 30|M 81.07 31.32 C 80.41 29.67 81.73 28.02 83.38 28.35 C 84.04 25.05 89.65 25.05 90.31 28.02 C 92.62 27.03 93.94 28.35 93.61 30 C 95.26 29.67 95.92 31.65 94.27 31.98 L 82.39 31.98 C 81.4 31.98 81.07 31.65 81.07 31.32 Z",
                    "1|-1|1|2 0 0 7.970000000000001 80 11|M 74.33 13.08 C 73.79 11.73 74.87 10.38 76.22 10.65 C 76.76 7.95 81.35 7.95 81.89 10.38 C 83.78 9.57 84.86 10.65 84.59 12 C 85.94 11.73 86.48 13.35 85.13 13.62 L 75.41 13.62 C 74.6 13.62 74.33 13.35 74.33 13.08 Z",
                    "2|-1|1|2 0 0 7.970000000000001 80 11|M 74.33 12.08 C 73.79 10.73 74.87 9.38 76.22 9.65 C 76.76 6.95 81.35 6.95 81.89 9.38 C 83.78 8.57 84.86 9.65 84.59 11 C 85.94 10.73 86.48 12.35 85.13 12.62 L 75.41 12.62 C 74.6 12.62 74.33 12.35 74.33 12.08 Z",
                    "1|-1|1|2 0 0 10.39 8 89|M -2.29 91.96 C -3.27 89.51 -1.31 87.06 1.14 87.55 C 2.12 82.65 10.45 82.65 11.43 87.06 C 14.86 85.59 16.82 87.55 16.33 90 C 18.78 89.51 19.76 92.45 17.31 92.94 L -0.33 92.94 C -1.8 92.94 -2.29 92.45 -2.29 91.96 Z",
                    "2|-1|1|2 0 0 10.39 8 89|M -2.29 90.96 C -3.27 88.51 -1.31 86.06 1.14 86.55 C 2.12 81.65 10.45 81.65 11.43 86.06 C 14.86 84.59 16.82 86.55 16.33 89 C 18.78 88.51 19.76 91.45 17.31 91.94 L -0.33 91.94 C -1.8 91.94 -2.29 91.45 -2.29 90.96 Z",
                    "1|-1|1|2 0 0 9.620000000000001 22 92|M 13.18 94.68 C 12.34 92.58 14.02 90.48 16.12 90.9 C 16.96 86.7 24.1 86.7 24.94 90.48 C 27.88 89.22 29.56 90.9 29.14 93 C 31.24 92.58 32.08 95.1 29.98 95.52 L 14.86 95.52 C 13.6 95.52 13.18 95.1 13.18 94.68 Z",
                    "2|-1|1|2 0 0 9.620000000000001 22 92|M 13.18 93.68 C 12.34 91.58 14.02 89.48 16.12 89.9 C 16.96 85.7 24.1 85.7 24.94 89.48 C 27.88 88.22 29.56 89.9 29.14 92 C 31.24 91.58 32.08 94.1 29.98 94.52 L 14.86 94.52 C 13.6 94.52 13.18 94.1 13.18 93.68 Z",
                    "1|-1|1|2 0 0 12.04 88 92|M 74.56 95.56 C 73.28 92.36 75.84 89.16 79.04 89.8 C 80.32 83.4 91.2 83.4 92.48 89.16 C 96.96 87.24 99.52 89.8 98.88 93 C 102.08 92.36 103.36 96.2 100.16 96.84 L 77.12 96.84 C 75.2 96.84 74.56 96.2 74.56 95.56 Z",
                    "2|-1|1|2 0 0 12.04 88 92|M 74.56 94.56 C 73.28 91.36 75.84 88.16 79.04 88.8 C 80.32 82.4 91.2 82.4 92.48 88.16 C 96.96 86.24 99.52 88.8 98.88 92 C 102.08 91.36 103.36 95.2 100.16 95.84 L 77.12 95.84 C 75.2 95.84 74.56 95.2 74.56 94.56 Z",
                    "1|-1|1|2 0 0 7.53 66 88|M 61.17 89.92 C 60.71 88.77 61.63 87.62 62.78 87.85 C 63.24 85.55 67.15 85.55 67.61 87.62 C 69.22 86.93 70.14 87.85 69.91 89 C 71.06 88.77 71.52 90.15 70.37 90.38 L 62.09 90.38 C 61.4 90.38 61.17 90.15 61.17 89.92 Z",
                    "2|-1|1|2 0 0 7.53 66 88|M 61.17 88.92 C 60.71 87.77 61.63 86.62 62.78 86.85 C 63.24 84.55 67.15 84.55 67.61 86.62 C 69.22 85.93 70.14 86.85 69.91 88 C 71.06 87.77 71.52 89.15 70.37 89.38 L 62.09 89.38 C 61.4 89.38 61.17 89.15 61.17 88.92 Z",
                    "-1|6|0.51|1.4 -1 0 7 11 27|M 8 27 C 9 26 10 26 11 28 C 12 26 13 26 14 27",
                    "-1|6|0.51|1.4 -1 0 6.68 17 23|M 14.96 23 C 15.64 22.32 16.32 22.32 17 23.68 C 17.68 22.32 18.36 22.32 19.04 23",
                    "-1|6|0.51|1.4 -1 0 6.75 80 73|M 77.75 73 C 78.5 72.25 79.25 72.25 80 73.75 C 80.75 72.25 81.5 72.25 82.25 73",
                    "-1|6|0.51|1.4 -1 0 6.87 88 68|M 85.39 68 C 86.26 67.13 87.13 67.13 88 68.87 C 88.87 67.13 89.74 67.13 90.61 68"
                ]}}
        case "✦ N I K A ✦":
            return {id:nombre, particula:"M 12 4 L 14 8 L 18 7 L 17 11 L 20 13 L 16 15 L 16 19 L 12 17 L 8 19 L 8 15 L 4 13 L 7 10 L 6 7 L 10 8 Z M 12 1 L 12 3 M 12 21 L 12 23", vx:[-5, 11], vy:[-11, 5], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"D49286 FFBB52 FFB43B DE5942 FFF1B3", opacidades:[57,69,69,88,157], capas:[
                    "-1|2|0.65|1 1 0 6 48 70|M -3 72 C 4 70 1 55 10 58 C 17 58 17 74 11 73 C 6 73 9 66 11 67 M 13 73 C 25 57 22 83 32 81 M 99 72 C 92 70 95 55 86 58 C 79 58 79 74 85 73 C 90 73 87 66 85 67 M 83 73 C 71 57 74 83 64 81",
                    "-1|3|0.65|1 1 0 7 48 70|M 2 85 C 9 83 6 68 15 71 C 22 71 22 87 16 86 C 11 86 14 79 16 80 M 18 86 C 30 70 27 96 37 94 M 94 85 C 87 83 90 68 81 71 C 74 71 74 87 80 86 C 85 86 82 79 80 80 M 78 86 C 66 70 69 96 59 94",
                    "-1|1|0.65|0 0 0 0 0 0|M 11.56 35.58 L -7.15 32.28 M 84.44 35.58 L 103.15 32.28",
                    "-1|1|0.65|0 0 0 0 0 0|M 13.69 28.14 L -3.92 21.02 M 82.31 28.14 L 99.92 21.02",
                    "-1|1|0.65|0 0 0 0 0 0|M 17.33 21.31 L 1.57 10.69 M 78.67 21.31 L 94.43 10.69",
                    "-1|1|0.65|0 0 0 0 0 0|M 22.3 15.38 L 9.1 1.72 M 73.7 15.38 L 86.9 1.72",
                    "-1|1|0.65|0 0 0 0 0 0|M 28.39 10.62 L 18.32 -5.49 M 67.61 10.62 L 77.68 -5.49",
                    "-1|1|0.65|0 0 0 0 0 0|M 35.35 7.23 L 28.85 -10.62 M 60.65 7.23 L 67.15 -10.62",
                    "-1|1|0.65|0 0 0 0 0 0|M 42.85 5.36 L 40.21 -13.46 M 53.15 5.36 L 55.79 -13.46",
                    "3|-1|1|0 0 0 3.7 75 60 0.23 0.23|M 75 57.5 C 75.3 59.42 75.45 59.7 77.05 60 C 75.45 60.3 75.3 60.58 75 62.5 C 74.7 60.58 74.55 60.3 72.95 60 C 74.55 59.7 74.7 59.42 75 57.5 Z"
                ]}}
        case "◓ Pokémon":
            return {id:nombre, particula:"M 4 21 L 4 4 L 22 4 L 18 9 L 22 14 L 4 14 M 11 7 L 11 11 M 9 9 L 13 9", vx:[7, 27], vy:[1, 15], spin:0.03, sway:1,
                escena:{nombre:nombre, paleta:"A08EAB 7AA89E 6C968E BB7034 F5B649", opacidades:[60,64,69,92,116], capas:[
                    "-1|2|0.38|0 0 0 0 0 0|M -3 55 C 12 57 8 27 21 26 C 36 27 30 5 35 -3 M 99 55 C 84 57 88 27 75 26 C 60 27 66 5 61 -3",
                    "-1|2|0.38|0 0 0 0 0 0|M -5 51 C 10 53 6 23 19 22 C 34 23 28 1 33 -7 M 101 51 C 86 53 90 23 77 22 C 62 23 68 1 63 -7",
                    "-1|2|0.38|0 0 0 0 0 0|M -7 47 C 8 49 4 19 17 18 C 32 19 26 -3 31 -11 M 103 47 C 88 49 92 19 79 18 C 64 19 70 -3 65 -11",
                    "-1|2|0.38|0 0 0 0 0 0|M -9 43 C 6 45 2 15 15 14 C 30 15 24 -7 29 -15 M 105 43 C 90 45 94 15 81 14 C 66 15 72 -7 67 -15",
                    "-1|3|0.62|0 0 0 0 0 0|M 2 77 L 4 79",
                    "-1|3|0.62|0 0 0 0 0 0|M 9 82.93 L 11 84.44",
                    "-1|3|0.62|0 0 0 0 0 0|M 16 85.92 L 18 86.18",
                    "-1|3|0.62|0 0 0 0 0 0|M 23 84.48 L 25 83.37",
                    "-1|3|0.62|0 0 0 0 0 0|M 30 79.33 L 32 77.4",
                    "-1|3|0.62|0 0 0 0 0 0|M 37 73.02 L 39 71.22",
                    "-1|3|0.62|0 0 0 0 0 0|M 44 68.68 L 46 67.92",
                    "-1|3|0.62|0 0 0 0 0 0|M 51 68.48 L 53 69.12",
                    "-1|3|0.62|0 0 0 0 0 0|M 58 72.5 L 60 74.24",
                    "-1|3|0.62|0 0 0 0 0 0|M 65 78.76 L 67 80.72",
                    "-1|3|0.62|0 0 0 0 0 0|M 72 84.14 L 74 85.36",
                    "-1|3|0.62|0 0 0 0 0 0|M 79 85.98 L 81 85.85",
                    "-1|3|0.62|0 0 0 0 0 0|M 86 83.36 L 88 81.94",
                    "-1|3|0.62|0 0 0 0 0 0|M 93 77.58 L 95 75.59",
                    "4|3|0.51|0 0 0 0 0 0|M 87.5 27 C 87.5 31.42 85.49 35 83 35 C 80.51 35 78.5 31.42 78.5 27 C 78.5 22.58 80.51 19 83 19 C 85.49 19 87.5 22.58 87.5 27 Z|1",
                    "-1|3|0.6|0 0 0 0 0 0|M 83 14 L 83 40 M 76 27 L 90 27"
                ]}}
        case "⚓ One Piece":
            return {id:nombre, particula:"M 12 1 L 15 9 L 23 12 L 15 15 L 12 23 L 9 15 L 1 12 L 9 9 Z M 12 4 L 12 20 M 4 12 L 20 12", vx:[-15, 10], vy:[-22, 0], spin:0.013, sway:2,
                escena:{nombre:nombre, paleta:"244256 587375 7E775E 989156 B1AB96", capas:[
                    "1|-1|1|0 0 0 0 0 0|M 19.20 85.00 C 19.20 90.14 15.98 94.30 12.00 94.30 C 8.02 94.30 4.80 90.14 4.80 85.00 C 4.80 79.86 8.02 75.70 12.00 75.70 C 15.98 75.70 19.20 79.86 19.20 85.00 Z",
                    "-1|2|0.37|0 0 0 0 0 0|M 4 85 C 4 80.04 20 80.04 20 85",
                    "-1|3|0.37|0 0 0 0 0 0|M -1 85 C -1 76.94 25 76.94 25 85",
                    "-1|2|0.37|0 0 8 5.87 12 85|M -8 85 C -8 72.60 32 72.60 32 85",
                    "-1|3|0.37|0 0 0 0 0 0|M -16 85 C -16 67.64 40 67.64 40 85",
                    "1|-1|1|0 0 35 5.87 12 85|M 12.00 85.00 L 35.00 80.00 L 31.00 69.00 Z",
                    "-1|3|0.57|3.69 0.6 0 5.87 48 48|M 72 83 C 79 77 92 97 99 83",
                    "2|-1|1|0 0 0 0 0 0|M 5.62 86.11 C 5.62 86.36 5.31 86.57 4.93 86.57 C 4.55 86.57 4.25 86.36 4.25 86.11 C 4.25 85.85 4.55 85.64 4.93 85.64 C 5.31 85.64 5.62 85.85 5.62 86.11 Z",
                    "3|-1|1|0 0 0 0 0 0|M 84.24 72.42 C 84.24 72.77 84.07 73.05 83.86 73.05 C 83.65 73.05 83.48 72.77 83.48 72.42 C 83.48 72.07 83.65 71.78 83.86 71.78 C 84.07 71.78 84.24 72.07 84.24 72.42 Z",
                    "4|-1|1|0 0 0 0 0 0|M 84.57 35.51 C 84.57 35.79 84.42 36.02 84.24 36.02 C 84.05 36.02 83.90 35.79 83.90 35.51 C 83.90 35.23 84.05 35.00 84.24 35.00 C 84.42 35.00 84.57 35.23 84.57 35.51 Z",
                    "2|-1|1|0 0 0 0 0 0|M 6.70 35.74 C 6.70 36.08 6.55 36.36 6.35 36.36 C 6.16 36.36 6.00 36.08 6.00 35.74 C 6.00 35.41 6.16 35.13 6.35 35.13 C 6.55 35.13 6.70 35.41 6.70 35.74 Z",
                    "3|-1|1|0 0 0 0 0 0|M 3.70 20.68 C 3.70 20.99 3.50 21.25 3.26 21.25 C 3.01 21.25 2.82 20.99 2.82 20.68 C 2.82 20.37 3.01 20.11 3.26 20.11 C 3.50 20.11 3.70 20.37 3.70 20.68 Z",
                    "4|-1|1|0 0 0 0 0 0|M 5.39 7.61 C 5.39 8.02 5.19 8.36 4.95 8.36 C 4.70 8.36 4.50 8.02 4.50 7.61 C 4.50 7.19 4.70 6.86 4.95 6.86 C 5.19 6.86 5.39 7.19 5.39 7.61 Z",
                    "2|-1|1|0 0 0 0 0 0|M 79.83 34.33 C 79.83 34.57 79.46 34.77 79.01 34.77 C 78.56 34.77 78.19 34.57 78.19 34.33 C 78.19 34.09 78.56 33.89 79.01 33.89 C 79.46 33.89 79.83 34.09 79.83 34.33 Z",
                    "-1|4|0.44|3.69 0.6 0 5.87 48 48|M 12.00 10.47 L 12.69 12.31 L 14.53 13.00 L 12.69 13.69 L 12.00 15.53 L 11.31 13.69 L 9.47 13.00 L 11.31 12.31 Z M 12.00 11.16 L 12.00 14.84 M 10.16 13.00 L 13.84 13.00",
                    "-1|2|0.44|0 0 0 0 0 0|M 84.00 30.70 L 84.90 33.10 L 87.30 34.00 L 84.90 34.90 L 84.00 37.30 L 83.10 34.90 L 80.70 34.00 L 83.10 33.10 Z M 84.00 31.60 L 84.00 36.40 M 81.60 34.00 L 86.40 34.00"
                ]}}
        case "➰ Naruto":
            return {id:nombre, particula:"M 2 15 C 6 1 23 4 22 12 C 19 22 7 22 7 15 C 8 8 18 7 18 13 C 18 17 12 18 12 13 M 2 20 L 5 22", vx:[-20, 20], vy:[-11, 2], spin:0.015, sway:3.5,
                escena:{nombre:nombre, paleta:"DE5524 F39A31 FBE194 A12E21 55304B", opacidades:[80,109,130,97,128], capas:[
                    "-1|0|1.8|0 0 0 0 48 48|M -1 69 C 17 80 10 94 32 96",
                    "-1|1|0.4|0 0 0 0 48 48|M -1 65 C 22 76 15 89 41 96 M 5 64 C 23 72 24 88 43 92",
                    "1|-1|1|0.9 -1.4 11 5.7 7 83|M 3.71 83.88 C 4.78 81.08 6.86 80.8 10.29 82.12 C 9.22 84.92 7.14 85.2 3.71 83.88 Z",
                    "1|-1|1|0.9 -1.4 11 6.3 13 90|M 9.6 89.82 C 11.48 87.49 13.54 87.87 16.4 90.18 C 14.52 92.51 12.46 92.13 9.6 89.82 Z",
                    "1|-1|1|0.9 -1.4 11 7.3 23 92|M 20.14 90.14 C 22.94 89.06 24.54 90.42 25.86 93.86 C 23.06 94.94 21.46 93.58 20.14 90.14 Z",
                    "1|-1|1|0.9 -1.4 11 5.6 6 55|M 2.76 56.05 C 3.68 53.2 5.74 52.81 9.24 53.95 C 8.32 56.8 6.26 57.19 2.76 56.05 Z",
                    "-1|0|1.8|0 0 0 0 48 48|M 97 27 C 79 16 86 2 64 0",
                    "-1|1|0.4|0 0 0 0 48 48|M 97 31 C 74 20 81 7 55 0 M 91 32 C 73 24 72 8 53 4",
                    "1|-1|1|0.9 -1.4 11 5.7 89 13|M 92.29 12.12 C 91.22 14.92 89.14 15.2 85.71 13.88 C 86.78 11.08 88.86 10.8 92.29 12.12 Z",
                    "1|-1|1|0.9 -1.4 11 6.3 83 6|M 86.4 6.18 C 84.52 8.51 82.46 8.13 79.6 5.82 C 81.48 3.49 83.54 3.87 86.4 6.18 Z",
                    "1|-1|1|0.9 -1.4 11 7.3 73 4|M 75.86 5.86 C 73.06 6.94 71.46 5.58 70.14 2.14 C 72.94 1.06 74.54 2.42 75.86 5.86 Z",
                    "1|-1|1|0.9 -1.4 11 5.6 90 41|M 93.24 39.95 C 92.32 42.8 90.26 43.19 86.76 42.05 C 87.68 39.2 89.74 38.81 93.24 39.95 Z",
                    "-1|1|0.58|0 0 0 0 48 48|M 2 17 C 14 16 22 8 15 5 C 9 2 6 11 13 9 M 96 81 C 81 80 76 90 81 92 C 86 95 92 88 84 89"
                ]}}
        case "☀ F E N I X ☀":
            return {id:nombre, particula:"M 4 22 C 1 15 11 10 10 4 C 15 8 16 5 18 1 C 27 12 18 21 12 22 M 9 21 C 9 16 14 14 16 10", vx:[-14,20], vy:[-55,-24], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"E7A271 F8BF73 FFE596 D55824 99321C", opacidades:[118,130,133,165,182], capas:[
                "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 76.00 L 4.00 83.52 L 11.00 77.23 L 18.00 84.67 L 25.00 80.93 L 32.00 84.62 L 39.00 85.89 L 46.00 86.79 L 53.00 84.00 L 60.00 85.39 L 67.00 85.55 L 74.00 85.16 L 81.00 78.03 L 88.00 79.28 L 95.00 84.10 L 102.00 73.00 L 103.00 98.00 Z",
                "-1|3|0.46|0 0 0 0 0 0|M -3.00 76.00 L 4.00 83.52 L 11.00 77.23 L 18.00 84.67 L 25.00 80.93 L 32.00 84.62 L 39.00 85.89 L 46.00 86.79 L 53.00 84.00 L 60.00 85.39 L 67.00 85.55 L 74.00 85.16 L 81.00 78.03 L 88.00 79.28 L 95.00 84.10 L 102.00 73.00",
                "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 84.00 L 4.00 88.63 L 11.00 87.54 L 18.00 87.33 L 25.00 91.92 L 32.00 90.62 L 39.00 93.06 L 46.00 92.39 L 53.00 91.26 L 60.00 90.09 L 67.00 89.80 L 74.00 85.02 L 81.00 82.17 L 88.00 88.45 L 95.00 84.26 L 102.00 79.00 L 103.00 98.00 Z",
                "-1|3|0.46|0 0 0 0 0 0|M -3.00 84.00 L 4.00 88.63 L 11.00 87.54 L 18.00 87.33 L 25.00 91.92 L 32.00 90.62 L 39.00 93.06 L 46.00 92.39 L 53.00 91.26 L 60.00 90.09 L 67.00 89.80 L 74.00 85.02 L 81.00 82.17 L 88.00 88.45 L 95.00 84.26 L 102.00 79.00",
                "2|3|0.42|0 0 0 0 0 0|M 3.91 88.00 L 7.00 74.00 L 10.09 85.00 L 8.00 89.00 Z",
                "-1|4|0.34|0 0 0 0 0 0|M 7 74 L 8 89",
                "2|3|0.42|0 0 0 0 0 0|M 11.97 88.00 L 15.00 74.00 L 18.03 85.00 L 16.00 89.00 Z",
                "-1|4|0.34|0 0 0 0 0 0|M 15 74 L 16 89",
                "2|3|0.42|0 0 0 0 0 0|M 78.64 85.00 L 83.00 71.00 L 87.36 82.00 L 84.00 86.00 Z",
                "-1|4|0.34|0 0 0 0 0 0|M 83 71 L 84 86",
                "2|3|0.42|0 0 0 0 0 0|M 88.13 87.00 L 91.00 73.00 L 93.87 84.00 L 92.00 88.00 Z",
                "-1|4|0.34|0 0 0 0 0 0|M 91 73 L 92 88",
                "-1|4|0.44|1.37 0.6 0 6.89 48 48|M 10.16 15.30 C 9.47 13.69 11.77 12.54 11.54 11.16 C 12.69 12.08 12.92 11.39 13.38 10.47 C 15.45 13.00 13.38 15.07 12.00 15.30 M 11.31 15.07 C 11.31 13.92 12.46 13.46 12.92 12.54",
                "-1|2|0.44|0 0 0 0 0 0|M 81.60 85.00 C 80.70 82.90 83.70 81.40 83.40 79.60 C 84.90 80.80 85.20 79.90 85.80 78.70 C 88.50 82.00 85.80 84.70 84.00 85.00 M 83.10 84.70 C 83.10 83.20 84.60 82.60 85.20 81.40"
                ]}}
        case "⛏ Minecraft":
            return {id:nombre, particula:"M 12 1 L 22 6 L 22 17 L 12 23 L 2 17 L 2 6 Z M 2 6 L 12 12 L 22 6 M 12 12 L 12 23", vx:[4, 24], vy:[4, 18], spin:0.03, sway:1,
                escena:{nombre:nombre, paleta:"46422C 655F39 777A3F 61A40B B3A771", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 75.00 L 4.00 75.00 L 4.00 84.00 L 11.00 84.00 L 11.00 81.00 L 18.00 81.00 L 18.00 84.00 L 25.00 84.00 L 25.00 84.00 L 32.00 84.00 L 32.00 87.00 L 39.00 87.00 L 39.00 87.00 L 46.00 87.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 87.00 L 67.00 87.00 L 67.00 84.00 L 74.00 84.00 L 74.00 84.00 L 81.00 84.00 L 81.00 78.00 L 88.00 78.00 L 88.00 81.00 L 95.00 81.00 L 95.00 81.00 L 102.00 81.00 L 102.00 81.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 75.00 L 4.00 75.00 L 4.00 84.00 L 11.00 84.00 L 11.00 81.00 L 18.00 81.00 L 18.00 84.00 L 25.00 84.00 L 25.00 84.00 L 32.00 84.00 L 32.00 87.00 L 39.00 87.00 L 39.00 87.00 L 46.00 87.00 L 46.00 87.00 L 53.00 87.00 L 53.00 84.00 L 60.00 84.00 L 60.00 87.00 L 67.00 87.00 L 67.00 84.00 L 74.00 84.00 L 74.00 84.00 L 81.00 84.00 L 81.00 78.00 L 88.00 78.00 L 88.00 81.00 L 95.00 81.00 L 95.00 81.00 L 102.00 81.00 L 102.00 81.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 84.00 L 4.00 84.00 L 4.00 84.00 L 11.00 84.00 L 11.00 90.00 L 18.00 90.00 L 18.00 87.00 L 25.00 87.00 L 25.00 90.00 L 32.00 90.00 L 32.00 90.00 L 39.00 90.00 L 39.00 90.00 L 46.00 90.00 L 46.00 93.00 L 53.00 93.00 L 53.00 93.00 L 60.00 93.00 L 60.00 93.00 L 67.00 93.00 L 67.00 93.00 L 74.00 93.00 L 74.00 90.00 L 81.00 90.00 L 81.00 84.00 L 88.00 84.00 L 88.00 84.00 L 95.00 84.00 L 95.00 90.00 L 102.00 90.00 L 102.00 84.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 84.00 L 4.00 84.00 L 4.00 84.00 L 11.00 84.00 L 11.00 90.00 L 18.00 90.00 L 18.00 87.00 L 25.00 87.00 L 25.00 90.00 L 32.00 90.00 L 32.00 90.00 L 39.00 90.00 L 39.00 90.00 L 46.00 90.00 L 46.00 93.00 L 53.00 93.00 L 53.00 93.00 L 60.00 93.00 L 60.00 93.00 L 67.00 93.00 L 67.00 93.00 L 74.00 93.00 L 74.00 90.00 L 81.00 90.00 L 81.00 84.00 L 88.00 84.00 L 88.00 84.00 L 95.00 84.00 L 95.00 90.00 L 102.00 90.00 L 102.00 84.00",
                    "-1|4|0.44|3.12 0.6 0 7.55 48 48|M 12.00 10.47 L 14.30 11.62 L 14.30 14.15 L 12.00 15.53 L 9.70 14.15 L 9.70 11.62 Z M 9.70 11.62 L 12.00 13.00 L 14.30 11.62 M 12.00 13.00 L 12.00 15.53",
                    "-1|2|0.44|0 0 0 0 0 0|M 84.00 78.70 L 87.00 80.20 L 87.00 83.50 L 84.00 85.30 L 81.00 83.50 L 81.00 80.20 Z M 81.00 80.20 L 84.00 82.00 L 87.00 80.20 M 84.00 82.00 L 84.00 85.30"
                ]}}
        case "▣ Matrix":
            return {id:nombre, particula:"M 4 3 L 12 3 L 12 11 L 4 11 Z M 16 12 L 19 9 L 19 21 M 5 16 L 10 16 L 7 22", vx:[-2, 8], vy:[16, 39], spin:0.005, sway:0.9,
                escena:{nombre:nombre, paleta:"0E5B36 067744 0FAD54 3ADA78 ADFEBF", flujo:"lluvia", opacidades:[65,72,67,86,109], capas:[
                    "-1|0|0.4|0 0 0 0 0 0|M 2 -13.2 L 2.6 -14 L 2.6 -11.4 M 2 -10 L 3.15 -10 L 3.15 -7.36 L 2 -7.36 Z M 2 -6 L 3.15 -6 L 2.58 -3.24 L 2.58 -6.4 M 2 -1.2 L 2.6 -2 L 2.6 0.6 M 2 2 L 3.15 2 L 3.15 4.64 L 2 4.64 Z M 2 6 L 3.15 6 L 2.58 8.76 L 2.58 5.6 M 2 10.8 L 2.6 10 L 2.6 12.6 M 2 14 L 3.15 14 L 3.15 16.64 L 2 16.64 Z M 2 18 L 3.15 18 L 2.58 20.76 L 2.58 17.6 M 2 22.8 L 2.6 22 L 2.6 24.6 M 2 26 L 3.15 26 L 3.15 28.64 L 2 28.64 Z M 2 30 L 3.15 30 L 2.58 32.76 L 2.58 29.6 M 2 34.8 L 2.6 34 L 2.6 36.6 M 2 38 L 3.15 38 L 3.15 40.64 L 2 40.64 Z M 2 42 L 3.15 42 L 2.58 44.76 L 2.58 41.6 M 2 46.8 L 2.6 46 L 2.6 48.6 M 2 50 L 3.15 50 L 3.15 52.64 L 2 52.64 Z M 2 54 L 3.15 54 L 2.58 56.76 L 2.58 53.6 M 2 58.8 L 2.6 58 L 2.6 60.6 M 2 62 L 3.15 62 L 3.15 64.64 L 2 64.64 Z M 2 66 L 3.15 66 L 2.58 68.76 L 2.58 65.6 M 2 70.8 L 2.6 70 L 2.6 72.6 M 2 74 L 3.15 74 L 3.15 76.64 L 2 76.64 Z M 2 78 L 3.15 78 L 2.58 80.76 L 2.58 77.6 M 2 82.8 L 2.6 82 L 2.6 84.6 M 2 86 L 3.15 86 L 3.15 88.64 L 2 88.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 7.7 3 L 8.85 3 L 8.85 5.64 L 7.7 5.64 Z M 7.7 7 L 8.85 7 L 8.28 9.76 L 8.28 6.6 M 7.7 11.8 L 8.3 11 L 8.3 13.6 M 7.7 15 L 8.85 15 L 8.85 17.64 L 7.7 17.64 Z M 7.7 19 L 8.85 19 L 8.28 21.76 L 8.28 18.6 M 7.7 23.8 L 8.3 23 L 8.3 25.6 M 7.7 27 L 8.85 27 L 8.85 29.64 L 7.7 29.64 Z M 7.7 31 L 8.85 31 L 8.28 33.76 L 8.28 30.6 M 7.7 35.8 L 8.3 35 L 8.3 37.6 M 7.7 39 L 8.85 39 L 8.85 41.64 L 7.7 41.64 Z M 7.7 43 L 8.85 43 L 8.28 45.76 L 8.28 42.6 M 7.7 47.8 L 8.3 47 L 8.3 49.6 M 7.7 51 L 8.85 51 L 8.85 53.64 L 7.7 53.64 Z M 7.7 55 L 8.85 55 L 8.28 57.76 L 8.28 54.6 M 7.7 59.8 L 8.3 59 L 8.3 61.6 M 7.7 63 L 8.85 63 L 8.85 65.64 L 7.7 65.64 Z M 7.7 67 L 8.85 67 L 8.28 69.76 L 8.28 66.6 M 7.7 71.8 L 8.3 71 L 8.3 73.6 M 7.7 75 L 8.85 75 L 8.85 77.64 L 7.7 77.64 Z M 7.7 79 L 8.85 79 L 8.28 81.76 L 8.28 78.6 M 7.7 83.8 L 8.3 83 L 8.3 85.6 M 7.7 87 L 8.85 87 L 8.85 89.64 L 7.7 89.64 Z M 7.7 91 L 8.85 91 L 8.28 93.76 L 8.28 90.6 M 7.7 95.8 L 8.3 95 L 8.3 97.6 M 7.7 99 L 8.85 99 L 8.85 101.64 L 7.7 101.64 Z M 7.7 103 L 8.85 103 L 8.28 105.76 L 8.28 102.6",
                    "-1|2|0.4|0 0 0 0 0 0|M 13.4 -9 L 14.55 -9 L 13.97 -6.24 L 13.97 -9.4 M 13.4 -4.2 L 14 -5 L 14 -2.4 M 13.4 -1 L 14.55 -1 L 14.55 1.64 L 13.4 1.64 Z M 13.4 3 L 14.55 3 L 13.97 5.76 L 13.97 2.6 M 13.4 7.8 L 14 7 L 14 9.6 M 13.4 11 L 14.55 11 L 14.55 13.64 L 13.4 13.64 Z M 13.4 15 L 14.55 15 L 13.97 17.76 L 13.97 14.6 M 13.4 19.8 L 14 19 L 14 21.6 M 13.4 23 L 14.55 23 L 14.55 25.64 L 13.4 25.64 Z M 13.4 27 L 14.55 27 L 13.97 29.76 L 13.97 26.6 M 13.4 31.8 L 14 31 L 14 33.6 M 13.4 35 L 14.55 35 L 14.55 37.64 L 13.4 37.64 Z M 13.4 39 L 14.55 39 L 13.97 41.76 L 13.97 38.6 M 13.4 43.8 L 14 43 L 14 45.6 M 13.4 47 L 14.55 47 L 14.55 49.64 L 13.4 49.64 Z M 13.4 51 L 14.55 51 L 13.97 53.76 L 13.97 50.6 M 13.4 55.8 L 14 55 L 14 57.6 M 13.4 59 L 14.55 59 L 14.55 61.64 L 13.4 61.64 Z M 13.4 63 L 14.55 63 L 13.97 65.76 L 13.97 62.6 M 13.4 67.8 L 14 67 L 14 69.6 M 13.4 71 L 14.55 71 L 14.55 73.64 L 13.4 73.64 Z M 13.4 75 L 14.55 75 L 13.97 77.76 L 13.97 74.6 M 13.4 79.8 L 14 79 L 14 81.6 M 13.4 83 L 14.55 83 L 14.55 85.64 L 13.4 85.64 Z M 13.4 87 L 14.55 87 L 13.97 89.76 L 13.97 86.6 M 13.4 91.8 L 14 91 L 14 93.6",
                    "-1|0|0.4|0 0 0 0 0 0|M 19.1 8.8 L 19.7 8 L 19.7 10.6 M 19.1 12 L 20.25 12 L 20.25 14.64 L 19.1 14.64 Z M 19.1 16 L 20.25 16 L 19.68 18.76 L 19.68 15.6 M 19.1 20.8 L 19.7 20 L 19.7 22.6 M 19.1 24 L 20.25 24 L 20.25 26.64 L 19.1 26.64 Z M 19.1 28 L 20.25 28 L 19.68 30.76 L 19.68 27.6 M 19.1 32.8 L 19.7 32 L 19.7 34.6 M 19.1 36 L 20.25 36 L 20.25 38.64 L 19.1 38.64 Z M 19.1 40 L 20.25 40 L 19.68 42.76 L 19.68 39.6 M 19.1 44.8 L 19.7 44 L 19.7 46.6 M 19.1 48 L 20.25 48 L 20.25 50.64 L 19.1 50.64 Z M 19.1 52 L 20.25 52 L 19.68 54.76 L 19.68 51.6 M 19.1 56.8 L 19.7 56 L 19.7 58.6 M 19.1 60 L 20.25 60 L 20.25 62.64 L 19.1 62.64 Z M 19.1 64 L 20.25 64 L 19.68 66.76 L 19.68 63.6 M 19.1 68.8 L 19.7 68 L 19.7 70.6 M 19.1 72 L 20.25 72 L 20.25 74.64 L 19.1 74.64 Z M 19.1 76 L 20.25 76 L 19.68 78.76 L 19.68 75.6 M 19.1 80.8 L 19.7 80 L 19.7 82.6 M 19.1 84 L 20.25 84 L 20.25 86.64 L 19.1 86.64 Z M 19.1 88 L 20.25 88 L 19.68 90.76 L 19.68 87.6 M 19.1 92.8 L 19.7 92 L 19.7 94.6 M 19.1 96 L 20.25 96 L 20.25 98.64 L 19.1 98.64 Z M 19.1 100 L 20.25 100 L 19.68 102.76 L 19.68 99.6 M 19.1 104.8 L 19.7 104 L 19.7 106.6 M 19.1 108 L 20.25 108 L 20.25 110.64 L 19.1 110.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 24.8 -4 L 25.95 -4 L 25.95 -1.36 L 24.8 -1.36 Z M 24.8 0 L 25.95 0 L 25.38 2.76 L 25.38 -0.4 M 24.8 4.8 L 25.4 4 L 25.4 6.6 M 24.8 8 L 25.95 8 L 25.95 10.64 L 24.8 10.64 Z M 24.8 12 L 25.95 12 L 25.38 14.76 L 25.38 11.6 M 24.8 16.8 L 25.4 16 L 25.4 18.6 M 24.8 20 L 25.95 20 L 25.95 22.64 L 24.8 22.64 Z M 24.8 24 L 25.95 24 L 25.38 26.76 L 25.38 23.6 M 24.8 28.8 L 25.4 28 L 25.4 30.6 M 24.8 32 L 25.95 32 L 25.95 34.64 L 24.8 34.64 Z M 24.8 36 L 25.95 36 L 25.38 38.76 L 25.38 35.6 M 24.8 40.8 L 25.4 40 L 25.4 42.6 M 24.8 44 L 25.95 44 L 25.95 46.64 L 24.8 46.64 Z M 24.8 48 L 25.95 48 L 25.38 50.76 L 25.38 47.6 M 24.8 52.8 L 25.4 52 L 25.4 54.6 M 24.8 56 L 25.95 56 L 25.95 58.64 L 24.8 58.64 Z M 24.8 60 L 25.95 60 L 25.38 62.76 L 25.38 59.6 M 24.8 64.8 L 25.4 64 L 25.4 66.6 M 24.8 68 L 25.95 68 L 25.95 70.64 L 24.8 70.64 Z M 24.8 72 L 25.95 72 L 25.38 74.76 L 25.38 71.6 M 24.8 76.8 L 25.4 76 L 25.4 78.6 M 24.8 80 L 25.95 80 L 25.95 82.64 L 24.8 82.64 Z M 24.8 84 L 25.95 84 L 25.38 86.76 L 25.38 83.6 M 24.8 88.8 L 25.4 88 L 25.4 90.6 M 24.8 92 L 25.95 92 L 25.95 94.64 L 24.8 94.64 Z M 24.8 96 L 25.95 96 L 25.38 98.76 L 25.38 95.6",
                    "-1|2|0.4|0 0 0 0 0 0|M 30.5 13 L 31.65 13 L 31.07 15.76 L 31.07 12.6 M 30.5 17.8 L 31.1 17 L 31.1 19.6 M 30.5 21 L 31.65 21 L 31.65 23.64 L 30.5 23.64 Z M 30.5 25 L 31.65 25 L 31.07 27.76 L 31.07 24.6 M 30.5 29.8 L 31.1 29 L 31.1 31.6 M 30.5 33 L 31.65 33 L 31.65 35.64 L 30.5 35.64 Z M 30.5 37 L 31.65 37 L 31.07 39.76 L 31.07 36.6 M 30.5 41.8 L 31.1 41 L 31.1 43.6 M 30.5 45 L 31.65 45 L 31.65 47.64 L 30.5 47.64 Z M 30.5 49 L 31.65 49 L 31.07 51.76 L 31.07 48.6 M 30.5 53.8 L 31.1 53 L 31.1 55.6 M 30.5 57 L 31.65 57 L 31.65 59.64 L 30.5 59.64 Z M 30.5 61 L 31.65 61 L 31.07 63.76 L 31.07 60.6 M 30.5 65.8 L 31.1 65 L 31.1 67.6 M 30.5 69 L 31.65 69 L 31.65 71.64 L 30.5 71.64 Z M 30.5 73 L 31.65 73 L 31.07 75.76 L 31.07 72.6 M 30.5 77.8 L 31.1 77 L 31.1 79.6 M 30.5 81 L 31.65 81 L 31.65 83.64 L 30.5 83.64 Z M 30.5 85 L 31.65 85 L 31.07 87.76 L 31.07 84.6 M 30.5 89.8 L 31.1 89 L 31.1 91.6 M 30.5 93 L 31.65 93 L 31.65 95.64 L 30.5 95.64 Z M 30.5 97 L 31.65 97 L 31.07 99.76 L 31.07 96.6 M 30.5 101.8 L 31.1 101 L 31.1 103.6 M 30.5 105 L 31.65 105 L 31.65 107.64 L 30.5 107.64 Z M 30.5 109 L 31.65 109 L 31.07 111.76 L 31.07 108.6 M 30.5 113.8 L 31.1 113 L 31.1 115.6",
                    "-1|0|0.4|0 0 0 0 0 0|M 36.2 1.8 L 36.8 1 L 36.8 3.6 M 36.2 5 L 37.35 5 L 37.35 7.64 L 36.2 7.64 Z M 36.2 9 L 37.35 9 L 36.78 11.76 L 36.78 8.6 M 36.2 13.8 L 36.8 13 L 36.8 15.6 M 36.2 17 L 37.35 17 L 37.35 19.64 L 36.2 19.64 Z M 36.2 21 L 37.35 21 L 36.78 23.76 L 36.78 20.6 M 36.2 25.8 L 36.8 25 L 36.8 27.6 M 36.2 29 L 37.35 29 L 37.35 31.64 L 36.2 31.64 Z M 36.2 33 L 37.35 33 L 36.78 35.76 L 36.78 32.6 M 36.2 37.8 L 36.8 37 L 36.8 39.6 M 36.2 41 L 37.35 41 L 37.35 43.64 L 36.2 43.64 Z M 36.2 45 L 37.35 45 L 36.78 47.76 L 36.78 44.6 M 36.2 49.8 L 36.8 49 L 36.8 51.6 M 36.2 53 L 37.35 53 L 37.35 55.64 L 36.2 55.64 Z M 36.2 57 L 37.35 57 L 36.78 59.76 L 36.78 56.6 M 36.2 61.8 L 36.8 61 L 36.8 63.6 M 36.2 65 L 37.35 65 L 37.35 67.64 L 36.2 67.64 Z M 36.2 69 L 37.35 69 L 36.78 71.76 L 36.78 68.6 M 36.2 73.8 L 36.8 73 L 36.8 75.6 M 36.2 77 L 37.35 77 L 37.35 79.64 L 36.2 79.64 Z M 36.2 81 L 37.35 81 L 36.78 83.76 L 36.78 80.6 M 36.2 85.8 L 36.8 85 L 36.8 87.6 M 36.2 89 L 37.35 89 L 37.35 91.64 L 36.2 91.64 Z M 36.2 93 L 37.35 93 L 36.78 95.76 L 36.78 92.6 M 36.2 97.8 L 36.8 97 L 36.8 99.6 M 36.2 101 L 37.35 101 L 37.35 103.64 L 36.2 103.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 41.9 -11 L 43.05 -11 L 43.05 -8.36 L 41.9 -8.36 Z M 41.9 -7 L 43.05 -7 L 42.48 -4.24 L 42.48 -7.4 M 41.9 -2.2 L 42.5 -3 L 42.5 -0.4 M 41.9 1 L 43.05 1 L 43.05 3.64 L 41.9 3.64 Z M 41.9 5 L 43.05 5 L 42.48 7.76 L 42.48 4.6 M 41.9 9.8 L 42.5 9 L 42.5 11.6 M 41.9 13 L 43.05 13 L 43.05 15.64 L 41.9 15.64 Z M 41.9 17 L 43.05 17 L 42.48 19.76 L 42.48 16.6 M 41.9 21.8 L 42.5 21 L 42.5 23.6 M 41.9 25 L 43.05 25 L 43.05 27.64 L 41.9 27.64 Z M 41.9 29 L 43.05 29 L 42.48 31.76 L 42.48 28.6 M 41.9 33.8 L 42.5 33 L 42.5 35.6 M 41.9 37 L 43.05 37 L 43.05 39.64 L 41.9 39.64 Z M 41.9 41 L 43.05 41 L 42.48 43.76 L 42.48 40.6 M 41.9 45.8 L 42.5 45 L 42.5 47.6 M 41.9 49 L 43.05 49 L 43.05 51.64 L 41.9 51.64 Z M 41.9 53 L 43.05 53 L 42.48 55.76 L 42.48 52.6 M 41.9 57.8 L 42.5 57 L 42.5 59.6 M 41.9 61 L 43.05 61 L 43.05 63.64 L 41.9 63.64 Z M 41.9 65 L 43.05 65 L 42.48 67.76 L 42.48 64.6 M 41.9 69.8 L 42.5 69 L 42.5 71.6 M 41.9 73 L 43.05 73 L 43.05 75.64 L 41.9 75.64 Z M 41.9 77 L 43.05 77 L 42.48 79.76 L 42.48 76.6 M 41.9 81.8 L 42.5 81 L 42.5 83.6 M 41.9 85 L 43.05 85 L 43.05 87.64 L 41.9 87.64 Z M 41.9 89 L 43.05 89 L 42.48 91.76 L 42.48 88.6",
                    "-1|2|0.4|0 0 0 0 0 0|M 47.6 6 L 48.75 6 L 48.18 8.76 L 48.18 5.6 M 47.6 10.8 L 48.2 10 L 48.2 12.6 M 47.6 14 L 48.75 14 L 48.75 16.64 L 47.6 16.64 Z M 47.6 18 L 48.75 18 L 48.18 20.76 L 48.18 17.6 M 47.6 22.8 L 48.2 22 L 48.2 24.6 M 47.6 26 L 48.75 26 L 48.75 28.64 L 47.6 28.64 Z M 47.6 30 L 48.75 30 L 48.18 32.76 L 48.18 29.6 M 47.6 34.8 L 48.2 34 L 48.2 36.6 M 47.6 38 L 48.75 38 L 48.75 40.64 L 47.6 40.64 Z M 47.6 42 L 48.75 42 L 48.18 44.76 L 48.18 41.6 M 47.6 46.8 L 48.2 46 L 48.2 48.6 M 47.6 50 L 48.75 50 L 48.75 52.64 L 47.6 52.64 Z M 47.6 54 L 48.75 54 L 48.18 56.76 L 48.18 53.6 M 47.6 58.8 L 48.2 58 L 48.2 60.6 M 47.6 62 L 48.75 62 L 48.75 64.64 L 47.6 64.64 Z M 47.6 66 L 48.75 66 L 48.18 68.76 L 48.18 65.6 M 47.6 70.8 L 48.2 70 L 48.2 72.6 M 47.6 74 L 48.75 74 L 48.75 76.64 L 47.6 76.64 Z M 47.6 78 L 48.75 78 L 48.18 80.76 L 48.18 77.6 M 47.6 82.8 L 48.2 82 L 48.2 84.6 M 47.6 86 L 48.75 86 L 48.75 88.64 L 47.6 88.64 Z M 47.6 90 L 48.75 90 L 48.18 92.76 L 48.18 89.6 M 47.6 94.8 L 48.2 94 L 48.2 96.6 M 47.6 98 L 48.75 98 L 48.75 100.64 L 47.6 100.64 Z M 47.6 102 L 48.75 102 L 48.18 104.76 L 48.18 101.6 M 47.6 106.8 L 48.2 106 L 48.2 108.6",
                    "-1|0|0.4|0 0 0 0 0 0|M 53.3 -5.2 L 53.9 -6 L 53.9 -3.4 M 53.3 -2 L 54.45 -2 L 54.45 0.64 L 53.3 0.64 Z M 53.3 2 L 54.45 2 L 53.88 4.76 L 53.88 1.6 M 53.3 6.8 L 53.9 6 L 53.9 8.6 M 53.3 10 L 54.45 10 L 54.45 12.64 L 53.3 12.64 Z M 53.3 14 L 54.45 14 L 53.88 16.76 L 53.88 13.6 M 53.3 18.8 L 53.9 18 L 53.9 20.6 M 53.3 22 L 54.45 22 L 54.45 24.64 L 53.3 24.64 Z M 53.3 26 L 54.45 26 L 53.88 28.76 L 53.88 25.6 M 53.3 30.8 L 53.9 30 L 53.9 32.6 M 53.3 34 L 54.45 34 L 54.45 36.64 L 53.3 36.64 Z M 53.3 38 L 54.45 38 L 53.88 40.76 L 53.88 37.6 M 53.3 42.8 L 53.9 42 L 53.9 44.6 M 53.3 46 L 54.45 46 L 54.45 48.64 L 53.3 48.64 Z M 53.3 50 L 54.45 50 L 53.88 52.76 L 53.88 49.6 M 53.3 54.8 L 53.9 54 L 53.9 56.6 M 53.3 58 L 54.45 58 L 54.45 60.64 L 53.3 60.64 Z M 53.3 62 L 54.45 62 L 53.88 64.76 L 53.88 61.6 M 53.3 66.8 L 53.9 66 L 53.9 68.6 M 53.3 70 L 54.45 70 L 54.45 72.64 L 53.3 72.64 Z M 53.3 74 L 54.45 74 L 53.88 76.76 L 53.88 73.6 M 53.3 78.8 L 53.9 78 L 53.9 80.6 M 53.3 82 L 54.45 82 L 54.45 84.64 L 53.3 84.64 Z M 53.3 86 L 54.45 86 L 53.88 88.76 L 53.88 85.6 M 53.3 90.8 L 53.9 90 L 53.9 92.6 M 53.3 94 L 54.45 94 L 54.45 96.64 L 53.3 96.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 59 11 L 60.15 11 L 60.15 13.64 L 59 13.64 Z M 59 15 L 60.15 15 L 59.58 17.76 L 59.58 14.6 M 59 19.8 L 59.6 19 L 59.6 21.6 M 59 23 L 60.15 23 L 60.15 25.64 L 59 25.64 Z M 59 27 L 60.15 27 L 59.58 29.76 L 59.58 26.6 M 59 31.8 L 59.6 31 L 59.6 33.6 M 59 35 L 60.15 35 L 60.15 37.64 L 59 37.64 Z M 59 39 L 60.15 39 L 59.58 41.76 L 59.58 38.6 M 59 43.8 L 59.6 43 L 59.6 45.6 M 59 47 L 60.15 47 L 60.15 49.64 L 59 49.64 Z M 59 51 L 60.15 51 L 59.58 53.76 L 59.58 50.6 M 59 55.8 L 59.6 55 L 59.6 57.6 M 59 59 L 60.15 59 L 60.15 61.64 L 59 61.64 Z M 59 63 L 60.15 63 L 59.58 65.76 L 59.58 62.6 M 59 67.8 L 59.6 67 L 59.6 69.6 M 59 71 L 60.15 71 L 60.15 73.64 L 59 73.64 Z M 59 75 L 60.15 75 L 59.58 77.76 L 59.58 74.6 M 59 79.8 L 59.6 79 L 59.6 81.6 M 59 83 L 60.15 83 L 60.15 85.64 L 59 85.64 Z M 59 87 L 60.15 87 L 59.58 89.76 L 59.58 86.6 M 59 91.8 L 59.6 91 L 59.6 93.6 M 59 95 L 60.15 95 L 60.15 97.64 L 59 97.64 Z M 59 99 L 60.15 99 L 59.58 101.76 L 59.58 98.6 M 59 103.8 L 59.6 103 L 59.6 105.6 M 59 107 L 60.15 107 L 60.15 109.64 L 59 109.64 Z M 59 111 L 60.15 111 L 59.58 113.76 L 59.58 110.6",
                    "-1|2|0.4|0 0 0 0 0 0|M 64.7 -1 L 65.85 -1 L 65.28 1.76 L 65.28 -1.4 M 64.7 3.8 L 65.3 3 L 65.3 5.6 M 64.7 7 L 65.85 7 L 65.85 9.64 L 64.7 9.64 Z M 64.7 11 L 65.85 11 L 65.28 13.76 L 65.28 10.6 M 64.7 15.8 L 65.3 15 L 65.3 17.6 M 64.7 19 L 65.85 19 L 65.85 21.64 L 64.7 21.64 Z M 64.7 23 L 65.85 23 L 65.28 25.76 L 65.28 22.6 M 64.7 27.8 L 65.3 27 L 65.3 29.6 M 64.7 31 L 65.85 31 L 65.85 33.64 L 64.7 33.64 Z M 64.7 35 L 65.85 35 L 65.28 37.76 L 65.28 34.6 M 64.7 39.8 L 65.3 39 L 65.3 41.6 M 64.7 43 L 65.85 43 L 65.85 45.64 L 64.7 45.64 Z M 64.7 47 L 65.85 47 L 65.28 49.76 L 65.28 46.6 M 64.7 51.8 L 65.3 51 L 65.3 53.6 M 64.7 55 L 65.85 55 L 65.85 57.64 L 64.7 57.64 Z M 64.7 59 L 65.85 59 L 65.28 61.76 L 65.28 58.6 M 64.7 63.8 L 65.3 63 L 65.3 65.6 M 64.7 67 L 65.85 67 L 65.85 69.64 L 64.7 69.64 Z M 64.7 71 L 65.85 71 L 65.28 73.76 L 65.28 70.6 M 64.7 75.8 L 65.3 75 L 65.3 77.6 M 64.7 79 L 65.85 79 L 65.85 81.64 L 64.7 81.64 Z M 64.7 83 L 65.85 83 L 65.28 85.76 L 65.28 82.6 M 64.7 87.8 L 65.3 87 L 65.3 89.6 M 64.7 91 L 65.85 91 L 65.85 93.64 L 64.7 93.64 Z M 64.7 95 L 65.85 95 L 65.28 97.76 L 65.28 94.6 M 64.7 99.8 L 65.3 99 L 65.3 101.6",
                    "-1|0|0.4|0 0 0 0 0 0|M 70.4 -12.2 L 71 -13 L 71 -10.4 M 70.4 -9 L 71.55 -9 L 71.55 -6.36 L 70.4 -6.36 Z M 70.4 -5 L 71.55 -5 L 70.98 -2.24 L 70.98 -5.4 M 70.4 -0.2 L 71 -1 L 71 1.6 M 70.4 3 L 71.55 3 L 71.55 5.64 L 70.4 5.64 Z M 70.4 7 L 71.55 7 L 70.98 9.76 L 70.98 6.6 M 70.4 11.8 L 71 11 L 71 13.6 M 70.4 15 L 71.55 15 L 71.55 17.64 L 70.4 17.64 Z M 70.4 19 L 71.55 19 L 70.98 21.76 L 70.98 18.6 M 70.4 23.8 L 71 23 L 71 25.6 M 70.4 27 L 71.55 27 L 71.55 29.64 L 70.4 29.64 Z M 70.4 31 L 71.55 31 L 70.98 33.76 L 70.98 30.6 M 70.4 35.8 L 71 35 L 71 37.6 M 70.4 39 L 71.55 39 L 71.55 41.64 L 70.4 41.64 Z M 70.4 43 L 71.55 43 L 70.98 45.76 L 70.98 42.6 M 70.4 47.8 L 71 47 L 71 49.6 M 70.4 51 L 71.55 51 L 71.55 53.64 L 70.4 53.64 Z M 70.4 55 L 71.55 55 L 70.98 57.76 L 70.98 54.6 M 70.4 59.8 L 71 59 L 71 61.6 M 70.4 63 L 71.55 63 L 71.55 65.64 L 70.4 65.64 Z M 70.4 67 L 71.55 67 L 70.98 69.76 L 70.98 66.6 M 70.4 71.8 L 71 71 L 71 73.6 M 70.4 75 L 71.55 75 L 71.55 77.64 L 70.4 77.64 Z M 70.4 79 L 71.55 79 L 70.98 81.76 L 70.98 78.6 M 70.4 83.8 L 71 83 L 71 85.6 M 70.4 87 L 71.55 87 L 71.55 89.64 L 70.4 89.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 76.1 4 L 77.25 4 L 77.25 6.64 L 76.1 6.64 Z M 76.1 8 L 77.25 8 L 76.68 10.76 L 76.68 7.6 M 76.1 12.8 L 76.7 12 L 76.7 14.6 M 76.1 16 L 77.25 16 L 77.25 18.64 L 76.1 18.64 Z M 76.1 20 L 77.25 20 L 76.68 22.76 L 76.68 19.6 M 76.1 24.8 L 76.7 24 L 76.7 26.6 M 76.1 28 L 77.25 28 L 77.25 30.64 L 76.1 30.64 Z M 76.1 32 L 77.25 32 L 76.68 34.76 L 76.68 31.6 M 76.1 36.8 L 76.7 36 L 76.7 38.6 M 76.1 40 L 77.25 40 L 77.25 42.64 L 76.1 42.64 Z M 76.1 44 L 77.25 44 L 76.68 46.76 L 76.68 43.6 M 76.1 48.8 L 76.7 48 L 76.7 50.6 M 76.1 52 L 77.25 52 L 77.25 54.64 L 76.1 54.64 Z M 76.1 56 L 77.25 56 L 76.68 58.76 L 76.68 55.6 M 76.1 60.8 L 76.7 60 L 76.7 62.6 M 76.1 64 L 77.25 64 L 77.25 66.64 L 76.1 66.64 Z M 76.1 68 L 77.25 68 L 76.68 70.76 L 76.68 67.6 M 76.1 72.8 L 76.7 72 L 76.7 74.6 M 76.1 76 L 77.25 76 L 77.25 78.64 L 76.1 78.64 Z M 76.1 80 L 77.25 80 L 76.68 82.76 L 76.68 79.6 M 76.1 84.8 L 76.7 84 L 76.7 86.6 M 76.1 88 L 77.25 88 L 77.25 90.64 L 76.1 90.64 Z M 76.1 92 L 77.25 92 L 76.68 94.76 L 76.68 91.6 M 76.1 96.8 L 76.7 96 L 76.7 98.6 M 76.1 100 L 77.25 100 L 77.25 102.64 L 76.1 102.64 Z M 76.1 104 L 77.25 104 L 76.68 106.76 L 76.68 103.6",
                    "-1|2|0.4|0 0 0 0 0 0|M 81.8 -8 L 82.95 -8 L 82.38 -5.24 L 82.38 -8.4 M 81.8 -3.2 L 82.4 -4 L 82.4 -1.4 M 81.8 0 L 82.95 0 L 82.95 2.64 L 81.8 2.64 Z M 81.8 4 L 82.95 4 L 82.38 6.76 L 82.38 3.6 M 81.8 8.8 L 82.4 8 L 82.4 10.6 M 81.8 12 L 82.95 12 L 82.95 14.64 L 81.8 14.64 Z M 81.8 16 L 82.95 16 L 82.38 18.76 L 82.38 15.6 M 81.8 20.8 L 82.4 20 L 82.4 22.6 M 81.8 24 L 82.95 24 L 82.95 26.64 L 81.8 26.64 Z M 81.8 28 L 82.95 28 L 82.38 30.76 L 82.38 27.6 M 81.8 32.8 L 82.4 32 L 82.4 34.6 M 81.8 36 L 82.95 36 L 82.95 38.64 L 81.8 38.64 Z M 81.8 40 L 82.95 40 L 82.38 42.76 L 82.38 39.6 M 81.8 44.8 L 82.4 44 L 82.4 46.6 M 81.8 48 L 82.95 48 L 82.95 50.64 L 81.8 50.64 Z M 81.8 52 L 82.95 52 L 82.38 54.76 L 82.38 51.6 M 81.8 56.8 L 82.4 56 L 82.4 58.6 M 81.8 60 L 82.95 60 L 82.95 62.64 L 81.8 62.64 Z M 81.8 64 L 82.95 64 L 82.38 66.76 L 82.38 63.6 M 81.8 68.8 L 82.4 68 L 82.4 70.6 M 81.8 72 L 82.95 72 L 82.95 74.64 L 81.8 74.64 Z M 81.8 76 L 82.95 76 L 82.38 78.76 L 82.38 75.6 M 81.8 80.8 L 82.4 80 L 82.4 82.6 M 81.8 84 L 82.95 84 L 82.95 86.64 L 81.8 86.64 Z M 81.8 88 L 82.95 88 L 82.38 90.76 L 82.38 87.6 M 81.8 92.8 L 82.4 92 L 82.4 94.6",
                    "-1|0|0.4|0 0 0 0 0 0|M 87.5 9.8 L 88.1 9 L 88.1 11.6 M 87.5 13 L 88.65 13 L 88.65 15.64 L 87.5 15.64 Z M 87.5 17 L 88.65 17 L 88.08 19.76 L 88.08 16.6 M 87.5 21.8 L 88.1 21 L 88.1 23.6 M 87.5 25 L 88.65 25 L 88.65 27.64 L 87.5 27.64 Z M 87.5 29 L 88.65 29 L 88.08 31.76 L 88.08 28.6 M 87.5 33.8 L 88.1 33 L 88.1 35.6 M 87.5 37 L 88.65 37 L 88.65 39.64 L 87.5 39.64 Z M 87.5 41 L 88.65 41 L 88.08 43.76 L 88.08 40.6 M 87.5 45.8 L 88.1 45 L 88.1 47.6 M 87.5 49 L 88.65 49 L 88.65 51.64 L 87.5 51.64 Z M 87.5 53 L 88.65 53 L 88.08 55.76 L 88.08 52.6 M 87.5 57.8 L 88.1 57 L 88.1 59.6 M 87.5 61 L 88.65 61 L 88.65 63.64 L 87.5 63.64 Z M 87.5 65 L 88.65 65 L 88.08 67.76 L 88.08 64.6 M 87.5 69.8 L 88.1 69 L 88.1 71.6 M 87.5 73 L 88.65 73 L 88.65 75.64 L 87.5 75.64 Z M 87.5 77 L 88.65 77 L 88.08 79.76 L 88.08 76.6 M 87.5 81.8 L 88.1 81 L 88.1 83.6 M 87.5 85 L 88.65 85 L 88.65 87.64 L 87.5 87.64 Z M 87.5 89 L 88.65 89 L 88.08 91.76 L 88.08 88.6 M 87.5 93.8 L 88.1 93 L 88.1 95.6 M 87.5 97 L 88.65 97 L 88.65 99.64 L 87.5 99.64 Z M 87.5 101 L 88.65 101 L 88.08 103.76 L 88.08 100.6 M 87.5 105.8 L 88.1 105 L 88.1 107.6 M 87.5 109 L 88.65 109 L 88.65 111.64 L 87.5 111.64 Z",
                    "-1|1|0.4|0 0 0 0 0 0|M 93.2 -3 L 94.35 -3 L 94.35 -0.36 L 93.2 -0.36 Z M 93.2 1 L 94.35 1 L 93.78 3.76 L 93.78 0.6 M 93.2 5.8 L 93.8 5 L 93.8 7.6 M 93.2 9 L 94.35 9 L 94.35 11.64 L 93.2 11.64 Z M 93.2 13 L 94.35 13 L 93.78 15.76 L 93.78 12.6 M 93.2 17.8 L 93.8 17 L 93.8 19.6 M 93.2 21 L 94.35 21 L 94.35 23.64 L 93.2 23.64 Z M 93.2 25 L 94.35 25 L 93.78 27.76 L 93.78 24.6 M 93.2 29.8 L 93.8 29 L 93.8 31.6 M 93.2 33 L 94.35 33 L 94.35 35.64 L 93.2 35.64 Z M 93.2 37 L 94.35 37 L 93.78 39.76 L 93.78 36.6 M 93.2 41.8 L 93.8 41 L 93.8 43.6 M 93.2 45 L 94.35 45 L 94.35 47.64 L 93.2 47.64 Z M 93.2 49 L 94.35 49 L 93.78 51.76 L 93.78 48.6 M 93.2 53.8 L 93.8 53 L 93.8 55.6 M 93.2 57 L 94.35 57 L 94.35 59.64 L 93.2 59.64 Z M 93.2 61 L 94.35 61 L 93.78 63.76 L 93.78 60.6 M 93.2 65.8 L 93.8 65 L 93.8 67.6 M 93.2 69 L 94.35 69 L 94.35 71.64 L 93.2 71.64 Z M 93.2 73 L 94.35 73 L 93.78 75.76 L 93.78 72.6 M 93.2 77.8 L 93.8 77 L 93.8 79.6 M 93.2 81 L 94.35 81 L 94.35 83.64 L 93.2 83.64 Z M 93.2 85 L 94.35 85 L 93.78 87.76 L 93.78 84.6 M 93.2 89.8 L 93.8 89 L 93.8 91.6 M 93.2 93 L 94.35 93 L 94.35 95.64 L 93.2 95.64 Z M 93.2 97 L 94.35 97 L 93.78 99.76 L 93.78 96.6"
                ]}}
        case "⌖ Valorant":
            return {id:nombre, particula:"M 2 5 L 12 15 L 22 5 M 5 13 L 12 20 L 19 13 M 10 4 L 14 4", vx:[-16, 9], vy:[-21, 1], spin:0.013, sway:2,
                escena:{nombre:nombre, paleta:"351D34 65213D 972246 F4475B 65EEED", opacidades:[54,64,84,104,144], capas:[
                    "-1|2|0.53|0 0 0 0 0 0|M 0 39 L 10 29 L 20 29 L 34 3 M 0 82 L 9 82 L 16 69 L 24 69 L 30 57 M 35 100 L 12 62 L 0 62 M 96 39 L 86 29 L 76 29 L 62 3 M 96 82 L 87 82 L 80 69 L 72 69 L 66 57 M 61 100 L 84 62 L 96 62",
                    "-1|3|0.42|0 0 0 0 0 0|M 3 42 L 11 34 L 19 34 M 5 75 L 11 64 L 18 76 M 93 42 L 85 34 L 77 34 M 91 75 L 85 64 L 78 76",
                    "4|-1|1|0 1 0 6 48 48|M 8 27 L 13 27 L 10 32 Z M 22 66 L 25 66 L 23 70 Z M 88 27 L 83 27 L 86 32 Z M 74 66 L 71 66 L 73 70 Z"
                ]}}
        case "★ Brawl":
            return {id:nombre, particula:"M 12 3 L 15 9 L 21 9 L 16 14 L 17 20 L 12 16 L 7 20 L 8 14 L 3 9 L 9 9 Z M 3 14 L 6 16 M 21 14 L 18 16", vx:[-12,16], vy:[-24,-5], spin:0.018, sway:2.1,
                escena:{nombre:nombre, paleta:"15264B 274E9D 478BDE FFC96C 7BDCFF", opacidades:[118,130,133,165,182], capas:[
                "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 69.00 L 4.00 69.00 L 4.00 75.00 L 11.00 75.00 L 11.00 75.00 L 18.00 75.00 L 18.00 78.00 L 25.00 78.00 L 25.00 81.00 L 32.00 81.00 L 32.00 84.00 L 39.00 84.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 87.00 L 60.00 87.00 L 60.00 84.00 L 67.00 84.00 L 67.00 84.00 L 74.00 84.00 L 74.00 84.00 L 81.00 84.00 L 81.00 75.00 L 88.00 75.00 L 88.00 75.00 L 95.00 75.00 L 95.00 72.00 L 102.00 72.00 L 102.00 78.00 L 103.00 98.00 Z",
                "-1|3|0.46|0 0 0 0 0 0|M -3.00 69.00 L 4.00 69.00 L 4.00 75.00 L 11.00 75.00 L 11.00 75.00 L 18.00 75.00 L 18.00 78.00 L 25.00 78.00 L 25.00 81.00 L 32.00 81.00 L 32.00 84.00 L 39.00 84.00 L 39.00 84.00 L 46.00 84.00 L 46.00 87.00 L 53.00 87.00 L 53.00 87.00 L 60.00 87.00 L 60.00 84.00 L 67.00 84.00 L 67.00 84.00 L 74.00 84.00 L 74.00 84.00 L 81.00 84.00 L 81.00 75.00 L 88.00 75.00 L 88.00 75.00 L 95.00 75.00 L 95.00 72.00 L 102.00 72.00 L 102.00 78.00",
                "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 87.00 L 4.00 87.00 L 4.00 90.00 L 11.00 90.00 L 11.00 84.00 L 18.00 84.00 L 18.00 90.00 L 25.00 90.00 L 25.00 90.00 L 32.00 90.00 L 32.00 90.00 L 39.00 90.00 L 39.00 90.00 L 46.00 90.00 L 46.00 93.00 L 53.00 93.00 L 53.00 93.00 L 60.00 93.00 L 60.00 90.00 L 67.00 90.00 L 67.00 90.00 L 74.00 90.00 L 74.00 93.00 L 81.00 93.00 L 81.00 90.00 L 88.00 90.00 L 88.00 87.00 L 95.00 87.00 L 95.00 84.00 L 102.00 84.00 L 102.00 81.00 L 103.00 98.00 Z",
                "-1|3|0.46|0 0 0 0 0 0|M -3.00 87.00 L 4.00 87.00 L 4.00 90.00 L 11.00 90.00 L 11.00 84.00 L 18.00 84.00 L 18.00 90.00 L 25.00 90.00 L 25.00 90.00 L 32.00 90.00 L 32.00 90.00 L 39.00 90.00 L 39.00 90.00 L 46.00 90.00 L 46.00 93.00 L 53.00 93.00 L 53.00 93.00 L 60.00 93.00 L 60.00 90.00 L 67.00 90.00 L 67.00 90.00 L 74.00 90.00 L 74.00 93.00 L 81.00 93.00 L 81.00 90.00 L 88.00 90.00 L 88.00 87.00 L 95.00 87.00 L 95.00 84.00 L 102.00 84.00 L 102.00 81.00",
                "-1|4|0.44|2.43 0.6 0 7.84 48 48|M 8.00 10.47 L 8.00 11.39 M 8.00 14.61 L 8.00 15.53 M 5.47 13.00 L 6.39 13.00 M 9.61 13.00 L 10.53 13.00 M 8.00 11.85 L 9.15 13.00 L 8.00 14.15 L 6.85 13.00 Z",
                "-1|2|0.44|0 0 0 0 0 0|M 88.00 78.70 L 88.00 79.90 M 88.00 84.10 L 88.00 85.30 M 84.70 82.00 L 85.90 82.00 M 90.10 82.00 L 91.30 82.00 M 88.00 80.50 L 89.50 82.00 L 88.00 83.50 L 86.50 82.00 Z"
                ]}}
        case "✦ Discord":
            return {id:nombre, particula:"M 3 5 L 21 5 L 21 16 L 13 16 L 7 21 L 8 16 L 3 16 Z M 8 9 L 8 12 M 12 8 L 12 13 M 16 9 L 16 12", vx:[-6,9], vy:[-22,-11], spin:0.003, sway:1.6,
                escena:{nombre:nombre, paleta:"212644 373F72 5766CE 9CADFF 78E5BF", opacidades:[118,130,133,165,182], capas:[
                "-1|1|0.72|0 0 0 0 0 0|M 0 19 L 3 19 L 8 16 L 13 16",
                "4|-1|1|0 0 0 0 0 0|M 13.47 16.00 C 13.47 16.47 13.26 16.86 13.00 16.86 C 12.74 16.86 12.53 16.47 12.53 16.00 C 12.53 15.53 12.74 15.14 13.00 15.14 C 13.26 15.14 13.47 15.53 13.47 16.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 5 19 L 6.30 19",
                "-1|2|0.72|0 0 0 0 0 0|M 0 21 L 6 21 L 11 18 L 16 18",
                "4|-1|1|0 0 0 0 0 0|M 16.47 18.00 C 16.47 18.47 16.26 18.86 16.00 18.86 C 15.74 18.86 15.53 18.47 15.53 18.00 C 15.53 17.53 15.74 17.14 16.00 17.14 C 16.26 17.14 16.47 17.53 16.47 18.00 Z",
                "-1|3|0.72|0 0 0 0 0 0|M 0 95 L 9 95 L 14 92 L 19 92",
                "4|-1|1|0 0 0 0 0 0|M 19.47 92.00 C 19.47 92.47 19.26 92.86 19.00 92.86 C 18.74 92.86 18.53 92.47 18.53 92.00 C 18.53 91.53 18.74 91.14 19.00 91.14 C 19.26 91.14 19.47 91.53 19.47 92.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 11 95 L 12.30 95",
                "-1|1|0.72|0 0 0 0 0 0|M 0 84 L 12 84 L 17 81 L 22 81",
                "4|-1|1|0 0 0 0 0 0|M 22.47 81.00 C 22.47 81.47 22.26 81.86 22.00 81.86 C 21.74 81.86 21.53 81.47 21.53 81.00 C 21.53 80.53 21.74 80.14 22.00 80.14 C 22.26 80.14 22.47 80.53 22.47 81.00 Z",
                "-1|2|0.72|0 0 0 0 0 0|M 0 95 L 15 95 L 20 88 L 25 88",
                "4|-1|1|0 0 0 0 0 0|M 25.47 88.00 C 25.47 88.47 25.26 88.86 25.00 88.86 C 24.74 88.86 24.53 88.47 24.53 88.00 C 24.53 87.53 24.74 87.14 25.00 87.14 C 25.26 87.14 25.47 87.53 25.47 88.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 17 95 L 18.30 95",
                "0|-1|1|0 0 0 0 0 0|M 0.00 81.00 L 2.70 81.00 L 2.70 96.00 L 0.00 96.00 Z",
                "1|-1|1|0 0 0 0 0 0|M 3.20 86.00 L 5.90 86.00 L 5.90 96.00 L 3.20 96.00 Z",
                "2|-1|1|0 0 0 0 0 0|M 6.40 75.00 L 9.10 75.00 L 9.10 96.00 L 6.40 96.00 Z",
                "0|-1|1|0 0 0 0 0 0|M 9.60 79.00 L 12.30 79.00 L 12.30 96.00 L 9.60 96.00 Z",
                "-1|1|0.72|0 0 0 0 0 0|M 96 20 L 93 20 L 88 17 L 83 17",
                "4|-1|1|0 0 0 0 0 0|M 83.47 17.00 C 83.47 17.47 83.26 17.86 83.00 17.86 C 82.74 17.86 82.53 17.47 82.53 17.00 C 82.53 16.53 82.74 16.14 83.00 16.14 C 83.26 16.14 83.47 16.53 83.47 17.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 91 20 L 89.70 20",
                "-1|2|0.72|0 0 0 0 0 0|M 96 28 L 90 28 L 85 21 L 80 21",
                "4|-1|1|0 0 0 0 0 0|M 80.47 21.00 C 80.47 21.47 80.26 21.86 80.00 21.86 C 79.74 21.86 79.53 21.47 79.53 21.00 C 79.53 20.53 79.74 20.14 80.00 20.14 C 80.26 20.14 80.47 20.53 80.47 21.00 Z",
                "-1|3|0.72|0 0 0 0 0 0|M 96 85 L 87 85 L 82 80 L 77 80",
                "4|-1|1|0 0 0 0 0 0|M 77.47 80.00 C 77.47 80.47 77.26 80.86 77.00 80.86 C 76.74 80.86 76.53 80.47 76.53 80.00 C 76.53 79.53 76.74 79.14 77.00 79.14 C 77.26 79.14 77.47 79.53 77.47 80.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 85 85 L 83.70 85",
                "-1|1|0.72|0 0 0 0 0 0|M 96 77 L 84 77 L 79 74 L 74 74",
                "4|-1|1|0 0 0 0 0 0|M 74.47 74.00 C 74.47 74.47 74.26 74.86 74.00 74.86 C 73.74 74.86 73.53 74.47 73.53 74.00 C 73.53 73.53 73.74 73.14 74.00 73.14 C 74.26 73.14 74.47 73.53 74.47 74.00 Z",
                "-1|2|0.72|0 0 0 0 0 0|M 96 81 L 81 81 L 76 76 L 71 76",
                "4|-1|1|0 0 0 0 0 0|M 71.47 76.00 C 71.47 76.47 71.26 76.86 71.00 76.86 C 70.74 76.86 70.53 76.47 70.53 76.00 C 70.53 75.53 70.74 75.14 71.00 75.14 C 71.26 75.14 71.47 75.53 71.47 76.00 Z",
                "-1|4|0.68|2.17 0.6 0 6.44 48 48|M 79 81 L 77.70 81",
                "0|-1|1|0 0 0 0 0 0|M 96.00 75.00 L 93.30 75.00 L 93.30 96.00 L 96.00 96.00 Z",
                "1|-1|1|0 0 0 0 0 0|M 92.80 90.00 L 90.10 90.00 L 90.10 96.00 L 92.80 96.00 Z",
                "2|-1|1|0 0 0 0 0 0|M 89.60 81.00 L 86.90 81.00 L 86.90 96.00 L 89.60 96.00 Z",
                "0|-1|1|0 0 0 0 0 0|M 86.40 75.00 L 83.70 75.00 L 83.70 96.00 L 86.40 96.00 Z",
                "-1|4|0.44|2.17 0.6 0 6.44 48 48|M 88.70 13.46 L 89.62 13.46 L 90.08 11.62 L 91.00 14.61 L 91.69 10.93 L 92.15 13.46 L 93.30 13.46",
                "-1|2|0.44|0 0 0 0 0 0|M 2.00 82.60 L 3.20 82.60 L 3.80 80.20 L 5.00 84.10 L 5.90 79.30 L 6.50 82.60 L 8.00 82.60"
                ]}}
        case "✦ E C L I P S E ✦":
            return {id:nombre, particula:"M 20 7 C 2 -5 -5 22 12 22 C 17 22 21 18 22 14 M 17 3 L 20 4 L 21 1 M 15 14 L 20 10 L 24 11", vx:[-5, 11], vy:[-11, 5], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"242033 554865 81634B 966A2D B4AA85", capas:[
                    "1|-1|1|0 0 0 0 0 0|M 87.20 15.00 C 87.20 20.14 83.98 24.30 80.00 24.30 C 76.02 24.30 72.80 20.14 72.80 15.00 C 72.80 9.86 76.02 5.70 80.00 5.70 C 83.98 5.70 87.20 9.86 87.20 15.00 Z",
                    "-1|2|0.37|0 0 0 0 0 0|M 72 15 C 72 10.04 88 10.04 88 15 C 88 19.96 72 19.96 72 15",
                    "-1|3|0.37|0 0 0 0 0 0|M 67 15 C 67 6.94 93 6.94 93 15 C 93 23.06 67 23.06 67 15",
                    "-1|2|0.37|0 0 8 6.29 80 15|M 60 15 C 60 2.60 100 2.60 100 15 C 100 27.40 60 27.40 60 15",
                    "-1|3|0.37|0 0 0 0 0 0|M 52 15 C 52 -2.36 108 -2.36 108 15 C 108 32.36 52 32.36 52 15",
                    "-1|3|0.57|3.67 0.6 0 6.29 48 48|M 4 83 C 11 77 24 97 31 83",
                    "2|-1|1|0 0 0 0 0 0|M 21.10 42.00 C 21.10 42.20 20.92 42.37 20.69 42.37 C 20.47 42.37 20.29 42.20 20.29 42.00 C 20.29 41.79 20.47 41.62 20.69 41.62 C 20.92 41.62 21.10 41.79 21.10 42.00 Z",
                    "3|-1|1|0 0 0 0 0 0|M 94.42 77.25 C 94.42 77.66 94.23 78.00 94.01 78.00 C 93.78 78.00 93.60 77.66 93.60 77.25 C 93.60 76.84 93.78 76.50 94.01 76.50 C 94.23 76.50 94.42 76.84 94.42 77.25 Z",
                    "4|-1|1|0 0 0 0 0 0|M 81.20 66.26 C 81.20 66.67 80.84 67.00 80.39 67.00 C 79.94 67.00 79.57 66.67 79.57 66.26 C 79.57 65.85 79.94 65.52 80.39 65.52 C 80.84 65.52 81.20 65.85 81.20 66.26 Z",
                    "2|-1|1|0 0 0 0 0 0|M 81.25 60.29 C 81.25 60.56 80.92 60.78 80.51 60.78 C 80.10 60.78 79.77 60.56 79.77 60.29 C 79.77 60.02 80.10 59.80 80.51 59.80 C 80.92 59.80 81.25 60.02 81.25 60.29 Z",
                    "3|-1|1|0 0 0 0 0 0|M 7.85 51.81 C 7.85 52.12 7.59 52.37 7.28 52.37 C 6.96 52.37 6.70 52.12 6.70 51.81 C 6.70 51.50 6.96 51.25 7.28 51.25 C 7.59 51.25 7.85 51.50 7.85 51.81 Z",
                    "4|-1|1|0 0 0 0 0 0|M 81.07 75.48 C 81.07 75.81 80.81 76.07 80.49 76.07 C 80.17 76.07 79.91 75.81 79.91 75.48 C 79.91 75.15 80.17 74.89 80.49 74.89 C 80.81 74.89 81.07 75.15 81.07 75.48 Z",
                    "2|-1|1|0 0 0 0 0 0|M 9.11 23.43 C 9.11 23.72 8.87 23.96 8.58 23.96 C 8.29 23.96 8.05 23.72 8.05 23.43 C 8.05 23.13 8.29 22.89 8.58 22.89 C 8.87 22.89 9.11 23.13 9.11 23.43 Z",
                    "-1|4|0.44|3.67 0.6 0 6.29 48 48|M 81.84 40.85 C 77.70 38.09 76.09 44.30 80.00 44.30 C 81.15 44.30 82.07 43.38 82.30 42.46 M 81.15 39.93 L 81.84 40.16 L 82.07 39.47 M 80.69 42.46 L 81.84 41.54 L 82.76 41.77",
                    "-1|2|0.44|0 0 0 0 0 0|M 18.40 80.50 C 13.00 76.90 10.90 85.00 16.00 85.00 C 17.50 85.00 18.70 83.80 19.00 82.60 M 17.50 79.30 L 18.40 79.60 L 18.70 78.70 M 16.90 82.60 L 18.40 81.40 L 19.60 81.70"
                ]}}
        case "✦ C O S M O S ✦":
            return {id:nombre, particula:"M 11 4 C 22 0 24 19 13 20 C 2 23 -1 11 11 4 Z M 1 19 C 4 16 18 10 23 10 C 26 11 18 17 9 20", vx:[-9,7], vy:[-7,9], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"211942 423078 9365CB D799E6 FFE0A8", opacidades:[118,130,133,165,182], capas:[
                "1|-1|1|0 0 0 0 0 0|M 92.20 15.00 C 92.20 20.14 88.98 24.30 85.00 24.30 C 81.02 24.30 77.80 20.14 77.80 15.00 C 77.80 9.86 81.02 5.70 85.00 5.70 C 88.98 5.70 92.20 9.86 92.20 15.00 Z",
                "-1|2|0.37|0 0 0 0 0 0|M 77 15 C 77 10.04 93 10.04 93 15 C 93 19.96 77 19.96 77 15",
                "-1|3|0.37|0 0 0 0 0 0|M 72 15 C 72 6.94 98 6.94 98 15 C 98 23.06 72 23.06 72 15",
                "-1|2|0.37|0 0 8 6.46 85 15|M 65 15 C 65 2.60 105 2.60 105 15 C 105 27.40 65 27.40 65 15",
                "-1|3|0.37|0 0 0 0 0 0|M 57 15 C 57 -2.36 113 -2.36 113 15 C 113 32.36 57 32.36 57 15",
                "-1|3|0.57|3.43 0.6 0 6.46 48 48|M -1 83 C 6 77 19 97 26 83",
                "2|-1|1|0 0 0 0 0 0|M 4.61 56.91 C 4.61 57.13 4.37 57.31 4.08 57.31 C 3.79 57.31 3.55 57.13 3.55 56.91 C 3.55 56.68 3.79 56.50 4.08 56.50 C 4.37 56.50 4.61 56.68 4.61 56.91 Z",
                "3|-1|1|0 0 0 0 0 0|M 11.74 31.74 C 11.74 31.96 11.57 32.14 11.37 32.14 C 11.16 32.14 11.00 31.96 11.00 31.74 C 11.00 31.51 11.16 31.33 11.37 31.33 C 11.57 31.33 11.74 31.51 11.74 31.74 Z",
                "4|-1|1|0 0 0 0 0 0|M 16.82 82.56 C 16.82 82.97 16.68 83.29 16.52 83.29 C 16.35 83.29 16.22 82.97 16.22 82.56 C 16.22 82.16 16.35 81.83 16.52 81.83 C 16.68 81.83 16.82 82.16 16.82 82.56 Z",
                "2|-1|1|0 0 0 0 0 0|M 8.43 30.03 C 8.43 30.33 8.26 30.58 8.05 30.58 C 7.84 30.58 7.66 30.33 7.66 30.03 C 7.66 29.73 7.84 29.48 8.05 29.48 C 8.26 29.48 8.43 29.73 8.43 30.03 Z",
                "3|-1|1|0 0 0 0 0 0|M 92.10 39.50 C 92.10 39.75 91.86 39.95 91.56 39.95 C 91.27 39.95 91.03 39.75 91.03 39.50 C 91.03 39.25 91.27 39.05 91.56 39.05 C 91.86 39.05 92.10 39.25 92.10 39.50 Z",
                "4|-1|1|0 0 0 0 0 0|M 22.15 42.48 C 22.15 42.85 21.92 43.16 21.64 43.16 C 21.36 43.16 21.13 42.85 21.13 42.48 C 21.13 42.10 21.36 41.79 21.64 41.79 C 21.92 41.79 22.15 42.10 22.15 42.48 Z",
                "2|-1|1|0 0 0 0 0 0|M 77.14 74.24 C 77.14 74.55 76.91 74.81 76.63 74.81 C 76.36 74.81 76.13 74.55 76.13 74.24 C 76.13 73.92 76.36 73.67 76.63 73.67 C 76.91 73.67 77.14 73.92 77.14 74.24 Z",
                "-1|4|0.44|3.43 0.6 0 6.46 48 48|M 84.77 40.16 C 87.30 39.24 87.76 43.61 85.23 43.84 C 82.70 44.53 82.01 41.77 84.77 40.16 Z M 82.47 43.61 C 83.16 42.92 86.38 41.54 87.53 41.54 C 88.22 41.77 86.38 43.15 84.31 43.84",
                "-1|2|0.44|0 0 0 0 0 0|M 10.70 79.60 C 14.00 78.40 14.60 84.10 11.30 84.40 C 8.00 85.30 7.10 81.70 10.70 79.60 Z M 7.70 84.10 C 8.60 83.20 12.80 81.40 14.30 81.40 C 15.20 81.70 12.80 83.50 10.10 84.40"
                ]}}
        case "♦ P R E M I U M ♦":
            return {id:nombre, particula:"M 1 8 L 6 3 L 18 3 L 23 8 L 12 23 Z M 1 8 L 23 8 M 6 3 L 9 8 L 12 23 L 15 8 L 18 3", vx:[-9, 13], vy:[2, 14], spin:0.037, sway:1.1,
                escena:{nombre:nombre, paleta:"FF4E91 FFA54C 83E570 30E9E1 537CFF B570FF F7F4FF", prisma:true, opacidades:[15,49,164,92,98,96,171], capas:[
                    "-1|0|6|0.4 1.4 0 8 48 48|M -5 71 C 9 73 7 87 28 91 C 51 95 61 79 87 87 C 95 89 98 93 101 97",
                    "-1|1|1.55|0.4 1.4 0 8 48 48|M -5 71 C 9 73 7 87 28 91 C 51 95 61 79 87 87 C 95 89 98 93 101 97",
                    "-1|2|0.32|0.4 1.4 0 8 48 48|M -5 71 C 9 73 7 87 28 91 C 51 95 61 79 87 87 C 95 89 98 93 101 97",
                    "-1|1|0.28|0.4 1.4 0 8 48 48|M -1.82 69.62 C 11.34 71.5 9.46 84.66 29.2 88.42 C 50.82 92.18 60.22 77.14 84.66 84.66 C 92.18 86.54 95 90.3 97.82 94.06",
                    "-1|0|6|-0.7 -1.3 0 11 48 48|M -6 92 C 9 95 18 81 37 88 C 55 94 74 103 102 73",
                    "-1|1|1.55|-0.7 -1.3 0 11 48 48|M -6 92 C 9 95 18 81 37 88 C 55 94 74 103 102 73",
                    "-1|2|0.32|-0.7 -1.3 0 11 48 48|M -6 92 C 9 95 18 81 37 88 C 55 94 74 103 102 73",
                    "-1|1|0.28|-0.7 -1.3 0 11 48 48|M -2.76 89.36 C 11.34 92.18 19.8 79.02 37.66 85.6 C 54.58 91.24 72.44 99.7 98.76 71.5",
                    "-1|0|6|1.3 -0.6 0 10 48 48|M 54 -4 C 72 11 86 -2 92 17 C 94 24 95 29 102 33",
                    "-1|1|1.55|1.3 -0.6 0 10 48 48|M 54 -4 C 72 11 86 -2 92 17 C 94 24 95 29 102 33",
                    "-1|2|0.32|1.3 -0.6 0 10 48 48|M 54 -4 C 72 11 86 -2 92 17 C 94 24 95 29 102 33",
                    "-1|1|0.28|1.3 -0.6 0 10 48 48|M 53.64 -0.88 C 70.56 13.22 83.72 1 89.36 18.86 C 91.24 25.44 92.18 30.14 98.76 33.9",
                    "-1|0|6|-0.7 0.7 0 9 48 48|M -6 38 C 6 28 -4 12 19 6 C 23 5 28 4 32 -3",
                    "-1|1|1.55|-0.7 0.7 0 9 48 48|M -6 38 C 6 28 -4 12 19 6 C 23 5 28 4 32 -3",
                    "-1|2|0.32|-0.7 0.7 0 9 48 48|M -6 38 C 6 28 -4 12 19 6 C 23 5 28 4 32 -3",
                    "-1|1|0.28|-0.7 0.7 0 9 48 48|M -2.76 38.6 C 8.52 29.2 -0.88 14.16 20.74 8.52 C 24.5 7.58 29.2 6.64 32.96 0.06",
                    "4|6|0.85|0.35 0.8 4 7.266666666666667 8 80|M 2.4 78.6 L 5.2 75.8 L 10.8 75.8 L 13.6 78.6 L 8 84.67 Z|1",
                    "-1|6|0.74|0.35 0.8 4 7.266666666666667 8 80|M 2.4 78.6 L 13.6 78.6 M 5.2 75.8 L 6.13 78.6 L 8 84.67 L 9.87 78.6 L 10.8 75.8 M 6.13 78.6 L 8 75.8 L 9.87 78.6",
                    "6|-1|1|0.35 0.8 4 7.266666666666667 8 80|M 5.4239999999999995 76.416 L 7.44 76.416 L 6.208 78.32 Z",
                    "6|-1|1|0 0 7 3.8 10.911999999999999 76.92 0.25 0.25|M 10.91 75.27 C 11.04 76.46 11.23 76.72 12.23 76.92 C 11.27 77.09 11.04 77.37 10.91 78.57 C 10.78 77.37 10.56 77.09 9.59 76.92 C 10.56 76.75 10.78 76.47 10.91 75.27 Z",
                    "5|6|0.85|0.35 0.8 4 9.9 87 84|M 81.9 82.72 L 84.45 80.17 L 89.55 80.17 L 92.1 82.72 L 87 88.25 Z|1",
                    "-1|6|0.74|0.35 0.8 4 9.9 87 84|M 81.9 82.72 L 92.1 82.72 M 84.45 80.17 L 85.3 82.72 L 87 88.25 L 88.7 82.72 L 89.55 80.17 M 85.3 82.72 L 87 80.17 L 88.7 82.72",
                    "6|-1|1|0.35 0.8 4 9.9 87 84|M 84.654 80.736 L 86.49 80.736 L 85.368 82.47 Z",
                    "6|-1|1|0 0 7 3.8 89.652 81.195 0.25 0.25|M 89.65 79.54 C 89.78 80.73 89.97 81 90.97 81.19 C 90.01 81.36 89.78 81.64 89.65 82.84 C 89.52 81.64 89.3 81.36 88.33 81.19 C 89.3 81.03 89.52 80.75 89.65 79.54 Z",
                    "3|6|0.85|0.35 0.8 4 10 90 13|M 86.8 12.2 L 88.4 10.6 L 91.6 10.6 L 93.2 12.2 L 90 15.67 Z|1",
                    "-1|6|0.74|0.35 0.8 4 10 90 13|M 86.8 12.2 L 93.2 12.2 M 88.4 10.6 L 88.93 12.2 L 90 15.67 L 91.07 12.2 L 91.6 10.6 M 88.93 12.2 L 90 10.6 L 91.07 12.2",
                    "6|-1|1|0.35 0.8 4 10 90 13|M 88.528 10.952 L 89.68 10.952 L 88.976 12.04 Z",
                    "6|-1|1|0 0 7 3.8 91.664 11.24 0.25 0.25|M 91.66 9.59 C 91.8 10.78 91.98 11.04 92.98 11.24 C 92.02 11.41 91.8 11.69 91.66 12.89 C 91.53 11.69 91.31 11.41 90.34 11.24 C 91.31 11.07 91.53 10.79 91.66 9.59 Z",
                    "5|6|0.85|0.35 0.8 4 7.2 6 26|M 4 25.5 L 5 24.5 L 7 24.5 L 8 25.5 L 6 27.67 Z|1",
                    "-1|6|0.74|0.35 0.8 4 7.2 6 26|M 4 25.5 L 8 25.5 M 5 24.5 L 5.33 25.5 L 6 27.67 L 6.67 25.5 L 7 24.5 M 5.33 25.5 L 6 24.5 L 6.67 25.5",
                    "6|-1|1|0.35 0.8 4 7.2 6 26|M 5.08 24.72 L 5.8 24.72 L 5.36 25.4 Z",
                    "6|-1|1|0 0 7 3.8 7.04 24.9 0.25 0.25|M 7.04 23.25 C 7.17 24.44 7.36 24.7 8.36 24.9 C 7.4 25.06 7.17 25.35 7.04 26.55 C 6.91 25.35 6.68 25.06 5.72 24.9 C 6.68 24.73 6.91 24.45 7.04 23.25 Z",
                    "6|-1|1|0 0 7 3.8 14 87 0.25 0.25|M 14 85.88 C 14.09 86.69 14.22 86.86 14.9 87 C 14.24 87.11 14.09 87.3 14 88.13 C 13.91 87.3 13.76 87.11 13.1 87 C 13.76 86.89 13.91 86.7 14 85.88 Z",
                    "6|-1|1|0 0 7 3.8 23 89 0.25 0.25|M 23 88.19 C 23.07 88.77 23.16 88.9 23.65 89 C 23.18 89.08 23.07 89.22 23 89.81 C 22.93 89.22 22.82 89.08 22.35 89 C 22.82 88.92 22.93 88.78 23 88.19 Z",
                    "6|-1|1|0 0 7 3.8 92 73 0.25 0.25|M 92 71.63 C 92.11 72.61 92.26 72.83 93.1 73 C 92.3 73.14 92.11 73.37 92 74.38 C 91.89 73.37 91.7 73.14 90.9 73 C 91.7 72.86 91.89 72.63 92 71.63 Z",
                    "6|-1|1|0 0 7 3.8 79 90 0.25 0.25|M 79 89.03 C 79.08 89.73 79.19 89.88 79.78 90 C 79.21 90.1 79.08 90.26 79 90.97 C 78.92 90.26 78.79 90.1 78.22 90 C 78.79 89.9 78.92 89.74 79 89.03 Z",
                    "6|-1|1|0 0 7 3.8 95 29 0.25 0.25|M 95 28.15 C 95.07 28.76 95.16 28.9 95.68 29 C 95.18 29.09 95.07 29.23 95 29.85 C 94.93 29.23 94.82 29.09 94.32 29 C 94.82 28.91 94.93 28.77 95 28.15 Z",
                    "6|-1|1|0 0 7 3.8 7 10 0.25 0.25|M 7 8.5 C 7.12 9.58 7.29 9.82 8.2 10 C 7.32 10.15 7.12 10.4 7 11.5 C 6.88 10.4 6.68 10.15 5.8 10 C 6.68 9.85 6.88 9.6 7 8.5 Z",
                    "6|-1|1|0 0 7 3.8 15 5 0.25 0.25|M 15 4.19 C 15.06 4.77 15.16 4.9 15.65 5 C 15.18 5.08 15.06 5.22 15 5.81 C 14.94 5.22 14.82 5.08 14.35 5 C 14.82 4.92 14.94 4.78 15 4.19 Z"
                ]}}
        case "☀ Retrowave":
            return {id:nombre, particula:"M 2 11 C 3 0 21 0 22 11 Z M 3 14 L 21 14 M 6 18 L 18 18 M 9 21 L 15 21", vx:[-6, 4], vy:[20, 43], spin:0.005, sway:0.9,
                escena:{nombre:nombre, paleta:"66368F F582B8 FF467F FFA051 FFDD88 1A1045 3B1A68 9940A5 58D4FF F637C3", flujo:"carretera", opacidades:[43,49,96,108,127,101,93,119,124,128], capas:[
                    "0|-1|1|0 0 0 0 0 0|M 71 35 C 71 57.64 60.7 76 48 76 C 35.3 76 25 57.64 25 35 C 25 12.36 35.3 -6 48 -6 C 60.7 -6 71 12.36 71 35 Z|1",
                    "1|-1|1|0 0 0 0 0 0|M 66 35 C 66 53.23 57.94 68 48 68 C 38.06 68 30 53.23 30 35 C 30 16.77 38.06 2 48 2 C 57.94 2 66 16.77 66 35 Z|1",
                    "4|-1|1|0 0 0 0 0 0|M 48 12 L 44.67 12.81 L 43.34 13.61 L 42.35 14.42 L 41.54 15.23 L 40.84 16.03 L 40.24 16.84 L 55.76 16.84 L 55.16 16.03 L 54.46 15.23 L 53.65 14.42 L 52.66 13.61 L 51.33 12.81 L 48 12 Z",
                    "4|-1|1|0 0 0 0 0 0|M 40.2 16.9 L 39.67 17.71 L 39.19 18.51 L 38.76 19.32 L 38.38 20.13 L 38.02 20.93 L 37.7 21.74 L 58.3 21.74 L 57.98 20.93 L 57.62 20.13 L 57.24 19.32 L 56.81 18.51 L 56.33 17.71 L 55.8 16.9 Z",
                    "3|-1|1|0 0 0 0 0 0|M 37.68 21.8 L 37.39 22.61 L 37.13 23.41 L 36.89 24.22 L 36.68 25.03 L 36.49 25.83 L 36.31 26.64 L 59.69 26.64 L 59.51 25.83 L 59.32 25.03 L 59.11 24.22 L 58.87 23.41 L 58.61 22.61 L 58.32 21.8 Z",
                    "3|-1|1|0 0 0 0 0 0|M 36.3 26.7 L 36.16 27.45 L 36.04 28.2 L 35.93 28.95 L 35.84 29.7 L 35.76 30.45 L 35.7 31.2 L 60.3 31.2 L 60.24 30.45 L 60.16 29.7 L 60.07 28.95 L 59.96 28.2 L 59.84 27.45 L 59.7 26.7 Z",
                    "3|-1|1|0 0 0 0 0 0|M 35.67 31.6 L 35.64 32.29 L 35.61 32.99 L 35.6 33.68 L 35.6 34.37 L 35.61 35.07 L 35.64 35.76 L 60.36 35.76 L 60.39 35.07 L 60.4 34.37 L 60.4 33.68 L 60.39 32.99 L 60.36 32.29 L 60.33 31.6 Z",
                    "2|-1|1|0 0 0 0 0 0|M 35.68 36.5 L 35.73 37.14 L 35.78 37.77 L 35.85 38.41 L 35.93 39.05 L 36.02 39.68 L 36.12 40.32 L 59.88 40.32 L 59.98 39.68 L 60.07 39.05 L 60.15 38.41 L 60.22 37.77 L 60.27 37.14 L 60.32 36.5 Z",
                    "2|-1|1|0 0 0 0 0 0|M 36.32 41.4 L 36.44 41.98 L 36.58 42.56 L 36.72 43.14 L 36.88 43.72 L 37.04 44.3 L 37.22 44.88 L 58.78 44.88 L 58.96 44.3 L 59.12 43.72 L 59.28 43.14 L 59.42 42.56 L 59.56 41.98 L 59.68 41.4 Z",
                    "2|-1|1|0 0 0 0 0 0|M 37.72 46.3 L 37.92 46.82 L 38.14 47.35 L 38.37 47.87 L 38.62 48.39 L 38.89 48.92 L 39.17 49.44 L 56.83 49.44 L 57.11 48.92 L 57.38 48.39 L 57.63 47.87 L 57.86 47.35 L 58.08 46.82 L 58.28 46.3 Z",
                    "2|-1|1|0 0 0 0 0 0|M 40.27 51.2 L 40.61 51.67 L 40.98 52.13 L 41.38 52.6 L 41.81 53.07 L 42.3 53.53 L 42.83 54 L 53.17 54 L 53.7 53.53 L 54.19 53.07 L 54.62 52.6 L 55.02 52.13 L 55.39 51.67 L 55.73 51.2 Z",
                    "6|-1|1|0 0 0 0 0 0|M 0 55 L 0 41 L 10 29 L 14 34 L 20 27 L 34 46 L 38 43 L 45 55 L 56 53 L 63 39 L 66 44 L 79 24 L 87 39 L 93 35 L 96 39 L 96 57 Z",
                    "5|-1|1|0 0 0 0 0 0|M 0 57 L 0 23 L 10 38 L 15 34 L 25 50 L 32 44 L 44 57 Z M 50 57 L 64 48 L 73 38 L 77 41 L 89 21 L 96 34 L 96 57 Z|1",
                    "-1|7|0.6|0 0 0 0 0 0|M 0 23 L 10 38 L 15 34 L 25 50 L 32 44 L 44 57 M 50 57 L 64 48 L 73 38 L 77 41 L 89 21 L 96 34 M 20 27 L 34 46 M 66 44 L 79 24",
                    "-1|2|0.38|0 0 0 0 0 0|M 0 23 L 4 48 L 10 38 L 7 55 M 15 34 L 18 51 L 23 56 M 89 21 L 87 41 L 80 54 M 89 21 L 94 55 M 73 38 L 68 55",
                    "5|-1|1|0 0 0 0 0 0|M 0 57 L 96 57 L 96 96 L 0 96 Z",
                    "-1|9|0.83|0 0 0 0 0 0|M 0 57 L 96 57",
                    "-1|7|0.38|0 0 0 0 0 0|M 48 57 L -48 96 M 48 57 L -36 96 M 48 57 L -24 96 M 48 57 L -12 96 M 48 57 L 0 96 M 48 57 L 12 96 M 48 57 L 24 96 M 48 57 L 36 96 M 48 57 L 48 96 M 48 57 L 60 96 M 48 57 L 72 96 M 48 57 L 84 96 M 48 57 L 96 96 M 48 57 L 108 96 M 48 57 L 120 96 M 48 57 L 132 96 M 48 57 L 144 96",
                    "-1|8|0.72|0 0 0 0 0 0|M 48 57 L 12 96 M 48 57 L 84 96",
                    "-1|9|0.57|0 0 0 0 0 0|M 48 57 L 18 96 M 48 57 L 78 96",
                    "4|-1|1|0 0 0 3.8 6 23 0.23 0.23|M 6 21.7 C 6.16 22.7 6.23 22.84 7.07 23 C 6.23 23.16 6.16 23.3 6 24.3 C 5.84 23.3 5.77 23.16 4.93 23 C 5.77 22.84 5.84 22.7 6 21.7 Z",
                    "4|-1|1|0 0 0 4.43 27 14 0.23 0.23|M 27 12.5 C 27.18 13.65 27.27 13.82 28.23 14 C 27.27 14.18 27.18 14.35 27 15.5 C 26.82 14.35 26.73 14.18 25.77 14 C 26.73 13.82 26.82 13.65 27 12.5 Z",
                    "4|-1|1|0 0 0 5.06 69 32 0.23 0.23|M 69 30.9 C 69.13 31.75 69.2 31.87 69.9 32 C 69.2 32.13 69.13 32.25 69 33.1 C 68.87 32.25 68.8 32.13 68.1 32 C 68.8 31.87 68.87 31.75 69 30.9 Z",
                    "4|-1|1|0 0 0 5.69 92 8 0.23 0.23|M 92 6.4 C 92.19 7.63 92.29 7.81 93.31 8 C 92.29 8.19 92.19 8.37 92 9.6 C 91.81 8.37 91.71 8.19 90.69 8 C 91.71 7.81 91.81 7.63 92 6.4 Z",
                    "4|-1|1|0 0 0 6.32 82 21 0.23 0.23|M 82 20.25 C 82.09 20.83 82.14 20.91 82.61 21 C 82.14 21.09 82.09 21.17 82 21.75 C 81.91 21.17 81.86 21.09 81.39 21 C 81.86 20.91 81.91 20.83 82 20.25 Z",
                    "8|-1|1|0 0 0 3.7 32 24 0.23 0.23|M 32 21.7 C 32.28 23.47 32.41 23.72 33.89 24 C 32.41 24.28 32.28 24.53 32 26.3 C 31.72 24.53 31.59 24.28 30.11 24 C 31.59 23.72 31.72 23.47 32 21.7 Z",
                    "4|-1|1|0 0 0 3.7 68 14 0.23 0.23|M 68 11.8 C 68.26 13.49 68.4 13.74 69.8 14 C 68.4 14.26 68.26 14.51 68 16.2 C 67.74 14.51 67.6 14.26 66.2 14 C 67.6 13.74 67.74 13.49 68 11.8 Z"
                ]}}
        case "◆ Cyberpunk":
            return {id:nombre, particula:"M 2 4 L 14 4 L 17 9 L 22 9 M 2 9 L 8 9 L 12 15 L 22 15 M 8 17 L 3 22 M 13 22 L 22 22", vx:[-6, 4], vy:[20, 43], spin:0.005, sway:0.9,
                escena:{nombre:nombre, paleta:"251741 3B236A 70338E E7529C 25D9DC", opacidades:[95,108,124,145,166], capas:[
                    "0|-1|1|0 0 0 0 0 0|M 0 72 L 7.7 72 L 7.7 96 L 0 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 0.8 74 L 0.8 77",
                    "3|-1|1|0 0 0 0 0 0|M 2 76 L 4 76 L 4 77 L 2 77 Z M 2 79 L 5 79 L 5 80 L 2 80 Z M 2 82 L 4 82 L 4 83 L 2 83 Z M 2 85 L 5 85 L 5 86 L 2 86 Z M 2 88 L 4 88 L 4 89 L 2 89 Z",
                    "1|-1|1|0 0 0 0 0 0|M 7.7 53 L 15.4 53 L 15.4 96 L 7.7 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 8.5 55 L 8.5 67.5",
                    "4|-1|1|0 0 0 0 0 0|M 9.7 57 L 11.7 57 L 11.7 58 L 9.7 58 Z M 9.7 60 L 12.7 60 L 12.7 61 L 9.7 61 Z M 9.7 63 L 11.7 63 L 11.7 64 L 9.7 64 Z M 9.7 66 L 12.7 66 L 12.7 67 L 9.7 67 Z M 9.7 69 L 11.7 69 L 11.7 70 L 9.7 70 Z",
                    "2|-1|1|0 0 0 0 0 0|M 15.4 34 L 23.1 34 L 23.1 96 L 15.4 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 16.2 36 L 16.2 58",
                    "3|-1|1|0 0 0 0 0 0|M 17.4 38 L 19.4 38 L 19.4 39 L 17.4 39 Z M 17.4 41 L 20.4 41 L 20.4 42 L 17.4 42 Z M 17.4 44 L 19.4 44 L 19.4 45 L 17.4 45 Z M 17.4 47 L 20.4 47 L 20.4 48 L 17.4 48 Z M 17.4 50 L 19.4 50 L 19.4 51 L 17.4 51 Z",
                    "0|-1|1|0 0 0 0 0 0|M 23.1 68 L 30.8 68 L 30.8 96 L 23.1 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 23.9 70 L 23.9 75",
                    "4|-1|1|0 0 0 0 0 0|M 25.1 72 L 27.1 72 L 27.1 73 L 25.1 73 Z M 25.1 75 L 28.1 75 L 28.1 76 L 25.1 76 Z M 25.1 78 L 27.1 78 L 27.1 79 L 25.1 79 Z M 25.1 81 L 28.1 81 L 28.1 82 L 25.1 82 Z M 25.1 84 L 27.1 84 L 27.1 85 L 25.1 85 Z",
                    "1|-1|1|0 0 0 0 0 0|M 30.8 49 L 38.5 49 L 38.5 96 L 30.8 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 31.6 51 L 31.6 65.5",
                    "3|-1|1|0 0 0 0 0 0|M 32.8 53 L 34.8 53 L 34.8 54 L 32.8 54 Z M 32.8 56 L 35.8 56 L 35.8 57 L 32.8 57 Z M 32.8 59 L 34.8 59 L 34.8 60 L 32.8 60 Z M 32.8 62 L 35.8 62 L 35.8 63 L 32.8 63 Z M 32.8 65 L 34.8 65 L 34.8 66 L 32.8 66 Z",
                    "2|-1|1|0 0 0 0 0 0|M 38.5 30 L 46.2 30 L 46.2 96 L 38.5 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 39.3 32 L 39.3 56",
                    "4|-1|1|0 0 0 0 0 0|M 40.5 34 L 42.5 34 L 42.5 35 L 40.5 35 Z M 40.5 37 L 43.5 37 L 43.5 38 L 40.5 38 Z M 40.5 40 L 42.5 40 L 42.5 41 L 40.5 41 Z M 40.5 43 L 43.5 43 L 43.5 44 L 40.5 44 Z M 40.5 46 L 42.5 46 L 42.5 47 L 40.5 47 Z",
                    "0|-1|1|0 0 0 0 0 0|M 46.2 64 L 53.9 64 L 53.9 96 L 46.2 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 47 66 L 47 73",
                    "3|-1|1|0 0 0 0 0 0|M 48.2 68 L 50.2 68 L 50.2 69 L 48.2 69 Z M 48.2 71 L 51.2 71 L 51.2 72 L 48.2 72 Z M 48.2 74 L 50.2 74 L 50.2 75 L 48.2 75 Z M 48.2 77 L 51.2 77 L 51.2 78 L 48.2 78 Z M 48.2 80 L 50.2 80 L 50.2 81 L 48.2 81 Z",
                    "1|-1|1|0 0 0 0 0 0|M 53.9 45 L 61.6 45 L 61.6 96 L 53.9 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 54.7 47 L 54.7 63.5",
                    "4|-1|1|0 0 0 0 0 0|M 55.9 49 L 57.9 49 L 57.9 50 L 55.9 50 Z M 55.9 52 L 58.9 52 L 58.9 53 L 55.9 53 Z M 55.9 55 L 57.9 55 L 57.9 56 L 55.9 56 Z M 55.9 58 L 58.9 58 L 58.9 59 L 55.9 59 Z M 55.9 61 L 57.9 61 L 57.9 62 L 55.9 62 Z",
                    "2|-1|1|0 0 0 0 0 0|M 61.6 26 L 69.3 26 L 69.3 96 L 61.6 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 62.4 28 L 62.4 54",
                    "3|-1|1|0 0 0 0 0 0|M 63.6 30 L 65.6 30 L 65.6 31 L 63.6 31 Z M 63.6 33 L 66.6 33 L 66.6 34 L 63.6 34 Z M 63.6 36 L 65.6 36 L 65.6 37 L 63.6 37 Z M 63.6 39 L 66.6 39 L 66.6 40 L 63.6 40 Z M 63.6 42 L 65.6 42 L 65.6 43 L 63.6 43 Z",
                    "0|-1|1|0 0 0 0 0 0|M 69.3 60 L 77 60 L 77 96 L 69.3 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 70.1 62 L 70.1 71",
                    "4|-1|1|0 0 0 0 0 0|M 71.3 64 L 73.3 64 L 73.3 65 L 71.3 65 Z M 71.3 67 L 74.3 67 L 74.3 68 L 71.3 68 Z M 71.3 70 L 73.3 70 L 73.3 71 L 71.3 71 Z M 71.3 73 L 74.3 73 L 74.3 74 L 71.3 74 Z M 71.3 76 L 73.3 76 L 73.3 77 L 71.3 77 Z",
                    "1|-1|1|0 0 0 0 0 0|M 77 41 L 84.7 41 L 84.7 96 L 77 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 77.8 43 L 77.8 61.5",
                    "3|-1|1|0 0 0 0 0 0|M 79 45 L 81 45 L 81 46 L 79 46 Z M 79 48 L 82 48 L 82 49 L 79 49 Z M 79 51 L 81 51 L 81 52 L 79 52 Z M 79 54 L 82 54 L 82 55 L 79 55 Z M 79 57 L 81 57 L 81 58 L 79 58 Z",
                    "2|-1|1|0 0 0 0 0 0|M 84.7 22 L 92.4 22 L 92.4 96 L 84.7 96 Z",
                    "-1|4|0.45|0 0 0 0 0 0|M 85.5 24 L 85.5 52",
                    "4|-1|1|0 0 0 0 0 0|M 86.7 26 L 88.7 26 L 88.7 27 L 86.7 27 Z M 86.7 29 L 89.7 29 L 89.7 30 L 86.7 30 Z M 86.7 32 L 88.7 32 L 88.7 33 L 86.7 33 Z M 86.7 35 L 89.7 35 L 89.7 36 L 86.7 36 Z M 86.7 38 L 88.7 38 L 88.7 39 L 86.7 39 Z",
                    "0|-1|1|0 0 0 0 0 0|M 92.4 56 L 100.1 56 L 100.1 96 L 92.4 96 Z",
                    "-1|3|0.45|0 0 0 0 0 0|M 93.2 58 L 93.2 69",
                    "3|-1|1|0 0 0 0 0 0|M 94.4 60 L 96.4 60 L 96.4 61 L 94.4 61 Z M 94.4 63 L 97.4 63 L 97.4 64 L 94.4 64 Z M 94.4 66 L 96.4 66 L 96.4 67 L 94.4 67 Z M 94.4 69 L 97.4 69 L 97.4 70 L 94.4 70 Z M 94.4 72 L 96.4 72 L 96.4 73 L 94.4 73 Z",
                    "-1|4|0.61|0 0 0 0 0 0|M -2 64 L 15 64 L 20 71 L 58 71 L 68 59 L 98 59",
                    "-1|3|0.7|0 0 0 0 0 0|M -2 67 L 14 67 L 19 74 L 59 74 L 69 62 L 98 62"
                ]}}
        case "⛩ King of Curses":
            return {id:nombre, particula:"M 1 17 L 18 4 L 11 13 L 4 20 Z M 9 22 L 23 8 L 17 18 Z", vx:[-19, 15], vy:[-50, -19], spin:0.036, sway:1.9,
                escena:{nombre:nombre, paleta:"2C161D 651E2A 7E2D2B 6C0000 B1967B", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 69.00 L 4.00 83.52 L 11.00 80.10 L 18.00 81.89 L 25.00 80.51 L 32.00 81.55 L 39.00 85.89 L 46.00 85.38 L 53.00 86.53 L 60.00 86.43 L 67.00 79.96 L 74.00 85.16 L 81.00 80.53 L 88.00 70.56 L 95.00 71.44 L 102.00 63.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 69.00 L 4.00 83.52 L 11.00 80.10 L 18.00 81.89 L 25.00 80.51 L 32.00 81.55 L 39.00 85.89 L 46.00 85.38 L 53.00 86.53 L 60.00 86.43 L 67.00 79.96 L 74.00 85.16 L 81.00 80.53 L 88.00 70.56 L 95.00 71.44 L 102.00 63.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 79.00 L 4.00 73.40 L 11.00 81.07 L 18.00 86.22 L 25.00 84.85 L 32.00 92.46 L 39.00 89.08 L 46.00 90.37 L 53.00 92.95 L 60.00 89.30 L 67.00 91.20 L 74.00 92.11 L 81.00 88.39 L 88.00 78.93 L 95.00 83.29 L 102.00 74.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 79.00 L 4.00 73.40 L 11.00 81.07 L 18.00 86.22 L 25.00 84.85 L 32.00 92.46 L 39.00 89.08 L 46.00 90.37 L 53.00 92.95 L 60.00 89.30 L 67.00 91.20 L 74.00 92.11 L 81.00 88.39 L 88.00 78.93 L 95.00 83.29 L 102.00 74.00",
                    "2|3|0.42|0 0 0 0 0 0|M 2.50 86.00 L 7.00 72.00 L 11.50 83.00 L 8.00 87.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 7 72 L 8 87",
                    "2|3|0.42|0 0 0 0 0 0|M 10.21 85.00 L 15.00 71.00 L 19.79 82.00 L 16.00 86.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 15 71 L 16 86",
                    "2|3|0.42|0 0 0 0 0 0|M 79.00 85.00 L 83.00 71.00 L 87.00 82.00 L 84.00 86.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 83 71 L 84 86",
                    "2|3|0.42|0 0 0 0 0 0|M 86.70 95.00 L 91.00 81.00 L 95.30 92.00 L 92.00 96.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 91 81 L 92 96",
                    "-1|4|0.44|1.76 0.6 0 6.86 48 48|M 77.47 14.15 L 81.38 11.16 L 79.77 13.23 L 78.16 14.84 Z M 79.31 15.30 L 82.53 12.08 L 81.15 14.38 Z",
                    "-1|2|0.44|0 0 0 0 0 0|M 12.70 83.50 L 17.80 79.60 L 15.70 82.30 L 13.60 84.40 Z M 15.10 85.00 L 19.30 80.80 L 17.50 83.80 Z"
                ]}}
        case "♾ The Honored One":
            return {id:nombre, particula:"M 12 12 C 8 4 1 4 1 12 C 1 20 8 20 12 12 C 16 4 23 4 23 12 C 23 20 16 20 12 12 Z", vx:[-5, 11], vy:[-11, 5], spin:0.026, sway:3.4,
                escena:{nombre:nombre, paleta:"134986 296CCC 318DDF 5ACBFF C3F9FF", opacidades:[54,64,71,98,148], capas:[
                    "-1|1|0.38|0 2 2 7 48 48|M -3 61 C 19 99 66 104 101 10",
                    "-1|2|0.38|0 2 2 8 48 48|M -3 66 C 19 104 66 99 101 15",
                    "-1|1|0.38|0 2 2 9 48 48|M -3 71 C 19 109 66 94 101 20",
                    "-1|2|0.38|0 2 2 10 48 48|M -3 76 C 19 114 66 89 101 25",
                    "0|-1|1|0 0 0 0 0 0|M 60 -3 C 76 9 68 45 97 55 L 100 -3 Z|1",
                    "-1|3|0.48|0 0 0 0 0 0|M 92 0 C 93 22 73 35 65 35 M 61 36 C 44 39 28 31 25 23",
                    "-1|1|0.5|0 0.8 4 8 87 21|M 91.6 28.07 L 90.94 29.29 L 90.19 30.32 L 89.36 31.11 L 88.48 31.66 L 87.56 31.95 L 86.62 31.98 L 85.69 31.74 L 84.8 31.23 L 83.96 30.48 L 83.19 29.5 L 82.52 28.32 L 81.95 26.95 L 81.51 25.44 L 81.2 23.82 L 81.03 22.14 L 81.01 20.42 L 81.13 18.72 L 81.39 17.08 L 81.79 15.53 L 82.32 14.11 L 82.96 12.87 L 83.7 11.81 L 84.52 10.99 L 85.4 10.4 L 86.31 10.07 L 87.25 10.01 L 88.18 10.21 L 89.08 10.68 L 89.93 11.4 L 90.7 12.35 L 91.39 13.51 L 91.97 14.85",
                    "-1|2|0.5|0 0.8 4 9 87 21|M 93.89 31.61 L 92.91 33.44 L 91.79 34.97 L 90.54 36.17 L 89.22 36.99 L 87.83 37.43 L 86.43 37.47 L 85.04 37.1 L 83.7 36.35 L 82.44 35.23 L 81.29 33.75 L 80.28 31.97 L 79.43 29.93 L 78.77 27.66 L 78.3 25.24 L 78.05 22.71 L 78.01 20.14 L 78.19 17.59 L 78.59 15.12 L 79.19 12.8 L 79.98 10.67 L 80.94 8.8 L 82.05 7.22 L 83.28 5.98 L 84.59 5.1 L 85.97 4.61 L 87.37 4.51 L 88.77 4.82 L 90.12 5.52 L 91.39 6.6 L 92.56 8.02 L 93.59 9.76 L 94.46 11.77",
                    "-1|3|0.5|0 0.8 4 10 87 21|M 96.19 35.14 L 94.88 37.59 L 93.38 39.63 L 91.72 41.22 L 89.95 42.32 L 88.11 42.91 L 86.24 42.96 L 84.39 42.47 L 82.6 41.47 L 80.92 39.97 L 79.39 38.01 L 78.04 35.63 L 76.91 32.9 L 76.02 29.88 L 75.4 26.65 L 75.06 23.28 L 75.02 19.85 L 75.26 16.45 L 75.79 13.16 L 76.59 10.06 L 77.64 7.23 L 78.92 4.73 L 80.4 2.63 L 82.04 0.97 L 83.79 -0.2 L 85.63 -0.86 L 87.5 -0.98 L 89.35 -0.57 L 91.15 0.36 L 92.85 1.79 L 94.41 3.69 L 95.79 6.01 L 96.95 8.7",
                    "4|-1|1|0 0 0 3.8 6 23 0.23 0.23|M 6 21.7 C 6.16 22.7 6.23 22.84 7.07 23 C 6.23 23.16 6.16 23.3 6 24.3 C 5.84 23.3 5.77 23.16 4.93 23 C 5.77 22.84 5.84 22.7 6 21.7 Z",
                    "4|-1|1|0 0 0 4.43 27 14 0.23 0.23|M 27 12.5 C 27.18 13.65 27.27 13.82 28.23 14 C 27.27 14.18 27.18 14.35 27 15.5 C 26.82 14.35 26.73 14.18 25.77 14 C 26.73 13.82 26.82 13.65 27 12.5 Z",
                    "4|-1|1|0 0 0 5.06 69 32 0.23 0.23|M 69 30.9 C 69.13 31.75 69.2 31.87 69.9 32 C 69.2 32.13 69.13 32.25 69 33.1 C 68.87 32.25 68.8 32.13 68.1 32 C 68.8 31.87 68.87 31.75 69 30.9 Z",
                    "4|-1|1|0 0 0 5.69 92 8 0.23 0.23|M 92 6.4 C 92.19 7.63 92.29 7.81 93.31 8 C 92.29 8.19 92.19 8.37 92 9.6 C 91.81 8.37 91.71 8.19 90.69 8 C 91.71 7.81 91.81 7.63 92 6.4 Z",
                    "4|-1|1|0 0 0 6.32 82 21 0.23 0.23|M 82 20.25 C 82.09 20.83 82.14 20.91 82.61 21 C 82.14 21.09 82.09 21.17 82 21.75 C 81.91 21.17 81.86 21.09 81.39 21 C 81.86 20.91 81.91 20.83 82 20.25 Z",
                    "4|-1|1|0 0 0 3.8 71 78 0.23 0.23|M 71 75.6 C 71.29 77.45 71.43 77.71 72.97 78 C 71.43 78.29 71.29 78.55 71 80.4 C 70.71 78.55 70.57 78.29 69.03 78 C 70.57 77.71 70.71 77.45 71 75.6 Z",
                    "4|-1|1|0 0 0 4.43 9 73 0.23 0.23|M 9 69.8 C 9.38 72.26 9.58 72.62 11.62 73 C 9.58 73.38 9.38 73.74 9 76.2 C 8.62 73.74 8.42 73.38 6.38 73 C 8.42 72.62 8.62 72.26 9 69.8 Z",
                    "4|-1|1|0 0 0 5.06 32 86 0.23 0.23|M 32 84.4 C 32.19 85.63 32.29 85.81 33.31 86 C 32.29 86.19 32.19 86.37 32 87.6 C 31.81 86.37 31.71 86.19 30.69 86 C 31.71 85.81 31.81 85.63 32 84.4 Z",
                    "4|-1|1|0 0 0 5.69 78 13 0.23 0.23|M 78 9.5 C 78.42 12.2 78.63 12.58 80.87 13 C 78.63 13.42 78.42 13.8 78 16.5 C 77.58 13.8 77.37 13.42 75.13 13 C 77.37 12.58 77.58 12.2 78 9.5 Z",
                    "4|-1|1|0 0 0 6.32 84 44 0.23 0.23|M 84 41.2 C 84.34 43.36 84.5 43.66 86.3 44 C 84.5 44.34 84.34 44.64 84 46.8 C 83.66 44.64 83.5 44.34 81.7 44 C 83.5 43.66 83.66 43.36 84 41.2 Z"
                ]}}
        case "Personalizado":
            return {id:nombre, particula:"M 12 1 L 23 12 L 12 23 L 1 12 Z M 12 1 L 8 12 L 12 23 L 16 12 Z M 1 12 L 23 12", vx:[-8, 14], vy:[1, 13], spin:0.037, sway:1.1,
                escena:{nombre:nombre, paleta:"1E2431 9FA1A5 486E8D 9D9FA3 A8A9AC", capas:[
                    "0|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 76.00 L 4.00 80.84 L 11.00 79.38 L 18.00 84.11 L 25.00 78.85 L 32.00 84.93 L 39.00 85.66 L 46.00 85.78 L 53.00 82.31 L 60.00 83.30 L 67.00 79.61 L 74.00 79.49 L 81.00 82.39 L 88.00 68.18 L 95.00 70.47 L 102.00 68.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 76.00 L 4.00 80.84 L 11.00 79.38 L 18.00 84.11 L 25.00 78.85 L 32.00 84.93 L 39.00 85.66 L 46.00 85.78 L 53.00 82.31 L 60.00 83.30 L 67.00 79.61 L 74.00 79.49 L 81.00 82.39 L 88.00 68.18 L 95.00 70.47 L 102.00 68.00",
                    "1|-1|1|0 0 0 0 0 0|M -3.00 96.00 L -3.00 87.00 L 4.00 79.67 L 11.00 91.13 L 18.00 79.00 L 25.00 91.50 L 32.00 89.70 L 39.00 91.42 L 46.00 88.76 L 53.00 91.89 L 60.00 92.43 L 67.00 92.25 L 74.00 89.27 L 81.00 78.43 L 88.00 80.52 L 95.00 74.52 L 102.00 68.00 L 103.00 98.00 Z",
                    "-1|3|0.46|0 0 0 0 0 0|M -3.00 87.00 L 4.00 79.67 L 11.00 91.13 L 18.00 79.00 L 25.00 91.50 L 32.00 89.70 L 39.00 91.42 L 46.00 88.76 L 53.00 91.89 L 60.00 92.43 L 67.00 92.25 L 74.00 89.27 L 81.00 78.43 L 88.00 80.52 L 95.00 74.52 L 102.00 68.00",
                    "2|3|0.42|0 0 0 0 0 0|M 3.74 96.00 L 7.00 82.00 L 10.26 93.00 L 8.00 97.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 7 82 L 8 97",
                    "2|3|0.42|0 0 0 0 0 0|M 11.87 88.00 L 15.00 74.00 L 18.13 85.00 L 16.00 89.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 15 74 L 16 89",
                    "2|3|0.42|0 0 0 0 0 0|M 78.54 96.00 L 83.00 82.00 L 87.46 93.00 L 84.00 97.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 83 82 L 84 97",
                    "2|3|0.42|0 0 0 0 0 0|M 88.22 97.00 L 91.00 83.00 L 93.78 94.00 L 92.00 98.00 Z",
                    "-1|4|0.34|0 0 0 0 0 0|M 91 83 L 92 98",
                    "-1|4|0.44|3.43 0.6 0 5.48 48 48|M 15.00 10.47 L 17.53 13.00 L 15.00 15.53 L 12.47 13.00 Z M 15.00 10.47 L 14.08 13.00 L 15.00 15.53 L 15.92 13.00 Z M 12.47 13.00 L 17.53 13.00",
                    "-1|2|0.44|0 0 0 0 0 0|M 81.00 78.70 L 84.30 82.00 L 81.00 85.30 L 77.70 82.00 Z M 81.00 78.70 L 79.80 82.00 L 81.00 85.30 L 82.20 82.00 Z M 77.70 82.00 L 84.30 82.00"
                ]}}
    }
    return {id:"", particula:""}
}

class LienzoOverlay {
    regionTema := 0
    areaTema := 0
    hdc := 0
    hbm := 0
    anterior := 0
    imagen := 0
    g := 0
    ocupado := false

    __New(w, h, conAlfa) {
        this.w := w
        this.h := h
        this.tam := Buffer(8)
        NumPut("Int", w, "Int", h, this.tam)
        this.blend := Buffer(4)
        NumPut("UInt", 0x01FF0000, this.blend)
        this.hdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        if !this.hdc
            return
        bmi := Buffer(40, 0)
        NumPut("UInt", 40, "Int", w, "Int", -h, "UShort", 1, "UShort", 32, bmi)
        bits := 0
        this.hbm := DllCall("CreateDIBSection", "Ptr", this.hdc, "Ptr", bmi, "UInt", 0,
            "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
        if (!this.hbm || !bits)
            return
        this.anterior := DllCall("SelectObject", "Ptr", this.hdc, "Ptr", this.hbm, "Ptr")
        if (!this.anterior || !conAlfa)
            return
        bmp := 0, g := 0
        if DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", w * 4,
            "Int", 0xE200B, "Ptr", bits, "Ptr*", &bmp)
            return
        this.imagen := bmp
        if DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", bmp, "Ptr*", &g)
            return
        this.g := g
        DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    }

    __Delete() {
        if this.regionTema
            DllCall("DeleteObject", "Ptr", this.regionTema)
        if this.g
            DllCall("gdiplus\GdipDeleteGraphics", "Ptr", this.g)
        if this.imagen
            DllCall("gdiplus\GdipDisposeImage", "Ptr", this.imagen)
        if this.anterior
            DllCall("SelectObject", "Ptr", this.hdc, "Ptr", this.anterior)
        if this.hdc
            DllCall("DeleteDC", "Ptr", this.hdc)
        if this.hbm
            DllCall("DeleteObject", "Ptr", this.hbm)
    }
}
