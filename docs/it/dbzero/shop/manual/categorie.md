## 📘 Documentazione Concettuale – Tabella `shop.categorie`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.articoli_vendibili_categorie](/dbzero/shop/tabelle/articoli_vendibili_categorie) — il legame fra una categoria e una scelta di vendita
> * [shop.articoli_vendibili](/dbzero/shop/tabelle/articoli_vendibili) — che cosa è in vendita, per azienda
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda della categoria
>
> Approfondimento viste:
>
> * [shop.vw_categorie_lista](/dbzero/shop/views/vw_categorie_lista) — la lista dell'operatore
>
> Approfondimento funzioni:
>
> * [shop.fn_categoria_scrivi](/dbzero/shop/funzioni/fn_categoria_scrivi) — l'unico verbo che la scrive
> * [shop.fn_categorie](/dbzero/shop/funzioni/fn_categorie) — le categorie che il cliente vede
> * [shop.trgfn_articoli_vendibili_categorie_guard_azienda](/dbzero/shop/funzioni/trgfn_articoli_vendibili_categorie_guard_azienda) — una scelta di vendita prende solo categorie sue o comuni
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le categorie nel percorso del cliente e dell'operatore

---

### 🎯 Scopo Principale

`shop.categorie` è l'elenco delle **categorie del negozio**: le voci che il cliente tocca per restringere il catalogo.

È un elenco a un solo livello, fatto per chi compra. Non coincide col gruppo né con la tipologia dell'articolo, che
servono all'azienda e decidono anche l'IVA: una categoria si può riordinare, rinominare o spegnere senza toccare
niente di fiscale.

---

### La categoria senza azienda è di tutte

L'azienda è facoltativa. Una categoria con l'azienda è solo sua; una categoria senza azienda è **comune** a tutte, e la
scrive il solo super admin. Ogni azienda può avere le sue accanto a quelle comuni.

L'azienda fa parte dell'identità della riga: il codice è unico dentro un'azienda, ed è unico fra le categorie comuni.
Lo stesso codice può quindi esistere una volta come comune e una volta per ogni azienda. L'azienda di una categoria non
cambia dopo la nascita.

---

### ⛔ Una categoria non si cancella: si spegne

Una categoria spenta non si mostra al cliente e non prende articoli nuovi. I legami che aveva restano, così riaccenderla
la riporta com'era. Una categoria con dei legami non si può cancellare: lo impedisce la chiave esterna.

---

### Chi la scrive e chi la legge

La scrive solo `shop.fn_categoria_scrivi`. L'applicazione ha la tabella in sola lettura, e la row level security la mostra
alla sola veste `OPERATORE`: le categorie delle aziende del suo perimetro, più quelle comuni.

Il cliente non legge la tabella. Le categorie gli arrivano da `shop.fn_categorie`, che rende solo quelle accese con almeno
un articolo che lui vede.

---

### Codici errore

* `E_SHOP_CATEGORIA_NON_TROVATA` — la categoria da modificare non c'è, o è di un'azienda che l'operatore non gestisce.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — una categoria comune scritta da chi non è super admin.
* `E_SCOPE_EMITTENTE` — una categoria per un'azienda fuori dal perimetro dell'operatore.
* `E_COLONNA_NON_MODIFICABILE` — il cambio dell'azienda dopo la nascita.

---

### Test

* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (17-20, 23-24) — la categoria comune riservata al super admin, le categorie della scelta che vince, il
  catalogo filtrato per categoria.
* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (12-14) — la lista dell'operatore: la categoria dell'azienda, quella comune, quella spenta, e chi le vede.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
