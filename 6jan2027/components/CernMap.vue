<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import { circleMarker, map, tileLayer } from 'leaflet'
import 'leaflet/dist/leaflet.css'

const container = ref(null)
let campusMap
let resizeObserver

onMounted(() => {
  campusMap = map(container.value, {
    keyboard: false,
  }).setView([46.2349, 6.0505], 14)
  campusMap.attributionControl.setPrefix(false)

  // Render 256-pixel tiles at half size for a sharper projected map.
  tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    tileSize: 128,
    zoomOffset: 1,
    maxZoom: 18,
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>',
  }).addTo(campusMap)

  circleMarker([46.233058, 6.055692], {
    radius: 7,
    color: 'white',
    weight: 2,
    fillColor: '#0063a3',
    fillOpacity: 1,
  }).bindTooltip('CERN Science Gateway').addTo(campusMap)

  resizeObserver = new ResizeObserver(() => campusMap.invalidateSize({ pan: false }))
  resizeObserver.observe(container.value)
})

onUnmounted(() => {
  resizeObserver?.disconnect()
  campusMap?.remove()
})
</script>

<template>
  <div ref="container" role="region" aria-label="Interactive map of CERN’s Meyrin campus" />
</template>
