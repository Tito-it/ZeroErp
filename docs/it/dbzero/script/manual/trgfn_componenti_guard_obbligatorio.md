## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_guard_obbligatorio`

> **Ultimo aggiornamento**: 20 dicembre 2026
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

Rifiuta lo spegnimento di un componente di kit che la distinta dice obbligatorio. Un componente obbligatorio fa
sempre parte del documento; un facoltativo si accende e si spegne nel singolo documento.

---

### Si guarda solo lo spegnimento

La funzione interviene solo quando il componente passa da acceso a spento: legge dal legame di distinta se è
obbligatorio, e in quel caso rifiuta. Accendere un componente non si controlla. Un legame che non si trova non
rifiuta.

È montata `BEFORE UPDATE` della colonna `attivo`, nella fase dei guard, sui componenti di preventivi, ordini, DDT,
contratti ed eccezioni d'offerta. La cancellazione di una riga componente non passa da qui.

---

### ⭐ L'obbligo si cambia sulla distinta, non sul documento

Il flag `obbligatorio` sta sul legame di distinta, e il documento non lo può contraddire. Per togliere un componente
obbligatorio dai documenti nuovi si cambia la distinta: si chiude il legame e, se il componente deve restare
facoltativo, se ne apre uno nuovo. Il meccanismo è descritto nella guida della distinta dei kit.

---

### Codici errore

* `E_DOC_COMPONENTE_OBBLIGATORIO` — si spegne un componente obbligatorio; il messaggio nomina il codice del
  componente.

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — il montaggio sui componenti del preventivo.
* `db/pgtap/vendite/test-righe-e-componenti-le-altre-famiglie-v1.sql` — fuori dalla bozza, spegnere un obbligatorio
  è rifiutato prima dal lucchetto del documento.

---

### Note di migrazione

* 2026-05-13 — nasce col modello unificato della distinta, in cui ogni componente attivo diventa una riga del
  documento.

---

{% include-markdown "signature-core.md" %}
