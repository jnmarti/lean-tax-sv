import CodigoTributario.RevisionHallazgos

open CodigoTributario.RevisionHallazgos

def main (args : List String) : IO UInt32 := do
  if args == ["--json"] then
    IO.println informe.compress
    return 0
  else if args.isEmpty then
    IO.println "Revisión documental de los 22 hallazgos históricos (fase II)"
    IO.println "Los cortes varían por ley; no es una certificación de legislación vigente."
    for r in revisiones do
      IO.println s!"{r.id}. {r.articulos} — {r.estado.nombre} ({r.corte})"
      IO.println s!"   {r.explicacion}"
      for f in r.fuentes do
        IO.println s!"   Fuente: {f}"
    return 0
  else
    IO.eprintln "Uso: lake exe revisar [--json]"
    return 2
