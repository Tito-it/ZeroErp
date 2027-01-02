## 📘 Documentazione Concettuale – Funzione `vendite.fn_origine_prezzo_ammessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — gli stadi da cui vengono le origini
> * [vendite.fn_provenienza_prezzo_coerente](/dbzero/vendite/funzioni/fn_provenienza_prezzo_coerente) — quando l'origine va d'accordo col prezzo
> * [vendite.trgfn_riga_documento_provenienza_prezzo](/dbzero/vendite/funzioni/trgfn_riga_documento_provenienza_prezzo) — l'origine segue il prezzo sulla riga
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la riga di commessa
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il prezzo del kit dalla somma dei componenti
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — gli stadi del prezzo, e il prezzo scritto a mano
> * [Gestione commesse](/guide/gestione-commesse) — la provenienza sulla riga di commessa

---

### 🎯 Scopo Principale

È l'elenco unico delle **origini** di un prezzo: dice se un valore è una delle origini ammesse.

---

### Le otto origini

| Origine | Da dove viene il prezzo |
| --- | --- |
| `PROMO` | una promozione sull'articolo |
| `CONTRATTO_OVERRIDE` | la riga del contratto, per un articolo che il suo listino ha |
| `CONTRATTO_AGGIUNTA` | la riga del contratto, per un articolo che il suo listino non porta |
| `CONTRATTO_LISTINO` | il listino del contratto |
| `CATEGORIA` | il listino della categoria del cliente |
| `LISTINO_BUNDLE` | il prezzo di un componente dentro il suo kit |
| `MANUALE` | una persona, o nessuno ha dichiarato da dove viene |
| `COMPONENTI` | la somma dei componenti della riga, ciascuno con la sua provenienza |

Le prime sei le dà il risolutore dei prezzi, che non ne rende altre. Le ultime due non vengono da lui: le scrive chi mette un prezzo a mano, o
la somma dei componenti di un kit.

---

### ⭐ Un elenco solo

Lo leggono i vincoli delle righe dei documenti e dei loro componenti, della riga di commessa e dell'attività fatturabile. Un'origine nuova si
aggiunge qui, e vale per tutti: con un elenco per tabella un prezzo passerebbe sull'ordine e si fermerebbe sulla commessa.

---

### Il vuoto è ammesso

La funzione risponde sì anche senza origine. Se l'origine è **dovuta** lo dice chi la pretende: sulle righe dei documenti lo fa
`vendite.fn_provenienza_prezzo_coerente`, che la vuole quando c'è un prezzo.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — gli otto valori e il vuoto, nient'altro; i vincoli che leggono questo
  elenco.

---

### Note di migrazione

* 2026-11-13 — nasce al posto degli elenchi scritti nei vincoli delle singole tabelle.
* 2026-12-30 — entra `CONTRATTO_AGGIUNTA`, che il risolutore rendeva già.

---

{% include-markdown "signature-core.md" %}
