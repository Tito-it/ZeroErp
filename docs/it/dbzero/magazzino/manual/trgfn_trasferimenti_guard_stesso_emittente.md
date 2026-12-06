## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_trasferimenti_guard_stesso_emittente`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — dove è montato
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — l'emittente dei due magazzini
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — classi e campi dei codici

---

### 🎯 Scopo Principale

**Nessuna operazione di magazzino attraversa due emittenti**: rifiuta un trasferimento i cui
due magazzini appartengono a emittenti diversi. Fra due emittenti sarebbe una cessione, con un
documento, non uno spostamento interno.

Un trasferimento ha due magazzini, e il perimetro della sicurezza di riga della tabella poggia
su quello di **origine**: questo guard lega la **destinazione** alla stessa azienda. È montato
prima dell'inserimento e dell'aggiornamento della partenza o dell'arrivo.

---

### È un dato errato, e il form lo sa

La destinazione la sceglie una persona: classe `DATO_ERRATO`, campo `magazzino_id_to`,
messaggio che nomina i due magazzini. Il frontend accende il campo giusto.

---

### Chi scrive è il proprietario: il guard confronta le aziende, non il perimetro

La funzione legge `magazzini` con i diritti di chi scrive, e chi scrive i trasferimenti è il
verbo di nascita, che gira con i diritti del proprietario delle tabelle: lì la sicurezza di
riga non vale, entrambi i magazzini si leggono, e il guard confronta soltanto le due aziende.
Che l'arrivo sia nel perimetro dell'operatore lo controlla il verbo, **prima**, e un arrivo
fuori perimetro è «magazzino non trovato». Dal verbo, quindi, questo codice arriva solo a chi
ha nel perimetro tutte e due le aziende.

Se un magazzino non si risolve, il guard rifiuta lo stesso, con lo stesso codice: è
fail-closed. Succede a una scrittura che giri sotto la sicurezza di riga, per la quale un
magazzino fuori perimetro non c'è.

---

### Codici errore

* `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI` — i due magazzini sono di emittenti diversi, o uno
  dei due non si risolve per chi scrive.

---

### Test

`db/pgtap/rls/test-rls-magazzino-perimetro-v1.sql` (test 9): un trasferimento verso il
magazzino di un'altra azienda, scritto sotto la sicurezza di riga, è rifiutato; il test guarda
che la scrittura sia rifiutata, non con quale codice.

⚠️ Nessun test asserisce `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI` sulla strada di oggi, il verbo
di nascita con due magazzini di aziende diverse: la regola «nessun trasferimento fra aziende»
non ha un presidio che ne fissi il codice. È previsto un caso nel test dei verbi dei documenti
interni: il trasferimento fra i magazzini di due aziende, rifiutato con questo codice.

---

### Note di migrazione

* 2026-09-15 — nasce con `brief-db-magazzino-lotto-1-terreno-vuoto` (§4.7, M-6).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
