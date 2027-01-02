## 📘 Documentazione Concettuale – Vista `vendite.vw_lotti_fase`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — i tre assi, a catalogo
>
> Approfondimento viste:
>
> * [vendite.vw_documenti_trattenuti_da_lotto](/dbzero/vendite/views/vw_documenti_trattenuti_da_lotto) — chi chiede «questo lotto tiene ancora il documento?»
>
> Approfondimento funzioni:
>
> * [script.fn_check_documento_escludibile_da_giro](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro) — la **porta d'uscita**, che usa lo stesso flag
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) · [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) · [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — le altre uscite dal lotto
> * [script.fn_check_attivita_riportabile_da_emettere](/dbzero/script/funzioni/fn_check_attivita_riportabile_da_emettere) — il ritorno di un'attività fra quelle da emettere
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — gli stati del lotto, in diagramma

---

### 🎯 Scopo Principale

Dice **in che fase è un lotto**, in un posto solo: una riga per lotto, coi tre assi che il catalogo degli stati porta con sé più il
derivato che li interpreta. Non decide niente: dice un fatto, e lo dice anche quando lo stato non si risolve.

La leggono le regole che decidono le uscite da un lotto, la vista dei documenti trattenuti, i cruscotti della competenza e i
presidi sui lotti fermi.

---

### ⛔ Perché una sede sola

Senza, ogni lettore rifà da capo la stessa lettura del catalogo con la propria difesa, e prima o poi uno scrive «vivo»
intendendo *«non annullato»*. Ma un lotto **DEFINITIVA** non è annullato: è **chiuso**. Un documento fatturato in un lotto
regolarmente chiuso risulterebbe trattenuto **per sempre**, e il verbo «Riporta da emettere» smetterebbe di avere effetto senza
che niente lo segnali.

---

### Il derivato è **uno solo**, e si chiama `pre_fiscale`

| Colonna | Che cos'è |
| --- | --- |
| `is_abortito` · `congela_fiscale` · `chiude_lotto` | **il fatto**, come sta a catalogo; può essere vuoto, perché un fatto ignoto si dice ignoto |
| `pre_fiscale` | **la decisione**: il lotto non ha ancora congelato i suoi documenti. Mai vuota |

| stato | abortito | congela | chiude il lotto | **pre-fiscale** |
| --- | :---: | :---: | :---: | :---: |
| DRAFT | no | no | no | **sì** |
| EMESSA | no | no | no | **sì** |
| DEFINITIVA | no | sì | **sì** | no |
| INVIATA | no | sì | no | no |
| ANNULLATA | **sì** | sì | no | no |
| *(non risolvibile)* | — | — | — | **no** |

`pre_fiscale` risponde a due domande che sono la stessa cosa: *«il giro può ancora agire su questo documento?»* e *«il documento
si può ancora togliere dal giro?»*.

---

### ⛔ Perché **non** si deriva da `chiude_lotto`

Sembra naturale scrivere «il giro non ha finito» come «non abortito e non chiuso». Non regge, e lo dice la matrice dei
passaggi: **`DEFINITIVA → INVIATA` è ammessa** per il lotto, e `INVIATA` non porta `chiude_lotto`.

Quel flag marca la **transizione che chiude**, non la **proprietà di essere chiuso**: gli stati che vengono *dopo* non lo
portano. Un lotto chiuso e poi inviato tornerebbe «aperto», e i suoi documenti risulterebbero trattenuti di nuovo.

---

### ⭐ Coincide con la porta d'uscita

`script.fn_check_documento_escludibile_da_giro` ammette di togliere un documento dal giro **solo se il lotto è pre-fiscale**. La
vista dei trattenuti usa lo stesso flag per dire «trattenuto». Quindi:

**Trattenuto ⇔ si può ancora uscire.**

Se i due criteri divergessero, esisterebbe un documento **trattenuto senza via d'uscita**: un cancello senza chiave.

---

### ⚠️ Le due assenze non sono la stessa cosa

| Che cosa manca | Che cosa significa | Come risponde la vista |
| --- | --- | --- |
| lo **stato** non si risolve | non succede: lo stato del lotto è obbligatorio e nasce dal vocabolario | la vista lo difende lo stesso: `pre_fiscale` è falso e i tre assi restano vuoti |
| la **riga** non c'è | il lotto non esiste, oppure è fuori dal perimetro di chi legge | è un'altra domanda: le regole che la leggono la trattano come errore (`E_LOTTO_NON_TROVATO`) |

**La difesa sta nel derivato, non nei tre assi.** Se anche quelli fossero già difesi, la stessa colonna direbbe «fatto» e
«difesa» insieme.

---

### ⚠️ Il perimetro è di chi interroga

La vista legge `vendite.fatturazione_lotti`, che ha la row security, e gira coi permessi di chi la legge
(`security_invoker`). L'opzione va **ridichiarata** ogni volta che la vista si ricrea: PostgreSQL altrimenti la azzera in
silenzio.

---

### Test

* `db/pgtap/vendite/test-vw-lotti-fase-v1.sql` — gli stati uno per uno, su casi costruiti; e nel catalogo il passaggio che
  spiega perché il flag non è `chiude_lotto`.

---

### Note di migrazione

* 2026-09-09 — nasce e prende il posto di cinque letture uguali, una delle quali aveva scritto «vivo» come «non annullato».

---

{% include-markdown "signature-core.md" %}
