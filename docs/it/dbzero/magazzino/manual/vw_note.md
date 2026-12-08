## 📘 Documentazione Concettuale – Vista `magazzino.vw_note`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — la tabella madre delle note di magazzino, che la vista espone
> * [config.note_stili](/dbzero/config/tabelle/note_stili) — lo stile della nota
> * [config.lingue](/dbzero/config/tabelle/lingue) — la lingua della nota
>
> Approfondimento viste:
>
> * [catalogo.vw_note](/dbzero/catalogo/views/vw_note) — la sorella di catalogo, dove la forma comune è spiegata

---

### 🎯 Scopo Principale

La proiezione di una nota di magazzino: una riga per nota, di ogni partizione, con le colonne della
nota e la decodifica dello stile e della lingua. Ha le stesse colonne, nello stesso ordine, delle
viste delle note delle altre sedi: la forma comune è spiegata in
[catalogo.vw_note](/dbzero/catalogo/views/vw_note).

---

### Come si legge

La vista non filtra: ci sono le note che si stampano e quelle interne, e quali stampare lo dice
`nota_in_stampa`; a video una nota si vede sempre. Fino al 2026-12-08 i flag erano due,
`nota_visibile` e `nota_solo_stampa`. Si legge filtrando per `nota_target_tipo`, che è la chiave di partizione: il filtro
scende sulla madre e legge una sola partizione. Si legge e basta.

**Oggi nessuno scrive le note di magazzino.** L'applicazione ha solo la lettura della madre e
delle partizioni, e nessun verbo del database le scrive: la vista mostra le righe che ci sono,
e un verbo delle note di magazzino ancora non esiste.

**Chi vede che cosa.** La vista è `security_invoker` e `magazzino.note` è sotto RLS, con la
policy di perimetro: chi la interroga vede le note che la policy della madre gli concede.

---

### Test

* `db/pgtap/dbops/test-viste-note-gemelle-v1.sql` — una vista per sede, gemelle, `security_invoker`,
  letta dall'applicazione.

---

### Note di migrazione

* 2026-11-12 — nasce, con le sorelle delle altre sedi; prende il posto di `script.fn_get_note` e
  del suo involucro di questo schema, ritirati (brief-db-revisione-catalogo §20).

---

{% include-markdown "signature-core.md" %}
