import CodigoTributario.TextoEstructura

namespace CodigoTributario

namespace Condicion

def atomos : Condicion → List String
  | .siempre => []
  | .hecho descripcion => [descripcion]
  | .no condicion => condicion.atomos
  | .y izq der | .o izq der => izq.atomos ++ der.atomos

/-- Disyunción de condiciones, incluida la disyunción vacía. -/
def algunaCondicion (condiciones : List Condicion) : Condicion :=
  condiciones.foldr .o (.no .siempre)

end Condicion

namespace Auditoria

abbrev Asignacion := List (String × Bool)

def Asignacion.valor (asignacion : Asignacion) (hecho : String) : Bool :=
  ((asignacion.find? fun entrada => entrada.1 == hecho).map Prod.snd).getD false

def confirma (condicion : Condicion) (asignacion : Asignacion) : Bool :=
  condicion.evaluar (fun hecho => some (asignacion.valor hecho)) == some true

private def explorar (condicion : Condicion) (asignacion : Asignacion) :
    List String → Option Asignacion
  | [] => if confirma condicion asignacion then some asignacion else none
  | hecho :: restantes =>
    (explorar condicion ((hecho, false) :: asignacion) restantes).orElse fun () =>
      explorar condicion ((hecho, true) :: asignacion) restantes

/-- Enumera las asignaciones de los átomos de una condición hasta hallar un testigo.
Las restricciones sustantivas entre hechos deben incluirse en la condición. -/
def buscarAsignacion (condicion : Condicion) : Option Asignacion :=
  explorar condicion [] condicion.atomos.eraseDups

private theorem explorar_confirma (condicion : Condicion) (atomos : List String)
    (asignacion resultado : Asignacion)
    (hallado : explorar condicion asignacion atomos = some resultado) :
    confirma condicion resultado = true := by
  induction atomos generalizing asignacion with
  | nil =>
    simp only [explorar] at hallado
    split at hallado
    · cases hallado
      assumption
    · contradiction
  | cons hecho restantes ih =>
    cases previo : explorar condicion ((hecho, false) :: asignacion) restantes with
    | none =>
      simp only [explorar, previo, Option.orElse] at hallado
      exact ih ((hecho, true) :: asignacion) hallado
    | some anterior =>
      simp only [explorar, previo, Option.orElse, Option.some.injEq] at hallado
      exact ih ((hecho, false) :: asignacion) (previo.trans (congrArg some hallado))

/-- Todo testigo que devuelve la búsqueda satisface la interpretación proposicional. -/
theorem buscarAsignacion_satisface {condicion : Condicion} {asignacion : Asignacion}
    (hallado : buscarAsignacion condicion = some asignacion) :
    condicion.seCumple (fun hecho => asignacion.valor hecho = true) := by
  have confirmado := explorar_confirma condicion _ [] asignacion hallado
  obtain ⟨resultado, evaluado, satisface⟩ :=
    condicion.evaluarConHechosDeterminados asignacion.valor
  simp [confirma, evaluado] at confirmado
  exact satisface.mpr confirmado

/-- Identidad de una conducta dentro del mismo caso. Las reglas comparables deben usar
el mismo rol y acto normalizados. -/
structure Conducta where
  rol : String
  acto : String
  deriving DecidableEq, BEq, Repr

inductive Mandato where
  | obligatoria | prohibida
  deriving DecidableEq, BEq, Repr

def Mandato.admite (mandato : Mandato) (ocurre : Bool) : Prop :=
  match mandato with
  | .obligatoria => ocurre = true
  | .prohibida => ocurre = false

theorem mandatosContrarios (ocurre : Bool) :
    ¬ (Mandato.obligatoria.admite ocurre ∧ Mandato.prohibida.admite ocurre) := by
  cases ocurre <;> simp [Mandato.admite]

structure NormaConducta where
  fuente : ClausulaId
  conducta : Conducta
  mandato : Mandato
  supuesto : Condicion
  deriving Repr

/-- Criterio explícito y condicionado que hace prevalecer una cláusula sobre otra. -/
structure Preferencia where
  superior : ClausulaId
  subordinada : ClausulaId
  fundamento : ClausulaId
  supuesto : Condicion
  deriving Repr

structure ChoqueConducta where
  conducta : Conducta
  obligacion : ClausulaId
  prohibicion : ClausulaId
  hechos : Asignacion
  deriving Repr

private def preferenciaEn (preferencias : List Preferencia) (superior subordinada : ClausulaId) : Condicion :=
  Condicion.algunaCondicion (preferencias.filterMap fun preferencia =>
    if preferencia.superior == superior && preferencia.subordinada == subordinada then
      some preferencia.supuesto
    else none)

/-- Busca una obligación y una prohibición simultáneas para la misma conducta. Una
preferencia directa y aplicable en un solo sentido resuelve el par en el modelo. -/
def buscarChoqueConducta (obligar prohibir : NormaConducta)
    (restricciones : Condicion := .siempre) (preferencias : List Preferencia := []) : Option ChoqueConducta := do
  if obligar.conducta != prohibir.conducta || obligar.fuente == prohibir.fuente ||
      obligar.mandato != .obligatoria || prohibir.mandato != .prohibida then
    none
  else
    let aFavorObligar := preferenciaEn preferencias obligar.fuente prohibir.fuente
    let aFavorProhibir := preferenciaEn preferencias prohibir.fuente obligar.fuente
    let sinPreferenciaDecisiva := Condicion.o (.y (.no aFavorObligar) (.no aFavorProhibir))
      (.y aFavorObligar aFavorProhibir)
    let simultaneas := Condicion.y restricciones
      (.y obligar.supuesto (.y prohibir.supuesto sinPreferenciaDecisiva))
    let hechos ← buscarAsignacion simultaneas
    return ⟨obligar.conducta, obligar.fuente, prohibir.fuente, hechos⟩

def buscarChoquesConducta (normas : List NormaConducta) (restricciones : Condicion := .siempre)
    (preferencias : List Preferencia := []) : List ChoqueConducta :=
  let obligaciones := normas.filter (·.mandato == .obligatoria)
  let prohibiciones := normas.filter (·.mandato == .prohibida)
  obligaciones.flatMap fun obligar =>
    prohibiciones.filterMap fun prohibir => buscarChoqueConducta obligar prohibir restricciones preferencias

end Auditoria
end CodigoTributario
