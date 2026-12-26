## ⚙️ Documentazione Concettuale – Trigger `vendite.trgfn_fatture_righe_importo`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la tabella
> * [script.fn_arrotonda_importo](/dbzero/script/funzioni/fn_arrotonda_importo) · [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'arrotondamento e l'imponibile pieno
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — l'arrotondamento configurabile, sul solo totale a pagare

---

### 🎯 Scopo Principale

Garantire che **l'importo di una riga di fattura esista sempre e sia coerente**
con quantità, prezzo e sconto della riga stessa.

Armato come `BEFORE INSERT OR UPDATE FOR EACH ROW`, fase `a20`:

```
imponibile_riga = script.fn_arrotonda_importo(
      script.fn_imponibile_riga(qta, prezzo_unitario, sconto_percentuale),
      2, 'HALF_UP')
```

### ⭐ Sempre ai centesimi

Né i parametri dell'azienda né le regole dell'articolo cambiano i decimali di una riga. L'arrotondamento
configurabile vale solo sul **totale a pagare**, dove lo scarto si riporta sulla fattura successiva: su una
riga i centesimi tolti uscirebbero dall'imponibile, e nessun riporto li vedrebbe.

La riga non legge la configurazione, quindi non rifiuta una fattura senza utility: la ferma il ricalcolo dei
totali (`E_CONFIG_MANCANTE`).

---

### Il difetto che chiude

La colonna `imponibile_riga` esisteva dal principio, ma **nessuno la scriveva**:
né `fn_generate_fatture_righe`, né il repository Python, né un trigger. Sette
righe su sette a `NULL`, che `fn_ricalcola_riepilogo_iva_fattura` trasformava in
zero con un `COALESCE`, fino a produrre fatture con **totale 0,00 €** — il 100%
di quelle emesse dal sistema.

La regola era persino già scritta nel manuale della tabella, ma classificata come
voce *«opzionale»* di roadmap: mai implementata, mentre il backend la dava per
fatta.

---

### Perché un trigger e non una colonna generata

La prima soluzione applicata fu una `GENERATED ALWAYS AS … STORED`, che è il
presidio più forte in assoluto — lo calcola il motore, nessuno può scriverla
diversa. È stata **revocata** perché una colonna generata può
usare **solo dati della propria riga**, e allora i decimali si leggevano dalle regole dell'articolo. Dal
26-12-2026 i decimali sono fissi e quel vincolo non c'è più; il trigger resta, perché fa lo stesso lavoro. Si perde la
garanzia del motore, ma poco: un `BEFORE INSERT OR UPDATE` scatta comunque per
**ogni** scrittore, funzione DB o Python che sia. La differenza è teorica — un
trigger si può disabilitare, il motore no — non pratica.

---

### ⚠️ Cosa si è perso, e come è compensato

Con la colonna generata un valore di `imponibile_riga` passato dall'esterno
faceva **fallire** la scrittura. Con il trigger viene **sovrascritto in
silenzio**: il risultato finale è lo stesso — il valore esterno non sopravvive
mai — ma la segnalazione sparisce.

La compensazione è un test dedicato in
`db/pgtap/vendite/test-fatture-righe-importo-e-kit-v1.sql` (caso 7), che verifica
proprio che un valore imposto non sopravviva. È ciò che tiene oneste le fixture,
che fino al 2026-07-28 iniettavano l'importo a mano — ed è il motivo per cui il
difetto è sopravvissuto a una suite verde.

---

### Cosa NON fa

**Non tocca `qta`.** La quantità arriva già pronta da chi scrive la riga, e con
l'aggregazione è la somma **esatta** delle attività che la compongono.
`arrotondamento_quantita_dec` si applica alla quantità della **singola attività**,
a monte, mai all'aggregato: arrotondare la somma perderebbe precisione dove
nessuno la cerca.

---

### Ordine

Ordine dei trigger `BEFORE` sulla tabella:

```
a10  guard_congelamento   → può respingere l'operazione
a20  importo              → calcola l'imponibile          ← questo
---  audit / tx_id / guard_normalize
z90  storico
```

Un'operazione respinta dal guard non arriva mai al calcolo.

---

### Note di migrazione

* 2026-12-26 — l'importo è sempre ai centesimi. Dal 21-10-2026 i decimali venivano dalla regola dell'articolo o,
  senza, dai parametri dell'azienda per l'utility: con un'azienda a 0 decimali 1000,33 diventava 1000.
* 2026-09-28 — l'imponibile pieno viene da `script.fn_imponibile_riga`.
