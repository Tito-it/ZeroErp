## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_riapri_in_bozza`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — «riporta in lavorazione», che la chiama
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri, che la chiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Riapre un lotto in bozza: è l'ultimo pezzo di ogni ritorno indietro, uguale per tutti.

1. Porta ad `ANNULLATO` le corse dei task del lotto: senza, il rilancio le troverebbe completate e salterebbe i
   passi.
2. Scrive lo stato iniziale del lotto. La matrice dei passaggi la giudica il guard del lotto.
3. Mette lo stato operativo ad `APERTO` e valorizza `riaperto_il`.
4. Scrive l'atto nel giornale del lotto, con l'evento che chi chiama indica: `LOTTO_RIAPERTO` per «riporta in
   lavorazione», `LOTTO_NUMERI_RECUPERATI` per il recupero dei numeri.

Che cosa succede alle fatture del lotto non è affar suo: le ha già sistemate chi chiama.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi: il permesso lo chiede il
verbo che la chiama, una volta, prima di cominciare.

---

### Output

Lotti aggiornati, corse annullate, e lo stato che il lotto aveva prima.
