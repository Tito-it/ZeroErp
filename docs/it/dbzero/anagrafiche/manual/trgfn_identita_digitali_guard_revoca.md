## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_identita_digitali_guard_revoca`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la tabella su cui scatta
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca_dal_verbo) — la strada del segno, in fase a05
> * [anagrafiche.fn_revoca_veste](/dbzero/anagrafiche/funzioni/fn_revoca_veste) — chi scrive il segno
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — chi lo toglie, con la stessa quaterna
> * [anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) — il link che il guard ferma
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_identita_digitali_guard_revoca` è il guard per cui, sulla quaterna di una veste revocata
(credenziale, ruolo d'impresa, tipo, azienda), non c'è una veste accesa: né la revocata, né un'altra al suo posto.

---

### Che cosa guarda

Scatta prima di ogni inserimento e modifica della veste, e parla solo quando, dopo la scrittura, la riga è accesa su una
quaterna su cui prima non lo era: una veste che nasce accesa, una che si accende, una accesa che cambia quaterna. Allora rifiuta se la riga
stessa porta il segno, o se un'altra riga della stessa quaterna lo porta. Le scritture che lasciano la veste spenta,
o accesa sulla stessa quaterna, non le guarda: una veste spenta può nascere sulla quaterna revocata, ma non si
accende.

Vale per chiunque scriva, anche per il proprietario e per i verbi: il nuovo invito toglie il segno prima, e il link
dopo trova la quaterna libera. È un guard sul **valore** e sta in fase a10. Che il segno stesso si scriva solo dai
verbi lo dice prima, in fase a05, il guard della strada: chi tocca il segno da fuori riceve quel rifiuto, non
questo.

---

### Codici errore

* `E_VESTE_REVOCATA` — una veste accesa sulla quaterna di una veste revocata; il contesto nomina la veste revocata.

---

### Test

* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` (2, 14, 15) — il guard montato su inserimento e modifica; una
  riga nuova accesa sulla stessa quaterna rifiutata, una spenta che nasce ma non si accende.
* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` (19) — la veste revocata non si accende
  nemmeno dalla fixture del proprietario.
* `db/pgtap/config/test-token-sede-unica-v1.sql` (18) — il link di una veste revocata: `E_VESTE_REVOCATA`, e il token
  resta da usare.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
