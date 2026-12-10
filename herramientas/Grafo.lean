-- Imports are prepended by generar_grafo.py so new library modules are included.
open Lean CodigoTributario CodigoTributario.Investigacion

namespace LexGrafo

def modulo (env : Environment) (n : Name) : Option String := do
  let i ← env.getModuleIdxFor? n
  let m ← env.header.moduleNames[i]?
  let s := m.toString
  if s == "CodigoTributario" || s.startsWith "CodigoTributario." then some s else none

def clase : ConstantInfo → String
  | .thmInfo _ => "teorema"
  | .axiomInfo _ => "axioma"
  | .defnInfo _ => "definicion"
  | .opaqueInfo _ => "opaco"
  | .inductInfo _ => "inductivo"
  | .ctorInfo _ => "constructor"
  | .recInfo _ => "recursor"
  | .quotInfo _ => "cociente"

def nombres (env : Environment) (e : Expr) : Array String :=
  (e.getUsedConstants.filter (fun n => (modulo env n).isSome)).map Name.toString

def nodo (env : Environment) (n : Name) (c : ConstantInfo) (m : String) : Json :=
  Json.mkObj [
    ("id", toJson n.toString), ("nombre", toJson (privateToUserName n).toString),
    ("modulo", toJson m), ("clase", toJson (clase c)),
    ("tipo", toJson (nombres env c.type)),
    ("cuerpo", toJson (c.value? (allowOpaque := true).map (nombres env) |>.getD #[]))]

def fuente (id : ArticuloId) (ordinal : Nat := 0) : Json :=
  Json.mkObj [("decreto", toJson id.decreto), ("articulo", toJson id.numero), ("ordinal", toJson ordinal)]

def implicacion (r : Implicacion AtomoFiscal) : Json :=
  Json.mkObj [("fuente", fuente r.fuente.articulo r.fuente.ordinal),
    ("premisas", toJson (r.premisas.map reprStr)), ("conclusion", toJson (reprStr r.conclusion))]

def condicion : Condicion → String
  | .siempre => "Siempre"
  | .hecho h => h
  | .no c => "NO (" ++ condicion c ++ ")"
  | .y a b => "(" ++ condicion a ++ " Y " ++ condicion b ++ ")"
  | .o a b => "(" ++ condicion a ++ " O " ++ condicion b ++ ")"

def reglaJson (f : Json) (categoria supuesto efecto : String) : Json :=
  Json.mkObj [("fuente", f), ("categoria", toJson categoria),
    ("supuesto", toJson supuesto), ("efecto", toJson efecto)]

def catalogo : List Json :=
  reglas.map (fun r => reglaJson (fuente r.articulo) "Regla general" (condicion r.supuesto)
    (reprStr r.efecto.modalidad ++ ": " ++ r.efecto.sujeto ++ " — " ++ r.efecto.contenido)) ++
  (normasConductaRenta ++ normasConductaIva).map (fun r =>
    reglaJson (fuente r.fuente.articulo r.fuente.ordinal) "Mandato" (condicion r.supuesto)
      (reprStr r.mandato ++ ": " ++ r.conducta.rol ++ " — " ++ r.conducta.acto)) ++
  normasCuantiaRenta.map (fun r => reglaJson (fuente r.fuente.articulo r.fuente.ordinal)
    "Cuantía de renta" (condicion r.supuesto) (reprStr r.magnitud ++ ": " ++ reprStr r.tramos)) ++
  tasasIva.map (fun r => reglaJson (fuente r.fuente.articulo r.fuente.ordinal)
    "Tasa de IVA" (condicion r.supuesto) (reprStr r.concepto ++ ": " ++ toString r.puntosBase ++ " puntos básicos")) ++
  multas.map (fun r => reglaJson (fuente r.fuente.articulo r.fuente.ordinal)
    "Multa" (condicion r.supuesto) (reprStr r.cuantia ++ "; unidad: " ++ reprStr r.unidad ++ "; límite superior: " ++ reprStr r.limiteSuperior)) ++
  (plazosPorClausula ++ plazosLeyRenta ++ plazosIva).map (fun r =>
    reglaJson (fuente r.fuente.articulo r.fuente.ordinal) "Plazo" r.hechoInicial
      (r.efecto ++ ": " ++ reprStr r.forma)) ++
  preferenciasConductaRenta.map (fun r =>
    reglaJson (fuente r.fundamento.articulo r.fundamento.ordinal) "Preferencia" (condicion r.supuesto)
      ("Prevalece " ++ reprStr r.superior ++ " sobre " ++ reprStr r.subordinada))

open Lean.Elab.Command in
elab "#exportar_grafo" : command => do
  let env ← getEnv
  let filas := env.constants.toList.filterMap fun (n, c) =>
    (modulo env n).map fun m => nodo env n c m
  let resultado := Json.mkObj [
    ("declaraciones", toJson filas),
    ("clasificacion", toJson (clasificacion.map implicacion)),
    ("retencion", toJson ((retencion true).map implicacion)),
    ("retencionSinExcepcion", toJson ((retencion false).map implicacion)),
    ("catalogo", toJson catalogo)]
  liftIO <| IO.FS.writeFile "site/grafo-raw.json" resultado.compress

#exportar_grafo
end LexGrafo
