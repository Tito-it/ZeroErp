## 📘 Documentazione Concettuale – Tabella `vendite.tipi_doc_fiscale_registri`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la sua azienda e la sua utility
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — il tipo documento
> * [config.nature_doc_fiscale](/dbzero/config/tabelle/nature_doc_fiscale) — la natura: fattura, nota di credito, nota di debito
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_registro_id](/dbzero/vendite/funzioni/fn_get_registro_id) — chi la legge per scrivere un documento
> * [vendite.fn_lookup_registro_id](/dbzero/vendite/funzioni/fn_lookup_registro_id) — la ricerca, che non solleva
> * [vendite.fn_provision_registri](/dbzero/vendite/funzioni/fn_provision_registri) — chi scrive le righe di un'azienda che nasce
> * [vendite.fn_registro_che_copre_coppia](/dbzero/vendite/funzioni/fn_registro_che_copre_coppia) — chi occupa già una coppia
> * [vendite.fn_chiave_lucchetto_coppia_registro](/dbzero/vendite/funzioni/fn_chiave_lucchetto_coppia_registro) — il lucchetto dei due guard
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Dice su quale registro, e con quale serie, si numera ogni coppia di tipo documento e natura.

Vale solo per le fatture, note di credito e di debito comprese. Le altre famiglie di documento non hanno un tipo fiscale,
e trovano il registro dall'azienda.

---

### La chiave è la coppia (tipo documento, natura)

La stessa coppia può stare su più registri, perché ogni azienda ha i suoi: quale vale lo decide la ricerca, che guarda
l'azienda e poi l'utility. Il collegamento non porta né l'una né l'altra: stanno sul registro.

La **natura**, se non la si indica, è la fattura.

La **serie** è facoltativa: se c'è, scavalca quella predefinita del registro; vuota vuol dire «vale quella del registro».

---

### ⭐ Registro proprio o serie dedicata: lo decide una riga

| Il collegamento dice | Effetto |
| --- | --- |
| stesso registro delle fatture, con una serie | le note di credito numerano a parte **dentro** quel registro |
| un altro registro | un **sezionale proprio**, con contatore e politica di azzeramento suoi |

Funzionano tutti e due senza codice diverso. È una scelta che appartiene all'azienda e non a chi sviluppa. Per renderla
possibile l'unicità porta anche la natura: senza, fattura e nota di credito non potrebbero stare sullo stesso registro.

---

### ⭐ Ogni azienda nasce con le sue righe

Con un'azienda nasce un registro delle fatture **standard**, e una riga qui per ogni coppia (tipo documento attivo, natura
attiva) che non ha ancora un registro.

* Uno standard solo per tutte le coppie, nota di debito compresa. Chi vuole sezionali separati li divide dalla gestione
  dei registri.
* Un'azienda configurata a mano riceve lo standard solo per le coppie che non ha.
* Un tipo documento o una natura che nasce, o si riaccende, si collega da sé allo standard di ogni azienda. Un salvataggio
  che non riaccende niente non ricollega: una coppia scollegata apposta resta scollegata.

---

### ⛔ Una coppia, un registro, per azienda e utility

Due registri della **stessa azienda** e della **stessa utility** sulla stessa coppia non sono ammessi
(`E_REGISTRO_COPPIA_GIA_COPERTA`): la ricerca ne sceglierebbe uno per id, cioè a caso. Conta anche un registro spento,
perché la ricerca non guarda se è acceso.

Un registro di **una** utility accanto a quello di tutte resta ammesso: la ricerca preferisce il più specifico.

Azienda e utility stanno sul registro, non su questa riga, quindi un indice unico non basta. Lo controllano **due guard**:

* qui, quando un collegamento nasce o cambia tipo, natura o registro. Chi sposta una riga da un registro a un altro non
  conta se stesso come occupante;
* sul registro, quando cambia azienda o utility e si porta dietro tutti i suoi collegamenti.

⭐ I due si mettono in fila. Quello del collegamento legge il registro bloccandolo: se qualcuno ne sta cambiando azienda o
utility aspetta, e giudica sui valori nuovi. Poi tutti e due prendono lo stesso lucchetto, uno per azienda, prima di
cercare chi occupa la coppia. Senza, due scritture insieme lascerebbero due registri sulla stessa coppia.

---

### Codici errore

* `E_REGISTRO_COPPIA_GIA_COPERTA` — la frase dice natura, tipo documento e registro che li copre già.
* `E_CODICE_NON_MODIFICABILE` — il codice interno di un collegamento non cambia.

---

### Test

* `db/pgtap/vendite/test-registro-fattura-nasce-con-emittente-v1.sql` — le righe che nascono con l'azienda e coi
  vocabolari, e il rifiuto di una coppia già coperta.
* `db/pgtap/vendite/test-registro-coppia-lucchetti-v1.sql` — l'ordine dei lucchetti dei due guard.
* `db/pgtap/vendite/test-registri-per-emittente-v1.sql` — nessuna coppia porta due aziende sullo stesso registro.

---

### Note di migrazione

* 2026-08-18 — la natura entra nella chiave, e con lei la serie: prima il registro dipendeva dal solo tipo documento.
* 2026-10-18 — le righe nascono con l'azienda. Prima nessuna azienda nasceva capace di fatturare, e la nota di debito non
  aveva un registro.

---

{% include-markdown "signature-core.md" %}
