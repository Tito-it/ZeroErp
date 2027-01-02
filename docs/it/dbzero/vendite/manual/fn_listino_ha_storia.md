## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_ha_storia`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — gli stati di una versione
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario, che dice qual è la bozza
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_guard_spegnimento_storia](/dbzero/vendite/funzioni/trgfn_listini_guard_spegnimento_storia) — il guard che la legge
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — un'altra domanda: quale versione vale a una data
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — come finisce un listino

---

### 🎯 Scopo Principale

Dice se un listino **ha storia**: se ha almeno una versione che è stata attivata, in vigore, futura o finita, anche spenta.

---

### La regola

| Il listino ha… | Ha storia? |
| --- | --- |
| nessuna versione, o solo bozze | no |
| almeno una versione attivata, anche finita | sì |

Una **bozza** non conta: nessuno ci ha mai potuto prendere un prezzo. Una versione **attivata** conta sempre: da lì può essere uscito un prezzo
che sta su un documento.

La bozza è lo stato che il vocabolario marca come iniziale. Uno stato nuovo dopo l'attivazione conterebbe da solo.

---

### ⭐ «Ha oggi» e «ha avuto» sono la stessa cosa

Gli stati di una versione non tornano indietro: nessun passaggio riporta in bozza una versione attivata, e una versione attivata non si elimina.
Guardare le versioni di oggi basta a sapere la storia.

⚠️ Non è la regola «quale versione vale a una data»: qui non c'è una data, e conta anche una versione spenta.

---

### Chi la legge

* **Il database**, per lo spegnimento: un listino con storia non si spegne con l'interruttore, si chiude con la fine validità della versione.
* **Il backend**, per il form: l'interruttore «Attivo» si mostra solo a un listino senza storia. La regola si legge da qui e non si ricopia.

Legge coi permessi di chi chiede: chi vede il listino vede anche le sue versioni, perché il perimetro è lo stesso.

---

### Test

* `db/pgtap/vendite/test-listino-spegnimento-storia-v1.sql` — i tre casi della storia e lo spegnimento.
* `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la bozza è quella che dice il vocabolario.

---

### Note di migrazione

* 2026-10-22 — nasce col divieto di spegnere un listino che ha dato prezzi.

---

{% include-markdown "signature-core.md" %}
