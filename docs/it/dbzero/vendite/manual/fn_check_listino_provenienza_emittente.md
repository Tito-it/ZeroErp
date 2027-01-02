## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_listino_provenienza_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga di listino, che non cambia identità
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione, che non dev'essere in bozza
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_riga_documento_guard_listino_provenienza](/dbzero/vendite/funzioni/trgfn_riga_documento_guard_listino_provenienza) — il guard delle righe dei documenti
> * [vendite.fn_check_listino_provenienza](/dbzero/vendite/funzioni/fn_check_listino_provenienza) — la stessa regola a partire da una commessa
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il risolutore che sceglie versione e riga
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la provenienza del prezzo

---

### 🎯 Scopo Principale

Dice se un'azienda può citare una certa versione o riga di listino come provenienza di un prezzo. Restituisce il codice del **primo motivo**
per cui non può, oppure niente se va bene.

È la sede della regola per tutti: le righe e i componenti dei documenti, le righe di commessa e le attività fatturabili.

---

### Le tre regole, in ordine

| # | Codice | La regola |
| --- | --- | --- |
| 1 | `E_ATTIVITA_LISTINO_RIGA_INCOERENTE` | la riga di listino c'è, è dello stesso articolo e della stessa unità di misura e, se la versione è data, di quella versione |
| 2 | `E_ATTIVITA_LISTINO_EMITTENTE_DIVERSO` | il listino è dell'azienda data |
| 3 | `E_ATTIVITA_LISTINO_VERSIONE_BOZZA` | la versione non è in bozza |

Le regole 2 e 3 guardano la versione data o, se manca, quella della riga di listino.

---

### ⭐ Perché

Una riga di listino è *il prezzo di un articolo, in un'unità di misura, dentro una versione*.

* Chi la cita **non può contraddirla**: un prezzo al chilo non viene da una riga a pezzo.
* Non può citare il listino di **un'altra azienda**. Oltre a essere sbagliato, renderebbe cieco il controllo «prezzo già usato» che ferma la
  rettifica: legge i documenti con i permessi di chi modifica il listino, e quelli di un'altra azienda non li vedrebbe.
* Non può prendere il prezzo da una **bozza**, che si modifica ancora: il prezzo non sarebbe riproducibile.

---

### Quando non c'è niente da giudicare

Né riga né versione: nessun motivo. È il prezzo scritto a mano, l'onere, la rettifica.

La **versione da sola** invece si giudica: è il caso del componente di un kit, il cui prezzo viene da un listino ma non da una riga di listino.

---

### ⭐ Legge oltre il perimetro di chi scrive

Listini e versioni si vedono per azienda. Letto coi permessi di chi scrive, il listino di un'altra azienda sembrerebbe non esserci, e la
regola 2 giudicherebbe un'assenza invece di un valore. La funzione legge quindi coi permessi del proprietario, e restituisce solo un codice:
del listino non rivela niente.

Se l'azienda non è data, il listino risulta di un altro emittente: nel dubbio si rifiuta.

Non solleva: è una domanda. Solleva il guard che la legge.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — le tre regole sulle righe dei documenti.
* `db/pgtap/vendite/test-guard-listino-riga-coerente-v1.sql` — le stesse sulla commessa.
* `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la bozza è quella che dice il vocabolario.

---

### Note di migrazione

* 2026-11-13 — nasce dalla regola della commessa, per usarla anche sulle righe dei documenti.

---

{% include-markdown "signature-core.md" %}
