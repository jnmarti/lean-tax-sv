import CodigoTributario.Investigacion.Pruebas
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

private def datosMulta (patrimonioAjustado : DatoMulta) : ConceptoMulta → DatoMulta
  | .salarioMinimoMensual => .conocido 1000
  | .patrimonioAjustado => patrimonioAjustado
  | .montoRetenidoNoEnterado => .conocido 900
  | .diasDeAtraso => .conocido 300
  | _ => .desconocido

#eval show IO Unit from do
  unless articulado.size == indice.size do
    throw (IO.userError "El articulado debe incluir cada artículo del índice")
  for entrada in articulado do
    let some localizador := buscarArticulo entrada.articulo
      | throw (IO.userError s!"Artículo estructurado sin índice: {repr entrada.articulo}")
    unless entrada.clausulas[0]?.any (·.tramo.primeraLinea == localizador.linea) do
      throw (IO.userError s!"Inicio de artículo incorrecto: {repr entrada.articulo}")
    for (clausula, posicion) in entrada.clausulas.toList.zipIdx do
      unless clausula.ordinal == posicion + 1 &&
          (clausula.padre.all fun padre => padre > 0 && padre < clausula.ordinal) do
        throw (IO.userError s!"Ordinal o padre inválido: {repr entrada.articulo}/{clausula.ordinal}")
  let mut siguiente := 1
  for parte in partesDocumento do
    unless parte.primeraLinea == siguiente && parte.primeraLinea ≤ parte.ultimaLinea do
      throw (IO.userError s!"Solapamiento o salto en la línea {siguiente}")
    siguiente := parte.ultimaLinea + 1
  let reconstruido := String.intercalate "\n" (partesDocumento.filterMap ParteFuente.texto)
  unless siguiente == cantidadLineasFuente + 1 && reconstruido == textoFuente do
    throw (IO.userError "La partición debe reconstruir exactamente la transcripción")
  unless (buscarClausula ⟨ct "114", 15⟩).map ClausulaFuente.padre == some (some 2) do
    throw (IO.userError "El numeral 11 pertenece al literal a) del art. 114")
  unless (buscarClausula ⟨ct "23", 12⟩).any (fun c => c.tramo.primeraPagina == 8 && c.tramo.ultimaPagina == 9) do
    throw (IO.userError "Un párrafo partido por el salto de página debe conservarse unido")
  unless (buscarArticuloFuente (ct "218")).any
      (fun a => a.clausulas.any fun c => c.forma == .literal "f" && c.tramo.primeraLinea == 7017) do
    throw (IO.userError "El literal 218(f) debe seguir vinculado al Código tras las notas de otros decretos")
  unless (textoDeClausula ⟨⟨730, "1"⟩, 1⟩).any (·.startsWith "Art. 1.- Suspéndase") do
    throw (IO.userError "El texto de la nota del D.L. 730 debe consultarse independientemente")
  for multa in multas do
    unless (buscarClausula multa.fuente).isSome && multa.referenciasAdicionales.all
        (fun ordinal => (buscarClausula ⟨multa.fuente.articulo, ordinal⟩).isSome) do
      throw (IO.userError s!"Multa sin fuente: {repr multa.fuente}")
  for plazo in plazosPorClausula do
    unless (buscarClausula plazo.fuente).isSome && plazo.referenciasAdicionales.all
        (fun ordinal => (buscarClausula ⟨plazo.fuente.articulo, ordinal⟩).isSome) do
      throw (IO.userError s!"Plazo sin fuente: {repr plazo.fuente}")

#eval show IO Unit from do
  let some multa := (multasDe (ct "241-A")).head?
    | throw (IO.userError "Falta la multa del artículo 241-A")
  let monto (valor : DatoMulta) := (multa.importe (datosMulta valor)).map ImporteMulta.minimo
  unless monto (.conocido 100000) == some 4000 && monto (.conocido 2000000) == some 10000 &&
      monto .noDeterminable == some 9000 && monto .desconocido == none do
    throw (IO.userError "La multa del art. 241-A debe distinguir porcentaje, piso y falta legal de balance")
  unless multa.evaluar (fun _ => none) (datosMulta (.conocido 100000)) == .supuestoPendiente do
    throw (IO.userError "Los datos monetarios conocidos no bastan para establecer el incumplimiento")
  let some banda := (multasDe (ct "242")).find? (fun multa => multa.fuente.ordinal == 8)
    | throw (IO.userError "Falta la banda del art. 242(c)(4)")
  unless banda.importe (datosMulta .desconocido) == some ⟨9000, 16000, .caso⟩ do
    throw (IO.userError "La multa del art. 242(c)(4) debe conservar ambos límites")
  let some tope := (multasDe (ct "242")).find? (fun multa => multa.fuente.ordinal == 5)
    | throw (IO.userError "Falta la multa del art. 242(c)(1)")
  unless (tope.importe (datosMulta .desconocido)).map ImporteMulta.minimo == some 20000 do
    throw (IO.userError "El incremento por atraso debe quedar limitado a veinte salarios")
  let some retencion := (multasDe (ct "246")).head?
    | throw (IO.userError "Falta la multa del art. 246(a)")
  unless (retencion.importe (datosMulta .desconocido)).map ImporteMulta.minimo == some 980 do
    throw (IO.userError "El mínimo de retenciones debe aplicarse en colones")

example : (FormaPlazo.calendario 2 .fecha).calcular date("2010-10-01") =
    some date("2010-10-02") := by decide

example : (FormaPlazo.habiles 1 .fecha).calcular date("2010-10-04") (some calendario) =
    some date("2010-10-04") := by decide

example : (FormaPlazo.habiles 1 .diaSiguiente).calcular date("2010-10-04") (some calendario) =
    some date("2010-10-05") := by decide

example : (FormaPlazo.finMesPosterior 2).calcular date("2010-01-15") =
    some date("2010-03-31") := by decide

open CodigoTributario.Auditoria

-- El supuesto general y la excepción pueden coincidir antes de aplicar la preferencia.
example : (buscarChoquesConducta retencionArt155).length = 1 := by decide

example : (buscarChoquesConducta retencionArt155 .siempre preferenciaArt155).isEmpty = true := by decide

example : (buscarAsignacion (.y (.hecho "hecho") (.no (.hecho "hecho")))).isNone = true := by decide

example : (buscarChoquesConducta [
    ⟨⟨lisr "35", 1⟩, declararRenta, .obligatoria, .siempre⟩,
    ⟨⟨lisr "35", 1⟩, declararRenta, .prohibida, .siempre⟩]).length = 1 := by decide

example : (buscarDiferenciasRenta [
    ⟨⟨lisr "35", 1⟩, .impuestoSucesion, .siempre, [⟨0, none, ⟨0, 0⟩⟩]⟩,
    ⟨⟨lisr "35", 1⟩, .impuestoSucesion, .siempre, [⟨0, none, ⟨2500, 0⟩⟩]⟩]).length = 1 := by decide

#eval show IO Unit from do
  for remision in remisionesExpresas do
    unless (buscarClausula remision.origen).isSome do
      throw (IO.userError s!"Remisión sin cláusula de origen: {repr remision.origen}")
  let some remision := remisionesExpresas.find? (·.origen == ⟨ct "249-A", 2⟩)
    | throw (IO.userError "Falta la remisión literal del art. 249-A(a)")
  unless remision.destino == ct "149-B" &&
      remision.verificar.any (·.problema == .literalesAusentes ["a", "b", "c", "d", "e"]) do
    throw (IO.userError "La auditoría debe detectar los literales faltantes del art. 149-B")
  unless ({remision with destino := ct "149-C"}).verificar.isNone do
    throw (IO.userError "El art. 149-C sí contiene esos cinco literales")
  unless supuestosSancionRepetidos.any
      (fun coincidencia => coincidencia.supuesto == "presentar la declaración con error aritmético" &&
        coincidencia.fuentes == [⟨ct "235", 6⟩, ⟨ct "238", 10⟩]) do
    throw (IO.userError "La búsqueda de texto repetido debe encontrar el mismo supuesto en ambos artículos")
  let some (.discrepancia discrepancia) := compararErrorAritmetico 1000 500 (some true)
    | throw (IO.userError "Las cuantías difieren por debajo del mínimo de dos salarios")
  unless discrepancia.primera == ⟨ct "235", 6⟩ && discrepancia.segunda == ⟨ct "238", 10⟩ &&
      discrepancia.importePrimera.minimo == 1000 && discrepancia.importeSegunda.minimo == 100 do
    throw (IO.userError "El testigo monetario debe conservar sus cuantías y fuentes")
  let some .bandasConInterseccion := compararErrorAritmetico 10000 500 (some true)
    | throw (IO.userError "Cuando se alcanza el mínimo las dos cuantías coinciden")
  let some .supuestoPendiente := compararErrorAritmetico 1000 500 none
    | throw (IO.userError "Una hipótesis desconocida debe quedar pendiente")
  let some .inaplicable := compararErrorAritmetico 1000 500 (some false)
    | throw (IO.userError "El análisis de una multa única requiere esa hipótesis")

private def impuestoTabla37 (base : Nat) : Option Rat :=
  (tablaArt37.find? fun tramo => decide (tramo.admite base)).map (·.formula.enColones base)

#eval show IO Unit from do
  unless indiceRenta.size == 151 && articuladoRenta.size == indiceRenta.size &&
      (articuladoRenta.foldl (fun cantidad articulo => cantidad + articulo.clausulas.size) 0) == 488 do
    throw (IO.userError "El índice de renta debe conservar cada entrada de la edición")
  for articulo in articuladoRenta do
    let some localizador := buscarArticulo articulo.articulo
      | throw (IO.userError s!"Artículo de renta sin índice {repr articulo.articulo}")
    unless articulo.clausulas[0]?.any (·.tramo.primeraLinea == localizador.linea) do
      throw (IO.userError s!"Inicio incorrecto en {repr articulo.articulo}")
  let mut siguiente := 1
  for parte in partesDocumentoRenta do
    unless siguiente == parte.primeraLinea && parte.primeraLinea ≤ parte.ultimaLinea do
      throw (IO.userError "La partición de renta tiene un salto o solapamiento")
    siguiente := parte.ultimaLinea + 1
  unless siguiente == cantidadLineasRenta + 1 &&
      String.intercalate "\n" (partesDocumentoRenta.filterMap ParteFuente.textoRenta) == textoFuenteRenta do
    throw (IO.userError "El articulado de renta debe reconstruir la transcripción")
  for remision in remisionesRenta do
    unless (buscarClausula remision.origen).isSome && (buscarArticulo remision.destino).isSome do
      throw (IO.userError s!"Falta el localizador de una remisión {repr remision}")
  unless remisionesRenta.any (fun remision => remision.origen == ⟨lisr "35", 1⟩ &&
      remision.destino == lisr "37") do
    throw (IO.userError "Debe localizarse la tabla citada por las reglas para sucesiones")
  unless remisionesRenta.all (fun remision => remision.origen.articulo != lisr "130-A" ||
      remision.destino != lisr "22") do
    throw (IO.userError "La cita de LISR 130-A apunta a la ley anterior, no al artículo 22 del D.L. 134")
  for fuente in (normasConductaRenta.map (·.fuente) ++ normasCuantiaRenta.map (·.fuente) ++ plazosLeyRenta.map (·.fuente)) do
    unless (buscarClausula fuente).isSome do
      throw (IO.userError s!"Falta una fuente de regla normalizada {repr fuente}")
  for destino in ["72", "107"] do
    unless hallazgosRemisionesRenta.any (fun hallazgo => hallazgo.remision.destino == lisr destino &&
        hallazgo.remision.origen.articulo == lisr "105-A" && hallazgo.problema == .articuloDerogado) do
      throw (IO.userError s!"Falta la remisión derogada desde LISR 105-A a LISR {destino}")
  unless numeracionesRepetidasRenta == [(lisr "130.-A", lisr "130-A")] do
    throw (IO.userError "Las dos grafías de LISR 130-A deben conservarse como entradas distintas")
  unless derogatoriasConTextoPosterior == [lisr "126"] do
    throw (IO.userError "El cotejo con CT 281 debe señalar el texto posterior de LISR 126")

#eval show IO Unit from do
  let verifica (primera segunda : ClausulaId) (importePrimera importeSegunda : Rat) :=
    diferenciasRenta.any fun hallazgo => hallazgo.primera == primera && hallazgo.segunda == segunda &&
      hallazgo.entrada == 100000 && hallazgo.importePrimera == importePrimera && hallazgo.importeSegunda == importeSegunda
  unless verifica ⟨lisr "35", 1⟩ ⟨lisr "35", 2⟩ 0 250 do
    throw (IO.userError "Una sucesión domiciliada con base de ¢1000 debe dar dos cuantías según LISR 35")
  unless verifica ⟨lisr "40", 1⟩ ⟨ct "158", 1⟩ 50 200 do
    throw (IO.userError "El evento de conjunto no domiciliado debe comparar 5% y 20%")
  unless verifica ⟨ct "68", 6⟩ ⟨lisr "27", 4⟩ 0 1000 do
    throw (IO.userError "El impuesto extranjero debe dar una diferencia de imputación")
  unless verifica ⟨lisr "4", 10⟩ ⟨ct "159", 6⟩ 0 100 do
    throw (IO.userError "El supuesto de depósito exento debe contrastarse con la retención definitiva")
  unless choquesRenta.any (fun hallazgo => hallazgo.obligacion == ⟨lisr "38", 1⟩ &&
      hallazgo.prohibicion == ⟨lisr "29", 24⟩ &&
      !hallazgo.hechos.valor "la renta del caso fue objeto de la retención correspondiente") do
    throw (IO.userError "La falta de retención debe producir el testigo de declaración")
  unless choquesRenta.all (fun hallazgo => hallazgo.obligacion.articulo != ct "155" &&
      hallazgo.obligacion.articulo != ct "160") do
    throw (IO.userError "Las excepciones expresas modeladas deben aplicar a los pagos correspondientes")
  unless impuestoTabla37 2200000 == some 0 && impuestoTabla37 8000000 == some 6300 &&
      impuestoTabla37 20000000 == some 30300 && impuestoTabla37 60000000 == some 150000 &&
      saltosTabla37.length == 1 do
    throw (IO.userError "La tabla del art. 37 debe conservar los tramos y el límite del 25%")
  let some (.discrepancia multa) := compararOmisionAnticipo 0 (some true)
    | throw (IO.userError "La omisión de declarar el anticipo debe comparar ambos pisos legales")
  unless multa.importePrimera.minimo == 1000 && multa.importeSegunda.minimo == 980 do
    throw (IO.userError "Los mínimos legales aplican incluso si no hay suma por enterar")
  let some .bandasConInterseccion := compararOmisionAnticipo 2000 (some true)
    | throw (IO.userError "Ambas multas deben coincidir cuando el 50% alcanza ¢1000")
  let some .supuestoPendiente := compararOmisionAnticipo 0 none
    | throw (IO.userError "La procedencia de una sola multa debe permanecer como hipótesis explícita")
  let some plazo := (plazosDe (lisr "48")).head?
    | throw (IO.userError "El plazo de declaración de renta debe estar disponible en plazosDe")
  unless plazo.forma.calcular date("2010-12-31") == some date("2011-04-30") do
    throw (IO.userError "La declaración anual de renta se presenta hasta el cuarto mes posterior")

example : (FormaPlazo.finMesPosterior 4).calcular date("2010-12-31") = some date("2011-04-30") := by decide

#eval show IO Unit from do
  unless indiceIva.size == 192 && articuladoIva.size == indiceIva.size &&
      (articuladoIva.foldl (fun cantidad entrada => cantidad + entrada.clausulas.size) 0) == 441 do
    throw (IO.userError "El índice de IVA debe conservar cada entrada y cláusula de la edición")
  let mut siguiente := 1
  for parte in partesDocumentoIva do
    unless siguiente == parte.primeraLinea && parte.primeraLinea ≤ parte.ultimaLinea do
      throw (IO.userError "La partición de IVA tiene un salto o solapamiento")
    siguiente := parte.ultimaLinea + 1
  unless siguiente == cantidadLineasIva + 1 &&
      String.intercalate "\n" (partesDocumentoIva.filterMap ParteFuente.textoIva) == textoFuenteIva do
    throw (IO.userError "La edición de IVA debe reconstruirse sin perder renglones")
  unless (textoDeClausula ⟨iva "94", 1⟩).any (·.startsWith "Artículo 94.-") do
    throw (IO.userError "El buscador de cláusulas debe leer el texto de IVA")
  for remision in remisionesIva do
    unless (buscarClausula remision.origen).isSome && (buscarArticulo remision.destino).isSome do
      throw (IO.userError s!"Falta el localizador de una remisión de IVA {repr remision}")
  for fuente in (plazosIva.map (·.fuente) ++ tasasIva.map (·.fuente) ++ normasConductaIva.map (·.fuente)) do
    unless (buscarClausula fuente).isSome do
      throw (IO.userError s!"Falta una fuente de regla de IVA {repr fuente}")
  let hallazgos := remisionesIva.filterMap Remision.verificar
  for (origen, destino) in [("18", "97"), ("18", "100"), ("45", "44"), ("171", "73")] do
    unless hallazgos.any (fun h => h.remision.origen.articulo == iva origen &&
        h.remision.destino == iva destino && h.problema == .articuloDerogado) do
      throw (IO.userError s!"Debe señalarse la remisión de IVA {origen} al derogado art. {destino}")
  unless hallazgos.length == 8 && derogatoriasConTextoPosteriorIva == [iva "165"] do
    throw (IO.userError "El auditor debe distinguir remisiones rotas de texto posterior a la derogación")
  for articulo in ["162", "163"] do
    unless remisionesIva.any (fun r => r.origen == ⟨ct articulo, 1⟩ && r.destino == iva "94") do
      throw (IO.userError s!"El plazo del CT art. {articulo} debe remitir al art. 94 IVA")
  for (primero, segundo) in paresPlazoIva do
    unless plazosIvaConcordantes primero segundo == some true do
      throw (IO.userError "Los plazos concordantes de IVA y el Código deben computarse de la misma forma")
  let some plazo := (plazosDe (iva "94")).head?
    | throw (IO.userError "El plazo del art. 94 IVA debe estar disponible en plazosDe")
  let calendarioIva := { calendario with desde := date("2010-10-01") }
  unless plazo.forma.calcular date("2010-09-30") (some calendarioIva) == some date("2010-10-15") do
    throw (IO.userError "El plazo del art. 94 debe contar diez días hábiles en el mes siguiente")

#eval show IO Unit from do
  let some ordinaria := tasasIva.find? (·.fuente == ⟨ct "162", 1⟩)
    | throw (IO.userError "Falta la retención ordinaria de IVA")
  let some especial := tasasIva.find? (·.fuente == ⟨ct "162", 7⟩)
    | throw (IO.userError "Falta la retención especial de IVA")
  let hechoInscrito := "proveedor inscrito en IVA"
  let hechosInscrito _ := some true
  let hechosNoInscrito hecho := some (hecho != hechoInscrito)
  unless ordinaria.cuota hechosInscrito 9999 == none && ordinaria.cuota hechosInscrito 10000 == some 1 &&
      especial.cuota hechosInscrito 10000 == none && especial.cuota hechosNoInscrito 10000 == some 13 do
    throw (IO.userError "CT 162 debe distinguir el umbral de US$100 y el estado de inscripción")
  let some debito := tasasIva.find? (·.fuente == ⟨iva "54", 1⟩)
    | throw (IO.userError "Falta la tasa general de IVA")
  let gravada := "operación en principio sujeta a IVA"
  let vivienda := "arrendamiento de inmueble destinado a vivienda"
  unless debito.cuota (fun hecho => some (hecho == gravada)) 10000 == some 13 &&
      debito.cuota (fun hecho => some (hecho == gravada || hecho == vivienda)) 10000 == none do
    throw (IO.userError "El arrendamiento exento debe quedar fuera de la tasa general")
  unless (compararParesTasaIva tasasIva).all Option.isNone do
    throw (IO.userError "Las tasas de distinto ámbito o concepto no deben originar choques")
  let conflicto := compararParesTasaIva [{ debito with supuesto := .siempre },
    { debito with supuesto := .siempre, puntosBase := 1200 }]
  unless conflicto.any (·.isSome) do
    throw (IO.userError "Una divergencia entre tasas aplicables debe producir un testigo")
  let choques := buscarChoquesConducta normasConductaIva
  unless choques.length == 1 && choques.any (fun h => h.obligacion == ⟨ct "162", 7⟩ &&
      h.prohibicion == ⟨iva "17", 17⟩) do
    throw (IO.userError "El auditor debe producir el caso condicionado de dietas laborales")

example : creditoProporcionalIva 1300 600 300 100 = some 780 := by decide
example : creditoProporcionalIva 1300 0 0 0 = none := by decide
example : reintegroExportadorMixtoIva 300 500 1000 = some 65 := by decide
example : reintegroExportadorMixtoIva 50 500 1000 = some 25 := by decide
example : reintegroExportadorMixtoIva 50 1001 1000 = none := by decide

section ReformasPosteriores
open Reformas

-- Publicación y ejercicio son condiciones distintas.
example : derogacionIncisoSegundo35 2011 date("2012-01-01") = .anterior := by decide
example : derogacionIncisoSegundo35 2012 date("2012-01-01") = .aplicable := by decide
example : derogacionIncisoSegundo35 2012 date("2011-12-15") = .anterior := by decide
example : derogacionIncisoSegundo35 2014 date("2013-10-31") = .incierto := by decide
example : derogacionIncisoSegundo35 2012 date("2026-12-10") = .incierto := by decide

-- Umbral temporal, importe antes de redondeo y límite de cobertura.
example : anticipoGeneral958 date("2011-12-31") 10000 = none := by decide
example : anticipoGeneral958 date("2012-01-01") 10000 = some 175 := by decide
#guard anticipoGeneral958 date("2012-01-31") 1 == some (7/400)
example : anticipoGeneral958 date("2013-11-01") 10000 = none := by decide

example : estado498 date("2013-10-21") = .anterior := by decide
example : estado498 date("2013-10-29") = .incierto := by decide
example : exencionTransferencia498 date("2013-10-30") true true true true true = some true := by decide
example : exencionTransferencia498 date("2013-10-30") false true true true true = some false := by decide
example : exencionTransferencia498 date("2013-11-01") true true true true true = none := by decide

-- D.L. 71: el arrastre y la acreditación solicitada son vías alternativas.
example : creditoDisponible71 date("2015-08-22") 200 50 .ivaRetenido true = none := by decide
example : creditoDisponible71 date("2015-08-23") 200 50 .periodoSiguiente false = some 150 := by decide
example : creditoDisponible71 date("2015-08-23") 200 50 .ivaPercibido false = some 0 := by decide
example : creditoDisponible71 date("2015-08-23") 200 50 .ivaImportacionBienes true = some 150 := by decide
example : creditoDisponible71 date("2015-08-23") 49 50 .ivaRetenido true = some 0 := by decide

example : documentoTributario487 date("2022-09-29") true true true false = some false := by decide
example : documentoTributario487 date("2022-09-29") true true true true = some true := by decide
example : usoExistencias487 date("2022-09-29") true false = some true := by decide
example : usoExistencias487 date("2022-09-29") true true = some false := by decide
example : usoExistencias487 date("2022-09-29") false false = some false := by decide

example : efectosRenta969 date("2024-03-22") .exterior true = none := by decide
example : efectosRenta969 date("2024-03-23") .exterior true = some ⟨true, true⟩ := by decide
example : efectosRenta969 date("2024-03-23") .exterior false = some ⟨true, false⟩ := by decide
example : efectosRenta969 date("2024-03-23") .nacional true = some ⟨false, false⟩ := by decide
example : efectosRenta969 date("2024-03-23") .sinDeterminar true = none := by decide
example : efectosRenta969 date("2026-12-10") .exterior true = none := by decide

example : nombreComprador94 date("2024-09-28") 2499999 false = .noExigir := by decide
example : nombreComprador94 date("2024-09-28") 2499999 true = .exigir := by decide
example : nombreComprador94 date("2024-09-28") 2500000 false = .incierta := by decide
example : nombreComprador94 date("2024-09-28") 2500001 false = .exigir := by decide
#guard multaIdentificacion94 date("2024-09-28") 1000 350 == some 700
#guard multaIdentificacion94 date("2024-09-28") 4000 350 == some 1200

example : exclusionBursatil544 date("2026-04-21") true true true true = none := by decide
example : exclusionBursatil544 date("2026-04-22") true true true true = some true := by decide
example : exclusionBursatil544 date("2026-04-22") true true true false = some false := by decide

end ReformasPosteriores
