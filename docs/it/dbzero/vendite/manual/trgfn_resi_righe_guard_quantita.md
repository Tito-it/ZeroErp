## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_righe_guard_quantita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga che controlla
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la quantità consegnata
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di annullo
>
> Approfondimento viste:
>
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — la merce davvero tornata: un'altra domanda
>
> Approfondimento funzioni:
>
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — calcola la quantità base, prima di questo controllo
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — la regola sorella, sull'ordine

---

### 🎯 Scopo Principale

Impedisce di rendere più merce di quanta ne sia stata consegnata con una riga di bolla.

Il tetto è sulla **somma** di tutti i resi di quella riga, non sul singolo reso.

---

### ⭐ Contano anche le bozze

Si sommano tutti i resi **non annullati**, bozze comprese. Una bozza non è merce tornata, ma prenota: se due bozze insieme superano il consegnato, è meglio saperlo subito che alla conferma.

È l'unico posto dove i resi si contano così. Il conto della merce e il residuo dell'ordine guardano solo i confermati.

---

### ⚠️ Quando scatta

A ogni ingresso della quantità base: quantità, quantità operativa, unità, fattore, articolo, riga di bolla. L'elenco è esplicito perché la quantità base la ricalcola un altro trigger: guardando solo lei, non si vedrebbe chi passa da pezzi a cartoni.

---

### 🔒 Il lucchetto

Blocca la riga di bolla e le righe di reso che la nominano. Due resi contemporanei della stessa merce si mettono in fila.

---

### ⚠️ Che cosa oggi non copre

* **Una riga di bolla che chi scrive non vede non ha un tetto.** La quantità consegnata si legge sotto la policy: se la riga è fuori perimetro il confronto resta indeterminato, e il controllo tace. La strada si apre perché nessuno impone che la riga sia della bolla citata dal reso. (RE-5, RE-1)
* **Una riga disattivata conta ancora**, anche se nessuno sta più rendendo quella merce. (RE-7)

---

### Codici errore

* `E_QTA_NON_POSITIVA` — quantità vuota, zero o negativa.
* `E_RESO_QTA_SUPERA_CONSEGNATO` — la somma dei resi supererebbe la quantità consegnata.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — la quantità oltre il consegnato rifiutata.
* `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql` — due resi sulla stessa riga, e quali stati contano.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-11-14 — i resi annullati si riconoscono dal vocabolario (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
