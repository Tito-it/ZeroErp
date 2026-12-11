## 📘 Documentazione Concettuale – Funzione `magazzino.fn_consuma_blocchi`

> **Ultimo aggiornamento**: 11 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — i blocchi che chiude
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — l'uscita che li consuma
>
> Approfondimento funzioni:
>
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — chi la chiama, dopo ogni uscita della bolla
> * [magazzino.fn_riapri_blocchi_consumati](/dbzero/magazzino/funzioni/fn_riapri_blocchi_consumati) — il contrario
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — l'altro modo di chiudere un blocco

---

### 🎯 Scopo Principale

**Chiude i blocchi manuali del beneficiario di un'uscita appena scritta**: la merce riservata a Rossi è
uscita verso Rossi, e la riserva ha fatto il suo lavoro. Ritorna la quantità consumata.

---

### Quali blocchi, e in che ordine

I blocchi **aperti** dello stesso articolo e dello stesso magazzino, intestati allo stesso soggetto
nello **stesso ruolo**, dal più vecchio, finché la quantità uscita non è finita. Un'uscita più grande
dei blocchi li consuma tutti, e il resto esce dal libero.

Non tocca mai un blocco con la sola nota, che non è di nessuno, né un'attesa con documento. Senza
beneficiario non fa niente: è il caso della bolla di trasferimento, che sposta la merce e non la
consegna.

---

### ⭐ Il blocco si chiude, il residuo è un blocco nuovo

Ogni blocco toccato passa a `CHIUSA` e porta scritto **quale** movimento l'ha consumato e **quanto** ne
ha preso. Se ne resta, nasce un blocco nuovo per la differenza, con lo stesso beneficiario e la stessa
nota; `meta` ricorda da quale viene. Ridurre la quantità del blocco aperto avrebbe perso quanto era
stato promesso all'inizio.

---

### ⚠️ Dopo la primitiva, nella stessa transazione

Vuole il movimento già scritto: la coppia è allora sotto il lucchetto della primitiva. I blocchi si
leggono con il lucchetto di riga, così una liberazione a mano dello stesso blocco aspetta, e lo trova
chiuso.

Accetta solo un'**uscita** che non sia uno storno. È riservata: l'applicazione non la esegue.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — tecnico: il movimento manca, oppure il movimento o il beneficiario non
  è un identificativo maggiore di zero;
* `E_MAG_USCITA_NON_VALIDA` — tecnico: il movimento indicato non esiste, è un'entrata o è uno storno.

---

### Test

* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il consumo parziale col residuo, due blocchi
  dal più vecchio, l'altro ruolo, la bolla di trasferimento;
* `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` — lo storno e il movimento inesistente
  rifiutati, il beneficiario assente.

---

### Note di migrazione

* 2026-12-10 — nasce con `brief-db-revisione-magazzino`.
* 2026-12-11 — il movimento che non è un'uscita ha il suo codice, `E_MAG_USCITA_NON_VALIDA`.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
