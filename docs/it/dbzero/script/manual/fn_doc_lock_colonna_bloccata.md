## 📘 Documentazione Concettuale – Funzione `script.fn_doc_lock_colonna_bloccata`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_regola](/dbzero/script/funzioni/fn_doc_lock_regola) — la grammatica: la regola che qui si legge
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il blocco delle righe, che decide con questa funzione
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il blocco della testata, che decide con questa funzione
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

È la decisione dei due blocchi «si tocca solo in bozza»: con il documento in un certo stato, dice quale delle colonne che cambiano il montaggio non lascia cambiare.

Risponde con la prima colonna che ferma, con un asterisco quando si ferma la riga intera, o con niente se tutto passa. La usano i blocchi quando qualcuno scrive e le capability quando devono spegnere un pulsante: per questo non possono rispondere in due modi.

---

### Le regole

* **In bozza passa tutto.** Uno stato vuoto non è la bozza.
* **Righe, fuori bozza**: aggiungere o togliere una riga non passa mai. Una modifica passa solo negli stati dell'eccezione del montaggio, e solo se ogni colonna che cambia è fra quelle ammesse o fra quelle che scrive l'audit. Fuori da quegli stati si ferma anche una modifica che non cambia nessuna colonna. Una colonna nuova nasce chiusa.
* **Testata, fuori bozza**: si ferma la prima colonna nominata dal montaggio, nel suo ordine, che cambia e che in quello stato non è aperta. Le colonne che il montaggio non nomina sono libere.
* **Un montaggio sbagliato non lascia passare niente**, e nemmeno una regola che la funzione non sa leggere.

---

### ⛔ Le colonne ferme sempre non sono di questa decisione

Una colonna ferma in ogni stato, bozza compresa, la ferma il lucchetto di colonna, che parla prima di questi blocchi. Il montaggio dice solo che cosa si riapre fuori bozza e dove.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — la decisione su righe e testata, stato per stato, e il montaggio sbagliato.
* `db/pgtap/vendite/test-doc-emittente-utility-fermi-v1.sql` — utility ed emittente fermi dal lucchetto, non dal montaggio.

---

### Note di migrazione

* 2026-10-10 — nasce con la testata ferma dopo l'emissione, insieme alla grammatica e al lettore del montaggio.
* 2026-12-06 — si ritira il ramo «ferma sempre» della testata: in bozza torna a passare tutto, e le colonne ferme sempre passano al lucchetto di colonna.

---

{% include-markdown "signature-core.md" %}
