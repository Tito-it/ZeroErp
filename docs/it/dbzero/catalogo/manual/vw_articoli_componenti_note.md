## 📘 Documentazione Concettuale – Vista `catalogo.vw_articoli_componenti_note`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.note_articoli_componenti](/dbzero/catalogo/tabelle/note_articoli_componenti) — la partizione delle note che la vista legge
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta annotato
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — il padre e il componente del legame, da cui prende codice e descrizione
> * [config.note_stili](/dbzero/config/tabelle/note_stili) — lo stile della nota
> * [config.lingue](/dbzero/config/tabelle/lingue) — la lingua della nota
>
> Approfondimento viste:
>
> * [catalogo.vw_articoli_note](/dbzero/catalogo/views/vw_articoli_note) — la stessa lettura per le note degli articoli

---

### 🎯 Scopo Principale

Le note dei legami di distinta base, una riga per nota, con il padre e il componente del legame (codice e descrizione) e la decodifica dello stile e della lingua.

Si legge per mostrare o stampare le note di una distinta; si scrive sulla partizione
[catalogo.note_articoli_componenti](/dbzero/catalogo/tabelle/note_articoli_componenti), non qui.

---

### Mostra ogni nota, di ogni versione del legame

Le colonne della nota, dello stile e della lingua vengono da
[catalogo.vw_note](/dbzero/catalogo/views/vw_note), per le note con `target_tipo`
`ARTICOLO_COMPONENTE`. La vista non filtra: espone le note che si stampano e quelle interne, e le note dei legami chiusi nel tempo come quelle dei legami in vigore. Chi cerca le
note della distinta a una data deve filtrare il legame per la sua validità; quali note
stampare lo dice `nota_in_stampa` (a video si vedono tutte), e l'ordine lo danno posizione e
sequenza della nota. Fino al 2026-12-08 i flag erano due, `visibile` e `solo_stampa`.

Un legame senza note non compare.

---

### ⚠️ Che cosa oggi non copre

* **Non espone la validità del legame.** Per sapere se un legame è in vigore a una data bisogna
  tornare a [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti).

---

### Test

* `db/pgtap/catalogo/test-vw-articoli-componenti-note.sql` — su un padre e un componente
  costruiti dal test, la nota del legame compare nella vista con lo stile e la lingua giusti; una
  nota col tipo dell'articolo e il bersaglio di un legame è rifiutata.
* `db/pgtap/catalogo/test-note-catalogo-forma-v1.sql` — la vista ha le colonne di prima, nello
  stesso ordine.

---

### Note di migrazione

* 2026-01-14 — nasce.
* 2026-11-11 — legge la proiezione comune [catalogo.vw_note](/dbzero/catalogo/views/vw_note),
  con le stesse colonne; `nota_user_insert` e `nota_user_update` sono testo
  (brief-db-revisione-catalogo, giro 4).

---

{% include-markdown "signature-core.md" %}
