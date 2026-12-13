## 📘 Documentazione Concettuale – Funzione `script.fn_magazzino_documenti_aperti`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) e [vendite.resi](/dbzero/vendite/tabelle/resi) — i documenti di vendita che muovono merce
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari), [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche), [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — i documenti interni
>
> Approfondimento funzioni:
>
> * [script.fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile) — il ritiro la legge
> * [magazzino.trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni) — il cambio di `usa_ubicazioni` legge la merce in viaggio e il trasferimento aperto fra due scaffali (che compare due volte, in partenza e in arrivo)

---

### 🎯 Scopo Principale

**Elenca i documenti che possono ancora far entrare o uscire merce da un magazzino.** Con
un'ubicazione, solo quelli che la nominano.

«Aperto» non vuol dire «in bozza»: vuol dire che **un passaggio di stato ancora possibile muove
merce**.

| Documento | È aperto finché |
| --- | --- |
| bolla, per il magazzino di **partenza** | si può emettere, o annullare dopo l'emissione: l'annullo rimette la merce al suo posto |
| bolla di trasferimento, per il magazzino d'**arrivo** | non è consegnata o annullata |
| reso | si può confermare |
| inventario, rettifica, trasferimento interno | non è registrato o annullato |

Quali passaggi sono possibili lo dicono le matrici degli stati: un passaggio aggiunto lì conta qui
senza toccare la funzione. Per la bolla in **arrivo** conta invece a che punto è: finché il suo stato
viene prima di «consegnato», la merce deve ancora entrare.

⚠️ Un **reso confermato** non conta, anche se si può sempre annullare: contandolo, un magazzino che ha
ricevuto un reso non si ritirerebbe mai. Se lo si annulla dopo il ritiro, il movimento è rifiutato.

---

### Che cosa ritorna

Una riga per documento: la famiglia, l'id, il **lato** (`PARTENZA`, `ARRIVO`, `INTERNO`), l'etichetta
con cui nominarlo in una frase e `merce_in_viaggio`, vero per la bolla di trasferimento partita e non
ancora arrivata.

Vede i documenti che vede chi la chiama. Sta in `script` e non in `magazzino` perché legge i documenti
di vendita, e il registro non conosce chi lo usa.

---

### Test

`db/pgtap/magazzino/test-ritiro-magazzini-ubicazioni-v1.sql`.

---

### Note di migrazione

* 2026-12-10 — nasce con il ritiro di magazzini e ubicazioni (`brief-db-revisione-magazzino`).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
