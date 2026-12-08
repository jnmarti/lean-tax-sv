import CodigoTributario.Modelo

namespace CodigoTributario

/-- Coordenadas inclusivas en la transcripción. Las páginas corresponden al PDF de la OEA. -/
structure TramoFuente where
  primeraLinea : Nat
  ultimaLinea : Nat
  primeraPagina : Nat
  ultimaPagina : Nat
  deriving DecidableEq, BEq, Repr

/-- Marca visible en la fuente. `.parrafo` identifica un bloque de prosa sin enumerador. -/
inductive FormaClausula where
  | parrafo
  | literal (letra : String)
  | numeral (numero : Nat)
  | romano (letras : String)
  | guion
  deriving DecidableEq, BEq, Repr

/-- El ordinal empieza en uno dentro del artículo. El padre es el ordinal del encabezado
inmediato indicado por la sangría de la edición. -/
structure ClausulaFuente where
  ordinal : Nat
  forma : FormaClausula
  padre : Option Nat
  tramo : TramoFuente
  deriving DecidableEq, BEq, Repr

structure ArticuloFuente where
  articulo : ArticuloId
  rubrica : Option TramoFuente
  clausulas : Array ClausulaFuente
  deriving Repr

/-- Una referencia estable identifica una cláusula dentro del decreto, por artículo y ordinal. -/
structure ClausulaId where
  articulo : ArticuloId
  ordinal : Nat
  deriving DecidableEq, BEq, Repr, Hashable

end CodigoTributario
