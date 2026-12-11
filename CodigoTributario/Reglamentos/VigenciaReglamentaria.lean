import CodigoTributario.Reglamentos.Cobertura

namespace CodigoTributario.Reglamentos.VigenciaReglamentaria
open Lean Cobertura

/-- Fecha documental YYYYMMDD; solo fechas calendario válidas proporcionadas
por el llamador. Los metadatos de publicación no implican vigencia. -/
structure Publicacion where
  norma : Norma
  decreto : Nat
  emision : Nat
  publicacion : Nat
  diario : Nat
  tomo : Nat
  entradaCalculada : Option Nat
  alcance : String
  fuente : String
  deriving Repr

def rentaFuente := "https://www.taiia.gob.sv/wp-content/uploads/2023/08/REGLAMENTO-DE-LA-LEY-DEL-IMPUESTO-SOBRE-LA-RENTA.pdf#page=20"
def ivaFuente := "https://asp.salud.gob.sv/regulacion/pdf/docexternos/83%20Reglamento%20de%20la%20Ley%20de%20IVA.pdf#page=11"
def codigoFuente := "https://sgas.indes.gob.sv/secure_docs/leyesvinculadas/Reglamento%20aplicacion%20Codigo%20Tributario.pdf#page=85"
def judicialFuente := "https://www.jurisprudencia.gob.sv/DocumentosBoveda/D/2/2000-2009/2001/12/89024.PDF"

def publicaciones : List Publicacion := [
  ⟨.renta,101,19921221,19921221,235,317,some 19921229,"Emisión; art. 144",rentaFuente⟩,
  ⟨.renta,8,19930108,19930121,14,318,none,"RIR 32 e inciso tercero de 141; fecha de efecto por verificar",rentaFuente⟩,
  ⟨.renta,39,19930415,19930415,68,319,none,"RIR 12, 16, 18, 33 (incluidos b y k); decreto original por cotejar",rentaFuente⟩,
  ⟨.iva,83,19920922,19920922,174,316,some 19920930,"Emisión; art. 52",ivaFuente⟩,
  ⟨.iva,60,19930607,19930728,142,320,none,"RIVA 2, 28, 29, 30, 36, 45, 50; notas de compilación",ivaFuente⟩,
  ⟨.iva,10,19960202,19960209,28,330,none,"RIVA 30; notas de compilación",ivaFuente⟩,
  ⟨.codigo,117,20011211,20011211,234,353,some 20011219,"Emisión; art. 148",codigoFuente⟩,
  ⟨.renta,117,20011211,20011211,234,353,some 20011219,"Derogaciones art. 147(a); discrepancias 84 y 119",codigoFuente⟩,
  ⟨.iva,117,20011211,20011211,234,353,some 20011219,"24 derogaciones art. 147(b)",codigoFuente⟩]

inductive LecturaTemporal where
  | anteriorEmision | derogado2001 | discrepancia | derogadoFechaIncierta
  | pendienteCotejo | fueraInventario
  deriving DecidableEq, Repr

def LecturaTemporal.texto : LecturaTemporal → String
  | .anteriorEmision => "anterior_entrada_calculada"
  | .derogado2001 => "derogado_desde_20011219_segun_textos_coincidentes"
  | .discrepancia => "discrepancia_documental"
  | .derogadoFechaIncierta => "derogacion_anterior_fecha_incierta"
  | .pendienteCotejo => "vigencia_no_certificada"
  | .fueraInventario => "fuera_inventario"

def inicio : Norma → Nat
  | .renta => 19921229
  | .iva => 19920930
  | .codigo => 20011219

/-- Solo clasifica los efectos documentados. No devuelve «vigente» por
ausencia de derogación. Las compilaciones no garantizan la cronología total. -/
def estadoFecha (n : Norma) (a : String) (fecha : Nat) : LecturaTemporal :=
  if !(articulos n).contains a then .fueraInventario
  else if fecha < inicio n then .anteriorEmision
  else if estado n a == .discrepancia then .discrepancia
  else if estado n a == .derogadoAnterior then .derogadoFechaIncierta
  else if estado n a == .derogadoLista && fecha ≥ 20011219 then .derogado2001
  else .pendienteCotejo

theorem derogacion_no_retroactiva (n : Norma) (a : String) (f : Nat)
    (h : f < 20011219) : estadoFecha n a f ≠ .derogado2001 := by
  have hn : ¬ 20011219 ≤ f := Nat.not_le_of_lt h
  simp only [estadoFecha, hn, decide_false, Bool.and_false]
  split <;> try decide
  split <;> try decide
  split <;> try decide
  split <;> decide

example : estadoFecha .renta "45" 20011218 = .pendienteCotejo := by native_decide
example : estadoFecha .renta "45" 20011219 = .derogado2001 := by native_decide
example : estadoFecha .iva "11" 20011219 = .derogado2001 := by native_decide
example : estadoFecha .renta "84" 20261211 = .discrepancia := by native_decide
example : estadoFecha .renta "119" 20261211 = .discrepancia := by native_decide
example : estadoFecha .iva "36" 20261211 = .derogadoFechaIncierta := by native_decide
example : estadoFecha .codigo "45" 20261211 = .pendienteCotejo := by native_decide
example : estadoFecha .codigo "45" 20011218 = .anteriorEmision := by native_decide

def informe : Json := Json.mkObj [
  ("publicaciones",toJson (publicaciones.map fun p => Json.mkObj [
    ("norma",toJson p.norma.nombre),("decreto",toJson p.decreto),
    ("emision",toJson p.emision),("publicacion",toJson p.publicacion),
    ("diario",toJson p.diario),("tomo",toJson p.tomo),
    ("entradaCalculada",toJson p.entradaCalculada),("alcance",toJson p.alcance),
    ("fuente",toJson p.fuente)])),
  ("fuenteJudicial",toJson judicialFuente),
  ("corteConsulta",toJson (20261211 : Nat)),
  ("estados",toJson (normas.flatMap fun n => (articulos n).map fun a =>
    Json.mkObj [("norma",toJson n.nombre),("articulo",toJson a),
      ("estado",toJson (estadoFecha n a 20261211).texto)]))]

end CodigoTributario.Reglamentos.VigenciaReglamentaria
