import CodigoTributario.Reglamentos.ClausulasRentaIva
import CodigoTributario.Reglamentos.DetalleRAC
import CodigoTributario.Reglamentos.DetalleRentaIva

namespace CodigoTributario.Reglamentos.ClausulasIntegradas
open Lean Investigacion

/-! Cierre común para un único caso y período hipotético. Los enlaces
interreglamentarios reutilizan conceptos expresamente equivalentes; no
convierten el silencio normativo en permiso ni determinan vigencia. -/
def enlaces : List (Implicacion String) := [
  ClausulasRAC.rac "97" 1 ["no renta obtenida"] "no sujeto retencion",
  ClausulasRentaIva.riva "20" 1 ["autoconsumo servicio"] "emitir factura consumidor final",
  ClausulasRentaIva.riva "20" 1 ["autoconsumo servicio"] "no derecho credito fiscal segun RIVA20",
  ClausulasRAC.rac "42" 1 ["exportacion IVA"] "factura exportacion con correlativo independiente",
  ClausulasRAC.rac "42" 2 ["exportacion IVA"] "registrar factura en libro ventas consumidores",
  ClausulasRAC.rac "84" 1 ["mercancia libre circulacion enviada uso definitivo exterior"] "anexar detalle exportacion con factura cliente aduana valor y total mensual"
]

def reglas := ClausulasRAC.reglas ++ ClausulasRentaIva.reglas ++ DetalleRAC.reglas ++ DetalleRentaIva.reglas ++ enlaces

def cierre (datos : List String) : List String := (deducir reglas datos).map Resultado.hecho

theorem cierre_correcto (datos : List String) (hecho : String) (v : String → Prop)
    (modelo : ModeloDe reglas datos v) (h : hecho ∈ cierre datos) : v hecho :=
  deducir_correcto h modelo

def deduce (datos : List String) (hecho : String) : Bool := (cierre datos).contains hecho

-- RIR 28 → RAC 97. No se extiende a prestaciones personales que no
-- satisfagan los requisitos de exclusión.
theorem herramienta_laboral_no_retencion :
    deduce ["bien entregado trabajador para labor","sin beneficio personal ni incremento patrimonio"]
      "no sujeto retencion" = true := by native_decide
example : deduce ["bien entregado trabajador para labor"] "no sujeto retencion" = false := by native_decide

-- RIVA 2.10 → RAC 42 y 84.
theorem exportacion_documentacion :
    deduce ["mercancia libre circulacion enviada uso definitivo exterior"]
      "factura exportacion con correlativo independiente" = true ∧
    deduce ["mercancia libre circulacion enviada uso definitivo exterior"]
      "anexar detalle exportacion con factura cliente aduana valor y total mensual" = true := by native_decide
example : deduce ["servicio local a usuario no domiciliado ni residente"]
    "factura exportacion con correlativo independiente" = false := by native_decide

-- RIVA 5 → RIVA 20 (lectura reglamentaria, no excluye excepciones legales).
theorem autoconsumo_documentacion :
    deduce ["servicio propio destinado familia o tercero"] "emitir factura consumidor final" = true := by native_decide

def informe : Json := toJson (enlaces.map fun r =>
  Json.mkObj [("decreto",toJson r.fuente.articulo.decreto),
    ("articulo",toJson r.fuente.articulo.numero),("ordinal",toJson r.fuente.ordinal),
    ("premisas",toJson r.premisas),("conclusion",toJson r.conclusion)])

end CodigoTributario.Reglamentos.ClausulasIntegradas
