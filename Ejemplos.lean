import CodigoTributario

open Std.Time CodigoTributario

/-- Calendario hipotético con fines de semana y un asueto el 6 de octubre. -/
private def calendario : Calendario where
  desde := date("2010-10-02")
  hasta := date("2010-10-31")
  esHabil fecha :=
    fecha.weekday != .saturday && fecha.weekday != .sunday && fecha != date("2010-10-06")

example : vencimientoDiasHabiles calendario date("2010-10-01") 1 =
    some date("2010-10-04") := by decide

example : vencimientoProcedimental calendario date("2010-10-06") =
    some date("2010-10-07") := by decide

example : vencimientoProcedimental calendario date("2010-10-10") =
    some date("2010-10-11") := by decide

example : vencimientoProcedimental calendario date("2010-10-11") =
    some date("2010-10-11") := by decide

example : vencimientoMeses date("2010-01-31") 1 = date("2010-02-28") := by decide

example : vencimientoMeses date("2012-01-31") 2 = date("2012-03-31") := by decide

example : vencimientoAnios date("2012-02-29") 1 = date("2013-02-28") := by decide

example : esFraccionDeMes date("2010-01-31") date("2010-03-01") 1 := by decide

example : vencimientoEmplazamiento106 calendario date("2010-10-01") =
    some date("2010-10-18") := by decide

example : evaluarPresentacion106 calendario date("2010-10-01") date("2010-10-18") =
    some true := by decide

example : evaluarPresentacion106 calendario date("2010-10-01") date("2010-10-19") =
    some false := by decide

example : evaluarPresentacion106 { calendario with hasta := date("2010-10-15") }
    date("2010-10-01") date("2010-10-18") = none := by decide

private def hechosAmbito (aduanera : Option Bool) : String → Option Bool
  | "relación originada en un tributo estatal" => some true
  | "relación aduanera" => aduanera
  | "relación tributaria municipal" => some false
  | _ => none

example : (evaluarArticulo (ct "2") (hechosAmbito (some false))).map Prod.snd = [some true] := by decide
example : (evaluarArticulo (ct "2") (hechosAmbito (some true))).map Prod.snd = [some false] := by decide
example : (evaluarArticulo (ct "2") (hechosAmbito none)).map Prod.snd = [none] := by decide

example : vencimientoPagoACuenta152 { calendario with desde := date("2010-10-01") }
    date("2010-09-15") = some date("2010-10-15") := by decide

example : vencimientoOrdinarioDictamen134 2010 = date("2011-05-31") := by decide

example : vencimientoPrescripcion84 date("2010-02-28") = date("2020-03-01") := by decide

example : vencimientoInicioCobro270 { calendario with hasta := date("2010-11-30") }
    date("2010-10-01") = some date("2010-11-15") := by decide

example : multaOmitirDeclaracion238 1000 500 = 500 := by decide
example : multaDeclaracionTardia238 date("2010-01-31") date("2010-02-28") 1234 100 =
    some (Rat.normalize 617 10) := by decide
example : multaDeclaracionTardia238 date("2010-01-31") date("2010-03-01") 1234 100 =
    some (Rat.normalize 617 5) := by decide
example : multaDeclaracionTardia238 date("2010-01-31") date("2010-03-01") 0 100 =
    some 100 := by decide
example : multaRetencion246 .enteroInsuficiente 10000 = 98000 := by decide
example : multaAnticipo247 .sinEntero 200000 = 150000 := by decide
example : multaCumplimientoTardio262A 10 1000 100 = some 350 := by decide
example : multaCumplimientoTardio262A 11 1000 100 = some 500 := by decide

#eval show IO Unit from do
  unless indice.size == 336 && (indice.filter fun loc => loc.articulo.decreto == 230).size == 324 do
    throw (IO.userError "El índice debe cubrir los 324 artículos del Código y las 12 disposiciones reproducidas")
  for loc in indice do
    let entradas := reglasDe loc.articulo
    if entradas.isEmpty then
      throw (IO.userError s!"Falta una regla para el artículo {repr loc.articulo}")
    if loc.derogado && !entradas.all (·.efecto.modalidad == .deroga) then
      throw (IO.userError s!"Un artículo derogado tiene un efecto activo: {repr loc.articulo}")
  for entrada in reglas do
    if (buscarArticulo entrada.articulo).isNone then
      throw (IO.userError s!"Regla sin localizador: {repr entrada.articulo}")
  unless (buscarArticulo (ct "83")).map Localizador.pagina == some 27 &&
      (buscarArticulo ⟨497, "83"⟩).map Localizador.pagina == some 159 do
    throw (IO.userError "El índice debe distinguir ambos artículos 83 por decreto")
  unless (leerFuente 292 1).any (·.startsWith "Artículo 10.-") do
    throw (IO.userError "No se pudo recuperar la primera línea del artículo 10")
  unless (leerFuente 9664 1).any (·.startsWith "FIN DE NOTA") do
    throw (IO.userError "La transcripción incorporada en Lean debe llegar a la nota final")
