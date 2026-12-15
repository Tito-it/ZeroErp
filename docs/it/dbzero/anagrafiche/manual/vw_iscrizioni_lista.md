## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_iscrizioni_lista`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — una riga della vista per ogni domanda
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — l'url della porta
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_azioni](/dbzero/anagrafiche/views/vw_iscrizioni_azioni) — se «Approva» e «Rifiuta» sono spenti, e perché
>
> Approfondimento funzioni:
>
> * [script.fn_id_fiscale_univoco_cf_piva](/dbzero/script/funzioni/fn_id_fiscale_univoco_cf_piva) — l'identificativo dichiarato, composto come quello del soggetto
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — la coda dell'operatore

---

### 🎯 Scopo Principale

`anagrafiche.vw_iscrizioni_lista` è la sorgente della lista delle domande d'iscrizione: una riga per domanda, con
la porta, l'azienda, l'utility, la natura, il nominativo e l'identificativo dichiarati, lo stato, il motivo e
l'esito.

---

### Le colonne che la lista mostra

* Il **nominativo** e l'**identificativo** si compongono dai dati dichiarati con le stesse regole del soggetto
  (`script.fn_ragione_sociale_completa`, `script.fn_id_fiscale_univoco_cf_piva`): la domanda non ha ancora un
  soggetto da cui leggerli.
* `stato_key` e `motivo_key` sono le chiavi di traduzione dei due codici; `motivo_key` c'è solo dove c'è il codice.
  Accanto, `motivo_rifiuto` è il testo che l'operatore ha scritto rifiutando.
* `soggetto_id` e `cliente_id` sono l'esito: il soggetto creato o agganciato, e il cliente solo quando la conferma
  lo ha creato. Un cliente che c'era già non si scrive, e `cliente_id` resta vuoto.

Le colonne delle azioni non stanno qui: le dice `anagrafiche.vw_iscrizioni_azioni`, per chiave di riga.

---

### La domanda resta anche quando non si vede il resto

La vista gira coi diritti di chi legge: l'operatore vede le domande delle aziende del suo perimetro. Porta, azienda,
utility e natura sono in join esterno: una domanda che chi legge vede resta nella lista anche quando lui non vede
una di quelle righe, con la colonna vuota.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizioni-tabella-v1.sql` (17) — l'operatore di un'azienda vede dalla vista le sole
  domande della sua azienda, coi display e le chiavi di traduzione; la chiave del motivo solo dove c'è il codice.
* `db/pgtap/script/test-fn-ragione-sociale-completa-v1.sql` (4) — la vista legge il nominativo dal building block,
  non lo ricompone da sé.

---

### Note di migrazione

* 2026-12-15 — la descrizione nel catalogo dice che il cliente c'è solo quando la conferma l'ha creato, non quando
  ne aggancia uno che c'era già. Il comportamento non cambia.
* 2026-12-08 — nasce, come sorgente della lista configurabile delle domande.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
