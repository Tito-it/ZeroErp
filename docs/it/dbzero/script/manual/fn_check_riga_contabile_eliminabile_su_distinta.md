## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_contabile_eliminabile_su_distinta`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che riceve e giudica
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — le bandiere `is_final`, `righe_lavorabili` e `is_registrata`
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) — la firma per id: legge riga e testata, poi delega qui; la chiamano il guard del contenuto e il dettaglio
> * [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) — la stessa domanda per chi corregge i fatti
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — il precedente della stessa forma
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — il perimetro una volta per istruzione (§13.2)

---

### 🎯 Scopo Principale

Dice se una riga contabile si può **eliminare**, guardando la sua **distinta**.
Risponde `[]` quando si può (distinta `MANUALE` in `BOZZA`), altrimenti
l'elenco ordinato dei motivi.

La chiamano la firma per id e il backend, in `LATERAL` sulle liste delle righe contabili, con
l'alias della testata. Le regole e i codici sono quelli di
[`fn_check_riga_contabile_eliminabile`](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile):
qui c'è la stessa risposta, data su una distinta **già letta**.

La chiama anche [fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile):
il contenuto di una distinta si tocca, per correggere come per eliminare, solo se è compilata a mano e
in bozza.

---

### ⭐ Perché esiste: il perimetro una volta per lista

Il database decide che cosa vede ogni utente (il suo **perimetro**) e lo
calcola **una volta per istruzione**
([§10.3](/linee-guida-sql)). La firma per id legge riga e testata sotto la row
security: chiamata per ogni riga di una lista, ogni chiamata è un'istruzione a sé,
e il perimetro si ricalcola **per riga**. Eppure la lista quelle righe le ha già
lette, sotto la sua policy.

Questa metà **non legge niente sotto perimetro**: riceve la distinta e la
giudica. Legge solo il catalogo degli stati, che non ha row security, perché le
bandiere `is_final`, `righe_lavorabili` e `is_registrata` sono sue.

| Chi chiama | Che cosa usa | Perché |
| --- | --- | --- |
| una **lista** di righe | questa metà, con la testata della riga (`…_su_distinta(c)`) | la lista ha già letto la testata, una volta per istruzione |
| il **guard** del contenuto, il **dettaglio** di una riga | la firma per id | serve la lettura sotto RLS e il 404 no-leak |

Le regole stanno **qui**, una volta sola: la firma per id legge e delega.
Tooltip del cestino e rifiuto del guard non possono divergere.

---

### Il parametro: la riga della testata

`p_contabile` è una riga di `pagamenti.vendite_contabili`: il tipo **è** la
tabella. Il chiamante passa l'alias della testata, e il giorno in cui un motivo
chiede un'altra colonna della distinta la chiamata non cambia.

⚠️ **Nessun 404 qui, ed è giusto.** La funzione giudica un valore ricevuto, non
cerca niente: non c'è niente da nascondere. Il no-leak è della firma per id.
Una distinta passata a mano riceve la risposta su ciò che è stato passato. Il
guard resta l'autorità, perché chiama la firma per id.

---

### Le due finali, distinte dal registro

Le due distinte finali hanno entrambe le righe ferme (`righe_lavorabili` falsa), e il motivo le
distingue con `is_registrata`: l'**annullata** (righe ferme e distinta non registrata) dà
`DISTINTA_ANNULLATA`, la **chiusa**, cioè registrata, dà `DISTINTA_FINALE`, che copre da sola le
righe registrate (`POSTATA`, `DA_ATTRIBUIRE`): il loro rimedio è il ripensamento. Senza
`is_registrata` una riga sotto una distinta registrata riceverebbe il motivo dell'annullata, «il
denaro non è mai arrivato».

---

### Codici errore

I motivi e i loro codici sono quelli della firma per id
([tabella](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile)). In più:

| Codice | Classe | Quando |
| --- | --- | --- |
| `E_PAGAMENTI_CHIAMATA_NON_VALIDA` | `TECNICO` | la distinta non ha id: un `LEFT JOIN` che non ha trovato la testata, cioè un chiamante rotto |

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-eliminazione-v1.sql` (31-35) — stessa risposta per
  le due strade, nessuna rilettura, i codici ereditati dal guard.

---

### Note di migrazione

* 2026-10-21 — nasce separando dalla firma per id il giudizio sulla distinta, su una nota del
  backend sulla coda delle righe.
* 2026-12-14 — revisione pagamenti, giro 2b: la `CHIUSA` perde `righe_lavorabili`, e il motivo
  `DISTINTA_ANNULLATA` chiede anche che la distinta non sia registrata (`is_registrata`); la
  registrata cade in `DISTINTA_FINALE`.
* 2026-12-15 — revisione pagamenti, giro 3: la chiama anche la check della correzione.

---

{% include-markdown "signature-core.md" %}
