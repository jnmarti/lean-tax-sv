import CodigoTributario.Reglamentos.RentaIva
import CodigoTributario.Reglamentos.IndiceFinal
import CodigoTributario.Reglamentos.ClausulasRentaIva

namespace CodigoTributario.Reglamentos.Cobertura
open Lean RentaIva

inductive Norma where
  | renta | iva | codigo
  deriving DecidableEq, BEq, Repr

inductive Estado where
  | derogadoLista | derogadoAnterior | discrepancia | pendiente | cotejoReferencial | cotejoParcial | modeloParcial
  deriving DecidableEq, BEq, Repr

def Norma.nombre : Norma → String
  | .renta => "RIR"
  | .iva => "RIVA"
  | .codigo => "RAC"

def Estado.nombre : Estado → String
  | .derogadoLista => "derogado_lista_2001"
  | .derogadoAnterior => "derogado_anterior"
  | .discrepancia => "discrepancia_documental"
  | .pendiente => "pendiente"
  | .cotejoReferencial => "cotejo_referencial"
  | .cotejoParcial => "cotejo_parcial"
  | .modeloParcial => "modelo_parcial"

/-- Universo de identificadores en las compilaciones consultadas, no de
artículos vigentes. La lectura anómala 199 no es un artículo adicional. -/
def articulos : Norma → List String
  | .renta => rango 1 65 ++ ["65-A"] ++ rango 66 144
  | .iva => rango 1 52
  | .codigo => rango 1 148

def modelados : Norma → List String
  | .renta => ClausulasRentaIva.articulosModelados 101
  | .iva => ClausulasRentaIva.articulosModelados 83
  | .codigo => (["1","2","90","92","103","147","45","135"] ++ ClausulasRAC.articulosModelados).eraseDups

def cotejados : Norma → List String
  | .renta => ["2","6","7","9","10","11","59"]
  | .iva => ["4","5","24"]
  | .codigo => ["3","4","5","6","7","8","9","10","13","14","15","16","17","18","20","21","22","23","145"]

def estado (n : Norma) (a : String) : Estado :=
  let lista := match n with
    | .renta => estadoLista .renta a
    | .iva => estadoLista .iva a
    | .codigo => .noEnumerado
  if lista == .derogacionCoincidente then .derogadoLista
  else if lista == .discrepancia then .discrepancia
  else if n == .iva && ["36","45"].contains a then .derogadoAnterior
  else if (modelados n).contains a then .modeloParcial
  else if (cotejados n).contains a then .cotejoParcial
  else if IndiceFinal.existe n.nombre a then .cotejoReferencial
  else .pendiente

def normas : List Norma := [.renta,.iva,.codigo]
def estados : List Estado := [.derogadoLista,.derogadoAnterior,.discrepancia,.pendiente,.cotejoReferencial,.cotejoParcial,.modeloParcial]

def cuenta (n : Norma) (e : Estado) : Nat :=
  ((articulos n).filter fun a => estado n a == e).length

def resumen (n : Norma) : Json := Json.mkObj [
  ("norma",toJson n.nombre), ("total",toJson (articulos n).length),
  ("estados", Json.mkObj (estados.map fun e => (e.nombre,toJson (cuenta n e)))),
  ("articulos",toJson ((articulos n).map fun a =>
    Json.mkObj [("articulo",toJson a),("estado",toJson (estado n a).nombre)]))]

def informe : Json := toJson (normas.map resumen)

theorem universo_reglamentario : (normas.map fun n => (articulos n).length).foldl (· + ·) 0 = 345 := by native_decide
example : estado .renta "84" = .discrepancia := by decide
example : estado .renta "119" = .discrepancia := by decide
example : estado .iva "36" = .derogadoAnterior := by decide
example : estado .iva "45" = .derogadoAnterior := by decide
example : (articulos .renta).contains "199" = false := by decide
example : (normas.all fun n => (estados.map (cuenta n)).foldl (· + ·) 0 == (articulos n).length) = true := by native_decide

example : normas.all (fun n => cuenta n .pendiente == 0) = true := by native_decide
example : normas.all (fun n => (articulos n).all (fun a =>
    if IndiceFinal.existe n.nombre a then
      estado n a == .cotejoReferencial || (modelados n).contains a
    else true)) = true := by native_decide

end CodigoTributario.Reglamentos.Cobertura
