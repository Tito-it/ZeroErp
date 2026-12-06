## 📘 Documentazione Concettuale – Vista `magazzino.vw_disponibilita`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — i blocchi; il loro dettaglio sono le righe aperte
>
> Approfondimento viste:
>
> * [magazzino.vw_giacenza](/dbzero/magazzino/views/vw_giacenza) — il registro sommato
> * [magazzino.vw_disponibilita_articolo](/dbzero/magazzino/views/vw_disponibilita_articolo) — la stessa cosa per articolo, sommata sui magazzini
>
> Approfondimento funzioni:
>
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — la stessa formula, usata per rifiutare un'uscita
> * [magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco) — apre un blocco manuale
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — lo libera

---

### 🎯 Scopo Principale

**Il numero su cui si decide**: quanto c'è, quanto è promesso, quanto se ne può ancora usare,
per articolo e magazzino.

Il nome «situazione merce» in vendite è preso e risponde a un'altra domanda (quanto è uscito,
tornato, fatturato di un ordine): qui è la **disponibilità**.

---

### La formula sta nelle colonne

* `giacenza` — la somma del registro, da [vw_giacenza](/dbzero/magazzino/views/vw_giacenza);
* `bloccata` — la somma **con il segno** dei blocchi aperti in uscita: è un numero negativo;
* `disponibile` — la giacenza **sommata** alla quota bloccata, mai «meno»: i blocchi
  arrivano già con il loro verso;
* `n_blocchi` — quanti blocchi aperti concorrono.

---

### ⚠️ Un atteso in entrata non è un blocco

La merce in arrivo non entra nella quota bloccata: farebbe uscire merce promessa da un arrivo
non ancora avvenuto. Le colonne «impegnata», «potenziale», «in arrivo» **non ci sono** di
proposito: entreranno con la vista che le sa riempire (il satellite del ciclo acquisti), e il
nome della vista non cambierà. Una colonna vuota che il nome promette è un campo vuoto che il
template afferma.

---

### ⭐ Un blocco senza movimenti compare lo stesso

Un articolo con un blocco e **senza movimenti** compare, con giacenza zero e disponibile
negativo: la vista unisce registro e blocchi tenendo le righe di entrambi, non legge il solo
registro.

---

### La formula dei blocchi del controllo di uscita, non il controllo intero

[fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) usa la
stessa formula per il suo secondo motivo (la merce bloccata), ma il controllo è più largo della
vista:

* la vista conta **tutti** i blocchi aperti; il controllo esclude quelli della stessa provenienza
  di chi chiede;
* il controllo guarda anche il **fisico** alla grana più fine dell'uscita: il lotto o il seriale,
  se l'uscita li nomina, e non solo l'articolo;
* il controllo **esonera** le rettifiche dai blocchi (il fatto vince sulla promessa), e la
  primitiva non lo chiama affatto per una causale che ammette lo stock negativo.

Il numero della vista è quindi la disponibilità per articolo e magazzino vista da fuori, non la
risposta che una data uscita riceverà.

---

### ⚠️ Che cosa oggi non copre

* **I blocchi contano anche per il loro beneficiario, e non si consumano.** Un blocco manuale
  aperto per un soggetto toglie disponibilità anche alla bolla verso quel soggetto, e dopo l'uscita
  resta aperto e continua a contare qui. È deciso che il blocco non fermi l'uscita verso il suo
  soggetto e che quell'uscita lo consumi.

---

### Legge con gli occhi di chi interroga

La vista è `security_invoker`: la row level security del registro e degli attesi (attraverso
il magazzino) passa attraverso, e un operatore vede i magazzini del proprio emittente.
Meccanismo comune: [Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls).

---

### Test

* `db/pgtap/magazzino/test-vw-disponibilita-v1.sql` — la formula in colonne, un blocco
  liberato che non conta più, l'articolo bloccato senza movimenti, l'assenza delle colonne
  «impegnata» e «in arrivo», la postura `security_invoker`.

---

### Note di migrazione

* 2026-09-18 — nasce con il Lotto 2 (`brief-db-magazzino-lotto-2-motore`).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
