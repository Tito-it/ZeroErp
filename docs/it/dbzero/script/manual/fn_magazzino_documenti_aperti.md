## 📘 Documentazione Concettuale – Funzione `script.fn_magazzino_documenti_aperti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, in partenza e in arrivo
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso, in arrivo
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — l'inventario
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) — la rettifica
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — il trasferimento interno
>
> Approfondimento funzioni:
>
> * [script.fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile) — il ritiro del magazzino e dell'ubicazione la legge
> * [magazzino.trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni) — il cambio di `usa_ubicazioni` legge la merce in viaggio e il trasferimento aperto fra due scaffali
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — il ritiro di magazzini e ubicazioni

---

### 🎯 Scopo Principale

Elenca i documenti che possono ancora far entrare o uscire merce da un magazzino; con un'ubicazione, solo quelli che
la nominano.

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
ancora arrivata. Un trasferimento interno fra due scaffali dello stesso magazzino compare due volte, in
partenza e in arrivo.

Sta in `script` e non in `magazzino` perché legge i documenti di vendita, e il registro non conosce chi
lo usa.

---

### Vede i documenti con i diritti di chi la chiama

Non è `SECURITY DEFINER`: legge bolle, resi e documenti interni con i diritti e sotto la sicurezza di
riga di chi la chiama. Chiamata da un verbo che gira da proprietario vede tutti i documenti;
chiamata dall'applicazione, o da un guard che gira coi diritti dell'applicazione, vede solo quelli
che l'operatore vede. Oggi la leggono la check del ritiro del magazzino e il guard del cambio di
`usa_ubicazioni`, che girano anch'essi coi diritti di chi li chiama.

---

### Test

* `test-ritiro-magazzini-ubicazioni-v1.sql` — il ritiro del magazzino e dell'ubicazione coi documenti aperti, e il cambio di `usa_ubicazioni`.

---

### Note di migrazione

* 2026-12-10 — nasce con il ritiro di magazzini e ubicazioni.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
