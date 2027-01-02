## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_kit_guard`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la tabella su cui è montato
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — il pulsante, che dice lo stesso motivo
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola «solo in bozza»
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il gemello sulle righe
> * [vendite.trgfn_listini_righe_comp_guard_immutabilita_v5](/dbzero/vendite/funzioni/trgfn_listini_righe_comp_guard_immutabilita_v5) — il gemello sui prezzi dei componenti
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il kit sul listino

---

### 🎯 Scopo Principale

Protegge la periodicità dei kit sul listino: la riga di un kit si scrive solo in una versione in bozza, e solo per un articolo composito.

---

### Solo in bozza

Vale per l'inserimento, la modifica e l'eliminazione. In una versione attivata il ritmo con cui un kit si paga è già il ritmo dei contratti
del listino: cambiarlo cambierebbe ciò che i clienti pagano.

La regola non è scritta qui: la dice `script.fn_check_listino_riga_scrivibile`, la stessa delle righe e dei prezzi dei componenti, e la stessa
che spegne il pulsante (`periodicita_kit_blocco_reason`). Il pulsante e l'errore non possono dire due cose diverse.

Non c'è nessuna eccezione: la rettifica riguarda i prezzi, e la porta della distinta la fine dei prezzi dei componenti.

---

### Solo per un composito

La periodicità di un articolo semplice sta sulla sua riga di listino. Se potesse stare anche qui, lo stesso articolo avrebbe due ritmi nella
stessa versione.

---

### Il verbo nel registro

La periodicità del kit si scrive direttamente, senza una funzione che faccia da verbo: chi rifiuta è questo guard. Per questo nel registro è
lui il verbo dell'azione `PERIODICITA_KIT_LISTINO`.

Che kit e versione di una riga non cambino lo tiene un altro controllo, il blocco delle colonne d'identità, che parla prima
(`E_LISTINO_RIGA_IDENTITA_IMMUTABILE`).

---

### Codici errore

* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA` — la versione è attivata e non ancora finita.
* `E_RIGA_LISTINO_VERSIONE_CHIUSA` — la versione è finita.
* `E_LISTINO_KIT_NON_COMPOSITO` — l'articolo non è un kit.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — guard, regola e pulsante rispondono uguale.
* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — l'articolo semplice rifiutato, il kit fermo fuori dalla bozza.

---

### Note di migrazione

* 2026-10-31 — nasce con la tabella dei kit.
* 2026-11-15 — la regola «solo in bozza» passa alla funzione comune alle righe e ai componenti.

---

{% include-markdown "signature-core.md" %}
