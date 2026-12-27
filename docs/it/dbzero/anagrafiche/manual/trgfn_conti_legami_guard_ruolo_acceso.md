## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_conti_legami_guard_ruolo_acceso`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il legame del ruolo col conto, su cui il guard è montato
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato) — l'acceso del ruolo, che il guard legge
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — i legami e le loro regole

---

### 🎯 Scopo Principale

Un conto si lega a un ruolo **acceso**: il fornitore, il vettore o il PSP spento non riceve un legame nuovo.

---

### Come decide

È montata `BEFORE INSERT` su `anagrafiche.soggetti_ruoli_conti_bancari`
(`trg_soggetti_ruoli_conti_bancari_a10_guard_ruolo_acceso_ins`). Conta solo la nascita: il ruolo di un legame non si
cambia (`E_CONTO_LEGAME_IMMUTABILE`). L'acceso lo legge da `anagrafiche.vw_soggetti_ruoli_stato`.

* ⭐ **Acceso, non «si sceglie per il nuovo».** Un'azienda ritirata incassa ancora, e il conto su cui incassa è una
  conseguenza di ciò che esiste, non un rapporto nuovo: il legame su un'azienda ritirata nasce.
* **Il verso opposto non c'è, per scelta.** Un ruolo spento dopo resta sui suoi legami, come il vettore resta sulla
  bolla che ha portato. Il legame non ha un suo `attivo`: un blocco dello spegnimento direbbe «figli presenti» per
  sempre, anche coi legami chiusi.
* Un ruolo che non esiste lo rifiuta la chiave esterna, col suo messaggio.

È `SECURITY DEFINER`: il fornitore e il reseller hanno una riga per azienda sotto row level security, e coi permessi di
chi scrive il ruolo acceso solo presso un'altra azienda sembrerebbe spento. I conti sono del ruolo, comuni a tutte le
aziende: basta che il ruolo sia acceso presso una.

---

### Codici errore

* `E_CONTO_LEGAME_RUOLO_SPENTO` (`CONFLITTO_STATO`) — il ruolo del legame è spento; campo `soggetto_ruolo_id`, la frase
  nomina il tipo di ruolo.

---

### Test

* `db/pgtap/anagrafiche/test-ruolo-acceso-v1.sql` — il legame su un vettore spento e su un ruolo vettore senza
  vettore è rifiutato; su un vettore acceso, un ruolo senza specializzazione e un'azienda ritirata nasce; il vettore
  col legame si spegne, e il legame resta modificabile.
* `db/pgtap/anagrafiche/test-fornitore-per-azienda-v1.sql` — il conto si lega al ruolo del fornitore acceso solo presso
  un'altra azienda.

---

{% include-markdown "signature-core.md" %}
