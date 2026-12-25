## 📘 Documentazione Concettuale – Funzione `script.fn_sessione_di_altra_veste`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) — la veste della sessione, da cui parte
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — il primo lettore: il bypass vale solo nel gestionale
> * [script.fn_operatore_nel_contesto](/dbzero/script/funzioni/fn_operatore_nel_contesto) — la premessa delle catene dei permessi, che la usa
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi scrive e chi legge i valori di sessione

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **la sessione sta lavorando in una veste diversa da quella che mi
aspetto?** Serve alle funzioni che valgono solo in una veste, tipicamente quella di operatore: il
bypass del super admin e i permessi del gestionale non devono accendersi quando la stessa persona è
entrata dal portale come cliente.

---

### Che cosa risponde

| La sessione | Risposta |
| --- | --- |
| è nella veste chiesta | no |
| è in un'altra veste | **sì** |
| non ha una veste (un job, un comando, un test) | no |

⭐ **Senza veste non è «un'altra veste».** Un processo che gira fuori da una richiesta non è entrato
da nessuna porta: per lui la domanda non scatta, e chi chiama prosegue col suo controllo sulla
persona. È il significato che serve ai permessi. Chi invece vuole «solo da una sessione di
operatore», e senza veste deve rifiutare, non usa questa funzione: confronta la veste con quella
attesa, come fa la coda dei lavori.

---

### Quando si ferma

* La veste chiesta non è indicata: la domanda non ha senso, ed è un errore di chi chiama.
* La sessione porta un valore che non è una veste: lo rifiuta la sede della veste, e non diventa
  «un'altra veste».

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la veste chiesta manca, o la sessione porta un valore che non è
  una veste.

---

### Test

`db/pgtap/script/test-sedi-veste-e-identita-di-sessione-v1.sql`: le tre risposte, la veste chiesta
mancante, il valore rotto in sessione.

---

### Note di migrazione

* 2026-12-24 — nasce dal confronto «veste valorizzata e diversa da OPERATORE» scritto a mano nel
  controllo del super admin e nelle tre catene dei permessi (`20261224-24`).

---

{% include-markdown "signature-core.md" %}
