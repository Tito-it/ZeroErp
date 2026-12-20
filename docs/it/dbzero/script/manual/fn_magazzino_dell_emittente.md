## 📘 Documentazione Concettuale – Funzione `script.fn_magazzino_dell_emittente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — il magazzino e l'azienda a cui appartiene
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, che nomina il magazzino di partenza e di arrivo
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso, che nomina il magazzino di rientro
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ddt_guard_magazzino](/dbzero/vendite/funzioni/trgfn_ddt_guard_magazzino) — il guard della bolla che la chiama
> * [vendite.trgfn_resi_guard_magazzino](/dbzero/vendite/funzioni/trgfn_resi_guard_magazzino) — il guard del reso che la chiama
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — il magazzino è di un'azienda, fin dalla nascita

---

### 🎯 Scopo Principale

Dice se un magazzino appartiene a un emittente fiscale: è la sede unica della regola per cui un documento che nomina un
magazzino non attraversa due aziende.

---

### La risposta

* **Vero** solo se il magazzino si vede ed è dell'emittente passato.
* **Falso** se il magazzino è di un altro emittente, oppure non esiste, oppure chi chiama non lo vede.
* **Vuota** (NULL) se il magazzino non è indicato: non c'è niente da giudicare, e la scelta è del chiamante, che di
  solito salta il controllo.

La funzione non scrive e non solleva: il rifiuto, con il suo codice, lo dà il chiamante.

---

### ⭐ Gira come chi la chiama, di proposito

La funzione legge il magazzino sotto la row security di chi chiama. Un magazzino di un'altra azienda non si vede, e
quindi risponde come uno inesistente: il chiamante dice la stessa frase nei due casi, e il rifiuto non rivela che cosa
c'è fuori dal perimetro. Se girasse da proprietario, il rifiuto distinguerebbe «non esiste» da «è di un altro», e
direbbe una cosa in più.

---

### Chi la usa

* il guard della bolla, sul magazzino di partenza e su quello di arrivo, che rifiuta con `E_DDT_MAGAZZINO_INCOERENTE`;
* il guard del reso, sul magazzino di rientro, che rifiuta con `E_RESO_MAGAZZINO_INCOERENTE`.

Un documento nuovo che nomina un magazzino legge la regola da qui, invece di ricopiarla.

---

### Test

* `db/pgtap/vendite/test-ddt-da-ordine-emittente-prima-dei-lettori-v1.sql` — la bolla con un magazzino di un'altra
  azienda (caso 11).

---

{% include-markdown "signature-core.md" %}
