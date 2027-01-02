## 📘 Documentazione Concettuale – Tabella `config.utilities`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — quali utility gestisce ogni azienda, e i suoi parametri
> * [config.utilities_tipi_ruolo](/dbzero/config/tabelle/utilities_tipi_ruolo) — quali ruoli sono ammessi in un'utility
> * [config.listini_tipologie_utilities](/dbzero/config/tabelle/listini_tipologie_utilities) — quali tipi di listino ha un'utility
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_business_pronto](/dbzero/anagrafiche/funzioni/fn_business_pronto) — che cosa manca a un'azienda e a un suo business per la prima fattura
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — i parametri d'importo effettivi
> * [config.trgfn_utilities_guard_pdp_su_aperta](/dbzero/config/funzioni/trgfn_utilities_guard_pdp_su_aperta) — quando il contatore non si può rendere obbligatorio
>
> Guide:
>
> * [L'utility: per quale tipo di business lavora l'azienda](/guide/tipo-di-business-utility) — il racconto completo, con gli esempi

---

### 🎯 Scopo Principale

L'elenco dei **tipi di business** per cui ZeroErp può lavorare: gas, energia, acqua, telefonia, e «Base» per il commercio e i servizi. Ogni riga è un tipo.

Il nome non deve ingannare: un'utility non è solo una fornitura con contatore. Anche un negozio o un mobilificio
può essere una riga di questa tabella.

---

### ⭐ Una parte comune, e sopra ciò che è del business

Anagrafiche, documenti, magazzino, fatturazione e incassi sono gli stessi per tutti. L'utility distingue ciò che
cambia: i conti del cliente, i listini, i registri, i passi della fatturazione, gli arrotondamenti.

Un business che ha solo **valori** diversi si configura. Uno che ha **regole** diverse, come la bolletta calcolata
dalle letture, chiede un modulo verticale che si appoggia alla parte comune.

⚠️ Aggiungere una riga qui **non accende un modulo**: oggi niente collega un'utility a funzioni in più.

---

### La riga da sola non basta

Per lavorare con un'utility nuova servono anche i ruoli ammessi (senza righe nella matrice non è ammesso nessuno), i
tipi di listino e l'accensione sull'azienda. I passi, nell'ordine, sono nella guida.

---

### Il contatore: `richiede_pdp`

Dice se quel business consegna in un punto fisico misurato (PDP).

* **Acceso** (gas, energia, acqua): il PDP è obbligatorio nei passaggi operativi, per esempio l'attivazione.
* **Spento** (tutte le altre): il PDP può mancare.

È il solo posto dove la regola è scritta: nessun controllo nomina i singoli business. Un'utility che un'azienda tiene
aperta a chi si iscrive da sé non può passare ad «acceso», perché chi si iscrive non ha un contatore.

---

### La dichiarazione: `supportato`

Dice che il percorso di quel business, dal cliente alla prima fattura, è coperto da una prova automatica. È una
dichiarazione su ZeroErp, non sull'azienda, e non è una regola: un'utility non supportata si accende e si usa lo stesso.

Nasce spenta, anche per un'utility creata dal pannello; il programma la accende solo su «Base». Si cambia dal pannello
di configurazione.

---

### Gli arrotondamenti di sistema

`arrotondamento_importi_dec` e `metodo_arrotondamento_importi` sono il valore di sistema con cui si arrotonda il totale a
pagare delle fatture dell'utility. Gli importi di riga sono sempre ai centesimi.

Un'azienda li cambia per sé sulla sua riga di `anagrafiche.emittenti_fiscali_utilities`; per il metodo vale anche la sua
policy generale (`emittenti_fiscali.rounding_policy`). Il seed non li nomina: tutte le utility prendono il default.

---

### Il tipo di documento fiscale

È di sistema, e non si definisce per utility.

---

### Codici errore

* `E_UTILITY_APERTA_ISCRIZIONE`: si prova a rendere obbligatorio il contatore su un'utility aperta all'iscrizione.

---

{% include-markdown "signature-core.md" %}
