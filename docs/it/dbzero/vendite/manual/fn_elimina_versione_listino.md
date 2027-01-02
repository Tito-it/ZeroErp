## 📘 Documentazione Concettuale – Funzione `vendite.fn_elimina_versione_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione che si elimina
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — perché «Elimina» è spento
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_eliminabile](/dbzero/script/funzioni/fn_check_versione_listino_eliminabile) — che cosa vieta l'eliminazione
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — la stessa regola, per chi cancella a mano
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

È il verbo «Elimina» di una versione di listino: cancella una versione in bozza con tutto ciò che contiene, in una sola transazione.

Restituisce la versione e quante righe e quanti componenti ha cancellato.

---

### Il percorso

1. **La versione**, bloccata per tutta l'operazione: chi intanto la cita o le aggiunge righe aspetta. Non trovata o fuori perimetro:
   `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND`.
2. **Ciò che vieta**, prima di toccare i prezzi: il primo motivo della stessa regola che il pulsante mostra. La versione non è in bozza, oppure
   un documento la usa.
3. **La cancellazione**, dal basso: kit, componenti, righe, versione.

---

### ⭐ Solo una bozza, e solo se nessuno la usa

Una versione attivata ha dato prezzi: è storia, e si chiude con la fine. Una bozza può comunque essere citata da un documento, e allora resta.
Righe, componenti e kit della versione non la trattengono: se ne vanno con lei.

---

### Permessi

Gira coi permessi di chi la chiama: vede e cancella solo nel suo perimetro. Il permesso d'area lo chiede il backend.

I guard delle quattro tabelle restano la difesa contro chi cancella a mano: tutti lasciano cancellare in bozza e rifiutano fuori.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la versione.
* `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND` — non c'è, o è fuori perimetro.
* `E_LISTINO_VERSIONE_NON_ELIMINABILE` — non è in bozza.
* `E_LISTINO_VERSIONE_CITATA` — un documento la usa.

---

### Test

* `db/pgtap/vendite/test-fn-elimina-versione-listino-v1.sql` — l'eliminazione e i suoi rifiuti.
* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — la bozza se ne va coi suoi kit.

---

### Note di migrazione

* 2026-10-28 — nasce al posto delle tre cancellazioni che il backend faceva da sé.

---

{% include-markdown "signature-core.md" %}
