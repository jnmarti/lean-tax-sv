import CodigoTributario.Renta.Vigencia

open CodigoTributario.Vigencia CodigoTributario.RentaTemporal

example : leerFecha "2024-02-29" = some 20240229 := by native_decide
example : leerFecha "2025-02-29" = none := by native_decide
example : leerFecha "2025-13-01" = none := by native_decide
example : seleccionar ([⟨⟨20250101, 20250201⟩, "a", true⟩,
    ⟨⟨20250101, 20250201⟩, "b", false⟩] : List (Version Bool)) 20250102 =
    .ambigua := by decide
example : tablaEn 20111231 = .sinCobertura := by decide
example : tablaEn 20120101 = .unica .dl957 := by decide
example : tablaEn 20250507 = .unica .dl957 := by decide
example : tablaEn 20250508 = .sinCobertura := by decide
example : tablaEn 20250509 = .unica .dl293 := by decide
example : tablaEn 20250601 = .sinCobertura := by decide
example : incisoSegundoDerogado 2011 20120401 = .unica false := by decide
example : incisoSegundoDerogado 2012 20120401 = .unica true := by decide
example : incisoSegundoDerogado 2013 20120401 = .sinCobertura := by decide
example : conflicto35 2012 20120401 = .unica false := by decide
example : conflicto35 2011 20120401 = .sinCobertura := by decide
example : tablaEjercicio 2012 20121230 = .sinCobertura := by decide
example : tablaEjercicio 2012 20130401 = .unica .dl957 := by decide
example : tablaEjercicio 2025 20250531 = .sinCobertura := by decide
example : calcular .historica2009 .colon 100000 = some 0 := by decide
example : calcular .historica2009 .dolar 100000 = none := by decide
example : calcular .dl957 .dolar 406400 = some 0 := by decide
example : calcular .dl957 .dolar 406401 = some (Rat.normalize 212121 1000) := by decide
example : calcular .dl957 .dolar 914286 = some (Rat.normalize 720006 1000) := by decide
example : calcular .dl293 .dolar 660000 = some 0 := by decide
example : calcular .dl293 .dolar 660001 = some (Rat.normalize 212121 1000) := by decide
example : calcular .dl293 .dolar 914286 = some (Rat.normalize 466406 1000) := by decide
example : calcular .dl293 .dolar 914287 = some (Rat.normalize 720002 1000) := by decide
example : calcular .dl293 .dolar 2285714 = some (Rat.normalize 3462856 1000) := by decide
example : calcular .dl293 .dolar 2285715 = some (Rat.normalize 3462863 1000) := by decide
example : calcularNoDomiciliado .dl293 100000 = some 300 := by decide

example : conflictoHistorico35 = true := by decide
