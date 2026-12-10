import CodigoTributario.Investigacion.Piloto

open CodigoTributario.Investigacion AtomoFiscal

def main : IO Unit := do
  IO.println "CT 14 → 12 → 11. Derivación para el servicio individualizado e inherente:"
  let estado := (cierreCertificado clasificacion [servicioPublicoIndividualizado, servicioInherenteAlEstado]).val
  for fila in estado.reverse do
    IO.println (reprStr (fila.hecho, fila.origen))
  IO.println "CT 155. Primer testigo de solapamiento antes de aplicar la excepción:"
  IO.println (reprStr (buscarRetencion false))
  IO.println "CT 155. Testigo tras aplicar la excepción expresa y el filtro del caso:"
  IO.println (reprStr (buscarRetencion true))
