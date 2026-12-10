import CodigoTributario.Renta.Auditoria
import CodigoTributario.Iva.Auditoria
import CodigoTributario.ReformasPosteriores
import CodigoTributario.Renta.Vigencia
import Lean.Data.Json

open CodigoTributario CodigoTributario.Auditoria
open Lean (Json toJson)
open Std.Time

private def nombreDecreto (decreto : Nat) : String :=
  match decreto with
  | 230 => "Código Tributario"
  | 134 => "Ley de Renta"
  | 296 => "Ley de IVA"
  | otro => s!"D.L. {otro}"

private def archivoFuente (id : ArticuloId) : String :=
  if indiceRenta.any (·.articulo == id) then "ley-impuesto-renta-oea.txt"
  else if indiceIva.any (·.articulo == id) then "ley-iva-oea.txt"
  else "codigo-tributario-oea.txt"

private def nombreArticulo (id : ArticuloId) : String :=
  s!"{nombreDecreto id.decreto}, art. {id.numero}"

private def enlaceFuente (id : ArticuloId) (etiqueta : String) (inicio fin : Nat) : String :=
  s!"[{etiqueta}](fuentes/{archivoFuente id}#L{inicio}-L{fin})"

private def describirArticulo (id : ArticuloId) : String :=
  match buscarArticulo id with
  | some ubicacion => enlaceFuente id (nombreArticulo id) ubicacion.linea ubicacion.linea
  | none => nombreArticulo id

private def describirUbicacion (id : ClausulaId) : String :=
  match buscarClausula id with
  | some clausula =>
    let detalle := match clausula.forma with
      | .literal letra => s!", literal {letra})"
      | .numeral numero => s!", numeral {numero}"
      | .romano letras => s!", numeral {letras}"
      | _ => s!", bloque {id.ordinal}"
    enlaceFuente id.articulo (nombreArticulo id.articulo ++ detalle)
      clausula.tramo.primeraLinea clausula.tramo.ultimaLinea
  | none => describirArticulo id.articulo

private def describirRemision (hallazgo : HallazgoRemision) : String :=
  let origen := describirUbicacion hallazgo.remision.origen
  let destino := describirArticulo hallazgo.remision.destino
  match hallazgo.problema with
  | .articuloAusente => s!"{origen}. Este artículo cita {destino}, pero no se encontró ese artículo en la edición consultada. Conviene confirmar si la referencia es correcta."
  | .articuloDerogado => s!"{origen}. Este artículo cita {destino}, que aparece derogado en la edición consultada. Conviene comprobar si existe una disposición que lo sustituya."
  | .literalesAusentes letras =>
    s!"{origen}. Este artículo cita los literales {String.intercalate ", " letras} de {destino}, pero no aparecen allí. Conviene comprobar la numeración."

private def magnitud (concepto : MagnitudRenta) : String :=
  match concepto with
  | .impuestoSucesion => "impuesto de la sucesión"
  | .impuestoEvento => "impuesto definitivo de un evento de un grupo no domiciliado"
  | .creditoExtranjero => "crédito por el impuesto pagado en el extranjero sobre un depósito"
  | .cargaFinalDeposito => "impuesto definitivo sobre los intereses de un depósito"
  | .impuestoPersonaNatural => "impuesto de una persona natural"
  | .impuestoFideicomiso => "el impuesto de un fideicomiso"
  | .impuestoPersonaJuridica => "el impuesto de una persona jurídica"
  | .gananciaCapital => "el impuesto sobre la ganancia de capital"
  | .retencionServicios => "retención por servicios"
  | .retencionIntangible => "retención por derechos o intangibles"
  | .retencionSeguro => "retención por seguros"
  | .retencionNoDomiciliado => "retención a un beneficiario no domiciliado"

private def describirHechos (hechos : Asignacion) (relevantes : List String) : String :=
  let seleccion := hechos.filterMap fun (hecho, valor) =>
    if relevantes.contains hecho then some s!"{hecho} ({if valor then "sí" else "no"})" else none
  if seleccion.isEmpty then "" else s!" Para este ejemplo se supone lo siguiente: {String.intercalate "; " seleccion}."

private def describirConducta (normas : NormaConducta × NormaConducta) (hallazgo : ChoqueConducta) : String :=
  let hechos := describirHechos hallazgo.hechos (normas.1.supuesto.atomos ++ normas.2.supuesto.atomos)
  s!"Posible conflicto: {hallazgo.conducta.acto}. {describirUbicacion hallazgo.obligacion} exige esa acción y {describirUbicacion hallazgo.prohibicion} la excluye. Si ambas normas se aplican al mismo caso, debe aclararse cuál prevalece.{hechos}"

private def describirCuantia (hallazgo : ChoqueCuantiaRenta) : String :=
  let entrada := Rat.normalize (Int.ofNat hallazgo.entrada) 100
  let normas := normasCuantiaRenta.filter fun norma => norma.magnitud == hallazgo.magnitud &&
    (norma.fuente == hallazgo.primera || norma.fuente == hallazgo.segunda)
  let hechos := describirHechos hallazgo.hechos (normas.flatMap (·.supuesto.atomos))
  let vigencia := if hallazgo.primera == ⟨lisr "35", 1⟩ && hallazgo.segunda == ⟨lisr "35", 2⟩ &&
      Reformas.derogacionIncisoSegundo35 2012 date("2012-01-01") == .aplicable then
      s!" Hallazgo histórico corregido para el ejercicio 2012: el [D.L. 957, arts. 10(a), 11(a) y 12]({Reformas.renta957.url}) derogó el segundo inciso. La tabla histórica tampoco corresponde al nuevo ejercicio."
    else ""
  s!"Posible diferencia en el cálculo de {magnitud hallazgo.magnitud}. Para una base de ¢{entrada}, {describirUbicacion hallazgo.primera} da ¢{hallazgo.importePrimera}, mientras que {describirUbicacion hallazgo.segunda} da ¢{hallazgo.importeSegunda}. Conviene confirmar si ambas normas regulan el mismo pago.{hechos}{vigencia}"

private def comprobarMulta (caso : String) (resultado : Option ResultadoComparacion) :
    Except String (Option String) :=
  match resultado with
  | some .bandasConInterseccion => .ok none
  | some (.discrepancia hallazgo) =>
    .ok (some s!"{caso} {describirUbicacion hallazgo.primera} establece un mínimo de ¢{hallazgo.importePrimera.minimo} y {describirUbicacion hallazgo.segunda} uno de ¢{hallazgo.importeSegunda.minimo}.")
  | otro => .error s!"No se pudo evaluar la comparación de multas. {caso} {repr otro}"

private def describirTasaIva (choque : ChoqueTasaIva) : String :=
  let base := Rat.normalize (Int.ofNat choque.base) 100
  let hechos := describirHechos choque.hechos (choque.primera.supuesto.atomos ++ choque.segunda.supuesto.atomos)
  let tasa (regla : TasaIva) := Rat.normalize (Int.ofNat regla.puntosBase) 100
  s!"Posible diferencia en el porcentaje de IVA aplicable a la misma operación, con una base de US${base}. {describirUbicacion choque.primera.fuente} fija {tasa choque.primera}% y {describirUbicacion choque.segunda.fuente} fija {tasa choque.segunda}%. Conviene confirmar si ambos porcentajes se aplican al mismo concepto.{hechos}"

private def observaciones : List String :=
  let sanciones := supuestosSancionRepetidos.map fun coincidencia =>
    let fuentes := String.intercalate " y " (coincidencia.fuentes.map describirUbicacion)
    s!"Dos o más disposiciones describen con las mismas palabras una conducta sancionada. Conviene verificar si se duplican las multas. «{coincidencia.supuesto}», en {fuentes}."
  let derogatorias := derogatoriasConTextoPosterior.map fun articulo =>
    s!"Revisar secuencia de reformas de {describirArticulo articulo}. El {describirArticulo (ct "281")}, literal a), incluyó este artículo entre los derogados, pero la edición posterior vuelve a contener texto. Conviene revisar las reformas intermedias."
  let saltos := saltosTabla37.map fun salto =>
    let anterior := Rat.normalize (Int.ofNat salto.baseAnterior) 100
    let siguiente := Rat.normalize (Int.ofNat salto.baseSiguiente) 100
    s!"Cambio brusco en la tabla de {describirArticulo (lisr "37")}. Al pasar de una base ¢{anterior} a ¢{siguiente}, el impuesto pasa de ¢{salto.impuestoAnterior} a ¢{salto.impuestoSiguiente}."
  let reformasIva := derogatoriasConTextoPosteriorIva.map fun articulo =>
    s!"Revisar secuencia de reformas de {describirArticulo articulo}. El {describirArticulo (ct "281")}, literal b), incluyó este artículo entre los derogados y el D.L. 224 de 2009 le dio texto posterior. Conviene verificar cuándo volvió a estar vigente."
  let anticipo := Reformas.anticipoGeneral958 date("2012-01-01") 10000
  let nuevoIva := Reformas.exencionTransferencia498 date("2013-10-31") true true true true true
  let posteriores := [
    s!"Anticipo mensual. La edición histórica de {describirUbicacion ⟨ct "151", 3⟩} indica 1,5 %. En enero de 2012, si se aplica la tasa general, US$10 000 de ingresos dan US${anticipo.map toString |>.getD "indeterminado"}. [D.L. 958, arts. 1 y 3]({Reformas.codigo958.url}).",
    s!"IVA en transporte público. Al comparar {describirUbicacion ⟨iva "45", 13⟩} con el [D.L. 498, art. 1]({Reformas.iva498.url}), la transferencia del importador a un transportista el 31 de octubre de 2013, cumplidos los demás requisitos modelados, {if nuevoIva == some true then "queda comprendida en la exención" else "requiere revisión"}. Una reventa dentro del quinquenio exige otro análisis."]
  let credito := Reformas.creditoDisponible71 date("2015-08-25") 200 50 .ivaImportacionBienes true
  let fisicos := Reformas.usoExistencias487 date("2022-09-30") true true
  let renta := Reformas.efectosRenta969 date("2024-03-25") .exterior true
  let nombre := Reformas.nombreComprador94 date("2024-09-30") 2500000 false
  let bolsa := Reformas.exclusionBursatil544 date("2026-04-24") true true true true
  let cotejos := [
    s!"IVA art. 76, inciso segundo (D.L. 71). El 25/08/2015, de US$200 de crédito elegible y US$50 de débito quedan US${credito.map toString |>.getD "indeterminado"} disponibles para acreditar a solicitud contra IVA de importación de bienes.",
    s!"Código, D.L. 487, art. 13. El 30/09/2022, aun con formularios en existencia, si la Administración ya emitió la resolución que informa la obligación de emitir DTE, {if fisicos == some false then "cesa el permiso transitorio" else "se requiere revisión"}.",
    s!"Renta art. 3, núm. 4 (D.L. 969). El 25/03/2024, un mismo sujeto recibe valores de fuente exterior y rentas gravadas. {if renta == some ⟨true, true⟩ then "El valor exterior se excluye del concepto de renta y el sujeto queda exceptuado de la prorrata del art. 28." else "El resultado requiere revisión."}",
    s!"Código arts. 114 y 119-G (D.L. 94). Para una persona natural nacional y una factura de exactamente US$25 000 el 30/09/2024, {if nombre == .incierta then "la identificación queda indeterminada por la diferencia de redacción entre el considerando y los artículos" else "revisar el umbral"}.",
    s!"Código art. 158 inc. 4 (D.L. 544). Para un pago el 24/04/2026 a un inversionista no domiciliado por un rendimiento comprendido a través de la Bolsa en el mercado salvadoreño, {if bolsa == some true then "opera la exclusión de retención y pago del inciso primero" else "se requiere revisión"}. La casa de corredores domiciliada mantiene su obligación de informar."]
  sanciones ++ derogatorias ++ saltos ++ reformasIva ++ posteriores ++ cotejos

private def alcance := "Tres reformas seleccionadas tienen corte el 31 de octubre de 2013. Otros cinco decretos se contrastan en ventanas de 2015, 2022, 2024 y abril de 2026. Las demás comprobaciones corresponden a las versiones históricas del Código Tributario, la Ley de Renta y la Ley de IVA publicadas hasta diciembre de 2009. Los montos se muestran en la moneda original. La equivalencia legal es de 8.75 colones por dólar estadounidense (D.L. 201, art. 1)."

private structure Informe where
  total : Nat
  hallazgos : List String

private def auditar : Except String Informe := do
  let remisiones := (remisionesExpresas ++ remisionesRenta ++ remisionesIva).map fun remision =>
    remision.verificar.map describirRemision
  let numeros := gruposNumeracionRenta.map fun grupo =>
    if grupo.length ≤ 1 then none else
      some s!"Dos o más entradas tienen el mismo número de artículo en la edición. Conviene comprobar la numeración oficial. {String.intercalate " y " (grupo.map fun articulo => describirUbicacion ⟨articulo, 1⟩)}."
  let mandatos := (paresConductaComparables normasConductaRenta).map fun par =>
    (buscarChoqueConducta par.1 par.2 coherenciaCasoRenta preferenciasConductaRenta).map (describirConducta par)
  let cuantias := (compararParesCuantiaRenta normasCuantiaRenta coherenciaCasoRenta).map fun diferencias =>
    diferencias.head?.map describirCuantia
  let plazos ← paresPlazoIva.mapM fun (primero, segundo) => do
    let ambos := s!"{describirUbicacion primero} y {describirUbicacion segundo}"
    match plazosIvaConcordantes primero segundo with
    | some true => pure none
    | some false => pure (some s!"Estas disposiciones calculan de forma distinta el plazo de IVA para el mismo caso: {ambos}. Conviene aclarar cuál corresponde aplicar.")
    | none => throw s!"Falta un plazo de IVA para comparar {ambos}."
  let mandatosIva := (paresConductaComparables normasConductaIva).map fun par =>
    (buscarChoqueConducta par.1 par.2).map (describirConducta par)
  let cuantiasIva := (compararParesTasaIva tasasIva).map (Option.map describirTasaIva)
  let errorAritmetico ← comprobarMulta
    "Posible diferencia de multa por un error de cálculo en una declaración. Ejemplo: una diferencia de ¢1000 y un salario mínimo de ¢500, suponiendo que corresponde una sola multa."
    (compararErrorAritmetico 1000 500 (some true))
  let omisionAnticipo ← comprobarMulta
    "Posible diferencia de multa por no presentar la declaración del anticipo, incluso cuando no hay nada que pagar (¢0). El ejemplo supone que ambas normas son aplicables y corresponde una sola multa."
    (compararOmisionAnticipo 0 (some true))
  let comprobaciones := remisiones ++ numeros ++ mandatos ++ cuantias ++ plazos ++ mandatosIva ++ cuantiasIva ++
    [errorAritmetico, omisionAnticipo]
  return ⟨comprobaciones.length, comprobaciones.filterMap id⟩

private def Informe.json (informe : Informe) : Json :=
  Json.mkObj [("scope", toJson alcance), ("total", toJson informe.total),
    ("failed", toJson informe.hallazgos.length), ("findings", toJson informe.hallazgos),
    ("observations", toJson observaciones)]

private def auditarHistorico (args : List String) : IO UInt32 := do
  if args.any (fun arg => arg != "--estricto" && arg != "--json") || args.eraseDups.length != args.length then
    IO.eprintln "Uso de lake exe auditar [--estricto] [--json]"
    return 2
  match auditar with
  | .error mensaje =>
    IO.eprintln mensaje
    return 2
  | .ok informe =>
    if args.contains "--json" then
      IO.println informe.json.compress
    else
      IO.println "Informe de revisión de la legislación tributaria"
      IO.println alcance
      IO.println s!"Comprobaciones realizadas: {informe.total}. Hallazgos para revisar: {informe.hallazgos.length}."
      for hallazgo in informe.hallazgos do
        IO.println s!"- {hallazgo}"
      unless observaciones.isEmpty do
        IO.println "Observaciones para revisión"
        for observacion in observaciones do
          IO.println s!"- {observacion}"
    return if args.contains "--estricto" && !informe.hallazgos.isEmpty then 1 else 0


private def auditarTemporal (fecha : String) (ejercicio : String) : IO UInt32 := do
  match Vigencia.leerFecha fecha, ejercicio.toNat? with
  | some al, some periodo =>
    let textoTabla := match RentaTemporal.tablaEn al with
      | .unica .dl957 => "D.L. 957 (tabla en dólares)"
      | .unica .dl293 => "D.L. 293 (tabla en dólares)"
      | _ => "Indeterminado dentro de la cobertura disponible"
    let resultado := match RentaTemporal.conflicto35 periodo al with
      | .unica false => "El par histórico no produce conflicto: se derogó el inciso segundo para el ejercicio indicado."
      | .unica true => "El comparador encuentra una diferencia."
      | _ => "Indeterminado: se requiere revisión de vigencia."
    IO.println s!"Auditoría temporal parcial: fecha documental {fecha}, ejercicio {periodo}."
    IO.println s!"Art. 37 (texto a la fecha, no liquidación anual): {textoTabla}."
    IO.println s!"Art. 35 (hallazgo histórico): {resultado}"
    IO.println "Solo se reevalúa el par del art. 35. Los otros 21 hallazgos no se han reevaluado; no se certifica la legislación vigente."
    return 0
  | _, _ =>
    IO.eprintln "Fecha o ejercicio inválido; usar AAAA-MM-DD y AAAA."
    return 2

def main (args : List String) : IO UInt32 :=
  match args with
  | "--version" :: "historica-2009" :: resto => auditarHistorico resto
  | ["--fecha", fecha, "--ejercicio", ejercicio] => auditarTemporal fecha ejercicio
  | _ => auditarHistorico args
