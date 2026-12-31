## 📘 Documentazione Concettuale – Tabella `shop.articoli_vendibili_categorie`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.articoli_vendibili](/dbzero/shop/tabelle/articoli_vendibili) — la scelta di vendita a cui la categoria è assegnata
> * [shop.categorie](/dbzero/shop/tabelle/categorie) — la categoria
>
> Approfondimento funzioni:
>
> * [shop.fn_vendibile_scrivi](/dbzero/shop/funzioni/fn_vendibile_scrivi) — scrive i legami insieme alla riga
> * [shop.trgfn_articoli_vendibili_categorie_guard_azienda](/dbzero/shop/funzioni/trgfn_articoli_vendibili_categorie_guard_azienda) — il guard che tiene insieme le aziende dei due capi
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le categorie nel catalogo del cliente

---

### 🎯 Scopo Principale

`shop.articoli_vendibili_categorie` assegna le **categorie** a una scelta di vendita: quante servono, così lo stesso
articolo compare in più categorie senza essere duplicato.

---

### ⭐ Il legame è con la scelta di vendita, non con l'articolo

Le categorie sono della riga di `shop.articoli_vendibili`, cioè dell'articolo **per quell'azienda**. È ciò che permette
a due aziende di mostrare lo stesso articolo in categorie diverse, e alla riga di un'azienda di portare le sue senza
ereditare quelle della riga comune.

---

### Le aziende dei due capi devono andare d'accordo

La scelta di vendita di un'azienda prende le categorie di quella azienda e quelle comuni. La scelta comune a tutte le
aziende prende solo categorie comuni: altrimenti un'azienda vedrebbe il proprio articolo in una categoria che non è
sua. Lo fa valere un guard sulla tabella, quindi vale per chiunque scriva.

---

### Un legame sbagliato si toglie e si riscrive

I due capi non cambiano dopo la nascita. I legami li scrive `shop.fn_vendibile_scrivi` insieme alla riga: l'insieme
chiesto sostituisce quello che c'era. Il legame segue la scelta di vendita e se ne va con lei; una categoria con dei
legami invece non si cancella.

La visibilità è quella del padre: l'operatore legge i legami delle scelte di vendita che vede.

---

### Codici errore

* `E_SHOP_CATEGORIA_ALTRA_AZIENDA` — la categoria è di un'altra azienda, o la scelta comune prende una categoria di
  un'azienda.
* `E_SHOP_CATEGORIA_NON_TROVATA` — una delle categorie chieste al verbo non c'è.
* `E_COLONNA_NON_MODIFICABILE` — il cambio di uno dei due capi.

---

### Test

* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (20, 23-24) — la scelta comune non prende la categoria di un'azienda; le categorie sono quelle della
  scelta che vince.
* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (8, 12) — le categorie della riga nell'ordine del negozio, e quante righe portano una categoria.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
