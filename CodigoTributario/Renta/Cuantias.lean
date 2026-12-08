import CodigoTributario.Auditoria.Logica
import CodigoTributario.Auditoria.Tramos

namespace CodigoTributario

open Auditoria

/-- Cada magnitud identifica la misma consecuencia y la misma base monetaria en un caso. -/
inductive MagnitudRenta where
  | impuestoPersonaNatural | impuestoSucesion | impuestoFideicomiso | impuestoPersonaJuridica
  | gananciaCapital | impuestoEvento | creditoExtranjero | cargaFinalDeposito
  | retencionServicios | retencionIntangible | retencionSeguro | retencionNoDomiciliado
  deriving DecidableEq, BEq, Repr

structure NormaCuantiaRenta where
  fuente : ClausulaId
  magnitud : MagnitudRenta
  supuesto : Condicion
  tramos : List TramoAfin
  deriving Repr

structure ChoqueCuantiaRenta where
  primera : ClausulaId
  segunda : ClausulaId
  magnitud : MagnitudRenta
  hechos : Asignacion
  entrada : Nat
  importePrimera : Rat
  importeSegunda : Rat
  deriving Repr

private def tarifa (puntos : Int) : List TramoAfin := [⟨0, none, ⟨puntos, 0⟩⟩]

/-- Tabla del art. 37 en céntimos de colón, con el tope de 25%. Para el último tramo,
la tasa marginal de 30% alcanza el tope en ¢594,000. -/
def tablaArt37 : List TramoAfin := [
  ⟨0, some 2200000, ⟨0, 0⟩⟩,
  ⟨2200001, some 8000000, ⟨1000, -1700000000⟩⟩,
  ⟨8000001, some 20000000, ⟨2000, -9700000000⟩⟩,
  ⟨20000001, some 59400000, ⟨3000, -29700000000⟩⟩,
  ⟨59400001, none, ⟨2500, 0⟩⟩
]

private def esDomiciliado : Condicion := .hecho "beneficiario domiciliado en El Salvador"
private def esNatural : Condicion := .hecho "persona natural"

private def depositoCubierto : Condicion :=
  .y esNatural (.y esDomiciliado (.hecho "intereses de depósito en entidad salvadoreña comprendida en el art. 4.5 LISR"))

private def exencionDeposito : Condicion := Condicion.todas
  ["beneficiario titular del depósito", "saldo promedio mensual del depósito inferior a USD 25000"]

private def eventoLocal : Condicion := Condicion.todas
  ["conjunto no domiciliado artístico, cultural o deportivo", "evento con renta obtenida en El Salvador"]

private def primerInciso158 : Condicion := Condicion.salvo
  ["beneficiario no domiciliado", "pago sujeto de fuente salvadoreña hecho por pagador domiciliado comprendido"]
  ["pago sujeto al art. 158-A", "tratamiento reducido o exclusión aplicable en art. 158"]

private def creditoExterior : Condicion := Condicion.todas
  ["sujeto salvadoreño distinto de persona natural", "renta de depósito en institución financiera del exterior",
    "tasa extranjera inferior a la ordinaria salvadoreña", "impuesto de igual naturaleza efectivamente pagado en el exterior"]

/-- Reglas de cuantía comparables de ambas leyes. Cuando la base o el efecto difieren,
la regla ocupa otra magnitud y queda fuera de esa comparación. -/
def normasCuantiaRenta : List NormaCuantiaRenta := [
  ⟨⟨lisr "34", 1⟩, .impuestoPersonaNatural, esDomiciliado, tablaArt37⟩,
  ⟨⟨lisr "34", 2⟩, .impuestoPersonaNatural, .no esDomiciliado, tarifa 2500⟩,
  ⟨⟨lisr "35", 1⟩, .impuestoSucesion, esDomiciliado, tablaArt37⟩,
  ⟨⟨lisr "35", 2⟩, .impuestoSucesion, esDomiciliado, tarifa 2500⟩,
  ⟨⟨lisr "36", 1⟩, .impuestoFideicomiso, esDomiciliado, tablaArt37⟩,
  ⟨⟨lisr "36", 2⟩, .impuestoFideicomiso, .no esDomiciliado, tarifa 2500⟩,
  ⟨⟨lisr "41", 1⟩, .impuestoPersonaJuridica, .siempre, tarifa 2500⟩,
  ⟨⟨lisr "42", 1⟩, .gananciaCapital, .hecho "enajenación de bien después de doce meses y ganancia neta positiva", tarifa 1000⟩,
  ⟨⟨lisr "40", 1⟩, .impuestoEvento, eventoLocal, tarifa 500⟩,
  ⟨⟨ct "158", 1⟩, .impuestoEvento,
    .y eventoLocal (.y primerInciso158 (.hecho "un único pago del evento coincide con la renta bruta del conjunto")), tarifa 2000⟩,
  ⟨⟨ct "68", 6⟩, .creditoExtranjero, creditoExterior, tarifa 0⟩,
  ⟨⟨lisr "27", 4⟩, .creditoExtranjero, creditoExterior, tarifa 10000⟩,
  ⟨⟨lisr "4", 10⟩, .cargaFinalDeposito, .y depositoCubierto exencionDeposito, tarifa 0⟩,
  ⟨⟨lisr "27", 1⟩, .cargaFinalDeposito, .y depositoCubierto (.no exencionDeposito), tarifa 1000⟩,
  ⟨⟨ct "159", 6⟩, .cargaFinalDeposito, .y depositoCubierto (.hecho "retención del 10% del art. 159 practicada sobre ese interés"), tarifa 1000⟩,
  ⟨⟨ct "156", 1⟩, .retencionServicios,
    Condicion.salvo ["servicio independiente remunerado a persona natural por pagador comprendido en art. 156"]
      ["recolección eventual de productos agrícolas de temporada", "tasa superior autorizada", "premio remitido al art. 160"], tarifa 1000⟩,
  ⟨⟨ct "156-A", 2⟩, .retencionIntangible,
    .y esNatural (.y esDomiciliado (.hecho "pago por intangible o derecho comprendido en art. 156-A")), tarifa 1000⟩,
  ⟨⟨ct "156-A", 3⟩, .retencionIntangible,
    .y (.no esNatural) (.y esDomiciliado (.hecho "pago por intangible o derecho comprendido en art. 156-A")), tarifa 500⟩,
  ⟨⟨lisr "4", 16⟩, .retencionSeguro,
    .hecho "seguro sin siniestro e incluido en los dos supuestos gravables del art. 4.7 LISR", tarifa 1000⟩,
  ⟨⟨ct "158", 1⟩, .retencionNoDomiciliado, primerInciso158, tarifa 2000⟩,
  ⟨⟨ct "158-A", 1⟩, .retencionNoDomiciliado,
    Condicion.salvo ["pago sujeto al art. 158-A"] ["excepción de art. 158-A"], tarifa 2500⟩
]

private def diferenciasEntre (primera segunda : NormaCuantiaRenta) (restricciones : Condicion)
    (preferencias : List Preferencia) :
    List ChoqueCuantiaRenta :=
  let condiciones := Condicion.y restricciones (.y primera.supuesto (.y segunda.supuesto
    (sinPreferenciaDecisiva preferencias primera.fuente segunda.fuente)))
  match buscarAsignacion condiciones with
  | none => []
  | some hechos => primera.tramos.flatMap fun tramoPrimero =>
      segunda.tramos.filterMap fun tramoSegundo => do
        let entrada ← if tramoPrimero.difiere tramoSegundo 100000 then some 100000
          else tramoPrimero.testigo tramoSegundo
        return ⟨primera.fuente, segunda.fuente, primera.magnitud, hechos, entrada,
          tramoPrimero.formula.enColones entrada, tramoSegundo.formula.enColones entrada⟩

/-- Un resultado por cada par de reglas con la misma base y efecto. Un resultado vacío
indica que ningún tramo del par produjo una diferencia bajo sus supuestos comunes. -/
def compararParesCuantiaRenta (normas : List NormaCuantiaRenta) (restricciones : Condicion := .siempre)
    (preferencias : List Preferencia := []) : List (List ChoqueCuantiaRenta) :=
  match normas with
  | [] => []
  | primera :: demas =>
    let comparables := demas.filter (·.magnitud == primera.magnitud)
    comparables.map (fun segunda => diferenciasEntre primera segunda restricciones preferencias) ++
      compararParesCuantiaRenta demas restricciones preferencias

def buscarDiferenciasRenta (normas : List NormaCuantiaRenta) (restricciones : Condicion := .siempre)
    (preferencias : List Preferencia := []) : List ChoqueCuantiaRenta :=
  (compararParesCuantiaRenta normas restricciones preferencias).flatten

end CodigoTributario
