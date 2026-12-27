## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_guard_montaggi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard della provenienza
> * [script.fn_sorgente_guard_argomenti](/dbzero/script/funzioni/fn_sorgente_guard_argomenti) — la lettura degli argomenti
> * [script.trgfn_sorgente_in_uscita](/dbzero/script/funzioni/trgfn_sorgente_in_uscita) — il lato opposto: che cosa succede quando l'origine si cancella
> * [dbops.fn_sorgenti_orfane_perimetro](/dbzero/dbops/funzioni/fn_sorgenti_orfane_perimetro) — il perimetro del controllo sulle provenienze orfane
>
> Guide:
>
> * [Sorgente polimorfa — da quale documento nasce una riga](/guide/sorgente-polimorfa) — la provenienza e il suo guard

---

### 🎯 Scopo Principale

Elenca le tabelle che montano il guard della provenienza, con ciò che ciascuna ha dichiarato.

---

### ⭐ Il montaggio è il registro

Non c'è una tabella di configurazione da tenere allineata. Una tabella che cita documenti monta il guard, e da quel momento
è in questo elenco. Lo leggono:

* chi cancella un documento, per sapere in quali tabelle cercare chi lo cita;
* il controllo delle provenienze orfane, per sapere dove guardare.

Una tabella che citasse documenti senza montare il guard resterebbe fuori da tutti e due.

---

### Che cosa dice di ogni tabella

Il livello minimo richiesto, l'azione alla cancellazione, se gli argomenti sono validi, e se la tabella ha le colonne per
la riga e per il dettaglio. C'è una riga per tabella.

Delle tabelle temporanee compaiono solo quelle della propria sessione: le usano i test, e quelle degli altri non si
potrebbero leggere.

---

### Test

* `db/pgtap/dbops/test-sorgenti-struttura-v1.sql` — la struttura delle tabelle che citano una sorgente.
* I test `test-sorgente-*` di `vendite`, `magazzino`, `pratiche` e `documenti` — i montaggi, dominio per dominio.

---

{% include-markdown "signature-core.md" %}
