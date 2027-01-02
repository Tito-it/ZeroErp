## 📘 Documentazione Concettuale – Funzione `vendite.fn_cancella_fondo_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto che il gesto cancella
>
> Approfondimento funzioni:
>
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — la primitiva: perimetro, criterio e le tre cancellazioni
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il criterio, che sta altrove
> * [vendite.fn_riallinea_figlia_fondo](/dbzero/vendite/funzioni/fn_riallinea_figlia_fondo) — totali e rate della fattura che aveva il fondo
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso: l'azione `governa_fondo_fattura`
> * [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — l'altra strada che fa cadere un fondo: il riporto sbagliato, col suo permesso
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — chi decide su un fondo, e come
> * [Architettura permessi](/guide/architettura-permessi-e-autorizzazioni) — il verbo e la primitiva

---

### 🎯 Scopo Principale

Il verbo del gesto **«cancella il fondo»**: cancella un atto di fondo fattura che non è ancora
diventato un fatto e rimette d'accordo la fattura che lo aveva ricevuto, oppure **rifiuta, dicendo
perché**. È il gesto dell'elenco «Fondi da decidere».

---

### Con quale permesso

Gira come proprietario, fuori dalla row security, quindi permesso e perimetro li controlla il database:

* **il permesso**, in prima riga: l'azione `governa_fondo_fattura`, la stessa che controlla l'interfaccia.
  Chi arriva da lì non riceve un rifiuto nuovo. Senza l'azione: `E_PERMESSO_NEGATO`;
* **il perimetro**, sull'atto: lo rimette la primitiva che il verbo chiama. Un atto di un'altra
  azienda «non c'è» (`E_FONDO_NON_TROVATO`, la stessa risposta di un atto inesistente).

**Le porte spente all'ingresso.** Il verbo spegne la GUC delle righe contabili e quella del reset
del lotto prima di toccare qualunque cosa. Una GUC accesa davanti dall'applicazione non cambia
l'esito.

---

### Che cosa fa: la primitiva, poi la fattura figlia

1. Cancella l'atto con
   [`vendite.fn_applica_cancellazione_fondo_fattura`](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura),
   riservata al proprietario. È lei a leggere **una volta** il criterio e a fare le cancellazioni nell'ordine
   giusto, oppure a rifiutare.
2. Se il fondo era applicato a una fattura, **rifà il suo totale a pagare e il suo piano rate**, senza quel
   fondo. Se i totali non sono ancora stati calcolati non fa niente: li farà il lotto. Senza un termine di
   pagamento rifà solo i totali.

⚠️ **Una rata della figlia già impegnata da un incasso ferma tutto.** Il piano non si può rifare, esce
`E_SCADENZE_RATE_IMPEGNATE`, e il fondo resta dov'era: l'operazione torna indietro intera.

---

### ⭐ La fattura si blocca prima dell'atto

L'ordine dei blocchi è quello del ricalcolo: prima la fattura figlia, poi i suoi fondi. Per sapere qual è la
figlia serve però leggere l'atto, e in quel momento un lotto potrebbe starlo assegnando. Per questo il verbo blocca
l'atto e **rilegge** la figlia da lui: se è cambiata blocca quella vera.

⚠️ In quel caso la fattura si blocca dopo l'atto, al contrario dell'ordine. Al peggio PostgreSQL ferma uno dei due
gesti, e basta ripeterlo.

---

### ⭐ Perché il verbo è separato dalla primitiva

Un atto si cancella da tre strade, ognuna col suo permesso: questo gesto (`governa_fondo_fattura`), l'annullo di un
riporto confermato (il livello sull'area `pagamenti`) e il reset dei fondi quando una fattura si svuota. Se il permesso
stesse nella primitiva, chi annulla una sistemazione dovrebbe avere anche `governa_fondo_fattura`.

**Si cancella, non si annulla**: un atto che non è mai diventato un fatto non lascia una riga di
registro, lascia il posto vuoto che aveva prima.

---

### ⚠️ Due conseguenze da conoscere

1. **La cancellazione è definitiva**: la tabella non è storicizzata. Per il fondo `AUTOMATICA` della
   lista «da decidere» non c'è registro, e non se ne inventa uno: quell'atto non ha mai mosso
   denaro.
2. **Cancellare riapre la rigenerazione automatica**: il giro successivo può proporre un fondo
   nuovo, letto sul residuo di quel momento.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione `governa_fondo_fattura`, o manca l'utente.
* I codici della primitiva: `E_FONDO_NON_TROVATO`, `E_FONDO_NON_CANCELLABILE`,
  `E_FONDO_FIGLIA_CONGELATA`, `E_FONDO_TRATTENUTO_DA_SISTEMAZIONE`,
  `E_VENDITE_CHIAMATA_NON_VALIDA`. Quando li solleva, e che cosa dicono, sta nella sua scheda.
* `E_SCADENZE_RATE_IMPEGNATE` — una rata della figlia ha già un incasso. Passano di qui anche gli altri rifiuti del
  ricalcolo e del piano rate.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: il verbo gira da
  proprietario e l'app lo esegue; senza `governa_fondo_fattura` risponde `E_PERMESSO_NEGATO`;
  l'atto di un'altra azienda risponde `E_FONDO_NON_TROVATO` e resta com'era.
* `db/pgtap/vendite/test-fondo-fattura-cancellazione.sql` — il gesto e i suoi rifiuti.
* `db/pgtap/pagamenti/test-sistemazioni-giro-4b-v1.sql` — con due atti fra gli stessi documenti si toglie solo la riga
  di quello cancellato, e totale e rate della figlia si rifanno.

---

### Note di migrazione

* 2026-08-31 — nasce come sede unica delle tre cancellazioni del fondo; il reset dei fondi smette di
  scriverle da sé (brief-db-fondo-fattura-ricalcolo-e-governo).
* 2026-11-25 — diventa il verbo pubblico col guard di `governa_fondo_fattura`;
  il corpo passa alla primitiva `fn_applica_cancellazione_fondo_fattura`, che rimette il perimetro
  prima dato dalla row security (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
