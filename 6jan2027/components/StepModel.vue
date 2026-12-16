<template>
  <div @click.stop @keydown.stop @wheel.stop>
    <iframe :src="viewerUrl" :title="`3D model: ${src}`"
      style="width: 100%; height: 365px; border: 0; border-radius: 8px" />
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({ src: { type: String, required: true } })
const base = import.meta.env.BASE_URL
// Let Vite include STEP assets in both development and exported builds.
const files = import.meta.glob('../fig/step/**/*.{step,stp,STEP,STP,json,obj,OBJ}', {
  eager: true, query: '?url', import: 'default',
})
const previews = import.meta.glob('../public/models/*.json', {
  eager: true, query: '?url', import: 'default',
})
const viewerUrl = computed(() => {
  const path = props.src.replace(/^\.?\//, '')
  const source = files[`../${path}`] || props.src
  const stem = path.split('/').pop().replace(/\.(step|stp)$/i, '')
  const preview = previews[`../public/models/${stem}.json`]
  const model = preview || source
  return `${base}step-viewer.html?model=${encodeURIComponent(new URL(model, window.location.href).href)}`
})
</script>
