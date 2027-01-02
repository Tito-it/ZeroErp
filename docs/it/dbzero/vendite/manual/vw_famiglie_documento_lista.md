## 📘 Documentazione Concettuale – Vista `vendite.vw_famiglie_documento_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — il catalogo che la vista legge
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che conta
>
> Approfondimento funzioni:
>
> * [config.fn_sorgente_tabella](/dbzero/config/funzioni/fn_sorgente_tabella) — dalla sorgente alla tabella dei documenti
> * [script.fn_check_famiglia_documento_disattivabile](/dbzero/script/funzioni/fn_check_famiglia_documento_disattivabile) — «posso spegnerla?»
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — «posso cambiarle le colonne?»

---

### 🎯 Scopo Principale

La superficie di lettura del catalogo delle famiglie di documento: le colonne del catalogo, quanti registri le portano, e per ogni
riga se si può spegnere e se se ne può cambiare la struttura, col motivo quando la risposta è no.

---

### ⛔ Perché il lookup generico non basta

Il lookup generico dei cataloghi dà codice, descrizione e stato, e non può portare i valori di partenza della forma né le colonne
che dicono la natura della famiglia. Non è un suo difetto: è generico, e va lasciato generico.

---

### ⭐ Tre lettori, una sede

1. **L'elenco delle famiglie** nell'amministrazione. La vista è la sorgente dichiarata nel catalogo delle liste, e il database
   controlla ogni campo dichiarato contro le sue colonne vere.
2. **Il file esportato**, che legge le stesse righe con le stesse chiavi.
3. **La maschera dei registri**, che da qui prende prefisso e lunghezza di partenza per precompilare la forma, e sa quali campi
   mostrare. Così nessun programma deve confrontare il nome della famiglia con «fattura».

`ammette_regole_fiscali` dice quali campi il registro ammette; `presidia_data_documento` dice se c'è un pavimento sulla sequenza
delle date. ⚠️ Sono due domande diverse, tenute distinte anche quando la risposta è la stessa.

---

### ⚠️ Il nome delle colonne è un contratto

L'elenco a video e il file esportato leggono il valore per nome di colonna. Rinominarne una non è un dettaglio interno: rompe
tutti e due **in silenzio**, con una cella vuota sotto un'intestazione giusta.

---

### Che cosa aggiunge alle colonne del catalogo

| Colonna | Che cos'è |
| --- | --- |
| `schema_tabella`, `nome_tabella`, `tabella_documento` | dove vivono i documenti, letto dalla sorgente della famiglia: in due pezzi, e in una cella sola per chi guarda l'elenco |
| `gestisce_serie` | vera quando la colonna della serie è dichiarata: la maschera deve decidere se **offrire** il campo, e quella è una domanda sì/no |
| `n_registri` | tutti i registri, anche spenti: se non è zero la struttura non si cambia |
| `n_registri_attivi` | i registri accesi: se non è zero la famiglia non si spegne |
| `rimozione_blocco_*`, `can_disattivare` | «posso spegnerla?», col motivo |
| `struttura_blocco_*`, `can_modificare_struttura` | «posso cambiarle le colonne?», col motivo |

Mostrare i due conteggi fa capire il rifiuto prima di provarlo.

⛔ **Due blocchi, due nomi.** Su una famiglia con registri accesi sono spenti tutti e due, ma per motivi diversi: usare l'uno per
l'altra domanda mostrerebbe la frase sbagliata senza che niente fallisca.

---

### Il motivo mostrato è quello che il guard solleva

Le due verifiche possono dare più motivi, in ordine. La vista mostra il **primo**, lo stesso che il guard solleva al tentativo.

Una famiglia senza motivi resta nell'elenco: «nessun motivo» vuol dire «si può», non «manca la riga».

---

### Solo lettura, coi privilegi di chi chiama

Le scritture passano dalla funzione di creazione e dagli aggiornamenti sulla tabella, dove stanno i guard. Una vista aggiornabile
sarebbe una seconda porta senza portiere.

La vista gira coi privilegi del lettore, come gli altri elenchi di documenti. ⚠️ L'opzione si azzera quando la vista si ricrea:
chi la rivede la riscrive.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — i conteggi e i due blocchi.
* `db/pgtap/vendite/test-famiglie-documento-codice-v1.sql` — il codice modificabile accanto al codice interno.

---

### Note di migrazione

* 2026-10-20 — schema e tabella non sono più colonne della famiglia: la vista li legge dalla sorgente.
* 2026-09-24 — entra il codice modificabile, in coda alle colonne.
* 2026-09-01 — nasce con l'amministrazione delle famiglie.

---

{% include-markdown "signature-core.md" %}
