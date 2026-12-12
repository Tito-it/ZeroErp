## 📘 Documentazione Concettuale – Funzione `magazzino.fn_prendi_lucchetti_registro`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro che i lucchetti serializzano
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva, che li chiede per la propria riga
> * [magazzino.fn_ricalcola_valore_giacenza](/dbzero/magazzino/funzioni/fn_ricalcola_valore_giacenza) — chi vuole il magazzino fermo

---

### 🎯 Scopo Principale

**Prende i lucchetti di chi scrive il registro di magazzino**, e li tiene fino alla fine della
transazione: chi scrive sulle stesse coppie (magazzino, articolo) o sugli stessi seriali si mette in
fila. È la sede unica delle chiavi e dell'ordine.

Riceve magazzini e articoli in parallelo, l'uno accanto all'altro, e i seriali. Un elemento vuoto non
chiede niente, e un documento senza righe non è un errore.

---

### Tre lucchetti, in un ordine solo

1. il **magazzino**, *condiviso*: chi scrive articoli diversi dello stesso magazzino non si aspetta;
2. la **coppia** magazzino e articolo, in esclusiva: giacenza, blocchi, media e valore stanno tutti
   dentro la coppia;
3. il **seriale**, in esclusiva e senza il magazzino: un pezzo è uno solo, e due magazzini non possono
   riceverlo insieme.

Dentro ogni gruppo si prendono nell'ordine della chiave, senza doppioni. ⭐ Due documenti con gli
stessi articoli in ordine opposto chiedono quindi i lucchetti nello stesso ordine: uno aspetta l'altro,
e nessuno dei due si blocca.

---

### ⚠️ Una volta sola, con tutte le righe

L'ordine vale se lo si chiede **insieme**. Chi registra un documento di molte righe chiama questa
funzione una volta, con tutte le righe, prima di scrivere la prima. Chi la chiamasse riga per riga
prenderebbe i lucchetti nell'ordine delle righe, e due documenti opposti si bloccherebbero a vicenda.

La primitiva la richiama per la riga che scrive: un lucchetto già preso dalla stessa transazione non
aspetta.

---

### Il magazzino in esclusiva

Con `p_magazzino_esclusivo` il magazzino si prende per intero e ogni scrittura su di esso aspetta,
anche per un articolo che non ha ancora movimenti. Serve a chi legge tutto il magazzino e ne scrive il
risultato, come il ricalcolo del valore.

---

### Chi la chiama

La primitiva, le registrazioni di inventario, rettifica e trasferimento, il posting della bolla e del
reso, lo storno e il ricalcolo. È riservata: l'applicazione non la esegue.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — magazzini e articoli in numero diverso.

---

### Test

* `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` — quali lucchetti restano presi dopo
  un'entrata, un seriale e un ricalcolo; i rifiuti; l'app che non la esegue.

Un test ha una sessione sola: guarda **quali** lucchetti si prendono, non chi aspetta chi.

---

### Note di migrazione

* 2026-12-10 — nasce con `brief-db-revisione-magazzino`: prima il lucchetto stava dentro la primitiva,
  e solo in uscita.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
