import CodigoTributario.TextoEstructura

namespace CodigoTributario

/-- Bases de cálculo que el caso aporta en colones, salvo los recuentos indicados. -/
inductive ConceptoMulta where
  | salarioMinimoMensual | patrimonioAjustado | patrimonio | montoOperacion | montoNoDeclarado
  | impuestoDeterminado | impuestoImpago | impuestoAPagarTardiamente | tributoAPagar | impuestoDefraudado | impuestoComplementario
  | diferenciaDeclaracion | montoRetenidoNoEnterado | montoNoRetenido | montoEnteradoTarde
  | montoFaltante | anticipoOmitido | contribucionVialNoPagada | devolucionIndebidaSolicitada
  | ingresoBrutoMesAnterior | valorMercaderia | multaEstipulada | montoAfianzado
  | diasDeAtraso | mesesOFraccionesDeAtraso | documentosExtraviados
  deriving DecidableEq, BEq, Repr

inductive DatoMulta where
  | conocido (valor : Rat)
  | noDeterminable
  | desconocido
  deriving Repr

/-- Una cuantía en colones. Los recuentos se usan como factores sin unidad. -/
inductive Cuantia where
  | colones (importe : Rat)
  | base (concepto : ConceptoMulta)
  | escala (factor : Rat) (cuantia : Cuantia)
  | suma (izquierda derecha : Cuantia)
  | producto (izquierda derecha : Cuantia)
  | piso (cuantia minimo : Cuantia)
  | tope (cuantia maximo : Cuantia)
  /-- La alternativa exige que se haya establecido la imposibilidad de determinar la base. -/
  | subsidiaria (concepto : ConceptoMulta) (ordinaria alternativa : Cuantia)
  deriving Repr

namespace Cuantia

def evaluar (datos : ConceptoMulta → DatoMulta) : Cuantia → Option Rat
  | .colones importe => some importe
  | .base concepto => match datos concepto with
    | .conocido valor => some valor
    | .noDeterminable | .desconocido => none
  | .escala factor cuantia => (evaluar datos cuantia).map (factor * ·)
  | .suma izquierda derecha => return (← evaluar datos izquierda) + (← evaluar datos derecha)
  | .producto izquierda derecha => return (← evaluar datos izquierda) * (← evaluar datos derecha)
  | .piso cuantia minimo => return max (← evaluar datos cuantia) (← evaluar datos minimo)
  | .tope cuantia maximo => return min (← evaluar datos cuantia) (← evaluar datos maximo)
  | .subsidiaria concepto ordinaria alternativa =>
    match datos concepto with
    | .conocido _ => evaluar datos ordinaria
    | .noDeterminable => evaluar datos alternativa
    | .desconocido => none

def salarios (numero : Nat) : Cuantia :=
  .escala (numero : Rat) (.base .salarioMinimoMensual)

/-- `puntos 50` es el 0,5 % y `puntos 10000` es el 100 %. -/
def puntos (puntosBase : Nat) (concepto : ConceptoMulta) : Cuantia :=
  .escala (Rat.normalize (Int.ofNat puntosBase) 10000) (.base concepto)

end Cuantia

inductive UnidadMulta where
  | caso | documento | equipo | constancia
  deriving DecidableEq, BEq, Repr

/-- Una multa identificada por la cláusula que la establece. Las referencias adicionales
son ordinales dentro del mismo artículo y contienen límites o condiciones complementarias. -/
structure ReglaMulta where
  fuente : ClausulaId
  supuesto : Condicion
  cuantia : Cuantia
  limiteSuperior : Option Cuantia := none
  unidad : UnidadMulta := .caso
  referenciasAdicionales : List Nat := []
  deriving Repr

structure ImporteMulta where
  minimo : Rat
  maximo : Rat
  unidad : UnidadMulta
  deriving DecidableEq, Repr

inductive ResultadoMulta where
  | inaplicable
  | supuestoPendiente
  | cuantiaPendiente
  | calculada (importe : ImporteMulta)
  deriving DecidableEq, Repr

/-- Una multa fija tiene el mismo mínimo y máximo. Una banda conserva ambos límites. -/
def ReglaMulta.importe (regla : ReglaMulta) (datos : ConceptoMulta → DatoMulta) : Option ImporteMulta := do
  let minimo ← regla.cuantia.evaluar datos
  let maximo ← match regla.limiteSuperior with
    | none => some minimo
    | some limite => limite.evaluar datos
  some ⟨minimo, maximo, regla.unidad⟩

def ReglaMulta.evaluar (regla : ReglaMulta) (hechos : String → Option Bool)
    (datos : ConceptoMulta → DatoMulta) : ResultadoMulta :=
  match regla.supuesto.evaluar hechos with
  | none => .supuestoPendiente
  | some false => .inaplicable
  | some true => match regla.importe datos with
    | none => .cuantiaPendiente
    | some importe => .calculada importe

end CodigoTributario
