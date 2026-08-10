<template>
  <div ref="mapEl" class="w-full h-full rounded-lg"></div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'
import { useSlideContext } from '@slidev/client'

const { $clicks } = useSlideContext()

const cities = [
  { name: 'Kharkiv', coords: [49.9935, 36.2304], zoom: 11 },
  { name: 'Helsinki', coords: [60.1699, 24.9384], zoom: 11 },
  { name: 'Wuhan', coords: [30.5928, 114.3055], zoom: 11 },
]

const mapEl = ref(null)
let map

onMounted(() => {
  map = L.map(mapEl.value, { zoomControl: false, attributionControl: false })
    .setView(cities[0].coords, 4) // start zoomed out
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png').addTo(map)
})

watch($clicks, (n) => {
  const city = cities[n] ?? cities[cities.length - 1]
  map.flyTo(city.coords, city.zoom, { duration: 2.5 })
})
</script>
