<script setup>
import { computed, h, onMounted, onBeforeUnmount, ref } from 'vue'

const props = defineProps({
  src: { type: String, required: true },
  alt: { type: String, default: 'Interactive 3D model' },
  height: { type: [Number, String], default: 365 },
  exposure: { type: Number, default: 1 },
  toneMapping: { type: String, default: 'neutral' },
  orientation: { type: String, default: '0deg 0deg 0deg' },
  cameraOrbit: { type: String, default: '0deg 75deg auto' },
  autoRotate: { type: Boolean, default: false },
  rotationPerSecond: { type: String, default: '10deg' },
})
const error = ref('')
const ready = ref(false)
const host = ref(null)
const renderScale = ref(1)
const viewerHeight = computed(() => typeof props.height === 'number' ? `${props.height}px` : props.height)
let resizeObserver
function updateResolution() {
  const element = host.value
  if (!element?.clientWidth) return
  const slideScale = element.getBoundingClientRect().width / element.clientWidth
  // Render at the displayed size, then supersample fine CAD edges.
  renderScale.value = Math.min(4, Math.max(1, slideScale) * 1.5)
}
const files = import.meta.glob('../fig/**/*.glb', {
  eager: true, query: '?url', import: 'default',
})
const source = computed(() => {
  const path = props.src.replace(/^\.?\//, '')
  return files[`../${path}`] || props.src
})
onMounted(async () => {
  updateResolution()
  resizeObserver = new ResizeObserver(updateResolution)
  resizeObserver.observe(host.value)
  window.addEventListener('resize', updateResolution)
  try {
    const { ModelViewerElement } = await import('../vendor/model-viewer/model-viewer.min.js')
    // Do not sacrifice detail to maintain the viewer's target frame rate.
    ModelViewerElement.minimumRenderScale = 1
    await customElements.whenDefined('model-viewer')
    ready.value = true
  } catch (e) {
    error.value = `Unable to load model-viewer: ${e.message}`
  }
})
onBeforeUnmount(() => {
  resizeObserver?.disconnect()
  window.removeEventListener('resize', updateResolution)
})
// Render the web component directly, without a global Vue compiler setting.
const Viewer = () => h('model-viewer', {
  src: source.value,
  alt: props.alt,
  'camera-controls': '',
  'auto-rotate': props.autoRotate ? '' : null,
  'rotation-per-second': props.rotationPerSecond,
  'auto-rotate-delay': '0',
  'touch-action': 'none',
  'interaction-prompt': 'none',
  // Force an attribute so Vue cannot shadow the web component's setter.
  '^exposure': String(props.exposure),
  'tone-mapping': props.toneMapping,
  '^orientation': props.orientation,
  'camera-orbit': props.cameraOrbit,
  'min-camera-orbit': 'auto 0deg auto',
  'max-camera-orbit': 'auto 180deg auto',
  loading: 'eager',
  style: {
    display: 'block', width: `${renderScale.value * 100}%`,
    height: `calc(${viewerHeight.value} * ${renderScale.value})`,
    transform: `scale(${1 / renderScale.value})`,
    transformOrigin: 'top left',
    background: '#121212',
  },
  onError: () => { error.value = `Unable to load GLB: ${props.src}` },
  onLoad: () => { error.value = '' },
})
</script>

<template>
  <div ref="host" @click.stop @pointerdown.stop @keydown.stop @wheel.stop>
    <div :style="{ height: viewerHeight, overflow: 'hidden' }">
      <Viewer v-if="ready" />
    </div>
    <p v-if="error" role="alert" style="color: #fca5a5; font-size: 14px">{{ error }}</p>
  </div>
</template>
