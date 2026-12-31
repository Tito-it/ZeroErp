## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_email_azienda`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — dove sta l'indirizzo
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — `rispondi_a`, che lo riceve
>
> Approfondimento funzioni:
>
> * [script.fn_contatto_predefinito_con_email](/dbzero/script/funzioni/fn_contatto_predefinito_con_email) — la regola del predefinito con l'email
> * [anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email) — senza, il negozio non si apre
> * [anagrafiche.trgfn_contatti_guard_email_azienda_negozio](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_email_azienda_negozio) — a negozio aperto non si toglie
> * [config.fn_email_bozza_crea](/dbzero/config/funzioni/fn_email_bozza_crea) — la scrive sulla mail d'azienda
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — «L'email dell'azienda»
> * [Gestione Mail](/guide/gestione-mail) — la mail d'azienda e l'indirizzo a cui si risponde

---

### 🎯 Scopo Principale

Dato il ruolo di emittente fiscale di un'azienda, rende il suo **indirizzo di posta**: l'email del contatto
predefinito del ruolo di emittente e, se quello non ne ha una, del contatto predefinito del soggetto.

---

### Che cosa risponde

* l'indirizzo, se un predefinito dell'azienda ha un'email;
* niente, se nessun predefinito ne ha una, e se il ruolo non è di un'azienda.

L'azienda non ha un indirizzo scritto da un'altra parte: è quello dei suoi contatti, lo stesso che un operatore vede
e corregge sulla scheda del soggetto.

---

### ⭐ Risponde a tutti allo stesso modo

Un operatore che lavora in una sola azienda non vede i contatti dell'azienda stessa. La funzione attraversa il
perimetro (`SECURITY DEFINER`) perché la risposta non dipenda da chi chiede: altrimenti il negozio si aprirebbe o no
secondo chi preme il tasto. Rende il solo indirizzo, non il contatto.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il ruolo manca o non è positivo.

---

### Test

* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (6-10) — l'indirizzo dal soggetto e dal ruolo, per chi non vede i contatti; il ruolo che non è di
  un'azienda; il ruolo che manca.

---

{% include-markdown "signature-core.md" %}
