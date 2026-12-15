## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_righe_guard_movimento`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — dove è montato
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — la bandiera `ha_movimento`
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento che la riga deve avere
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — il nucleo che scrive prima i movimenti e poi gli stati
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — dopo l'ingresso, la riga è ferma
> * [pagamenti.trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile) — dopo l'ingresso, il movimento è fermo
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Registrare è irreversibile, e dichiara la propria portata»

---

### 🎯 Scopo Principale

Una riga contabile entra in uno stato che sta nel registro dei movimenti (`ha_movimento` sul
catalogo: `POSTATA`, `DA_ATTRIBUIRE`) solo se il suo movimento c'è ed è coerente con lei. Senza,
lo stato direbbe a parole che il denaro è registrato.

---

### ⭐ Lo stato lo dice, il guard lo verifica

Prima la regola «la riga postata ha il suo movimento» era una promessa di chi scriveva lo stato:
una riga portata a `POSTATA` da un'altra strada stava nel registro solo a parole. Il guard la fa
diventare una regola della tabella. Quando una riga attiva entra in uno stato con movimento
(nascita, cambio di stato, riattivazione), in
[vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) ci dev'essere **un solo**
movimento attivo della riga, con lo stesso importo, la stessa fattura, lo stesso cliente e la
stessa distinta. Fattura e cliente possono mancare tutti e due: è il denaro da attribuire.

---

### ⛔ Nessuna riga nasce in uno stato con movimento

Il movimento punta alla riga, e una riga che non è ancora nata non ha id: la nascita in uno di
quegli stati è sempre rifiutata. Per questo il nucleo della registrazione scrive **prima** i
movimenti e **poi** lo stato delle righe, in due istruzioni.

---

### Si giudica l'ingresso, non la permanenza

Il guard guarda il momento in cui la riga entra nello stato. Dopo, la tengono ferma altri due
guard: la distinta registrata ferma la riga
([trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale)),
e il movimento non cambia
([trgfn_vendite_movimenti_guard_immutabile](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_guard_immutabile)).

Scatta prima dell'inserimento e prima dell'aggiornamento dello stato o di `attivo`, in fase
`a10`, dopo i lucchetti e il guard d'uscita della distinta.

---

### Codici errore

* `E_RIGA_CONTABILE_SENZA_MOVIMENTO` — la riga entra (o nasce) in uno stato con movimento senza
  un solo movimento attivo coerente con lei. Tecnico: nessun gesto dell'operatore ci arriva,
  solo un verbo che scrive lo stato prima del movimento, o senza.

---

### Test

* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — una riga che entra in `POSTATA` senza
  movimento e una riga che nasce `POSTATA` sono rifiutate; la registrazione scrive un movimento
  per la abbinata e uno per la sospesa.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b, insieme allo stato `DA_ATTRIBUIRE` e
  alla bandiera `ha_movimento` del catalogo.

---

{% include-markdown "signature-core.md" %}
