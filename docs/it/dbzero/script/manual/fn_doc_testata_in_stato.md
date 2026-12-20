## 📘 Documentazione Concettuale – Funzione `script.fn_doc_testata_in_stato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il blocco della testata, che questa funzione legge
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — il lucchetto di colonna del documento, regole condizionali comprese
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

Dice al form, per la testata di un documento in uno stato, quali colonne non si cambiano e se la testata si modifica, leggendolo da ciò che il database rifiuterebbe.

---

### La testata vista dal form

Le capability dei documenti di vendita che hanno una testata modificabile la chiamano per dire al form quali campi spegnere e se la testata si modifica. Lo leggono da qui, cioè dal montaggio del blocco e dal lucchetto, e non da liste scritte a mano: il form blocca le stesse colonne che il database rifiuterebbe.

* **Le colonne non modificabili**, in quest'ordine e senza doppioni: quelle che la capability dichiara da sé (colonne di sistema che nessun blocco nomina, come lo stato o le date dei passaggi); quelle del lucchetto di colonna del documento (ferme sempre, e ferme per una regola condizionale che vale per quel documento); quelle che il montaggio del blocco di testata ferma in questo stato.
* **Modificabile**: vero se in questo stato almeno una colonna nominata dal blocco si cambia; in bozza tutte, a documento chiuso nessuna. Una tabella senza blocco di testata risponde falso.

Le colonne che il blocco non nomina e che nessuno dichiara non compaiono: le scrive il database, o il form non le mostra.

---

### L'id del documento

Le regole condizionali del lucchetto si valutano su quel documento, e le capability passano sempre l'id. Senza id una regola condizionale accesa conta come bloccata: il form spegne la colonna, dalla parte sicura.

---

### Test

* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` — per ogni stato, le colonne che il form spegne coincidono con quelle che il blocco rifiuta.
* `db/pgtap/vendite/test-doc-emittente-utility-fermi-v1.sql` — utility ed emittente fermi in ogni stato, dal lucchetto.
* `db/pgtap/dbops/test-lucchetto-colonne-v1.sql` — le regole condizionali, con e senza l'id.

---

### Note di migrazione

* 2026-10-10 — nasce con la testata ferma dopo l'emissione: prende il posto delle liste di stati e colonne scritte nelle capability.
* 2026-12-06 — riceve l'id del documento, per le regole condizionali del lucchetto; nessuna capability ricopia più il registro del lucchetto fra le colonne che dichiara da sé.

---

{% include-markdown "signature-core.md" %}
