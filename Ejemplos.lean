import CodigoTributario

open Std.Time CodigoTributario

/-- Calendario hipotético con fines de semana y un asueto el 6 de octubre. -/
private def calendario : Calendario where
  desde := date("2010-10-02")
  hasta := date("2010-10-31")
  esHabil fecha :=
    fecha.weekday != .saturday && fecha.weekday != .sunday && fecha != date("2010-10-06")

example : vencimientoDiasHabiles calendario date("2010-10-01") 1 =
    some date("2010-10-04") := by decide

example : vencimientoProcedimental calendario date("2010-10-06") =
    some date("2010-10-07") := by decide

example : vencimientoProcedimental calendario date("2010-10-10") =
    some date("2010-10-11") := by decide

example : vencimientoProcedimental calendario date("2010-10-11") =
    some date("2010-10-11") := by decide

example : vencimientoMeses date("2010-01-31") 1 = date("2010-02-28") := by decide

example : vencimientoMeses date("2012-01-31") 2 = date("2012-03-31") := by decide

example : vencimientoAnios date("2012-02-29") 1 = date("2013-02-28") := by decide

example : esFraccionDeMes date("2010-01-31") date("2010-03-01") 1 := by decide

example : vencimientoEmplazamiento106 calendario date("2010-10-01") =
    some date("2010-10-18") := by decide

example : evaluarPresentacion106 calendario date("2010-10-01") date("2010-10-18") =
    some true := by decide

example : evaluarPresentacion106 calendario date("2010-10-01") date("2010-10-19") =
    some false := by decide

example : evaluarPresentacion106 { calendario with hasta := date("2010-10-15") }
    date("2010-10-01") date("2010-10-18") = none := by decide
