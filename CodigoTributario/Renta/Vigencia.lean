import CodigoTributario.Vigencia
import CodigoTributario.Renta.Cuantias
import CodigoTributario.Reformas

namespace CodigoTributario.RentaTemporal

open Vigencia Auditoria

inductive Tabla where
  | historica2009 | dl957 | dl293
  deriving DecidableEq, Repr

inductive Moneda where
  | colon | dolar
  deriving DecidableEq, Repr

def moneda : Tabla → Moneda
  | .historica2009 => .colon
  | _ => .dolar

def fuente957 := Reformas.renta957.url
def fuente293 := "https://www.jurisprudencia.gob.sv/DocumentosBoveda/R/2/1990-1999/1991/12/10A04F.HTML?embedded=true"

/-- La fórmula utiliza centavos de la moneda indicada por la tabla, con
aritmética exacta. No convierte monedas ni redondea. -/
private def tramo (desde : Nat) (hasta : Option Nat) (tasa : Int)
    (exceso fija : Nat) : TramoAfin :=
  ⟨desde, hasta, ⟨tasa, Int.ofNat fija * 10000 - tasa * Int.ofNat exceso⟩⟩

def tramos : Tabla → List TramoAfin
  | .historica2009 => tablaArt37
  | .dl957 => [
    tramo 0 (some 406400) 0 0 0,
    tramo 406401 (some 914286) 1000 406400 21212,
    tramo 914287 (some 2285714) 2000 914286 72000,
    tramo 2285715 none 3000 2285714 346286]
  | .dl293 => [
    tramo 0 (some 660000) 0 0 0,
    tramo 660001 (some 914286) 1000 660000 21212,
    tramo 914287 (some 2285714) 2000 914286 72000,
    tramo 2285715 none 3000 2285714 346286]

/-- Cuota en unidades de la moneda, antes de redondear. Solo para renta
imponible ya determinada y sujeta a la tabla de domiciliados. -/
def calcular (tabla : Tabla) (unidad : Moneda) (baseCentavos : Nat) : Option Rat :=
  if unidad != moneda tabla then none
  else match (tramos tabla).filter (fun t => decide (t.admite baseCentavos)) with
    | [t] => some (Rat.normalize (t.formula.evaluar baseCentavos) 1000000)
    | _ => none

/-- Versiones del texto estudiado. El D.L. 293 confirma la configuración
introducida por el D.L. 957; se deja abierto el octavo día tras publicar.
El corte de esta revisión es el 31/05/2025, no una derogación.
No se certifica el resto de la legislación ni períodos anteriores a 2012. -/
def versionesTabla : List (Version Tabla) := [
  ⟨⟨20120101, 20250508⟩, fuente957, .dl957⟩,
  ⟨⟨20250509, 20250601⟩, fuente293, .dl293⟩]

def tablaEn (fecha : Fecha) : Seleccion Tabla :=
  seleccionar versionesTabla fecha

/-- El ejercicio cuenta para el D.L. 957, no la fecha de presentación.
La consulta anterior a 2012 no certifica qué texto regía entonces. -/
def incisoSegundoDerogado (ejercicio : Nat) (al : Fecha) : Seleccion Bool :=
  if !fechaValida al || al < 20120101 || al ≥ 20250601 ||
      ejercicio > al / 10000 || ejercicio < 2010 then .sinCobertura
  else .unica (decide (2012 ≤ ejercicio))

/-- Selecciona tabla para un ejercicio anual completo cerrado antes de 2025.
No infiere el régimen anual de transición de 2025 a partir de una fecha
de publicación; tablaEn sí permite consultar el texto posterior. -/
def tablaEjercicio (ejercicio : Nat) (al : Fecha) : Seleccion Tabla :=
  if fechaValida al && ejercicio ≥ 2012 && ejercicio < 2025 &&
      ejercicio * 10000 + 1231 ≤ al && al < 20250601 then
    tablaEn (ejercicio * 10000 + 1231)
  else .sinCobertura

/-- Art. 37 inciso segundo según D.L. 957: no domiciliados. El D.L. 293
modifica únicamente la tabla del inciso primero. No incluye retenciones
definitivas, deducciones ni rentas excluidas. -/
def calcularNoDomiciliado (tabla : Tabla) (baseCentavosDolar : Nat) : Option Rat :=
  match tabla with
  | .historica2009 => none
  | _ => some (Rat.normalize (Int.ofNat (30 * baseCentavosDolar)) 10000)

/-- Se reutiliza el comparador histórico, aislando únicamente la magnitud
de sucesiones. El segundo inciso no entra en las reglas candidatas posteriores. -/
def normasSucesionHistoricas : List NormaCuantiaRenta :=
  normasCuantiaRenta.filter (fun n => n.magnitud == .impuestoSucesion)

def conflictoHistorico35 : Bool :=
  !(buscarDiferenciasRenta normasSucesionHistoricas).isEmpty

def conflicto35 (ejercicio : Nat) (al : Fecha) : Seleccion Bool :=
  match incisoSegundoDerogado ejercicio al, tablaEn al with
  | .unica true, .unica tabla =>
    let candidatas := normasSucesionHistoricas.filter
      (fun n => n.fuente == ⟨lisr "35", 1⟩)
    let actualizadas := candidatas.map (fun n => { n with tramos := tramos tabla })
    .unica (!(buscarDiferenciasRenta actualizadas).isEmpty)
  | _, _ => .sinCobertura

end CodigoTributario.RentaTemporal
