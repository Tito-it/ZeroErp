## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_ruoli_accesi](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_ruoli_accesi) — chi la chiama
> * [script.fn_ruolo_visibile_a_chi_agisce](/dbzero/script/funzioni/fn_ruolo_visibile_a_chi_agisce) — la domanda per gli altri ruoli
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Lo spegnimento del soggetto»

---

### 🎯 Scopo Principale

Il fornitore e il reseller hanno una riga per azienda sullo stesso ruolo. La funzione dice se chi agisce ne vede una
accesa, e quindi se una frase può nominare quel ruolo. Senza una veste in sessione, cioè in un processo o in una
manutenzione, risponde sì.

---

### In che cosa è diversa da `fn_ruolo_visibile_a_chi_agisce`

`script.fn_ruolo_visibile_a_chi_agisce` dice chi vede contatti, indirizzi e conti del ruolo: per il fornitore e il
reseller li vedono tutti, perché sono comuni alle aziende. Qui la domanda è sul rapporto con un'azienda, che un'altra
azienda non deve leggere. Per un ruolo di altro tipo, con una veste, risponde no: non è la sua domanda.

⚠️ Non è un permesso di lettura: quello lo danno le policy.

---

### Test

* `db/pgtap/anagrafiche/test-fornitore-per-azienda-v1.sql` — il fornitore della propria azienda, quello di un'altra,
  nessuna veste.
* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` — il reseller, attraverso lo spegnimento del soggetto.


---

{% include-markdown "signature-core.md" %}
