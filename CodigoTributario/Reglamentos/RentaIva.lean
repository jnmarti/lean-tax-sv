import CodigoTributario.Reglamentos.Jerarquia
import CodigoTributario.Investigacion.Simbolico
import Lean

namespace CodigoTributario.Reglamentos.RentaIva
open Lean Investigacion

inductive Reglamento where
  | renta | iva
  deriving DecidableEq, BEq, Repr

inductive EstadoLista where
  | derogacionCoincidente | discrepancia | noEnumerado
  deriving DecidableEq, BEq, Repr

def rango (a b : Nat) : List String :=
  (List.range (b + 1 - a)).map (fun i => toString (a + i))

/-- RAC 147(a): lectura de Hacienda, no inferencia de vigencia actual. -/
def rentaBase : List String :=
  ["3","4","5","8","21","36"] ++ rango 40 58 ++ rango 60 65 ++ ["65-A"] ++
  rango 66 83 ++ rango 85 118 ++ rango 120 140 ++ ["142","143"]

def rentaHaciendaLista := rentaBase ++ ["119"]
def rentaEregLista := rentaBase ++ ["84","199"]

def ivaLista : List String :=
  rango 11 15 ++ ["27","28"] ++ rango 31 35 ++ rango 37 44 ++ rango 46 49

def estadoLista (r : Reglamento) (art : String) : EstadoLista :=
  let (a,b) := match r with
    | .renta => (rentaHaciendaLista.contains art, rentaEregLista.contains art)
    | .iva => (ivaLista.contains art, ivaLista.contains art)
  match a,b with
  | true,true => .derogacionCoincidente
  | false,false => .noEnumerado
  | _,_ => .discrepancia

example : estadoLista .renta "119" = .discrepancia := by decide
example : estadoLista .renta "84" = .discrepancia := by decide
example : estadoLista .renta "199" = .discrepancia := by decide
example : estadoLista .renta "65-A" = .derogacionCoincidente := by decide
example : estadoLista .iva "27" = .derogacionCoincidente := by decide
example : estadoLista .renta "17" = .noEnumerado := by decide
example : estadoLista .renta "32" = .noEnumerado := by decide
example : estadoLista .iva "22" = .noEnumerado := by decide

/-- Gastos comunes no directamente identificables. Montos en una misma unidad;
aritmética racional exacta sin redondear. -/
def deduccionLey (gasto gravada otra : Nat) : Option Rat :=
  if h : gravada + otra ≠ 0 then
    some (Rat.normalize (Int.ofNat (gasto * gravada)) (gravada + otra) h)
  else none

def deduccionReg (gasto : Nat) : Rat := Rat.normalize (Int.ofNat gasto) 2 (by decide)

def diferenciaDeduccion (gasto gravada otra : Nat) : Bool :=
  match deduccionLey gasto gravada otra with
  | none => false
  | some x => x != deduccionReg gasto

example : deduccionLey 100 800 200 = some 80 := by decide
example : deduccionReg 100 = 50 := by decide
example : diferenciaDeduccion 100 800 200 = true := by decide
example : diferenciaDeduccion 100 500 500 = false := by decide
example : deduccionLey 100 0 0 = none := by decide

/-- Rama del art. 17 final, persona natural domiciliada, sin renta ordinaria,
una ganancia positiva, bien mantenido más de doce meses. Umbral histórico de
la tabla de 2009 en colones. Si la suma con la renta del período es inferior
al umbral, la regla reglamentaria aplica 1% al total. -/
def gananciaLey (ganancia : Nat) : Rat :=
  Rat.normalize (Int.ofNat (10 * ganancia)) 100 (by decide)

def gananciaRegRama (ganancia anios : Nat) : Option Rat :=
  if decide (anios ≥ 2 ∧ ganancia < 22000) then
    some (Rat.normalize (Int.ofNat ganancia) 100 (by decide))
  else none

example : gananciaLey 1000 = 100 := by decide
example : gananciaRegRama 1000 2 = some 10 := by decide
example : gananciaRegRama 1000 0 = none := by decide

/-- Referencias expresas en disposiciones IVA no enumeradas en RAC 147(b).
La condición del destino se obtiene de CT 281(b) y del texto histórico IVA. -/
structure ReferenciaIVA where
  origen : String
  destino : String
  deriving DecidableEq, BEq, Repr

def referenciasIVA : List ReferenciaIVA := [⟨"22","107"⟩, ⟨"23","34"⟩]

def destinosDerogados : List String := ["34","107"]

def defectuosasIVA := referenciasIVA.filter (fun r =>
  estadoLista .iva r.origen == .noEnumerado && destinosDerogados.contains r.destino)

example : defectuosasIVA.length = 2 := by decide

/-- Una exención más amplia solo genera un conflicto bajo lectura suficiente
del reglamento; no se presume que el silencio excluya requisitos de la ley. -/
inductive AtomoDeposito where
  | personaNaturalTitular | bancoComprendido | saldoAlMenos25000 | domiciliada
  | lecturaSuficienteReg | excluidaReg | noExcluidaPor4N5
  deriving DecidableEq, Hashable, Repr

open AtomoDeposito

def reglasDeposito : List (Implicacion AtomoDeposito) := [
  ⟨⟨⟨101,"29"⟩,1⟩,[personaNaturalTitular,bancoComprendido,lecturaSuficienteReg],excluidaReg⟩,
  ⟨⟨lisr "4", 10⟩,[personaNaturalTitular,bancoComprendido,domiciliada,saldoAlMenos25000],noExcluidaPor4N5⟩]

def observablesDeposito := [personaNaturalTitular,bancoComprendido,domiciliada,saldoAlMenos25000]

def buscarDeposito (lectura : Bool) :=
  buscarParSimbolico reglasDeposito
    (if lectura then lecturaSuficienteReg :: observablesDeposito else observablesDeposito)
    [] excluidaReg noExcluidaPor4N5

example : (buscarDeposito true).isSome = true := by native_decide
example : (buscarDeposito false).isNone = true := by native_decide

def fuenteRenta := "https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5857_Reglamento_de_la_ley_de_Impuesto_sobre_la_renta.pdf"
def fuenteIva := "https://www.transparenciafiscal.gob.sv/downloads/pdf/DC5855_Reglamento_de_la_Ley_de_Impuesto_a_la_transferencia.pdf"
def fuenteRepo := "https://github.com/jnmarti/lean-tax-sv/blob/main/fuentes/"

def fila (id titulo articulos descripcion clase : String) (fuentes : List String) : Json :=
  Json.mkObj [("id",toJson id),("titulo",toJson titulo),("articulos",toJson articulos),
    ("descripcion",toJson descripcion),("clase",toJson clase),("fuentes",toJson fuentes),
    ("corte",toJson ("Reglamentos D.E. 101 y 83 (1992), lista D.E. 117 (2001), leyes compiladas a diciembre de 2009; no certifica vigencia actual" : String))]

def hallazgos : List Json :=
  (if estadoLista .renta "32" == .noEnumerado && diferenciaDeduccion 100 800 200 then [
    fila "RIR32" "Dos métodos para distribuir gastos comunes"
    "Reglamento de Renta, art. 32 · Ley de Renta, art. 28"
    "Con 800 de renta gravada, 200 de otra renta y 100 de gastos comunes no identificables, la ley permite deducir 80 y el reglamento asigna 50 a lo gravado. La comparación supone que ambas reglas cubren los mismos gastos y que se cumplen los demás requisitos de deducibilidad. Debe prevalecer la ley si ambas son aplicables."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L870-L888"]] else []) ++
  (if estadoLista .renta "17" == .noEnumerado && gananciaRegRama 1000 2 != some (gananciaLey 1000) then [
    fila "RIR17" "Dos tasas para una ganancia de capital"
    "Reglamento de Renta, art. 17 · Ley de Renta, arts. 37 y 42"
    "Ejemplo histórico: persona natural domiciliada sin renta ordinaria, ganancia neta de 1000 colones por un bien poseído dos años, sin pérdidas ni créditos. En la rama inferior al umbral de la tabla de 2009, el reglamento da 10 colones (1%) y la ley da 100 (10%). Debe verificarse si la antigua fórmula reglamentaria quedó desplazada por la reforma legal."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L1878-L1897",fuenteRepo ++ "ley-impuesto-renta-oea.txt#L1822-L1840"]] else []) ++
  (if estadoLista .renta "29" == .noEnumerado && (buscarDeposito true).isSome then [
    fila "RIR29" "El reglamento omite condiciones de la exención de depósitos"
    "Reglamento de Renta, art. 29 · Ley de Renta, art. 4 numeral 5"
    "Para una persona natural domiciliada titular de un depósito bancario con saldo promedio mensual de 25000 dólares o más, la ley no concede la exención del numeral 5. Una lectura autónoma del reglamento sí la concedería. La exención legal exige además domicilio y saldo inferior a dicho umbral; debe leerse el reglamento subordinado a la ley."
    "Posible contradicción" [fuenteRenta,fuenteRepo ++ "ley-impuesto-renta-oea.txt#L290-L296"]] else []) ++
  (defectuosasIVA.map fun r =>
    fila ("RIVA" ++ r.origen) ("Referencia a artículo derogado de IVA (" ++ r.destino ++ ")")
    ("Reglamento de IVA, art. " ++ r.origen ++ " · Ley de IVA, art. " ++ r.destino)
    (if r.origen == "22" then "El reglamento remite al artículo 107 de la Ley de IVA para el registro de compras, aunque en la compilación de 2009 figura derogado. El Código Tributario regula los libros de compras y ventas en su art. 141."
      else "El segundo inciso del reglamento remite al artículo 34 de la Ley de IVA para las retenciones, aunque en la compilación de 2009 figura derogado. Debe cotejarse el régimen de retenciones del Código Tributario y su vigencia.")
    "Referencia defectuosa"
    [fuenteIva,fuenteRepo ++ (if r.origen == "22" then "ley-iva-oea.txt#L2159" else "ley-iva-oea.txt#L782"),fuenteRepo ++ "codigo-tributario-oea.txt#L9355-L9364"])

example : hallazgos.length = 5 := by native_decide

end CodigoTributario.Reglamentos.RentaIva
