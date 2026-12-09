# Checking Salvadoran tax law with Lean

[Spanish README](README.md)

This project uses Lean 4 to check how rules in El Salvador’s Tax Code, Income Tax Law, and VAT Law fit together. It preserves the text of the historical editions that El Salvador submitted to the Organization of American States and links each modeled rule to its article, clause, and source page. The legal text is available in full. The audit covers the rules that have been translated into Lean. [Source editions](https://www.oas.org/juridico/spanish/mesicic3_slv_sp.htm)

## How the checks work

We translate a clause into a rule that says **when it applies** and **what it requires, excludes, or calculates**. A rule can depend on several facts, such as the type of transaction and whether a documented exception applies. The model can leave a fact unknown until there is evidence to decide it. [Model of conditions](CodigoTributario/Modelo.lean)

The auditor then checks assertions about the resulting system of rules. For example, two provisions that govern the same payment should produce compatible amounts, and a citation that relies on an article should point to an article still in force in the selected edition. For modeled rules with overlapping conditions, the auditor searches for a concrete case that makes them disagree. The report gives the source clauses and the facts or amounts that produced the finding. If the comparison depends on a legal interpretation, the report identifies the assumption so readers can review it. [Audit program](Auditar.lean)

## A deadline that agrees

VAT Article 94 sets a deadline in the first ten business days of the following month. In Lean, `.primerosHabilesMesSiguiente 10` represents that rule. The first check confirms that the code uses this rule for Article 94. The second compares it with the withholding deadline in Tax Code Article 162, which refers to VAT Article 94. It returns `some true`. Calculating an actual date also requires a calendar of business days and holidays. [VAT Article 94](fuentes/ley-iva-oea.txt#L2061-L2069) · [Tax Code Article 162](fuentes/codigo-tributario-oea.txt#L4693-L4701)

```lean
import CodigoTributario

open CodigoTributario

def vatDeadline : FormaPlazo := .primerosHabilesMesSiguiente 10

#eval (plazosDe (iva "94")).any (fun rule => decide (rule.forma = vatDeadline))
#eval plazosIvaConcordantes ⟨ct "162", 1⟩ ⟨iva "94", 1⟩
```

## An exemption turned into a rule

VAT Article 46(b) exempts leases of property used as housing. The excerpt below expresses that clause using the same kind of rule as the audit. `⟨iva "46", 3⟩` identifies the third text block of Article 46 in the source index. With the housing use confirmed and the export rule out of scope, `cuota` returns `some 0` on a base of 10,000 US cents. With the facts unknown, it returns `none`. [VAT Article 46(b)](fuentes/ley-iva-oea.txt#L1023-L1024) · [VAT rule definitions](CodigoTributario/Iva/Reglas.lean)

```lean
import CodigoTributario

open CodigoTributario

def housingLease : TasaIva where
  fuente := ⟨iva "46", 3⟩
  concepto := .debito
  supuesto := .y (.no (.hecho "exportación calificada conforme al art. 74 IVA"))
                 (.hecho "arrendamiento de inmueble destinado a vivienda")
  puntosBase := 0

#eval housingLease.cuota
  (fun fact => some (fact == "arrendamiento de inmueble destinado a vivienda")) 10000
#eval housingLease.cuota (fun _ => none) 10000
```

## What a failed check looks like

**A broken reference.** VAT Article 18 refers to the documents described in Articles 97 and 100. Both articles are marked repealed in the selected edition. The check below looks up the citation to Article 97 and returns `some articuloDerogado`, meaning “article repealed.” The report points to the surviving citation so a reader can check which later rules govern those documents. [VAT Article 18](fuentes/ley-iva-oea.txt#L534-L540) · [VAT Article 97](fuentes/ley-iva-oea.txt#L2107-L2109)

```lean
import CodigoTributario

open CodigoTributario CodigoTributario.Auditoria

def invoiceReference : Remision :=
  ⟨⟨iva "18", 2⟩, iva "97", [], "artículos 97 y 100 de esta ley"⟩

#eval invoiceReference.verificar.map (·.problema)
```

**Two amounts for the same case.** In the historical edition, both paragraphs of Income Tax Article 35 say they apply to domiciled estates. The first uses the Article 37 table. The second sets a flat 25% rate. For an estate with a taxable base of 1,000 colones, the checker finds two results, **0 and 250 colones**. The model stores the base in hundredths of a colón, so the example looks for `100000`. [Income Tax Articles 35 and 37](fuentes/ley-impuesto-renta-oea.txt#L1806-L1849)

```lean
import CodigoTributario

open CodigoTributario

#eval (diferenciasRenta.find? fun finding =>
  finding.primera == ⟨lisr "35", 1⟩ && finding.segunda == ⟨lisr "35", 2⟩ &&
    finding.entrada == 100000).map fun finding =>
  (finding.importePrimera, finding.importeSegunda)
```

## Reforms and tax periods

For a given tax period, a conflict requires both provisions to be in force and applicable to the same case. Start by recording the edition, identifying relevant amendments and repeals, and checking their effective dates and transitional rules. Keep an older provision in the historical record so its findings can still be reproduced. When a provision is replaced, compare each version only against the rules that apply during the same period.

The current audit runs against fixed OAS editions with reforms published through December 2009. Effective dates and later reforms are reviewed and recorded explicitly. The checker flags a surviving reference to a repealed article as a reference problem. It records a repeal followed by newer text, such as VAT Article 165, as a version-history observation. The current model has no automatic selector for later editions or tax periods. [Tax Code Article 281(b)](fuentes/codigo-tributario-oea.txt#L9355-L9364) · [Later text of VAT Article 165](fuentes/ley-iva-oea.txt#L2505-L2509)

Decree 957 repealed the second paragraph of Income Tax Article 35 starting with the 2012 tax year. The 2009 audit therefore still reports the two amounts as a historical finding. For 2012, that pair no longer qualifies as a conflict because only the first paragraph remained in force. [Later compilation, Article 35 and note (19)](https://ssf.gob.sv/wp-content/uploads/ssf2018/Otras%20Leyes/Ley_impuesto_sobre_la_renta.pdf#page=35)

## Run the audit

From the repository root, with Lean installed through `elan`, run the commands below. To try any of the Lean examples above, save the code block in a `.lean` file and run `lake env lean` on it.

```sh
lake build
lake exe auditar
lake exe auditar --json
```

GitHub Actions builds the project, runs the regression tests, and posts the number of assertions checked and the findings. The build can pass while the report lists failed legal assertions. Add `--estricto` to the audit command to return exit status `1` when the audit finds a failed assertion. [CI workflow](.github/workflows/lean-audit.yml) · [Example CI report](https://github.com/jnmarti/lean-tax-sv/commit/04c78d0e63dc4023c60dc0c25c39e35b1bc217a2#commitcomment-214093547)
