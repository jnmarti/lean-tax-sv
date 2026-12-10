import CodigoTributario.Reglamentos.RentaIva

namespace CodigoTributario.Reglamentos.Responsabilidad
open Lean Investigacion RentaIva

inductive Hecho where
  | administrador | participoEvasionEnGestion | revocacionAcreditada | plazosNoVencidos
  | responsabilidadLey | ceseReg
  | agenteRetuvo | noEntero | responsabilidadUnica | solidaridadReg
  | creditosFirmesLiquidosExigibles | tributosAdministrados | pagoNoEfectivoValido
  | compensarLey | noCompensarReg
  deriving DecidableEq, Hashable, Repr

open Hecho

/-- Cada consulta compara una sola obligación. La revocación ocurre después
del hecho de evasión; se presupone que la responsabilidad legal fue válidamente
determinada y no opera otra causa de extinción. La solidaridad genérica del RAC
11 y la exigencia de efectivo del RAC 19 se ensayan como lecturas autónomas. -/
def reglas : List (Implicacion Hecho) := [
  ⟨⟨ct "43",1⟩,[administrador,participoEvasionEnGestion,plazosNoVencidos],responsabilidadLey⟩,
  ⟨⟨⟨117,"12"⟩,2⟩,[administrador,participoEvasionEnGestion,revocacionAcreditada,plazosNoVencidos],ceseReg⟩,
  ⟨⟨ct "48",1⟩,[agenteRetuvo,noEntero],responsabilidadUnica⟩,
  ⟨⟨⟨117,"11"⟩,2⟩,[agenteRetuvo,noEntero],solidaridadReg⟩,
  ⟨⟨ct "77",1⟩,[creditosFirmesLiquidosExigibles,tributosAdministrados],compensarLey⟩,
  ⟨⟨⟨117,"19"⟩,1⟩,[creditosFirmesLiquidosExigibles,tributosAdministrados,pagoNoEfectivoValido],noCompensarReg⟩
]

def datosRevocacion := [administrador,participoEvasionEnGestion,revocacionAcreditada,plazosNoVencidos]
def datosRetencion := [agenteRetuvo,noEntero]
def datosCompensacion := [creditosFirmesLiquidosExigibles,tributosAdministrados,pagoNoEfectivoValido]

def buscarRevocacion := buscarParSimbolico reglas datosRevocacion [] responsabilidadLey ceseReg
def buscarAgente := buscarParSimbolico reglas datosRetencion [] responsabilidadUnica solidaridadReg
def buscarCompensacion := buscarParSimbolico reglas datosCompensacion [] compensarLey noCompensarReg

theorem testigo_revocacion : buscarRevocacion.isSome = true := by native_decide
theorem testigo_agente_unico : buscarAgente.isSome = true := by native_decide
theorem testigo_compensacion_no_efectivo : buscarCompensacion.isSome = true := by native_decide

example : (buscarParSimbolico reglas [administrador,revocacionAcreditada,plazosNoVencidos] [] responsabilidadLey ceseReg).isNone = true := by native_decide
example : (buscarParSimbolico reglas [administrador,participoEvasionEnGestion,plazosNoVencidos] [] responsabilidadLey ceseReg).isNone = true := by native_decide
example : (buscarParSimbolico reglas [noEntero] [] responsabilidadUnica solidaridadReg).isNone = true := by native_decide
example : (buscarParSimbolico reglas [creditosFirmesLiquidosExigibles,tributosAdministrados] [] compensarLey noCompensarReg).isNone = true := by native_decide

def fuenteRAC := "https://sansalvador.eregulations.org/media/REGLAMENTO%20DE%20APLICACION%20DEL%20CODIGO%20TRIBUTARIO.pdf"

def hallazgos : List Json :=
  (if buscarRevocacion.isSome then [
    fila "RAC12" "Responsabilidad por evasión anterior a la revocación del mandato"
    "Reglamento del Código Tributario, art. 12 · Código Tributario, arts. 43 y 32"
    "Un representante legal participó en una evasión durante su gestión y su responsabilidad se determinó válidamente. Después se revoca la representación y se acredita la revocación, sin que hayan vencido los plazos legales. El Código vincula la responsabilidad con la participación durante la gestión. Si la excepción del reglamento se lee como extinción anticipada de responsabilidad por hechos anteriores, ambas reglas difieren. La revocación por sí sola no figura como causa de extinción en la regla legal examinada."
    "Posible contradicción" [fuenteRAC ++ "#page=9",fuenteRepo ++ "codigo-tributario-oea.txt#L818-L829",fuenteRepo ++ "codigo-tributario-oea.txt#L678-L684"]] else []) ++
  (if buscarAgente.isSome then [
    fila "RAC11" "Responsabilidad exclusiva o solidaria por retenciones no enteradas"
    "Reglamento del Código Tributario, art. 11 · Código Tributario, arts. 47 y 48"
    "Si un agente efectivamente retuvo el impuesto pero no lo enteró, el Código lo hace único responsable por esa suma. El reglamento declara solidarios en general a los responsables. Si se extiende esa regla general al importe ya retenido, cambiaría quién responde ante el Fisco. La lectura armónica debe respetar la regla especial del Código: cuando no se efectuó la retención, el propio Código sí prevé solidaridad."
    "Posible contradicción" [fuenteRAC ++ "#page=8",fuenteRepo ++ "codigo-tributario-oea.txt#L921-L932"]] else []) ++
  (if buscarCompensacion.isSome then [
    fila "RAC19" "Restricción al pago en efectivo para compensar créditos fiscales"
    "Reglamento del Código Tributario, art. 19 · Código Tributario, arts. 70 y 77"
    "Un contribuyente pagó mediante cheque certificado que se hizo efectivo y tiene un crédito tributario firme, líquido y exigible de 800 frente a una deuda firme, líquida y exigible de 500; ambos tributos son administrados por la misma autoridad y se cumplen los demás requisitos. El Código admite el cheque como medio distinto del efectivo y ordena compensar créditos elegibles. Si el reglamento exige exclusivamente dinero efectivo como condición de origen del saldo, impediría compensar los 500. Debe verificarse el alcance jurídico de ese requisito de efectivo."
    "Posible contradicción" [fuenteRAC ++ "#page=11",fuenteRepo ++ "codigo-tributario-oea.txt#L1297-L1314",fuenteRepo ++ "codigo-tributario-oea.txt#L1476-L1480"]] else [])

example : hallazgos.length = 3 := by native_decide

end CodigoTributario.Reglamentos.Responsabilidad
