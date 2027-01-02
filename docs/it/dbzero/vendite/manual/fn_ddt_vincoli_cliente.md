## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_vincoli_cliente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla e il suo cliente
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ddt_guard_cliente_sorgente](/dbzero/vendite/funzioni/trgfn_ddt_guard_cliente_sorgente) — il guard che rifiuta il cambio
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — spegne il campo nel form
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — cliente e destinatario si scelgono in bozza

---

### 🎯 Scopo Principale

Dice da dove viene il cliente di una bolla, cioè che cosa gli impedisce di cambiare: una riga per ogni vincolo, nessuna se il cliente è libero.

---

### I due vincoli

| Vincolo | Quando | Che cosa porta |
| --- | --- | --- |
| `SORGENTE` | la bolla nasce da un ordine o da un reso | il cliente di quel documento, anche se è vuoto, e il suo nome |
| `FULFILLMENT` | la bolla evade già righe d'ordine | il nome del primo ordine evaso |

Un ordine o un reso dichiarato e **non trovato** dà lo stesso il vincolo, senza il nome: può non esistere, o non essere visibile. Chi legge deve fermarsi, non passare oltre.

Una bolla che nasce da un documento di un altro tipo non ha vincoli di sorgente.

---

### ⭐ Una regola, due lettori

Il guard la usa per rifiutare il cambio, il form per spegnere il campo. Scritta in due posti, il campo sarebbe spento dove il cambio è ammesso, o acceso dove viene rifiutato.

Gira con i permessi di chi scrive, come il guard.

---

### Test

* `db/pgtap/vendite/test-testata-dopo-emissione-rdb-v1.sql` — il campo del cliente spento dove il guard rifiuta.

---

### Note di migrazione

* 2026-10-11 — nasce: prima il form spegneva il cliente su ogni bolla, anche senza un documento d'origine (brief-db-testata-dopo-emissione).

---

{% include-markdown "signature-core.md" %}
