## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_magazzini_guard_usa_ubicazioni`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — `usa_ubicazioni`, dove è montato
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — ciò che legge
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — lo spostamento fra due scaffali
>
> Funzioni correlate:
>
> * [script.fn_magazzino_documenti_aperti](/dbzero/script/funzioni/fn_magazzino_documenti_aperti) — i documenti aperti che legge
> * [magazzino.trgfn_trasferimenti_guard_stesso_magazzino](/dbzero/magazzino/funzioni/trgfn_trasferimenti_guard_stesso_magazzino) — la stessa regola, alla nascita del trasferimento

---

### 🎯 Scopo Principale

**`usa_ubicazioni` si cambia solo a registro vuoto.** Il flag decide la *grana* del registro
di quel magazzino (ogni movimento nomina un'ubicazione, o nessuno); se esiste un movimento del
magazzino, il cambio è rifiutato.

---

### Perché si decide alla nascita

Cambiare il flag con merce a registro lascerebbe righe scritte con l'altra grana — cioè la
convivenza «con e senza posizione» che il flag esiste per rendere impossibile. Si decide alla
nascita del magazzino, prima del primo movimento. Con merce dentro, la strada è un magazzino
nuovo con l'impostazione giusta e un trasferimento.

---

### Che cosa conta

* Contano i **movimenti**, non il saldo: anche a saldo zero le righe hanno la grana vecchia.
* Conta la **merce in viaggio** verso questo magazzino: una bolla di trasferimento partita e non
  ancora arrivata. I suoi prelievi sono congelati con la grana di oggi, e dopo il cambio l'arrivo non
  si registrerebbe più.
* Spegnendo le ubicazioni, conta un **trasferimento aperto da questo magazzino a sé stesso**, in
  bozza o confermato: sposta merce fra due scaffali, i suoi magazzini non cambiano, e senza
  ubicazioni non si registrerebbe più. Si registra o si annulla prima. Accenderle non si ferma: le
  righe si completano con le ubicazioni.
* Non contano le altre **bozze**: una riga in bozza si corregge, e fermare il cambio obbligherebbe a
  buttare l'inventario iniziale di chi si accorge tardi che gli servono le ubicazioni.
* Non contano gli attesi: un blocco è sull'articolo, non su una posizione.
* Riscrivere lo stesso valore non è un cambio.

Il guard non filtra per perimetro: chi scrive è il verbo di modifica del magazzino, che gira
coi diritti del proprietario, e il guard vede tutti i movimenti del magazzino. Non rivela
niente: il magazzino è quello che l'operatore sta già modificando, e il verbo lo ha cercato
nel suo perimetro. È montato prima dell'aggiornamento di `usa_ubicazioni`.

---

### Il cambio mentre qualcuno registra

Un movimento, l'emissione di una bolla di trasferimento e la nascita di un trasferimento da questo
magazzino a sé stesso tengono ferma la riga del magazzino finché la loro transazione non finisce. Il
cambio aspetta, e poi li vede.

---

### Codici errore

* `E_MAG_MAGAZZINO_CON_GIACENZA` — cambio di `usa_ubicazioni` su un magazzino con movimenti a
  registro; il campo è `usa_ubicazioni`, la frase nomina il codice del magazzino;
* `E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO` — una bolla partita deve ancora arrivare qui; la frase la
  nomina;
* `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` — si spengono le ubicazioni con un trasferimento
  aperto fra due scaffali del magazzino; campo `usa_ubicazioni`, la frase nomina il magazzino e il
  trasferimento.

---

### Test

* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` — i casi 16 e 17;
* `db/pgtap/magazzino/test-ritiro-magazzini-ubicazioni-v1.sql` — la merce in viaggio;
* `db/pgtap/magazzino/test-trasferimento-stesso-magazzino-v1.sql` — il trasferimento fra due scaffali.

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§3 D-L2-m).
* 2026-12-10 — `brief-db-revisione-magazzino`: conta anche la merce in viaggio.
* 2026-12-12 — `brief-db-revisione-magazzino`: conta il trasferimento aperto fra due scaffali.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
