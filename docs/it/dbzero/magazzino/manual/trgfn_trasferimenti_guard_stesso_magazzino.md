## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_trasferimenti_guard_stesso_magazzino`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — dove è montato
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — `usa_ubicazioni`, ciò che legge
>
> Funzioni correlate:
>
> * [magazzino.trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni) — la stessa regola, dalla parte dell'anagrafica
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — perché il documento non si registrerebbe
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — classi e campi dei codici

---

### 🎯 Scopo Principale

**Un trasferimento da un magazzino a sé stesso nasce solo dove ci sono scaffali.** Partenza e
arrivo uguali sono ammessi: è lo spostamento fra due ubicazioni dello stesso magazzino. Ma se quel
magazzino non usa le ubicazioni, il trasferimento non potrebbe spostare niente, e il guard lo
rifiuta alla nascita.

---

### Perché alla nascita

Una riga di un magazzino senza ubicazioni non può indicarne, e la registrazione di uno spostamento
nello stesso magazzino le chiede tutte e due. Un documento così non si registrerebbe mai, qualunque
riga si scriva, e l'operatore lo scoprirebbe solo dopo averle scritte. I due magazzini di un
trasferimento non cambiano dopo la nascita: una testata sbagliata alla nascita non diventa mai
giusta, quindi la si rifiuta subito.

---

### È un dato errato, e il form lo sa

Classe `DATO_ERRATO`, campo `magazzino_id_to`: l'arrivo è il lato che l'operatore sceglie per
ultimo, e il frontend accende quel campo. La frase nomina il magazzino.

---

### Il cambio delle ubicazioni nello stesso momento

Quando partenza e arrivo coincidono, il guard tiene ferma la riga del magazzino finché la sua
transazione non finisce. Chi spegne le ubicazioni di quel magazzino aspetta, e poi vede il
trasferimento appena nato: il suo guard lo rifiuta. Se invece le ubicazioni si spengono prima, è
il trasferimento ad aspettare, e poi non nasce.

Il guard legge il magazzino con i diritti del proprietario: la decisione non dipende da che cosa
vede chi scrive. Un magazzino che non esiste lo dice prima il controllo dei padri.

---

### Codici errore

* `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` — partenza e arrivo sono lo stesso
  magazzino, e il magazzino non usa le ubicazioni.

---

### Test

* `db/pgtap/magazzino/test-trasferimento-stesso-magazzino-v1.sql` — la nascita, il cambio delle
  ubicazioni, il montaggio.

---

### Note di migrazione

* 2026-12-12 — nasce con `brief-db-revisione-magazzino` (§16.9).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
