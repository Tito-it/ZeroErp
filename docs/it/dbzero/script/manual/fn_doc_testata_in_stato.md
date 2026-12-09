## 📘 Documentazione Concettuale – Funzione `script.fn_doc_testata_in_stato()`

> 👀 **Vedi anche**
>
> • [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> • [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il lock che legge
> • [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna del documento, regole condizionali comprese

---

### 🎯 Scopo Principale

(nata il 2026-10-10, brief `brief-db-testata-dopo-emissione`, fase 2)

**La testata di un documento in uno stato, vista dal form.** Le capability di ordine,
bolla, reso, preventivo, offerta e contratto dicono al form quali campi spegnere
(`non_editable_fields`) e se la testata si modifica (`can_edit_testata`). Fino al
10 ottobre 2026 lo dicevano con liste e stati scritti a mano nella funzione: una terza copia
della regola, accanto al lock e al backend. Ora lo leggono da qui, cioè dal montaggio del lock.

Restituisce:

| Chiave | Che cosa |
| --- | --- |
| `non_modificabili` | in quest'ordine, senza doppioni: le colonne di sistema che la capability passa in `p_sempre` (uid, stato, date dei passaggi); le colonne del **lucchetto di colonna** del documento (`dbops.fn_lucchetto_colonne`: quelle ferme sempre, come il numero, il cliente dell'ordine, utility ed emittente di preventivo, offerta e contratto, e quelle ferme per una regola condizionale che vale per quel documento); quelle che il montaggio del lock ferma in questo stato. Dal 2026-12-06 nessuna capability ricopia il registro del lucchetto in `p_sempre` (brief-db-immutabilita-parla-per-prima §10.3) |
| `modificabile` | vero se in questo stato almeno una colonna nominata dal lock si cambia: in bozza tutte, dopo l'emissione quelle aperte (le note, i dati di trasporto della bolla, la fine validità del contratto attivo), a documento chiuso nessuna |

Le colonne che il lock non nomina non compaiono: le scrive il database, o il form non le
mostra.

**L'id del documento** (`p_id`, dal 2026-12-06, brief-db-immutabilita-parla-per-prima §10.12): le
regole condizionali si valutano su quel documento, e le capability lo passano sempre. Senza id una
regola condizionale accesa conta come bloccata: il form spegne la colonna, dalla parte sicura. Il
parametro ha un valore predefinito solo perché la sintassi lo chiede dopo `p_sempre`.
