> **Ultimo aggiornamento**: 13 dicembre 2026

### 🚪 I verbi di scrittura di magazzino — il modello comune

Un **verbo** è la funzione del database che fa un gesto dell'operatore: nuovo magazzino, modifica di un'ubicazione,
conferma di un inventario. È la sola strada con cui l'applicazione scrive le anagrafiche e i documenti interni. I
passi di ogni verbo (permesso, perimetro, campi, scrittura) e le azioni dei gesti di processo (`registra_magazzino`,
`blocca_merce`) sono nella guida
**[Il magazzino §8](/guide/gestione-magazzino#8-chi-puo-fare-che-cosa)**. Qui resta come sono costruiti.

### ⭐ Chi controlla che cosa

* Il **verbo** controlla il permesso e il perimetro di lettura, e sceglie i campi. Senza il permesso, o senza un
  operatore collegato, rifiuta con `E_PERMESSO_NEGATO`; fuori perimetro e inesistente rispondono con lo stesso codice
  «non trovato». Un campo fuori dalla lista (letta da `fn_<oggetto>_colonne_ammesse`, la stessa che legge il backend
  per il form) è `E_CAMPO_NON_AMMESSO`, col nome del campo.
* Il **building block di nascita** (`fn_crea_*`), dove c'è, scrive la riga: lo chiama il verbo di nascita. Quello del
  magazzino lo usano anche il provisioning dei dati di sviluppo e alcuni test, che non hanno un operatore con un
  livello. Non controlla il permesso.
* La **tabella** fa rispettare vincoli, perimetro in scrittura, padri attivi e stati, per chiunque scriva. Le colonne
  ferme dalla nascita le dice la tabella (`dbops.automation_lock_columns`): codice ed emittente del magazzino, il
  magazzino di un'ubicazione, articolo ed emittente di lotti e asset, il magazzino di inventari e rettifiche, partenza e
  arrivo del trasferimento, la provenienza dei tre documenti interni.

### Modificare è mandare un delta

I verbi di modifica ricevono solo le colonne che cambiano: una colonna assente resta com'è, una colonna mandata vuota
si svuota, un delta vuoto non scrive niente. Ritornano la riga con le colonne modificabili, per ridisegnare il form.

### ⛔ Che cosa non fanno

* **Non eliminano** le anagrafiche. Si elimina solo un documento interno in bozza. Un'anagrafica usata non si spegne:
  magazzino e ubicazione si ritirano con `obsoleto_dal`, lotto e seriale finiscono col saldo e con lo stato
  ([Il magazzino §2.3](/guide/gestione-magazzino#23-come-finisce-unanagrafica-usata)).
* **Non girano come l'operatore**: girano come il proprietario delle tabelle, con un percorso di ricerca bloccato. Per
  questo il perimetro lo controllano loro, con lo stesso predicato della policy: dentro un verbo la sicurezza per riga
  non filtra.
