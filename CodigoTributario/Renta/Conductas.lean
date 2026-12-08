import CodigoTributario.Auditoria
import CodigoTributario.Renta.Cuantias
import CodigoTributario.PlazosPorClausula

namespace CodigoTributario

open Auditoria

/-- Las obligaciones y exclusiones comparan la exigibilidad del mismo acto, por
período y por renta cubierta. Una exclusión de declarar no impide declarar voluntariamente. -/
def declararRenta : Conducta :=
  ⟨"sujeto pasivo del impuesto sobre la renta", "exigibilidad de declaración de renta para este período y esta renta"⟩

private def retenerPremio : Conducta :=
  ⟨"pagador de premio", "retener impuesto sobre la renta sobre este premio"⟩

private def retenerRemuneracion : Conducta :=
  ⟨"agente de retención de renta", "retener anticipo sobre la porción de remuneración del caso"⟩

private def asalariadoBajoLimite : Condicion := Condicion.todas
  ["persona natural", "rentas únicamente de remuneraciones laborales en el ejercicio", "remuneraciones anuales no exceden ¢50000"]

private def aplicacionArt38 : Condicion :=
  .y asalariadoBajoLimite (.hecho "beneficiario domiciliado en El Salvador")

private def noDomiciliadoConRentaLocal : Condicion :=
  Condicion.todas ["beneficiario no domiciliado", "renta salvadoreña del beneficiario"]

private def retencionCorrespondiente : Condicion :=
  .hecho "la renta del caso fue objeto de la retención correspondiente"

private def sinDeclaracionArt38 : Condicion := .y aplicacionArt38 retencionCorrespondiente
private def sinDeclaracionArt53 : Condicion := .y noDomiciliadoConRentaLocal retencionCorrespondiente

private def depositoDefinitivo : Condicion := Condicion.todas
  ["persona natural", "intereses de depósito en entidad salvadoreña comprendida en el art. 27 LISR",
    "retención definitiva del art. 159 por esos intereses"]

private def excepcionesDeclaracion : Condicion :=
  Condicion.algunaCondicion [asalariadoBajoLimite, sinDeclaracionArt53, depositoDefinitivo]

private def norma (fuente : ClausulaId) (conducta : Conducta) (mandato : Mandato) (supuesto : Condicion) : NormaConducta :=
  ⟨fuente, conducta, mandato, supuesto⟩

/-- Supuestos de declaración y retención comparados en la edición histórica. Los
hechos se expresan para un mismo pago o ejercicio según la conducta que se modela. -/
def normasConductaRenta : List NormaConducta := retencionArt155 ++ [
  norma ⟨ct "91", 1⟩ declararRenta .obligatoria
    (.y (.hecho "sujeto pasivo de impuesto administrado") (.no excepcionesDeclaracion)),
  norma ⟨ct "100", 1⟩ declararRenta .obligatoria (.hecho "sujeto excluido del pago por art. 6 LISR"),
  norma ⟨lisr "92", 1⟩ declararRenta .obligatoria
    (.y (.hecho "sujeto del impuesto según LISR") (.no excepcionesDeclaracion)),
  norma ⟨lisr "92", 2⟩ declararRenta .obligatoria
    (.y (Condicion.alguna ["persona natural domiciliada con rentas superiores a ¢22000", "persona jurídica",
      "obligado a contabilidad formal", "retención total o parcial de renta", "declaró en el ejercicio anterior",
      "sucesión", "fideicomiso", "conjunto no domiciliado sujeto", "inscrito como contribuyente de IVA"])
      (.no (Condicion.algunaCondicion [asalariadoBajoLimite, sinDeclaracionArt53, depositoDefinitivo]))),
  norma ⟨lisr "92", 13⟩ declararRenta .obligatoria (.hecho "requerimiento individual de declaración de la DGII"),
  norma ⟨lisr "29", 24⟩ declararRenta .prohibida asalariadoBajoLimite,
  norma ⟨lisr "38", 1⟩ declararRenta .prohibida sinDeclaracionArt38,
  norma ⟨lisr "38", 1⟩ declararRenta .obligatoria (.y aplicacionArt38 (.no retencionCorrespondiente)),
  norma ⟨lisr "39", 1⟩ declararRenta .obligatoria
    (.y (Condicion.todas ["persona natural", "ingresos de fuentes diversas hasta el límite del art. 38"])
      (.no (Condicion.algunaCondicion [asalariadoBajoLimite, sinDeclaracionArt53, depositoDefinitivo]))),
  norma ⟨lisr "53", 1⟩ declararRenta .prohibida sinDeclaracionArt53,
  norma ⟨lisr "53", 2⟩ declararRenta .obligatoria (.y noDomiciliadoConRentaLocal (.no retencionCorrespondiente)),
  norma ⟨ct "158", 12⟩ declararRenta .obligatoria
    (.y (.y noDomiciliadoConRentaLocal (.hecho "renta local gravable")) (.no retencionCorrespondiente)),
  norma ⟨lisr "27", 1⟩ declararRenta .prohibida depositoDefinitivo,
  norma ⟨lisr "27", 2⟩ declararRenta .obligatoria
    (Condicion.todas ["persona natural domiciliada", "intereses de depósito en institución financiera del exterior"]),
  norma ⟨lisr "27", 3⟩ declararRenta .obligatoria
    (Condicion.todas ["sujeto salvadoreño distinto de persona natural", "intereses de depósito en institución financiera del exterior"]),
  norma ⟨lisr "57", 2⟩ retenerRemuneracion .prohibida (.hecho "remuneración de servicios prestados a gobierno extranjero"),
  norma ⟨ct "160", 1⟩ retenerPremio .obligatoria
    (Condicion.salvo ["premio de concurso, lotería, rifa, sorteo o juego pagado a domiciliado por pagador comprendido"]
      ["premio de entidad exceptuada hasta treinta salarios mínimos"]),
  norma ⟨ct "160", 3⟩ retenerPremio .obligatoria
    (.hecho "premio de concurso, lotería, rifa, sorteo o juego pagado a no domiciliado por pagador comprendido"),
  norma ⟨lisr "4", 28⟩ retenerPremio .prohibida (.hecho "premio de lotería fiscal otorgado por la Administración Tributaria"),
  norma ⟨lisr "4", 16⟩ ⟨"agente de retención de renta", "retener sobre el pago de seguro del caso"⟩ .obligatoria
    (.hecho "seguro sin siniestro e incluido en los dos supuestos gravables del art. 4.7 LISR")
]

private def prevalece (superior subordinada : ClausulaId) : Preferencia :=
  ⟨superior, subordinada, superior, .siempre⟩

/-- Excepciones expresas aplicadas solo a los pares de reglas indicados. La hipótesis
de precedencia permanece visible en el modelo. -/
def preferenciasConductaRenta : List Preferencia := preferenciaArt155 ++ [
  prevalece ⟨lisr "57", 2⟩ ⟨ct "155", 1⟩,
  prevalece ⟨lisr "4", 28⟩ ⟨ct "160", 1⟩,
  prevalece ⟨lisr "4", 28⟩ ⟨ct "160", 3⟩,
  prevalece ⟨lisr "92", 13⟩ ⟨lisr "29", 24⟩,
  prevalece ⟨lisr "92", 13⟩ ⟨lisr "38", 1⟩,
  prevalece ⟨lisr "92", 13⟩ ⟨lisr "53", 1⟩,
  prevalece ⟨lisr "92", 13⟩ ⟨lisr "27", 1⟩
]

/-- Restricciones entre hechos mutuamente excluyentes del mismo caso. -/
def coherenciaCasoRenta : Condicion :=
  .no (Condicion.algunaCondicion [
    Condicion.todas ["beneficiario domiciliado en El Salvador", "beneficiario no domiciliado"],
    Condicion.todas ["beneficiario no domiciliado", "persona natural domiciliada"],
    Condicion.todas ["sujeto excluido del pago por art. 6 LISR", "persona natural"],
    Condicion.todas ["sujeto excluido del pago por art. 6 LISR", "la renta del caso fue objeto de la retención correspondiente"],
    Condicion.todas ["persona natural", "sujeto salvadoreño distinto de persona natural"],
    Condicion.todas ["rentas únicamente de remuneraciones laborales en el ejercicio", "ingresos de fuentes diversas hasta el límite del art. 38"],
    Condicion.todas ["rentas únicamente de remuneraciones laborales en el ejercicio", "intereses de depósito en entidad salvadoreña comprendida en el art. 27 LISR"],
    Condicion.todas ["intereses de depósito en entidad salvadoreña comprendida en el art. 27 LISR", "intereses de depósito en institución financiera del exterior"],
    Condicion.todas ["rentas únicamente de remuneraciones laborales en el ejercicio", "intereses de depósito en institución financiera del exterior"],
    Condicion.todas ["beneficiario no domiciliado", "retención definitiva del art. 159 por esos intereses"],
    Condicion.todas ["renta salvadoreña del beneficiario", "intereses de depósito en institución financiera del exterior"]])

end CodigoTributario
