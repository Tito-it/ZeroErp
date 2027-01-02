## 📘 Documentazione Concettuale – Funzione `vendite.fn_escludi_documento_da_giro`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — l'esito del documento, che diventa `ESCLUSO`
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il perimetro del giro, che non si tocca
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le bozze del lotto
>
> Approfondimento funzioni:
>
> * [script.fn_check_documento_escludibile_da_giro](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro) — i motivi
> * [script.fn_gruppi_trascinati_da_uscita](/dbzero/script/funzioni/fn_gruppi_trascinati_da_uscita) — i documenti trascinati
> * [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — il verbo che toglie le bozze
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) — le fatture che escono vuote invece di cancellarsi
> * [vendite.fn_get_lotto_segnalazioni_summary](/dbzero/vendite/funzioni/fn_get_lotto_segnalazioni_summary) — chi conta per fermare il giro
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso: l'azione `reset_lotto_fattura_draft`
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le vie d'uscita da un lotto, e chi le può prendere

---

### 🎯 Scopo Principale

Toglie un documento in errore da un giro di fatturazione, con un motivo scritto dall'operatore, così che il lotto
riparta con quelli che restano.

⭐ **Un documento rotto non deve tenere in ostaggio tutto il giro.** Un giro prende in carico più documenti. Se uno è
rotto, il lotto va in errore e si ferma: gli altri, che hanno già le loro bozze pronte, non vengono emessi. Senza questo
verbo l'unica azione su un lotto fermo sarebbe **annullarlo**, cioè buttare via il giro intero, bozze sane comprese.

---

### Chi la chiama, con quale permesso e su quale lotto

È il verbo dell'endpoint «escludi dal giro». Gira come proprietario (`SECURITY DEFINER`), fuori
dalla row security, quindi permesso e perimetro li controlla lei, all'ingresso:

* **il permesso**, in prima riga: l'azione `reset_lotto_fattura_draft`
  ([`script.fn_guard_azione`](/dbzero/script/funzioni/fn_guard_azione)), la stessa dell'endpoint.
  Senza l'azione: `E_PERMESSO_NEGATO`;
* **il perimetro**, sul lotto, prima dei motivi: un lotto di un'altra azienda risponde
  `E_LOTTO_NON_TROVATO`, come un lotto che non esiste. Le fatture del documento le toglie
  `fn_elimina_fattura_da_lotto`, che rimette il perimetro su ognuna. Chiede la stessa azione, quindi
  il controllo ripetuto non nega niente di nuovo.

**Le porte spente all'ingresso.** Il verbo spegne la GUC del reset del lotto e quella delle righe
contabili prima di cominciare.

---

### Che cosa fa, in ordine

1. **Chiede i motivi**, e non li decide da sé: interroga
   [`script.fn_check_documento_escludibile_da_giro`](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro)
   e, se c'è anche un solo motivo ostativo, solleva quello **in testa**.
2. **Guarda chi viene via insieme**, *prima* di cancellare qualcosa: una bozza
   può contenere righe di più documenti.
3. **Cancella le bozze** che contengono il documento, componendo
   [`vendite.fn_elimina_fattura_da_lotto`](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto)
   — la primitiva che esisteva già, con la sua semantica già decisa.
4. **Marca il documento come uscito**, con il motivo scritto dall'operatore.
5. **Lo racconta nel giornale del lotto**, con una riga informativa che porta il documento e il motivo. È un fatto voluto
   e motivato: chi guarda la storia del lotto deve vederlo.
6. **Rimette in coda i documenti trascinati**.

---

### Le regole che vale la pena conoscere

#### Il motivo è obbligatorio

Un documento che esce senza motivo è una riga che fra un mese nessuno sa
spiegare. Il motivo lo scrive l'operatore, ed è rifiutato anche se fatto di soli
spazi.

#### Non si torna indietro

`ESCLUSO` è uno stato **terminale**: il documento uscito non rientra in quel
lotto. Se serve fatturare tutto insieme, la strada è **annullare il lotto,
correggere il documento e rigenerare il giro** — una via che esiste già.

#### Escono solo i documenti in errore

Il verbo esiste per sbloccare un giro fermo, non per svuotarlo a mano. Un
documento sano non si toglie: se non deve essere fatturato, non lo si mette nel
perimetro, oppure si annulla e si rigenera.

#### La bozza condivisa viene cancellata lo stesso, e **trascina**

Se la bozza copre anche altri documenti, viene cancellata comunque e quegli
altri tornano **«da emettere»**: si fatturano al giro successivo. La bozza è
pre-fiscale — nessun numero, nessun effetto — quindi non si distrugge niente, si
rimanda.

> ⚠️ **Perché non si rifiuta, in quel caso.** Rifiutare lascerebbe bloccato anche
> chi sta in un'**altra** bozza e non c'entra niente: sarebbe il sequestro di
> partenza, in forma più stretta.

I documenti trascinati tornano allo stato **`PENDING`** — *preso in carico, non
ancora concluso* — e non a `ESCLUSO` (non sono usciti da niente) né restano a
`COMPLETED` (non hanno più una fattura).

#### La bozza recuperata e già stampata esce vuota

Una fattura passata da un recupero dei numeri tiene i PDF già stampati, segnati come superati, e
finché ci sono non si cancella. Se sono l'unica cosa che la ferma, esce dal lotto **vuota**, come con
«togli la fattura». Il consuntivo la conta in `fatture_conservate` e non in `fatture_cancellate`:
`fatture_cancellate: 0` con `fatture_conservate: 1` è un'operazione riuscita.

#### Il lotto ricorda di averlo preso in carico

Il **perimetro** del giro non viene toccato: se fra un mese qualcuno chiede
perché quel documento non è in quella fattura, la risposta deve stare nel lotto.

#### Nessuna segnalazione viene ritirata

Le criticità restano tutte leggibili. Cambia soltanto **chi conta** per fermare
il giro: la segnalazione di un documento uscito non blocca più, perché il suo
documento non è più in gioco. Il meccanismo è in
[`vendite.fn_get_lotto_segnalazioni_summary`](/dbzero/vendite/funzioni/fn_get_lotto_segnalazioni_summary).

---

### Output

Un `jsonb` con il consuntivo di ciò che è stato fatto — serve a chi chiama per
raccontarlo all'operatore:

| Campo | Significato |
| --- | --- |
| `gruppo_escluso` | il documento uscito |
| `lotto_id` | il lotto da cui è uscito |
| `fatture_cancellate` | quante bozze sono state cancellate (0 se non ne aveva, o se sono uscite vuote) |
| `fatture_conservate` | quante sono uscite dal lotto vuote, senza essere cancellate |
| `attivita_riemesse` | quante attività sono tornate disponibili |
| `gruppi_riaperti` | i documenti trascinati, per nome |
| `n_gruppi_riaperti` | quanti sono tornati effettivamente in coda |

---

### Note per chi ci mette le mani

* È una **funzione madre**: una sola `SELECT`, atomica per costruzione. Non va
  spezzata in più chiamate dal livello applicativo — sarebbe uno stato parziale
  in attesa di succedere.
* Gira come proprietario (`SECURITY DEFINER`): il perimetro non lo dà la row security, lo
  controlla il verbo all'ingresso (sezione «Chi la chiama»).
* Il **timbro** dell'uscita (quando, chi) non lo scrive questa funzione: lo
  deriva il trigger
  [`vendite.trgfn_fatturazione_lotti_esiti_uscita`](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_esiti_uscita).

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: il verbo è
  `SECURITY DEFINER`, e senza `reset_lotto_fattura_draft` risponde `E_PERMESSO_NEGATO`.
* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — l'uscita del documento.
* `db/pgtap/vendite/test-annulla-lotto-dopo-recupero-v1.sql` — un documento su due bozze, una
  recuperata e già stampata: il consuntivo le conta a parte, e il documento che condivide la bozza
  torna `PENDING`.

---

### Note di migrazione

* 2026-09-08 — nasce (brief-db-uscita-documento-dal-giro).
* 2026-11-25 — `SECURITY DEFINER`: il permesso dell'endpoint in prima riga, il perimetro sul lotto
  all'ingresso (prima lo dava la row security), le porte spente all'ingresso
  (brief-db-porte-aperte-dalla-sola-guc, giro 1-7).
* 2026-12-26 — `fatture_conservate` nel consuntivo (brief-db-be-residui-fattura-numerata, §1).

---

{% include-markdown "signature-core.md" %}
