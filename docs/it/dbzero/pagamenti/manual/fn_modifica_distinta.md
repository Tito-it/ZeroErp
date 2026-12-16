## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_modifica_distinta`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la testata che modifica
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — le bandiere `is_final` e `is_registrabile` che dicono se la testata si modifica
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — il verbo che apre la distinta
> * [pagamenti.fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) — il verbo che la riporta in bozza, prima di modificarla
> * [pagamenti.trgfn_vendite_contabili_guard_anno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_anno) — la data contabile resta nell'anno del registro
> * [pagamenti.trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro) — il canale del centro della distinta
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — le colonne che il verbo accetta
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la scrittura del delta
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Approfondimento guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il giro della distinta

---

### 🎯 Scopo Principale

È il gesto «modifica la testata della distinta». Riceve l'id della distinta e, in `p_dati`, il
delta sulle colonne che l'operatore compila; rende l'id e le colonne modificabili della riga
scritta.

---

### Le quattro colonne dell'operatore

| Colonna | Che cos'è |
| --- | --- |
| `data_contabile` | la data contabile della distinta |
| `data_registrazione` | la data di lavoro |
| `ente_incasso_id` | il canale |
| `importo_dichiarato` | il totale dichiarato |

Una colonna diversa è `E_CAMPO_NON_AMMESSO`. Le colonne assenti da `p_dati` restano come sono.
Il `meta` non si riceve.

---

### ⭐ Si modifica la bozza di una distinta manuale

La testata si modifica solo su una distinta `MANUALE` il cui stato non è né finale né
registrabile, cioè la bozza. Lo dicono le bandiere del catalogo degli stati, non il nome dello
stato. Altrimenti la risposta è `E_CONTABILE_NON_MODIFICABILE`:

* una distinta prodotta dal sistema la scrive il processo che la produce;
* validare è «ho finito»: una distinta validata si riporta prima in bozza
  ([fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta)), si
  modifica e si valida di nuovo;
* una distinta chiusa o annullata è un documento.

---

### Ciò che giudica la tabella, non la funzione

* le colonne d'identità (registro, anno, azienda, origine, centro, distinta corretta, codice)
  le fermano i lucchetti di colonna;
* la data contabile fuori dal suo anno la ferma
  [trgfn_vendite_contabili_guard_anno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_anno);
* il canale deve essere del centro e dell'azienda della distinta: lo dicono i trigger della
  coerenza fra canale e centro e della sede dell'emittente;
* la distinta non si sposta su un canale ritirato: lo ferma
  [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent).
  Una bozza che sta già su quel canale si modifica nelle altre colonne.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non
da `PUBLIC`.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`. Sotto il livello,
  o senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: prende la distinta bloccata e la giudica sul perimetro di chi agisce. Una distinta
  che non esiste e una fuori perimetro rispondono allo stesso modo, `E_CONTABILE_NON_TROVATA`.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_CAMPO_NON_AMMESSO` — `p_dati` nomina una colonna che l'operatore non compila.
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro di chi agisce.
* `E_CONTABILE_NON_MODIFICABILE` — la distinta non è manuale, o non è in bozza.
* `E_CONTABILE_ANNO_IMMUTABILE` — la data contabile nuova esce dall'anno del registro.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` — il canale nuovo è ritirato.
* i codici dei trigger della testata (coerenza fra canale e centro, sede dell'emittente).

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — una colonna non ammessa; la modifica
  della bozza, che rende le colonne scritte; la data in un altro anno; l'operatore di un'altra
  azienda che riceve `E_CONTABILE_NON_TROVATA`; la testata di una validata che non si modifica.

---

### Note di migrazione

* 2026-12-14 — nasce. Fino ad allora l'applicazione aggiornava la testata direttamente, su un
  elenco di cinque colonne che comprendeva il `meta`; lo stesso giorno perde la scrittura
  della testata.

---

{% include-markdown "signature-core.md" %}
