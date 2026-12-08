import CodigoTributario.Plazos
import CodigoTributario.TextoEstructura

namespace CodigoTributario

open Std.Time

inductive InicioPlazo where
  | fecha | diaSiguiente
  deriving DecidableEq, Repr

private def InicioPlazo.primerDia (inicio : InicioPlazo) (fecha : PlainDate) : PlainDate :=
  match inicio with
  | .fecha => fecha
  | .diaSiguiente => fecha.addDays 1

/-- La forma del término se mantiene separada de la fecha del hecho que lo inicia. -/
inductive FormaPlazo where
  | habiles (cantidad : Nat) (inicio : InicioPlazo)
  | calendario (cantidad : Nat) (inicio : InicioPlazo)
  | meses (cantidad : Nat) (inicio : InicioPlazo)
  | anios (cantidad : Nat) (inicio : InicioPlazo)
  | primerosHabilesMesSiguiente (cantidad : Nat)
  | finMesPosterior (cantidad : Nat)
  | fechaAnioSiguiente (mes : Month.Ordinal) (dia : Day.Ordinal)
  deriving DecidableEq, Repr

/-- Determina el vencimiento nominal. Los plazos hábiles requieren un calendario que
cubra el intervalo contado. Las prórrogas especiales se aplican por separado. -/
def FormaPlazo.calcular (forma : FormaPlazo) (fecha : PlainDate)
    (calendario : Option Calendario := none) : Option PlainDate :=
  match forma with
  | .habiles cantidad inicio => do
    let calendar ← calendario
    vencimientoDiasHabilesDesde calendar (inicio.primerDia fecha) cantidad
  | .calendario cantidad inicio =>
    match cantidad with
    | 0 => none
    | anteriores + 1 => some ((inicio.primerDia fecha).addDays (Day.Offset.ofNat anteriores))
  | .meses cantidad inicio => some (vencimientoMeses (inicio.primerDia fecha) cantidad)
  | .anios cantidad inicio => some (vencimientoAnios (inicio.primerDia fecha) cantidad)
  | .primerosHabilesMesSiguiente cantidad => do
    let calendar ← calendario
    vencimientoDiasHabiles calendar (fecha.withDaysClip 31) cantidad
  | .finMesPosterior cantidad => some ((vencimientoMeses fecha cantidad).withDaysClip 31)
  | .fechaAnioSiguiente mes dia => some (PlainDate.ofYearMonthDayClip (fecha.year + 1) mes dia)

structure PlazoDeClausula where
  fuente : ClausulaId
  efecto : String
  hechoInicial : String
  forma : FormaPlazo
  referenciasAdicionales : List Nat := []
  deriving Repr

private def plazo (articulo : String) (ordinal : Nat) (efecto hechoInicial : String)
    (forma : FormaPlazo) : PlazoDeClausula :=
  ⟨⟨ct articulo, ordinal⟩, efecto, hechoInicial, forma, []⟩

/-- Modelos con fuente localizable. `fecha` de `FormaPlazo.calcular` representa el hecho
inicial descrito, una vez establecida la aplicabilidad de la regla. -/
def plazosPorClausula : List PlazoDeClausula := [
  plazo "74" 2 "Pago de liquidación de oficio" "Firmeza de la resolución liquidatoria" (.meses 2 .fecha),
  plazo "78" 1 "Caducidad de la solicitud de compensación" "Vencimiento para declarar el saldo a favor" (.anios 2 .diaSiguiente),
  { plazo "84" 1 "Prescripción nominal del principal" "Vencimiento de pago aplicable" (.anios 10 .diaSiguiente) with referenciasAdicionales := [3] },
  { plazo "84" 2 "Prescripción nominal de multa aislada" "Vencimiento de pago de la multa" (.anios 10 .diaSiguiente) with referenciasAdicionales := [3] },
  plazo "86" 5 "Comunicar cambio de datos básicos al registro" "Cambio en los datos" (.habiles 5 .diaSiguiente),
  plazo "86" 7 "Informar modificación o finalización de unión de personas o sociedad de hecho" "Modificación o finalización del acuerdo" (.habiles 10 .diaSiguiente),
  plazo "90" 2 "Actualizar anualmente lugar de notificaciones" "Primer día del año" (.habiles 10 .fecha),
  plazo "90" 3 "Informar cambio de lugar de notificaciones" "Cambio del lugar" (.habiles 5 .diaSiguiente),
  plazo "102" 1 "Corrección de requisitos formales bajo el art. 102" "Vencimiento para presentar declaración original" (.anios 2 .fecha),
  plazo "104" 1 "Presentación de modificatoria con menor impuesto o mayor saldo" "Vencimiento para declarar" (.anios 2 .fecha),
  plazo "105" 1 "Corrección sin variar saldo o importe" "Vencimiento para declarar" (.anios 2 .fecha),
  plazo "106" 1 "Atender emplazamiento por declaraciones omitidas" "Notificación del emplazamiento" (.habiles 10 .diaSiguiente),
  plazo "111" 2 "Ajuste de ventas que rebaja débito fiscal" "Entrega del bien o fecha aplicable de prestación" (.meses 3 .fecha),
  plazo "115" 21 "Retirar máquinas o sistemas según el artículo" "Notificación del acto de retiro" (.habiles 5 .diaSiguiente),
  plazo "115-A" 5 "Asignar y autorizar numeración correlativa" "Presentación de solicitud" (.habiles 10 .diaSiguiente),
  plazo "116" 7 "Remitir listado mensual de clientes de imprenta" "Cierre del período tributario" (.habiles 15 .diaSiguiente),
  plazo "121" 8 "Proporcionar información semestral" "Fin del semestre calendario" (.habiles 15 .diaSiguiente),
  plazo "123-A" 1 "Remitir informe de retenciones, anticipos o percepciones de IVA" "Una fecha del mes del período informado" (.primerosHabilesMesSiguiente 15),
  plazo "124-A" 2 "Presentar informe de operaciones con sujetos relacionados o de régimen especial" "Cierre del ejercicio fiscal" (.finMesPosterior 3),
  plazo "131" 6 "Nombrar auditor para dictamen ordinario" "Fin del período anterior" (.finMesPosterior 5),
  plazo "131" 7 "Informar nombramiento ordinario de auditor" "Nombramiento del auditor fiscal" (.habiles 10 .diaSiguiente),
  plazo "131" 7 "Informar renuncia de auditor" "Renuncia del auditor fiscal" (.habiles 5 .diaSiguiente),
  plazo "131" 8 "Nombrar auditor sustituto" "Renuncia del auditor fiscal" (.habiles 10 .diaSiguiente),
  plazo "131" 8 "Informar nombramiento de auditor sustituto" "Nombramiento del sustituto" (.habiles 5 .diaSiguiente),
  plazo "134" 1 "Presentación ordinaria de dictamen y anexos" "Una fecha del año dictaminado" (.fechaAnioSiguiente 5 31),
  plazo "134" 3 "Presentación de dictamen por sociedad que acuerda fusión" "Cierre del ejercicio del acuerdo" (.finMesPosterior 2),
  plazo "134" 4 "Presentación de dictamen por sociedad resultante o subsistente" "Cierre del ejercicio de inscripción de la fusión" (.finMesPosterior 2),
  plazo "134" 8 "Presentación de dictamen por disolución" "Cierre del ejercicio del acuerdo o notificación aplicable" (.finMesPosterior 2),
  plazo "134" 9 "Presentación de dictamen por sociedad en liquidación" "Cierre del ejercicio de inscripción de la disolución" (.finMesPosterior 2),
  plazo "141" 4 "Límite de atraso en registros de Compras y Ventas de IVA" "Fecha de emisión exigible o recepción del documento" (.calendario 15 .diaSiguiente),
  plazo "146" 1 "Informar donación recibida" "Fecha de recepción de la donación" (.primerosHabilesMesSiguiente 10),
  plazo "146" 2 "Presentar estado de origen y aplicación de fondos en mes previsto" "Primer día de enero, abril, junio o septiembre" (.habiles 10 .fecha),
  plazo "147" 1 "Conservar documentación y pruebas" "Emisión o recibo de la documentación" (.anios 10 .fecha),
  plazo "149-C" 6 "Informar autorizaciones o informes de libros y sistemas" "Primer día de enero, abril, julio u octubre" (.habiles 10 .fecha),
  plazo "151" 3 "Enterar anticipo a cuenta" "Cierre del período mensual" (.habiles 10 .diaSiguiente),
  plazo "152" 1 "Presentar declaración de anticipo a cuenta" "Una fecha del mes calendario liquidado" (.primerosHabilesMesSiguiente 10),
  plazo "162-A" 6 "Enterar anticipos percibidos por emisores o administradores de tarjetas" "Una fecha del mes de la percepción" (.primerosHabilesMesSiguiente 10),
  plazo "173-A" 3 "Audiencia por decomiso" "Notificación del auto" (.habiles 3 .diaSiguiente),
  plazo "173-A" 3 "Prueba por decomiso" "Fin del plazo de audiencia" (.habiles 8 .diaSiguiente),
  plazo "173-A" 10 "Pago de multa por decomiso" "Notificación de la resolución" (.habiles 5 .diaSiguiente),
  { plazo "175" 2 "Caducidad ordinaria de fiscalización con liquidación en plazo" "Vencimiento para presentar liquidación" (.anios 3 .fecha) with referenciasAdicionales := [7, 8, 9] },
  { plazo "175" 2 "Caducidad ordinaria de fiscalización con liquidación omitida" "Vencimiento para presentar liquidación" (.anios 5 .fecha) with referenciasAdicionales := [7, 8, 9] },
  { plazo "175" 3 "Caducidad ordinaria de requerir liquidación" "Vencimiento para presentar liquidación" (.anios 5 .fecha) with referenciasAdicionales := [7, 8, 9] },
  { plazo "175" 4 "Caducidad ordinaria de sanción aislada de tres años" "Comisión de la infracción" (.anios 3 .diaSiguiente) with referenciasAdicionales := [7, 9] },
  { plazo "175" 5 "Caducidad ordinaria de sanción por mal uso del DIF" "Emisión del documento que constata mal uso" (.anios 3 .diaSiguiente) with referenciasAdicionales := [7, 9] },
  { plazo "175" 5 "Caducidad ordinaria de sanción por devolución indebida de contribución vial" "Presentación de la solicitud de devolución" (.anios 3 .diaSiguiente) with referenciasAdicionales := [7, 9] },
  { plazo "175" 6 "Caducidad ordinaria de fiscalización con liquidación extemporánea" "Presentación de liquidación tardía" (.anios 3 .diaSiguiente) with referenciasAdicionales := [7, 9] },
  plazo "185" 5 "Audiencia, prueba o modificatoria ante propuesta de declaración sustituta" "Recepción de propuesta y carta" (.habiles 15 .diaSiguiente),
  plazo "186" 1 "Audiencia previa a liquidación de oficio" "Notificación del auto" (.habiles 5 .diaSiguiente),
  plazo "186" 1 "Prueba anterior a liquidación de oficio" "Vencimiento de audiencia" (.habiles 10 .diaSiguiente),
  plazo "212" 1 "Solicitar devolución de saldo a favor" "Vencimiento para presentar declaración original" (.anios 2 .fecha),
  plazo "212" 1 "Solicitar devolución de pago indebido o en exceso" "Fecha del pago" (.anios 2 .fecha),
  plazo "215" 1 "Resolver devolución o compensación procedente" "Presentación de la solicitud" (.habiles 60 .diaSiguiente),
  plazo "242" 6 "Atraso máximo de anotación en registros de IVA" "Fecha de emisión exigible o recepción del documento" (.calendario 15 .diaSiguiente),
  plazo "248" 2 "Año para tener por no presentado el dictamen" "Vencimiento legal para presentar el dictamen" (.anios 1 .diaSiguiente),
  plazo "260" 2 "Audiencia antes de sanción aislada" "Notificación del auto" (.habiles 3 .diaSiguiente),
  plazo "260" 3 "Prueba antes de sanción aislada" "Vencimiento de audiencia" (.habiles 8 .diaSiguiente),
  plazo "262" 2 "Período de reincidencia por la misma obligación" "Firmeza de resolución de primera sanción" (.anios 3 .diaSiguiente),
  plazo "267" 2 "Remitir deuda firme a Tesorería" "Firmeza de la deuda" (.habiles 30 .diaSiguiente),
  plazo "270" 1 "Iniciar cobro administrativo" "Recepción de deuda firme" (.habiles 30 .diaSiguiente),
  plazo "270" 2 "Pagar tras requerimiento inicial" "Notificación del requerimiento" (.habiles 20 .diaSiguiente),
  plazo "270" 5 "Pagar el diez por ciento para resolución de pago a plazos" "Notificación de la resolución" (.habiles 15 .diaSiguiente),
  plazo "270" 7 "Certificar y remitir saldo pendiente a Fiscalía, cuando proceda" "Vencimiento del emplazamiento" (.habiles 30 .diaSiguiente),
  plazo "270" 17 "Resolver solicitud en etapa de cobro" "Recepción de la solicitud" (.habiles 15 .diaSiguiente),
  plazo "270-A" 9 "Nombrar y acreditar fiscal especial" "Presentación de la solicitud" (.habiles 10 .diaSiguiente),
  plazo "270-A" 10 "Informar recuperaciones del mes previo" "Una fecha del mes de la recuperación" (.primerosHabilesMesSiguiente 10),
  plazo "273-A" 8 "Enterar retenciones hechas por acciones de cobro" "Una fecha del mes de la retención" (.primerosHabilesMesSiguiente 10),
  plazo "274" 6 "Resolver aplicación de medida cautelar del supuesto" "Presentación de la solicitud" (.habiles 3 .diaSiguiente),
  plazo "274" 7 "Informar a Hacienda sobre medidas cautelares" "Fin de enero o de junio" (.habiles 15 .diaSiguiente),
  plazo "275" 4 "Interponer demanda de cobro a efectos de responsabilidad" "Recepción de certificación de deuda" (.meses 6 .fecha),
  ⟨⟨⟨233, "90"⟩, 2⟩, "Adecuación de inventarios de grandes contribuyentes", "Vigencia del D.L. 233", .meses 4 .diaSiguiente, [1, 4]⟩,
  ⟨⟨⟨233, "90"⟩, 3⟩, "Adecuación de inventarios de otros contribuyentes", "Vigencia del D.L. 233", .meses 12 .diaSiguiente, [1, 4]⟩,
  ⟨⟨⟨233, "91"⟩, 1⟩, "Adecuación para aplicar percepción del art. 163", "Vigencia del D.L. 233", .meses 3 .diaSiguiente, []⟩
]

/-- Vencimientos nominales de renta, una vez establecida su procedencia. -/
def plazosLeyRenta : List PlazoDeClausula := [
  ⟨⟨lisr "48", 1⟩, "Presentar declaración jurada anual", "Fin del ejercicio o período", .finMesPosterior 4, []⟩,
  ⟨⟨lisr "49", 1⟩, "Liquidar renta de conjunto no domiciliado", "Realización del evento", .habiles 1 .diaSiguiente, []⟩,
  ⟨⟨lisr "51", 1⟩, "Pagar impuesto anual", "Fin del ejercicio o período", .finMesPosterior 4, []⟩,
  ⟨⟨lisr "62", 1⟩, "Enterar la retención de renta", "Vencimiento del período de retención", .habiles 10 .diaSiguiente, []⟩
]

/-- Vencimientos nominales de IVA. Los arts. 162 y 163 del Código remiten al art. 94. -/
def plazosIva : List PlazoDeClausula := [
  ⟨⟨iva "81", 1⟩, "Pagar liquidación de oficio de IVA", "Firmeza de la resolución liquidatoria", .meses 2 .fecha, []⟩,
  ⟨⟨iva "94", 1⟩, "Declarar y enterar el IVA del período, incluidas retenciones y percepciones",
    "Una fecha del período mensual pertinente", .primerosHabilesMesSiguiente 10, []⟩,
  plazo "162" 1 "Enterar retención general de IVA" "Una fecha del mes de la adquisición" (.primerosHabilesMesSiguiente 10),
  plazo "162-A" 6 "Enterar percepción de IVA por tarjetas" "Una fecha del mes de la percepción" (.primerosHabilesMesSiguiente 10),
  plazo "163" 1 "Enterar percepción general de IVA" "Una fecha del mes de la transferencia" (.primerosHabilesMesSiguiente 10)
]

def plazosDe (articulo : ArticuloId) : List PlazoDeClausula :=
  (plazosPorClausula ++ plazosLeyRenta ++ plazosIva).filter fun plazo => plazo.fuente.articulo == articulo

end CodigoTributario
