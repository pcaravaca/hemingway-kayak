<script setup>
import { ref, computed, onMounted } from 'vue'
import axios from 'axios'

const kayaks = ref([])
const loading = ref(true)
const showForm = ref(false)
const editingId = ref(null)
const saving = ref(false)
const error = ref(null)
const message = ref('')

const mine = computed(() => kayaks.value.filter((k) => !k.isCatalog))
const catalog = computed(() => kayaks.value.filter((k) => k.isCatalog))
const mineNames = computed(() => new Set(mine.value.map((k) => k.name.toLowerCase())))

const emptyForm = {
  name: '',
  type: 'SIT_ON_TOP',
  length: '',
  width: '',
  weight: '',
  maxCapacity: '',
  material: 'FIBERGLASS',
  propulsion: 'PADDLE',
  imageUrl: ''
}

const form = ref({ ...emptyForm })
const confirmingId = ref(null)

const TYPES = ['SIT_ON_TOP', 'SIT_INSIDE', 'INFLATABLE', 'FISHING', 'RACING', 'TOURING', 'PADDLEBOARD']
const MATERIALS = ['FIBERGLASS', 'PLASTIC', 'CARBON', 'WOOD', 'INFLATABLE']
const PROPULSIONS = ['PADDLE', 'PEDAL', 'SAIL', 'MOTOR', 'MIXED']

const TYPE_LABELS = {
  SIT_ON_TOP: 'Sit-on-top',
  SIT_INSIDE: 'Sit-inside',
  INFLATABLE: 'Inflable',
  FISHING: 'Pesca',
  RACING: 'Carrera',
  TOURING: 'Touring',
  PADDLEBOARD: 'Paddleboard'
}

const MATERIAL_LABELS = {
  FIBERGLASS: 'Fibra de vidrio',
  PLASTIC: 'Plástico',
  CARBON: 'Carbono',
  WOOD: 'Madera',
  INFLATABLE: 'Inflable'
}

const PROPULSION_LABELS = {
  PADDLE: 'Paleta',
  PEDAL: 'Pedales',
  SAIL: 'Vela',
  MOTOR: 'Motor',
  MIXED: 'Mixto'
}

async function load() {
  loading.value = true
  try {
    const { data } = await axios.get('/api/v1/kayaks/')
    kayaks.value = data
  } catch (e) {
    error.value = e.response?.data?.error || 'No se pudieron cargar los kayaks'
  } finally {
    loading.value = false
  }
}

function openCreate() {
  editingId.value = null
  form.value = { ...emptyForm }
  error.value = null
  showForm.value = true
}

function openEdit(kayak) {
  editingId.value = kayak.id
  form.value = {
    name: kayak.name || '',
    type: kayak.type || 'SIT_ON_TOP',
    length: kayak.length ?? '',
    width: kayak.width ?? '',
    weight: kayak.weight ?? '',
    maxCapacity: kayak.maxCapacity ?? '',
    material: kayak.material || 'FIBERGLASS',
    propulsion: kayak.propulsion || 'PADDLE',
    imageUrl: kayak.imageUrl || ''
  }
  error.value = null
  showForm.value = true
}

function closeForm() {
  showForm.value = false
}

async function save() {
  if (!form.value.name.trim()) {
    error.value = 'El nombre es obligatorio'
    return
  }
  saving.value = true
  error.value = null
  try {
    const payload = {
      name: form.value.name.trim(),
      type: form.value.type,
      length: Number(form.value.length) || 0,
      width: Number(form.value.width) || 0,
      weight: Number(form.value.weight) || 0,
      maxCapacity: Number(form.value.maxCapacity) || 0,
      material: form.value.material,
      propulsion: form.value.propulsion,
      imageUrl: form.value.imageUrl || null
    }
    if (editingId.value) {
      await axios.put(`/api/v1/kayaks/${editingId.value}`, payload)
    } else {
      await axios.post('/api/v1/kayaks/', payload)
    }
    showForm.value = false
    message.value = 'Kayak guardado'
    await load()
  } catch (e) {
    error.value = e.response?.data?.error || 'No se pudo guardar el kayak'
  } finally {
    saving.value = false
  }
}

async function addFromCatalog(kayak) {
  if (mineNames.value.has(kayak.name.toLowerCase())) return
  saving.value = true
  error.value = null
  message.value = ''
  try {
    await axios.post('/api/v1/kayaks/', {
      name: kayak.name,
      type: kayak.type,
      length: kayak.length,
      width: kayak.width,
      weight: kayak.weight,
      maxCapacity: kayak.maxCapacity,
      material: kayak.material,
      propulsion: kayak.propulsion,
      imageUrl: kayak.imageUrl || null
    })
    message.value = `Agregado a tus kayaks: ${kayak.name}`
    await load()
  } catch (e) {
    error.value = e.response?.data?.error || 'No se pudo agregar el kayak'
  } finally {
    saving.value = false
  }
}

function askRemove(kayak) {
  confirmingId.value = kayak.id
}

function cancelRemove() {
  confirmingId.value = null
}

async function remove(kayak) {
  try {
    await axios.delete(`/api/v1/kayaks/${kayak.id}`)
    confirmingId.value = null
    message.value = 'Kayak eliminado'
    await load()
  } catch (e) {
    error.value = e.response?.data?.error || 'No se pudo eliminar el kayak'
  }
}

onMounted(load)
</script>

<template>
  <div class="kayaks-view">
    <div class="page-head">
      <div>
        <span class="kicker">Equipo</span>
        <h1 class="hemmingway-title">Kayaks y paddleboards</h1>
      </div>
      <button class="hemmingway-btn hemmingway-btn-primary" @click="openCreate">
        Agregar kayak
      </button>
    </div>

    <p v-if="message" class="form-success">{{ message }}</p>

    <div v-if="loading" class="loading">Cargando kayaks...</div>

    <div v-else-if="error && kayaks.length === 0" class="empty-state">
      <h3>No se pudieron cargar los kayaks</h3>
      <p class="text-muted">{{ error }}</p>
    </div>

    <div v-else-if="kayaks.length === 0" class="empty-state">
      <h3>Todavía no cargaste ningún kayak</h3>
      <p class="text-muted">Cargá el primero para asociarlo a tus salidas y torneos.</p>
    </div>

    <template v-else>
      <section class="kayaks-section">
        <div class="section-head">
          <h2 class="hemmingway-title">Mis kayaks</h2>
          <span class="kayak-count">{{ mine.length }}</span>
        </div>

        <div v-if="mine.length" class="kayak-grid">
          <div v-for="kayak in mine" :key="kayak.id" class="hemmingway-card kayak-card">
            <div class="kayak-head">
              <h3>{{ kayak.name }}</h3>
              <span class="hemmingway-badge">{{ TYPE_LABELS[kayak.type] || kayak.type }}</span>
            </div>

            <dl class="kayak-specs">
              <div v-if="kayak.length">
                <dt>Largo</dt>
                <dd>{{ kayak.length }} cm</dd>
              </div>
              <div v-if="kayak.width">
                <dt>Ancho</dt>
                <dd>{{ kayak.width }} cm</dd>
              </div>
              <div v-if="kayak.weight">
                <dt>Peso</dt>
                <dd>{{ kayak.weight }} kg</dd>
              </div>
              <div v-if="kayak.maxCapacity">
                <dt>Capacidad</dt>
                <dd>{{ kayak.maxCapacity }} kg</dd>
              </div>
              <div v-if="kayak.material">
                <dt>Material</dt>
                <dd>{{ MATERIAL_LABELS[kayak.material] || kayak.material }}</dd>
              </div>
              <div v-if="kayak.propulsion">
                <dt>Propulsión</dt>
                <dd>{{ PROPULSION_LABELS[kayak.propulsion] || kayak.propulsion }}</dd>
              </div>
            </dl>

            <div class="kayak-actions">
              <button class="hemmingway-btn hemmingway-btn-ghost" @click="openEdit(kayak)">
                Editar
              </button>
              <template v-if="confirmingId === kayak.id">
                <button class="hemmingway-btn hemmingway-btn-secondary" @click="remove(kayak)">
                  Confirmar
                </button>
                <button class="hemmingway-btn hemmingway-btn-ghost" @click="cancelRemove">
                  Cancelar
                </button>
              </template>
              <button
                v-else
                class="hemmingway-btn hemmingway-btn-secondary"
                @click="askRemove(kayak)"
              >
                Eliminar
              </button>
            </div>
          </div>
        </div>

        <p v-else class="text-muted">
          Aún no tenés kayaks propios. Agregá uno o elegilo del catálogo de abajo.
        </p>
      </section>

      <section class="kayaks-section">
        <div class="section-head">
          <h2 class="hemmingway-title">Catálogo</h2>
          <span class="kayak-count">{{ catalog.length }}</span>
        </div>
        <p class="text-muted catalog-hint">
          Modelos comunes para elegir. Al agregar uno se guarda como copia propia en tu lista;
          si tu modelo no está, crealo con “Agregar kayak”.
        </p>

        <div class="kayak-grid">
          <div v-for="kayak in catalog" :key="kayak.id" class="hemmingway-card kayak-card kayak-card-catalog">
            <div class="kayak-head">
              <h3>{{ kayak.name }}</h3>
              <span class="hemmingway-badge">{{ TYPE_LABELS[kayak.type] || kayak.type }}</span>
            </div>

            <dl class="kayak-specs">
              <div v-if="kayak.length">
                <dt>Largo</dt>
                <dd>{{ kayak.length }} cm</dd>
              </div>
              <div v-if="kayak.width">
                <dt>Ancho</dt>
                <dd>{{ kayak.width }} cm</dd>
              </div>
              <div v-if="kayak.weight">
                <dt>Peso</dt>
                <dd>{{ kayak.weight }} kg</dd>
              </div>
              <div v-if="kayak.maxCapacity">
                <dt>Capacidad</dt>
                <dd>{{ kayak.maxCapacity }} kg</dd>
              </div>
              <div v-if="kayak.material">
                <dt>Material</dt>
                <dd>{{ MATERIAL_LABELS[kayak.material] || kayak.material }}</dd>
              </div>
              <div v-if="kayak.propulsion">
                <dt>Propulsión</dt>
                <dd>{{ PROPULSION_LABELS[kayak.propulsion] || kayak.propulsion }}</dd>
              </div>
            </dl>

            <div class="kayak-actions">
              <button
                v-if="mineNames.has(kayak.name.toLowerCase())"
                class="hemmingway-btn hemmingway-btn-ghost"
                disabled
              >
                Ya tenés
              </button>
              <button
                v-else
                class="hemmingway-btn hemmingway-btn-primary"
                :disabled="saving"
                @click="addFromCatalog(kayak)"
              >
                Añadir a mis kayaks
              </button>
            </div>
          </div>
        </div>
      </section>
    </template>

    <div v-if="showForm" class="modal-backdrop" @click.self="closeForm">
      <form class="hemmingway-card modal" @submit.prevent="save">
        <h2 class="hemmingway-title">{{ editingId ? 'Editar kayak' : 'Agregar kayak' }}</h2>

        <label class="field">
          <span>Nombre</span>
          <input v-model="form.name" class="hemmingway-input" required />
        </label>

        <label class="field">
          <span>Tipo</span>
          <select v-model="form.type" class="hemmingway-input">
            <option v-for="t in TYPES" :key="t" :value="t">{{ TYPE_LABELS[t] || t }}</option>
          </select>
        </label>

        <div class="field-row">
          <label class="field">
            <span>Largo (cm)</span>
            <input v-model="form.length" type="number" step="any" class="hemmingway-input" />
          </label>
          <label class="field">
            <span>Ancho (cm)</span>
            <input v-model="form.width" type="number" step="any" class="hemmingway-input" />
          </label>
        </div>

        <div class="field-row">
          <label class="field">
            <span>Peso (kg)</span>
            <input v-model="form.weight" type="number" step="any" class="hemmingway-input" />
          </label>
          <label class="field">
            <span>Capacidad (kg)</span>
            <input v-model="form.maxCapacity" type="number" step="any" class="hemmingway-input" />
          </label>
        </div>

        <label class="field">
          <span>Material</span>
          <select v-model="form.material" class="hemmingway-input">
            <option v-for="m in MATERIALS" :key="m" :value="m">{{ MATERIAL_LABELS[m] || m }}</option>
          </select>
        </label>

        <label class="field">
          <span>Propulsión</span>
          <select v-model="form.propulsion" class="hemmingway-input">
            <option v-for="p in PROPULSIONS" :key="p" :value="p">{{ PROPULSION_LABELS[p] || p }}</option>
          </select>
        </label>

        <p v-if="error" class="form-error">{{ error }}</p>

        <div class="modal-actions">
          <button type="button" class="hemmingway-btn hemmingway-btn-ghost" @click="closeForm">
            Cancelar
          </button>
          <button type="submit" class="hemmingway-btn hemmingway-btn-primary" :disabled="saving">
            {{ saving ? 'Guardando...' : 'Guardar' }}
          </button>
        </div>
      </form>
    </div>
  </div>
</template>

<style scoped>
.page-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
  margin-bottom: 8px;
}
.kayaks-section {
  margin-top: 28px;
}
.section-head {
  display: flex;
  align-items: baseline;
  gap: 10px;
  margin-bottom: 12px;
}
.section-head h2 {
  margin: 0;
  font-size: 1.3rem;
}
.kayak-count {
  font-family: 'IBM Plex Mono', monospace;
  font-size: 0.85rem;
  color: var(--hemmingway-text-muted, #5d7794);
}
.catalog-hint {
  margin: 0 0 16px;
  max-width: 70ch;
  font-size: 0.9rem;
}
.kayak-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 18px;
}
.kayak-card-catalog {
  border-style: dashed;
}
.kayak-head {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 14px;
}
.kayak-head h3 {
  margin: 0;
  font-size: 1.1rem;
}
.kayak-specs {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px 16px;
  margin: 0 0 16px;
}
.kayak-specs dt {
  font-size: 0.72rem;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--hemmingway-text-muted, #5d7794);
}
.kayak-specs dd {
  margin: 2px 0 0;
  font-family: 'IBM Plex Mono', monospace;
  font-size: 0.9rem;
}
.kayak-actions {
  display: flex;
  gap: 10px;
}
.kayak-actions .hemmingway-btn {
  flex: 1;
}
.form-success {
  margin: 0 0 16px;
  padding: 10px 14px;
  border-radius: 8px;
  background: rgba(56, 189, 248, 0.12);
  color: #7dd3fc;
  font-size: 0.9rem;
}
.modal-backdrop {
  position: fixed;
  inset: 0;
  background: rgba(3, 8, 15, 0.7);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
  z-index: 50;
}
.modal {
  width: min(520px, 100%);
  max-height: 90vh;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.field {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.field > span {
  font-size: 0.8rem;
  color: var(--hemmingway-text-muted, #8ba3bd);
}
.field-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 14px;
}
.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 8px;
}
.form-error {
  color: #ff8a80;
  margin: 0;
  font-size: 0.85rem;
}
.empty-state {
  text-align: center;
  padding: 48px 16px;
}
.empty-state h3 {
  margin: 0 0 6px;
}
.loading {
  padding: 32px 0;
  color: var(--hemmingway-text-muted, #8ba3bd);
}
</style>