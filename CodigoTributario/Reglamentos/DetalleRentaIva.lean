import CodigoTributario.Reglamentos.ClausulasRentaIva

namespace CodigoTributario.Reglamentos.DetalleRentaIva
open Lean Investigacion

structure Clausula where
  decreto : Nat
  articulo : String
  literal : String
  premisas : List String
  conclusion : String
  deriving Repr

def clausulas : List Clausula := [
  ⟨101,"12","2.intereses",["arrendamiento promesa venta","intereses pactados"],"computar intereses percibidos o devengados segun metodo contable"⟩,
  ⟨101,"17","1",["ganancia capital bienes igual anos"],"determinar renta imponible ordinaria"⟩,
  ⟨101,"17","2",["ganancia capital bienes igual anos"],"restar costo basico mejoras conservacion y gastos necesarios transaccion"⟩,
  ⟨101,"17","3",["ganancia capital bienes igual anos"],"determinar anos posesion y sumar anos intermedios completos"⟩,
  ⟨101,"17","4",["ganancia capital bienes igual anos","anos positivos"],"dividir ganancia por anos posesion"⟩,
  ⟨101,"17","5",["renta periodo calculada"],"sumar renta periodo a renta ordinaria"⟩,
  ⟨101,"17","6",["renta periodo sumada a ordinaria","persona natural domiciliada"],"aplicar tabla LISR37"⟩,
  ⟨101,"17","6",["renta periodo sumada a ordinaria","persona juridica"],"aplicar tasa LISR41"⟩,
  ⟨101,"17","6",["renta periodo sumada a ordinaria","sucesion o fideicomiso no domiciliado"],"aplicar tasa reglamentaria 25 por ciento"⟩,
  ⟨101,"17","7",["impuesto combinado calculado","renta combinada positiva"],"dividir impuesto por renta combinada y coeficiente por dos"⟩,
  ⟨101,"17","8",["media tasa calculada"],"aplicar media tasa a remanente ganancia y sumar impuesto combinado"⟩,
  ⟨101,"17","9",["impuesto total calculado"],"restar retenciones anticipos pagos cuenta y creditos LISR27 procedentes"⟩,
  ⟨101,"32","1",["renta contribuyente contabilidad formal"],"sumar gastos no deducibles e ingresos gravados omitidos a utilidad liquida"⟩,
  ⟨101,"32","2",["determina renta neta"],"separar ingresos y gastos gravados de no gravados"⟩,
  ⟨101,"32","3",["gasto no atribuible a actividad gravada o no gravada"],"distribuir gasto por mitades"⟩,
  ⟨101,"33","a",["entidad seguros","siniestros pagados"],"deducir siniestros pagados"⟩,
  ⟨101,"33","b",["entidad seguros","polizas dotales o contratos vencidos pagados"],"deducir pagos polizas dotales o vencidos"⟩,
  ⟨101,"33","c",["entidad seguros","rentas vitalicias pagadas"],"deducir rentas vitalicias"⟩,
  ⟨101,"33","d",["entidad seguros","beneficios especiales polizas vencidas pagados"],"deducir beneficios especiales"⟩,
  ⟨101,"33","e",["entidad seguros","rescates pagados"],"deducir rescates"⟩,
  ⟨101,"33","f",["entidad seguros","gastos ajustes siniestros"],"deducir gastos ajustes"⟩,
  ⟨101,"33","g",["entidad seguros","devoluciones primas segun contrato o exceso posterior sorteo"],"deducir devoluciones sin dividendos suscriptores"⟩,
  ⟨101,"33","h",["entidad seguros","reclamaciones pagadas"],"deducir reclamaciones"⟩,
  ⟨101,"33","i",["entidad seguros","primas cedidas a reaseguradores o reafianzadores ejercicio"],"deducir primas cedidas"⟩,
  ⟨101,"33","j",["entidad seguros","contratos premiados pagados a suscriptores"],"deducir contratos premiados"⟩,
  ⟨101,"33","k",["entidad seguros","comisiones pagadas por reaseguro o reafianzamiento tomado"],"deducir comisiones"⟩,
  ⟨101,"33","l",["entidad seguros","reservas finales legales matematicas y tecnicas"],"deducir reservas finales legales"⟩,
  ⟨101,"33","m",["entidad seguros","devolucion primas muerte suscriptor segun contrato"],"deducir devolucion primas muerte"⟩,
  ⟨83,"2","15.a",["zona franca"],"regimen aduanero especial"⟩,
  ⟨83,"2","15.b",["importacion temporal o reexportacion mismo estado"],"regimen aduanero especial"⟩,
  ⟨83,"2","15.c",["recinto o deposito fiscal aduanero"],"regimen aduanero especial"⟩,
  ⟨83,"2","15.d",["tienda libre"],"regimen aduanero especial"⟩,
  ⟨83,"2","15.e",["admision temporal para perfeccionamiento activo"],"regimen aduanero especial"⟩,
  ⟨83,"2","15.f",["transito aduanero"],"regimen aduanero especial"⟩,
  ⟨83,"26","1.gravado",["transferencia activo fijo constituye hecho generador","comprador contribuyente IVA"],"emitir CCF"⟩,
  ⟨83,"26","1.gravado",["transferencia activo fijo constituye hecho generador","comprador consumidor final"],"emitir factura"⟩,
  ⟨83,"29","1",["transferencia definitiva bienes o servicios consumo empresa zona franca o recinto fiscal","supuesto DL461 art26"],"considerar exportacion segun regimen historico"⟩,
  ⟨83,"29","2",["exportacion segun regimen historico"],"documentar poliza o declaracion mercancias y anexos aduaneros"⟩,
  ⟨83,"30","1",["exportador solicita reintegro"],"presentar declaracion periodo antes de solicitud"⟩,
  ⟨83,"30","2",["solicitud reintegro presentada"],"acompanar requisitos documentos e informacion instructivos DGII"⟩,
  ⟨83,"30","3.export",["exportador con ventas locales"],"separar compras creditos necesarios exportacion y locales"⟩,
  ⟨83,"30","3.comun",["exportador con ventas locales","credito no identificable"],"registrar separado y distribuir segun ventas periodo"⟩,
  ⟨83,"30","3.exentas",["exportador con ventas locales","ventas locales exentas"],"adecuar registros LIVA66"⟩,
  ⟨83,"30","4",["reintegro credito exportador"],"limitar devolucion al periodo tributario exportacion"⟩,
  ⟨83,"30","5",["DGII requiere prueba reintegro"],"demostrar veracidad datos solicitud"⟩]

def reglas : List (Implicacion String) :=
  clausulas.zipIdx |>.map fun (c,i) =>
    ClausulasRentaIva.regla c.decreto c.articulo (2000+i) c.premisas c.conclusion

def informe : Json := toJson (clausulas.zipIdx |>.map fun (c,i) =>
  Json.mkObj [("decreto",toJson c.decreto),("articulo",toJson c.articulo),
    ("literal",toJson c.literal),("ordinal",toJson (2000+i)),
    ("premisas",toJson c.premisas),("conclusion",toJson c.conclusion)])

def deduce (datos : List String) (hecho : String) : Bool :=
  ((deducir reglas datos).map Resultado.hecho).contains hecho

example : deduce ["entidad seguros"] "deducir siniestros pagados" = false := by native_decide
example : deduce ["entidad seguros","siniestros pagados"] "deducir siniestros pagados" = true := by native_decide
example : deduce ["exportador con ventas locales"] "registrar separado y distribuir segun ventas periodo" = false := by native_decide
example : deduce ["exportador con ventas locales","credito no identificable"] "registrar separado y distribuir segun ventas periodo" = true := by native_decide

end CodigoTributario.Reglamentos.DetalleRentaIva
