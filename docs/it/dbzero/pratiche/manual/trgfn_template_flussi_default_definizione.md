## 📘 Documentazione Concettuale – Trigger function `pratiche.trgfn_template_flussi_default_definizione`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.template_flussi](/dbzero/pratiche/tabelle/template_flussi) — lo step di template che riceve l'edizione
> * [pratiche.workflow_definizioni](/dbzero/pratiche/tabelle/workflow_definizioni) — le edizioni di una definizione
>
> Approfondimento funzioni:
>
> * [pratiche.fn_definizione_pubblicata](/dbzero/pratiche/funzioni/fn_definizione_pubblicata) — la ricerca dell'edizione, senza errore (passaggio di forma)
> * [pratiche.fn_risolvi_definizione](/dbzero/pratiche/funzioni/fn_risolvi_definizione) — la stessa ricerca, che solleva se non trova (passaggio di giudizio)
> * [pratiche.trgfn_pratiche_default_definizione](/dbzero/pratiche/funzioni/trgfn_pratiche_default_definizione) — la stessa regola sulle pratiche
> * [pratiche.trgfn_template_flussi_guard_immutabile](/dbzero/pratiche/funzioni/trgfn_template_flussi_guard_immutabile) — il guard che protegge un'edizione pubblicata

---

### 🎯 Scopo Principale

La trigger function `pratiche.trgfn_template_flussi_default_definizione` assegna un'edizione a uno step
di template inserito senza: lo step appartiene al preset pubblicato del suo tipo di prestazione.

Chi lavora su un'edizione specifica, per esempio la bozza di un fork, passa l'edizione esplicita.

---

### Le regole

* Interviene solo all'inserimento, e solo quando l'edizione manca: un valore esplicito passa intatto,
  e la FK composita (edizione, tipo di prestazione) ne garantisce già la coerenza col tipo.
* ⭐ **Due passaggi, una funzione.** È montata due volte, e l'argomento dice il passaggio:
  * `forma`, fase `a01` (`trg_template_flussi_a01_default_definizione_ins`): cerca il preset
    `PUBBLICATA` del tipo con `pratiche.fn_definizione_pubblicata`; se non c'è lascia l'edizione vuota.
    Non solleva mai.
  * `giudizio`, fase `a10` (`trg_template_flussi_a10_default_definizione_ins`): se l'edizione è ancora
    vuota la risolve con `pratiche.fn_risolvi_definizione`, che solleva un errore parlante.
* Perché due: il guard dell'edizione pubblicata
  (`trg_template_flussi_a03_guard_immutabile_iud`) è in `a03`, ciò che non si tocca mai, e deve
  giudicare la riga con l'edizione che avrà. Un passo aggiunto a un'edizione pubblicata, anche per
  default, si ferma lì; chi configura passa dalle bozze. E l'errore «nessun preset» parla dopo
  l'immutabilità, non prima.
* Un montaggio senza argomento, o con un argomento diverso da `forma` e `giudizio`, solleva
  `E_TRIGGER_ARGOMENTI_INVALIDI`: è un difetto di chi monta.

L'inserimento senza edizione resta la forma dei seed e delle fixture, anche se la colonna è
obbligatoria.

---

### Codici errore

* `E_DEFINIZIONE_NON_TROVATA` — il tipo di prestazione non ha un preset pubblicato (sollevato da
  `pratiche.fn_risolvi_definizione`, nel passaggio di giudizio).
* `E_TRIGGER_ARGOMENTI_INVALIDI` — montaggio senza passaggio o con un passaggio sconosciuto.

---

### Test

* `pratiche/test-workflow-definizioni-fase0` — l'inserimento senza edizione prende il preset, quello
  con l'edizione esplicita la conserva.
* `dbops/test-immutabilita-parla-per-prima-v1` — i due montaggi, con l'argomento, e il passaggio di
  forma che ordina prima del guard dell'edizione.

---

### Note di migrazione

* 2026-07-02 — nasce con le definizioni versionate, quando l'edizione dello step diventa obbligatoria
  (brief-db-step-dominio-e-definizioni-versionate).
* 2026-12-06 — due passaggi, forma in `a01` e giudizio in `a10`, quando il guard dell'edizione passa in
  `a03`.

---

{% include-markdown "signature-core.md" %}
