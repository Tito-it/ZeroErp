## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_immagine_soggetto_modificabile`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — l'immagine
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende, il cui logo ha una regola in più
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_imposta_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_imposta_immagine_soggetto), [anagrafiche.fn_togli_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_togli_immagine_soggetto) — i due verbi che sollevano il primo motivo
> * [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro) — il rifiuto che non nomina l'altra azienda
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'immagine del soggetto»
> * [Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i livelli e i verbi

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_immagine_soggetto_modificabile` dice se chi agisce può mettere, cambiare o togliere l'immagine di un soggetto: rende i motivi per cui non può, o un elenco vuoto.

La leggono il pulsante a video e i due verbi: chi vede il pulsante è chi il verbo lascia passare.

---

### Chi può, nell'ordine

1. Il **super admin**, sempre, anche mentre lavora per un'altra azienda.
2. L'**operatore sul proprio soggetto**, anche senza nessun permesso sui soggetti. «Proprio» è il soggetto della veste
   con cui è entrato: senza la veste nella sessione la regola non vale.
3. Chi ha il livello `TUTTO` sul soggetto, lo stesso con cui se ne modificano i dati.
4. Se il soggetto è un'**azienda emittente**, la regola 3 vale solo per la propria azienda.

⭐ La regola 4 c'è perché il soggetto è comune a tutte le aziende: con la sola regola 3 l'operatore di un'azienda
cambierebbe il logo che gli utenti di un'altra vedono in ogni pagina. Vale anche per un'azienda spenta.

⚠️ La regola 2 è dell'operatore. Un cliente vede la propria immagine, ma non la cambia da sé.

---

### Il rifiuto non nomina l'altra azienda

Chi non può per la regola 4 legge che la modifica è riservata a un amministratore, e niente di più. È la forma
comune dei rifiuti che nascono fuori dal perimetro di chi agisce.

---

### Codici errore

I motivi portano `E_PERMESSO_NEGATO` (manca il livello) o `E_MODIFICA_RISERVATA_AMMINISTRATORE` (un'altra azienda), con la
stessa chiave di traduzione, `common.azione_reason.riservata_amministratore`. La funzione solleva solo
`E_SCRIPT_CHIAMATA_NON_VALIDA`, quando il soggetto non è passato. Che il soggetto esista lo dice il verbo.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (7-10, 16-21, 25, 26) — ogni regola nei due versi.

---

{% include-markdown "signature-core.md" %}
