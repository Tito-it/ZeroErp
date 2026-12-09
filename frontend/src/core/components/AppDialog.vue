<script setup>
// Scopo: building block standard per Dialog modali "azione" (conferma, form
// one-shot, registrazione esito). Mirror di AppDrawer per le Dialog.
//
// ⛔ `primevue/dialog` si importa SOLO qui (presidio: scripts/check-dialog-chrome.mjs).
//
// Incapsula il chrome uniforme:
//   - chrome (modal/closable/closeOnEscape/dismissableMask) con i default di
//     DIALOG_CHROME (core/constants.js) — LA sede unica, condivisa con la
//     ConfirmDialog globale. Un cambio di layout e' una riga la', non un giro
//     sui 48 dialog.
//   - ⭐ la X in alto a destra, col tasto nel tooltip «Chiudi (Esc)»
//     (2026-12-08, Tid), come nel drawer. Dal 2026-09-18 la X non c'era (il
//     footer e' sempre visibile) e dal 2026-10-11 il tasto lo diceva
//     un'etichetta «Esc» (`app-kbd`): tolta dal drawer perche' ridondante,
//     nel dialog la sostituisce la X. ⛔ La X e' la NOSTRA (slot
//     `closebutton`) e passa da `onCancel`: la stessa uscita di Annulla ed
//     ESC (`cancel`, poi `update:visible=false`, con `confermaUscita`) — la
//     X di PrimeVue del 2026-09-18 «chiudeva senza `cancel`». Spenta mentre
//     `loading`, come ESC. ⭐ La X c'e' dove c'e' ESC: e' la stessa uscita.
//     Un dialog che spegne ESC (`closeOnEscape=false`, EmittenteAttivoDialog:
//     una scelta che non si rimanda per distrazione) resta senza X, e non
//     serve un secondo override sul tag.
//     Il titolo lo rende lo slot `#header` (PrimeVue lo sostituisce intero):
//     l'id per `aria-labelledby` lo diamo noi (`useId`), via `pt.root`.
//   - `header` OBBLIGATORIO: un Dialog PrimeVue senza titolo rende comunque la
//     riga di testa, e l'unico figlio (le azioni) finisce a sinistra — era la
//     «X a sinistra» vista in-app, non un secondo chrome.
//   - ESC = Annulla, e si spegne mentre `loading`: a salvataggio in volo il
//     dialog non si chiude sotto la risposta. Era riscritto a mano in due
//     dialog (ExportDialog, AttivaVersioneDialog): ora lo fa il BB.
//     ⭐ E chiude SOLO QUESTO dialog: ESC si gestisce sulla RADICE del dialog
//     (`pt.root.onKeydown`, che nella risalita sta prima di `document`), non
//     col listener `document` di PrimeVue — che convive con quello del Drawer
//     sotto, e un ESC li chiudeva entrambi (rilievo di Tid, 2026-09-18). Il
//     listener di PrimeVue resta spento (`close-on-escape=false`) e
//     `core/utils/escapeSoloInCima` ingoia l'ESC che sfugge alla radice.
//     Un campo con la TENDINA APERTA (AutoComplete, Select, DatePicker...)
//     tiene l'ESC per se': la chiude lui, il dialog resta.
//   - UNA via d'uscita: Annulla/Chiudi, la X ed ESC passano dallo stesso handler ed
//     emettono `cancel` e poi `update:visible=false`. Un consumer che pulisce
//     stato su `@cancel` lo vede da qualunque uscita.
//   - width da scala centralizzata DIALOG_WIDTH (sm|md|lg|xl) — niente px
//     hardcoded sparsi nei singoli dialog
//   - v-model:visible standard
//   - footer = FormFooter integrato di default (icone ← / ✓, responsive
//     icon-only sotto 1024px, shortcut Ctrl+S). Override via slot #footer
//     per i casi speciali (severity dinamica, wizard multi-step).
//     ⛔ Un footer c'e' SEMPRE: e' l'uscita esplicita (Annulla/Chiudi), la X
//     non la sostituisce. `hideFooter` e' stato tolto il 2026-09-18.
//
// Uso tipico:
//   <AppDialog v-model:visible="visible" :header="t('...')" width="sm"
//     :loading="loading" :save-disabled="!canSave" :save-label="t('...')"
//     @save="onSave" @cancel="onCancel">
//     <!-- body -->
//   </AppDialog>
//
// Footer custom (es. terzo bottone, severity dinamica):
//   <AppDialog ...><template #footer> ... </template></AppDialog>
//
// Override di chrome sul tag = una decisione, e si commenta sopra al tag
// (unico oggi: EmittenteAttivoDialog, `:close-on-escape="false"`).
import { computed, onActivated, onDeactivated, provide, ref, shallowRef, useId, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Dialog from 'primevue/dialog'
import Button from 'primevue/button'
import FormFooter from './FormFooter.vue'
import { DIALOG_CHROME, DIALOG_WIDTH, MANAGE_ICONS } from '../constants'
import { READONLY_KEY, useInjectReadonly } from '../composables/useReadonlyMode'
import { drawerAttivi } from '../composables/useDrawerInCima'
import { TASTO, conScorciatoia } from '../utils/scorciatoie'

const props = defineProps({
  visible: { type: Boolean, required: true },
  header: { type: String, required: true },
  // Taglia da DIALOG_WIDTH: 'sm' | 'md' | 'lg' | 'xl'. Default 'md'.
  width: { type: String, default: 'md' },
  modal: { type: Boolean, default: DIALOG_CHROME.modal },
  closable: { type: Boolean, default: DIALOG_CHROME.closable },
  closeOnEscape: { type: Boolean, default: DIALOG_CHROME.closeOnEscape },
  dismissableMask: { type: Boolean, default: DIALOG_CHROME.dismissableMask },
  // --- Footer FormFooter integrato (pass-through) ---
  loading: { type: Boolean, default: false },
  saveDisabled: { type: Boolean, default: false },
  saveLabel: { type: String, default: null },
  cancelLabel: { type: String, default: null },
  saveSeverity: { type: String, default: null },
  closeOnly: { type: Boolean, default: false },
  // Override esplicito del contesto readonly per il contenuto/footer del
  // dialog. Default `undefined` = eredita il readonly dell'albero (parent
  // drawer/view). I dialog d'AZIONE lanciati da un drawer "locked-by-stato"
  // (es. cessazione contratto da contratto ATTIVO) devono passare qui il
  // readonly-da-PERMESSI puro (non quello combinato con lo stato), altrimenti
  // FormFooter eredita readonly=true e nasconde il pulsante di conferma —
  // pur essendo l'azione legittima sullo stato corrente.
  readonly: { type: Boolean, default: undefined },
  // ⭐ USCIRE CON DATI INSERITI CHIEDE (2026-10-03, D-14 di
  //    work-done/analisi-fe-chrome-drawer.md, decisione di Tid). Ogni
  //    uscita — X, ESC, clic sulla maschera, Annulla, e il `chiudi` dello slot
  //    `#footer` — passa da `confermaUscita(chiudi)`: un dialog con dei campi
  //    gli passa il `chiudiConConferma` della sua fotografia
  //    (useDrawerFormPreserve), che chiede solo se qualcosa e' cambiato. Fino a
  //    quel giorno i 43 dialog con campi si chiudevano in silenzio, buttando
  //    cio' che si era scritto (rilievo di Tid sul dialog dei componenti).
  //    Mirror di `AppDrawer`. Presidio: `check-dialog-chrome.mjs` (un
  //    `AppDialog` con campi deve passarla).
  confermaUscita: { type: Function, default: (chiudi) => chiudi() },
})

const emit = defineEmits(['update:visible', 'save', 'cancel'])

const { t, te } = useI18n()
const titoloId = useId()

// Il tooltip della X, col suo tasto: la X c'e' solo dove ESC chiude.
const etichettaChiudi = computed(() => conScorciatoia(t, te, t('common.close'), TASTO.ESC))

// Scopo: risolve la larghezza dalla scala; fallback 'md' se taglia ignota.
const resolvedWidth = computed(() => DIALOG_WIDTH[props.width] || DIALOG_WIDTH.md)

// Scopo: ESC chiude solo se il dialog non sta lavorando — la regola sta qui e
//        non nei consumer.
const escapeAttivo = computed(() => props.closeOnEscape && !props.loading)

// ⭐ ESC in DISCESA (capture): il dialog lo vede per PRIMO, prima del campo a
//    fuoco. Se quel campo ha la TENDINA APERTA (AutoComplete della lookup,
//    Select, DatePicker, MultiSelect) l'ESC e' suo — chiude la tendina, il
//    dialog resta. Il segnale e' lo standard ARIA `aria-expanded="true"`, che
//    tutti i componenti mettono sul controllo — letto qui, prima che lo
//    abbassino. Altrimenti si chiude subito, e non dopo, perche' il `Select` di
//    PrimeVue 4 su ESC ferma la risalita per conto suo anche a tendina chiusa
//    (un `@todo` loro): in risalita l'ESC non arriverebbe.
//    ⛔ Non `event.defaultPrevented`: l'AutoComplete di PrimeVue 4 fa
//    `preventDefault()` su ESC SEMPRE, anche a tendina chiusa — e cosi' ESC in
//    «Abbina fattura» non chiudeva niente (rilievo di Tid, 2026-09-18).
function onRootKeydownCapture(event) {
  if (event.code !== 'Escape') return
  if (event.target?.closest?.('[aria-expanded="true"]')) return
  if (escapeAttivo.value) onCancel()
}

// Scopo: ESC in RISALITA: si ferma qui e non arriva a `document`, dove il
//        Drawer sotto si chiuderebbe. Vale anche per l'ESC di una tendina.
function onRootKeydown(event) {
  if (event.code === 'Escape') event.stopPropagation()
}

// ⭐ IL FUOCO ENTRA NEL DIALOG ALL'APERTURA (2026-10-11, rilievo di Tid: «ESC
//    funziona su qualcuno, non su tutti»). L'ESC qui sopra si sente solo se
//    il fuoco e' DENTRO il dialog. PrimeVue lo porta dentro da se' solo verso
//    un `[autofocus]` o, in mancanza, verso la SUA X — che con lo slot
//    `closebutton` non e' piu' la sua. Senza un campo `autofocus` il fuoco restava fuori (sul
//    pulsante del drawer sotto, o sul body): l'ESC arrivava a `document`,
//    `escapeSoloInCima` lo ingoiava, e il dialog non si chiudeva. Funzionava
//    quindi solo nei dialog che un `autofocus` ce l'avevano, per caso.
//    Qui il fuoco va sulla RADICE (`tabindex=-1`, non e' una tappa del Tab),
//    se non e' gia' dentro: un `[autofocus]` lo sposta poi PrimeVue a fine
//    animazione, e vince lui.
const dialogRef = ref(null)
function onShow() {
  const radice = dialogRef.value?.container
  if (radice && !radice.contains(document.activeElement)) radice.focus({ preventScroll: true })
}

// Le sezioni pass-through di PrimeVue: la radice `.p-dialog` — testa, corpo e
// footer compresi — riceve il keydown, in discesa e in risalita.
// `app-riquadro` sul contenuto: le soglie dei form dentro la dialog si
// misurano sulla dialog, non sulla finestra (main.css, «I riquadri»).
// ⭐ UN DIALOG CON UN DRAWER SOPRA E' DELLA SUA SCHEDA, COME I DRAWER
//    (2026-12-08, collaudo del giro 4 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, Tid: dall'ordine, la dialog dei passaggi apre l'offerta).
//    * Si NASCONDE quando la sua vista si disattiva, e ricompare com'era:
//      il contenuto teleportato sul body non segue la vista (Vue 3.5,
//      `moveTeleport`), la stessa ragione di `AppDrawer`.
//    * Con un drawer aperto SOPRA, il velo lascia scoperte topbar e barra delle
//      schede, come il velo del drawer (D16): si cambia scheda col mouse.
//      `clip-path` e non `top`: il dialog resta dov'e' (centrato sulla
//      finestra), e la parte ritagliata del velo non riceve nemmeno i clic.
//    Davanti a tutto, il dialog copre ancora tutto: con un dialog davanti non
//    si cambia scheda (D16). I tasti lo sanno da `dialogDavanti`.
//    «Sopra» = a video c'e' un drawer che all'apertura del dialog non c'era.
//    ⛔ Quali drawer, non quanti: dopo una navigazione verso un'altra pagina i
//    drawer della scheda si chiudono e la dialog resta (sotto non ha piu'
//    niente); l'offerta riaperta da li' riporta il conteggio a quello
//    dell'apertura, e col conteggio il velo copriva di nuovo le schede.
const nascosto = ref(false)
onDeactivated(() => { nascosto.value = true })
onActivated(() => { nascosto.value = false })
const drawerAllApertura = shallowRef(new Set())
watch(() => props.visible, (v) => { if (v) drawerAllApertura.value = new Set(drawerAttivi()) }, { immediate: true })
const sottoUnDrawer = computed(
  () => props.visible && drawerAttivi().some((id) => !drawerAllApertura.value.has(id)),
)

const pt = computed(() => ({
  root: { 'aria-labelledby': titoloId, tabindex: '-1', onKeydownCapture: onRootKeydownCapture, onKeydown: onRootKeydown },
  content: { class: 'app-riquadro' },
  mask: {
    style: {
      ...(sottoUnDrawer.value ? { clipPath: 'inset(var(--app-drawer-inizio, 0px) 0 0 0)' } : {}),
      ...(nascosto.value ? { display: 'none' } : {}),
    },
  },
}))

// Contesto readonly per i discendenti del dialog (FormFooter + eventuali
// campi). Se `readonly` non e' passata -> ri-fornisce il valore ereditato
// (comportamento invariato). Se passata -> ha precedenza, scollegando il
// footer del dialog dal readonly combinato del drawer padre.
const parentReadonly = useInjectReadonly()
provide(
  READONLY_KEY,
  computed(() => (props.readonly === undefined ? parentReadonly.value : props.readonly)),
)

// Scopo: l'UNICA uscita senza salvare — footer Annulla/Chiudi, ESC, `chiudi`
//        dello slot, la X (e la maschera, se un consumer la riaccende).
//        `chiudi` esce e basta, ordine fisso: prima `cancel`, poi
//        `update:visible=false`; `onCancel` ci arriva passando da
//        `confermaUscita`.
function chiudi() {
  emit('cancel')
  emit('update:visible', false)
}
function onCancel() {
  props.confermaUscita(chiudi)
}

// Scopo: il Dialog PrimeVue emette `update:visible` solo con `false` (ESC,
//        X, maschera): lo si porta sulla stessa via del footer.
function onDialogVisible(v) {
  if (!v) onCancel()
  else emit('update:visible', v)
}

function onSave() {
  emit('save')
}
</script>

<template>
  <Dialog
    ref="dialogRef"
    :visible="visible"
    :header="header"
    :modal="modal"
    :closable="closable && closeOnEscape"
    :close-on-escape="false"
    :dismissable-mask="dismissableMask"
    :style="{ width: resolvedWidth }"
    :pt="pt"
    @update:visible="onDialogVisible"
    @show="onShow"
  >
    <template #header="{ class: classeTitolo }">
      <span :id="titoloId" :class="classeTitolo">{{ header }}</span>
    </template>

    <!-- La X: aspetto di PrimeVue (classe e varianti del suo pulsante), col
         tasto nel tooltip. Esce da `onCancel`, non dalla `closeCallback` di
         PrimeVue: la stessa via di Annulla ed ESC, spenta mentre `loading`. -->
    <template #closebutton>
      <Button
        class="p-dialog-close-button"
        :icon="MANAGE_ICONS.CANCEL"
        severity="secondary"
        text
        rounded
        :disabled="loading"
        :aria-label="etichettaChiudi"
        v-tooltip.bottom="etichettaChiudi"
        @click="onCancel"
      />
    </template>

    <slot />

    <template #footer>
      <!-- Default: FormFooter standard. Slot #footer per override (terzo
           bottone, severity dinamica, wizard) mantenendo il chrome AppDialog. -->
      <slot name="footer" :chiudi="onCancel">
        <FormFooter
          :save-label="saveLabel"
          :cancel-label="cancelLabel"
          :save-severity="saveSeverity"
          :loading="loading"
          :disabled="saveDisabled"
          :close-only="closeOnly"
          @cancel="onCancel"
          @save="onSave"
        />
      </slot>
    </template>
  </Dialog>
</template>
