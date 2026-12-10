import CodigoTributario.FaseIII

open CodigoTributario.FaseIII

def main (args : List String) : IO UInt32 := do
  if args == ["--json"] then
    IO.println informe.compress
    return 0
  else if args.isEmpty then
    IO.println "Fase III — inventario ampliado y auditoría parcial de reformas"
    IO.println informe.pretty
    return 0
  else
    IO.eprintln "Uso: lake exe actualizar [--json]"
    return 2
