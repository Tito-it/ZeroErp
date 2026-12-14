// Deriva le opzioni Select degli step di un'edizione. Estratto nel controllo
// qualità Fase 3 (regola del 2): stesse opzioni {value,label} duplicate in
// ArchiFormuleTab / ArchiRegoleTab / StepPrerequisitiTab.
//
// ⚠️ Dal 2026-12-14 (R-C2) niente piu' traduzione id → codice: le righe delle
// liste configurabili portano gia' i codici degli step (BE, R-C1), e la mappa
// che li ricostruiva dal vettore `steps` del dettaglio e' stata tolta.
//
// `steps` è un getter reattivo (es. `() => props.steps`).
import { computed } from 'vue'

export function useStepOptions(steps) {
  const stepOptions = computed(() => steps().map((s) => ({ value: s.id, label: s.codice })))
  return { stepOptions }
}
