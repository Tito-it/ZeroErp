## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_guard_obbligatorio`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta, col flag `obbligatorio`
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle cinque tabelle di componenti su cui è montata
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — l'altra regola del componente obbligatorio: non costa zero
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — che cosa dice un legame, e come si cambia

---

### 🎯 Scopo Principale

Rifiuta lo spegnimento e la cancellazione di un componente di kit che la distinta dice obbligatorio. Un componente obbligatorio fa
sempre parte del documento; un facoltativo si accende e si spegne nel singolo documento.

---

### Quando interviene

La funzione interviene quando un componente acceso esce dal documento, perché si spegne o perché si cancella: legge dal
legame di distinta se è obbligatorio, e in quel caso rifiuta. Accendere un componente non si controlla. Un legame che
non si trova non rifiuta.

È montata `BEFORE DELETE` e `BEFORE UPDATE` della colonna `attivo`, nella fase dei guard, sui componenti di preventivi,
ordini, DDT, contratti ed eccezioni d'offerta. Fuori dalla bozza parla prima il lucchetto del documento.

---

### ⭐ La riga del kit si cancella intera

Cancellare la riga del documento porta via i suoi componenti, obbligatori compresi, e deve passare. In quel momento la
riga non esiste più, e la funzione lo chiede a
[script.fn_get_testata_id_di_riga](/dbzero/script/funzioni/fn_get_testata_id_di_riga), che legge fuori dalla row level
security: così «non c'è» non si confonde con «non la vedo». Il montaggio le passa il documento e la colonna che lega il
componente alla riga.

---

### ⭐ L'obbligo si cambia sulla distinta, non sul documento

Il flag `obbligatorio` sta sul legame di distinta, e il documento non lo può contraddire. Per togliere un componente
obbligatorio dai documenti nuovi si cambia la distinta: si chiude il legame e, se il componente deve restare
facoltativo, se ne apre uno nuovo. Il meccanismo è descritto nella guida della distinta dei kit.

---

### Codici errore

* `E_DOC_COMPONENTE_OBBLIGATORIO` — si spegne o si cancella un componente obbligatorio; il messaggio nomina il codice del
  componente.

---

### Test

* `db/pgtap/vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1.sql` — spegnimento, cancellazione e cascata sulle
  cinque famiglie.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — il montaggio sui componenti del preventivo.
* `db/pgtap/vendite/test-righe-e-componenti-le-altre-famiglie-v1.sql` — fuori dalla bozza, spegnere un obbligatorio
  è rifiutato prima dal lucchetto del documento.

---

### Note di migrazione

* 2026-05-13 — nasce col modello unificato della distinta, in cui ogni componente attivo diventa una riga del
  documento.
* 2026-12-21 — il guard scatta anche sulla cancellazione diretta.

---

{% include-markdown "signature-core.md" %}
