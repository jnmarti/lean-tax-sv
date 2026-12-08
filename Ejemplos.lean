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
